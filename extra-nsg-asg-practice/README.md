# Extra - NSG and ASG practice

Not one of the official labs. After Lab 04 I could follow the steps but I didn't really get how NSGs and ASGs work together, so I built a small web/database setup from the CLI and broke it on purpose a few ways.

The goal: only web servers can reach the database, and only on 5432 (PostgreSQL). Nothing else gets in.

## Setup

Everything went in `practice-rg` in East US.

```
practice-rg
└── PracticeVnet 10.40.0.0/16
    ├── web-subnet 10.40.1.0/24
    │   └── web1  10.40.1.4   (in asg-web)
    └── db-subnet  10.40.2.0/24   <- nsg-db attached here
        └── db1   10.40.2.4   (in asg-db)
```

- Two ASGs, `asg-web` and `asg-db`
- Two Ubuntu VMs, no public IPs, created with `--nsg ""` so Azure wouldn't make a NIC NSG for me
- `nsg-db` on the db subnet

```bash
az vm create --resource-group practice-rg --name db1 --image Ubuntu2404 \
  --size Standard_D2ls_v6 --vnet-name PracticeVnet --subnet db-subnet \
  --public-ip-address "" --nsg "" --asgs asg-db \
  --admin-username azureuser --generate-ssh-keys
```

## Testing

I didn't log into the VMs at all. Every test was IP flow verify from Network Watcher, which tells you if a packet would get through and which rule decided it.

```bash
az network watcher test-ip-flow --resource-group practice-rg --vm db1 \
  --direction Inbound --protocol TCP \
  --local 10.40.2.4:5432 --remote 10.40.1.4:50000
```

Test A is web1 to db1 on 5432. Test B is the same but on 22.

## Results

| Step | What I changed | Test A (5432) | Test B (22) |
|------|----------------|---------------|-------------|
| 1 | Only `AllowWebToDb` (100, asg-web to asg-db, 5432) | Allow, AllowWebToDb | **Allow, AllowVnetInBound** |
| 2 | Added `DenyVnetInbound` (4000, source VirtualNetwork, Deny) | Allow, AllowWebToDb | Deny, DenyVnetInbound |
| 3 | Took web1 out of asg-web | **Deny, DenyVnetInbound** | Deny |
| 4 | Put web1 back, added a NIC NSG on db1 with `DenyPostgres` (100, 5432 Deny) | **Deny, DenyPostgres** | Deny |

## What each step showed me

**Step 1 was the trap.** I added the Allow rule and thought the database was locked down. It wasn't. The default `AllowVnetInBound` at 65000 still lets anything in the VNet hit any port. An Allow rule on its own doesn't block anything.

**Step 2** fixed it. The Deny has to be a higher number than my Allow (so the Allow still gets checked first) and lower than 65000 (so it beats the default). 4000 works.

**Step 3** I didn't touch a single rule, just removed the tag from web1's NIC:

```bash
az network nic ip-config update --resource-group practice-rg \
  --nic-name web1VMNic --name ipconfigweb1 --remove applicationSecurityGroups
```

And web1 lost access. Adding it back (`--asgs asg-web`) gave it back. So access follows the ASG, not the server. If you add a new web server you put it in the group, you don't edit the rule.

**Step 4** the subnet NSG said Allow and the NIC NSG said Deny, and Deny won. Inbound goes through the subnet NSG first, then the NIC NSG, and both have to allow it.

## Effective security rules

The portal didn't show me the two NSGs separately like I expected, so I used the CLI:

```bash
az network nic list-effective-nsg --resource-group practice-rg --name db1VMNic
```

It lists every rule from both NSGs that applies to that NIC. I had 9 inbound: my 3 plus the 3 defaults from each NSG.

IP flow verify = will this one packet get through.
Effective security rules = show me everything that applies to this VM.

## What went wrong

**SkuNotAvailable on B1s and B2s.** East US was just out of those sizes. That's a capacity problem, not something wrong with my account.

**0 vCPU quota on a bunch of VM families.** New pay-as-you-go subscriptions start with low limits per family. `az vm list-usage --location eastus -o table` shows what you've got. I ended up on Standard_D2ls_v6. Lab 05 uses D2s_v5 which I have no quota for, so I'll swap to D2s_v6.

## Takeaways

- No NSG means no filtering at all
- An Allow rule alone doesn't lock anything down. You need a Deny under it to beat AllowVnetInBound
- Lowest number wins, first match stops
- Access follows the ASG. Change who's in the group, not the rule
- Subnet NSG and NIC NSG both have to allow it

Tore it all down with `az group delete --name practice-rg --yes --no-wait`.
