# Lab 01 - Entra ID identities

[Microsoft's lab instructions](https://github.com/MicrosoftLearning/AZ-104-MicrosoftAzureAdministrator/blob/master/Instructions/Labs/LAB_01-Manage_Entra_ID_Identities.md)

## What I built

- A member user, `az104-user1`, with job title "IT Lab Administrator", department IT, usage location US
- A guest user, invited by email (B2B)
- A security group, **IT Lab Administrators**, with assigned membership. Both users are members and I'm the owner.

## What went wrong

**Couldn't even get into the portal at first.** I got "Selected user account does not exist in tenant 'Microsoft Services'". I'd followed a link that pointed at Microsoft's own tenant instead of mine. Opening a private window and going straight to portal.azure.com fixed it.

**Guest invite and my own email.** I almost invited the same email I use for the tenant. That account is already in the directory, so it would have either failed or ended up as both a member and a guest. I used a second address instead.

## Worth remembering

- A user needs a **usage location** before you can assign them a license.
- **Guests** sign in with their own home account. My tenant just stores a reference. Their UPN ends up looking like `name_domain.com#EXT#@tenant.onmicrosoft.com`.
- **Security groups** are for access. **Microsoft 365 groups** are for collaboration (mailbox, Teams, SharePoint).
- **Dynamic membership needs Entra ID P1** at minimum. I said P2 the first time I quizzed myself. P2 adds PIM, Identity Protection and access reviews on top of P1.
- A dynamic rule looks like `user.jobTitle -eq "IT Lab Administrator"`.
