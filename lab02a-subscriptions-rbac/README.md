# Lab 02a - Management groups and RBAC

[Microsoft's lab instructions](https://github.com/MicrosoftLearning/AZ-104-MicrosoftAzureAdministrator/blob/master/Instructions/Labs/LAB_02a_Manage_Subscriptions_and_RBAC_Entra.md)

## What I built

- A **Help Desk** security group (the lab assumes you already have one)
- A management group, `az104-mg1`, under the Tenant Root Group
- A role assignment: Help Desk gets **Virtual Machine Contributor** at the `az104-mg1` scope
- A custom role, **Custom Support Request**. It's a clone of Support Request Contributor with one permission removed (registering the Microsoft.Support resource provider).

## What went wrong / what surprised me

**No "Eligible" option.** The lab says to leave the assignment type as Eligible. That comes from PIM, which needs Entra ID P2, and I don't have it. I used Active instead.

**I had User Access Administrator at root and didn't add it.** On the role assignments page I saw UAA on my account, inherited from Root. That's what you get when "Access management for Azure resources" is turned on in Entra ID properties. It gives you access to every subscription in the tenant, so it should be off unless you actually need it.

**Activity log filter.** I couldn't find the "Operation" filter the lab mentions. It's under **+ Add Filter**, not shown by default. New entries can also take a few minutes to appear.

**Cleanup has an order.** Remove the role assignment, then delete the custom role, then the management group. The management group won't delete while things still depend on it.

## Worth remembering

- Hierarchy: root management group → management groups → subscriptions → resource groups → resources. The root group's ID is the tenant ID.
- Management groups nest up to 6 levels (not counting root or subscription). A subscription has one parent.
- Whoever creates a management group becomes its Owner.
- Role assignment = **who** (security principal) + **what** (role definition) + **where** (scope).
- **Scope flows down.** **Roles add up.** Reader on a subscription plus Contributor on one resource group = full Contributor in that resource group, read-only everywhere else.
- Owner can grant access. Contributor can't. User Access Administrator can only grant access.
- VM Contributor can manage VMs but not the VNet or storage account they use.
- `NotActions` is not a deny. It just takes permissions out of that one role. Another role can still grant them. Real blocks are deny assignments.
- Entra roles and Azure roles are separate. A Global Admin has no access to VMs by default.
- The activity log keeps 90 days. Send it to Log Analytics if you need longer.
