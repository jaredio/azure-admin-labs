# Lab 02b - Tags, Azure Policy and locks

[Microsoft's lab instructions](https://github.com/MicrosoftLearning/AZ-104-MicrosoftAzureAdministrator/blob/master/Instructions/Labs/LAB_02b-Manage_Governance_via_Azure_Policy.md)

## What I built

1. Resource group `az104-rg2` with the tag `Cost Center = 000`
2. A **Deny** policy ("Require a tag and its value on resources") scoped to that resource group
3. Swapped it for a **Modify** policy ("Inherit a tag from the resource group if missing") with a remediation task and a system-assigned managed identity
4. A **Delete** lock (`rg-lock`) on the resource group

## What happened

**Deny worked.** Creating a storage account without the tag failed validation:

```
RequestDisallowedByPolicy
Resource 'az104storage1' was disallowed by policy.
Policy(s): Require a tag and its value on resources
```

**Modify worked.** I created `az104storage1337` with no tags at all, and it came out with `Cost Center : 000` copied from the resource group.

**The lock worked.** Trying to delete the resource group as Owner:

```
Resource group az104-rg2 has locks applied. Remove the locks before deleting.
```

Both policies took around 5 to 10 minutes to start working after I assigned them.

## Worth remembering

- RBAC decides **who** can do something. Policy decides **what** is allowed to exist. Locks stop deletion or any change. They're separate checks, and Owner doesn't get around Policy or locks.
- Deny only affects new creates and updates. Existing non-compliant resources keep running and show as non-compliant, and any update to them gets denied.
- **Modify** changes the resource itself (tags, some properties). **DeployIfNotExists** deploys a separate related resource (an agent, diagnostic settings, backup). I mixed these up the first time.
- Modify and DeployIfNotExists need a **managed identity**, because the policy is making changes itself. Deny doesn't, because it only rejects requests.
- To fix resources that already existed before the policy, you need a **remediation task**.
- Contributor can't assign policy. You need Resource Policy Contributor or Owner.
- Tags don't inherit from the resource group on their own. That's what the Modify policy was for.
- You can't put a lock on a management group.
- Cleanup order: remove the lock, then delete the resource group.
