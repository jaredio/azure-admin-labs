# Lab 04 - Virtual networking

[Microsoft's lab instructions](https://github.com/MicrosoftLearning/AZ-104-MicrosoftAzureAdministrator/blob/master/Instructions/Labs/LAB_04-Implement_Virtual_Networking.md)

## What I built

Everything went in `az104-rg4` in East US.

```
az104-rg4
├── CoreServicesVnet 10.20.0.0/16
│   ├── SharedServicesSubnet 10.20.10.0/24   <- myNSGSecure attached here
│   └── DatabaseSubnet       10.20.20.0/24
├── ManufacturingVnet 10.30.0.0/16           <- linked to private.contoso.com
│   ├── SensorSubnet1 10.30.20.0/24
│   └── SensorSubnet2 10.30.21.0/24
├── asg-web               application security group
├── myNSGSecure           network security group
├── contosoxyz104.com     public DNS zone (www -> 10.1.1.4)
└── private.contoso.com   private DNS zone (sensorvm -> 10.1.1.4)
```

- **CoreServicesVnet**: made in the portal, deleted the default subnet, added two /24s. Then exported the template.
- **ManufacturingVnet**: deployed from that exported template with the names and ranges swapped. It uses 10.30 so it won't overlap CoreServicesVnet if I peer them later.
- **myNSGSecure** rules:

| Direction | Name | Priority | Source | Destination | Ports | Action |
|-----------|------|----------|--------|-------------|-------|--------|
| Inbound | AllowASG | 100 | asg-web | Any | 80, 443 TCP | Allow |
| Outbound | DenyInternetOutbound | 4096 | Any | Internet (service tag) | Any | Deny |

- **Public DNS zone** with an A record for `www`. I had to use a made-up name since contoso.com is taken.
- **Private DNS zone** `private.contoso.com`, linked only to ManufacturingVnet, with an A record for `sensorvm`.

## What went wrong

**The template deploy failed the first time.**

```
Subnet 'SharedServicesSubnet' is not valid because its IP address range is outside
the IP address range of virtual network 'ManufacturingVnet'. (Code: NetcfgSubnetRangeOutsideVnet)
```

I did the find and replace in the portal's template editor instead of locally. The VNet name and address space changed, but the subnet edits didn't all take, so the VNet was 10.30.0.0/16 while the subnets were still 10.20.x.x. Found the real error under az104-rg4 > Deployments > the failed deployment. The popup error by itself doesn't say anything useful.

When I went back in, the subnet `name` fields were fixed but the `id` lines still had the old names. The exported template also lists each subnet twice, once inside the VNet and once as its own resource, so there are more spots to change than you'd think. I searched for every old name and for `10.20` until each came back with no results, then redeployed and it worked.

**nslookup said NXDOMAIN.** I used `ns1-02.azure-dns.com` but my zone was on the `-01` set. Each zone gets its own set of four name servers, all with the same number. Copy them from that zone's overview page.

```
$ nslookup www.contosoxyz104.com ns1-01.azure-dns.com
Name:    www.contosoxyz104.com
Address: 10.1.1.4

$ nslookup www.contosoxyz104.com
** server can't find www.contosoxyz104.com: NXDOMAIN
```

The second one fails because I never delegated the domain. My normal DNS has no idea Azure hosts it.

**The portal delete didn't happen.** az104-rg4 was still there afterwards. Deleted it from the CLI instead.

## Worth remembering

- A subnet has to be inside the VNet's range and can't overlap another subnet. VNets you might connect later can't overlap either.
- Azure reserves 5 IPs in every subnet (first four and the last), so a /24 gives 251 usable, not 256.
- NSG rules go lowest number first and stop at the first match. My Deny at 4096 beats the default AllowInternetOutBound at 65001.
- Default rules (65000+) can't be deleted, only overridden. Inbound ends in DenyAllInBound.
- If there's an NSG on the subnet and on the NIC, traffic has to get through both. Inbound hits the subnet first, outbound hits the NIC first.
- An ASG is just a label for a group of VMs so rules don't need IP addresses.
- Service tags like `Internet`, `VirtualNetwork` and `AzureLoadBalancer` are IP ranges Microsoft keeps up to date for you.
- A public DNS zone isn't live until the registrar points the domain's NS records at Azure's name servers.
- A private DNS zone only works for VNets that are linked to it. A zone can link to many VNets, but a VNet can only have auto registration on with one zone.
- NetworkWatcherRG shows up on its own the first time you create a VNet in a region.
