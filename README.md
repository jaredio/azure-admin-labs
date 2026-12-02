# azure-admin-labs

My notes and code from working through the AZ-104 (Azure Administrator) labs.

I'm doing these in my own pay-as-you-go subscription, not a sandbox, so everything here was actually deployed and then torn down. Each lab folder has what I built, what broke, and what I'd want to remember for the exam.

The lab instructions are Microsoft's: [MicrosoftLearning/AZ-104-MicrosoftAzureAdministrator](https://github.com/MicrosoftLearning/AZ-104-MicrosoftAzureAdministrator). The write-ups are mine.

## Progress

| Lab | Topic | Status |
|-----|-------|--------|
| [01](lab01-entra-identities/) | Entra ID users, guests, groups | done |
| [02a](lab02a-subscriptions-rbac/) | Management groups, RBAC, custom roles | done |
| [02b](lab02b-policy-locks/) | Tags, Azure Policy, resource locks | done |
| [extra](extra-lock-test/) | ReadOnly vs. Delete lock, side by side | done |
| [03](lab03-arm-bicep/) | ARM templates, PowerShell, CLI, Bicep | done |
| [04](lab04-virtual-networking/) | VNets, subnets, NSGs, ASGs, DNS | done |
| [extra](extra-nsg-asg-practice/) | NSG and ASG practice, built and broken from the CLI | done |
| 05 | Intersite connectivity | next |
| 06 | Traffic management | |
| 07 | Storage | |
| 08 | Virtual machines | |
| 09a-c | Web Apps, containers | |
| 10 | Backup | |
| 11 | Monitoring | |

## Things I've used so far

- Azure portal, Cloud Shell (PowerShell and Bash), Azure CLI on my Mac
- Microsoft Entra ID: users, B2B guests, security groups
- Azure RBAC: built-in roles, custom roles, scope and inheritance
- Azure Policy: Deny, Modify, remediation tasks, managed identities
- Resource locks
- ARM templates and Bicep
- Virtual networks, subnets, NSGs, application security groups
- Azure DNS, public and private zones
- Network Watcher: IP flow verify, effective security rules
- Cost Management budgets

## Notes

- [Error codes I've run into](notes/error-codes.md)
- [Commands I keep looking up](notes/commands.md)

## Cost

I set a $10/month budget alert before starting. Labs 01 through 04 cost basically nothing because I deleted every resource group when I finished.
