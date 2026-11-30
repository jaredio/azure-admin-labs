# Error codes I've run into

Three different things can block a request in Azure, and the error code tells you which one.

| Error | What blocked it | Fix |
|-------|-----------------|-----|
| `AuthorizationFailed` | RBAC. The person doesn't have permission. | Give them a role at the right scope |
| `RequestDisallowedByPolicy` | Azure Policy. The resource isn't allowed. | Make the resource compliant, or get an exemption |
| `ScopeLocked` (409) | A resource lock | Remove the lock (needs Owner or User Access Administrator) |

The way I think about it: RBAC checks the **person**, Policy checks the **resource**, and a lock blocks the change no matter who you are. Owner gets past RBAC but not the other two.

## Where I hit them

- `RequestDisallowedByPolicy`: [Lab 02b](../lab02b-policy-locks/), creating a storage account without the required tag
- `ScopeLocked`: [lock test](../extra-lock-test/), showing access keys and adding a tag under a ReadOnly lock

## Other errors

- **"Selected user account does not exist in tenant 'Microsoft Services'"**: signing in through a link that points at Microsoft's tenant. Go straight to portal.azure.com in a private window.
- **"Unable to open parameters.json in editor"**: the Cloud Shell editor. Edit from the command line instead (see [Lab 03](../lab03-arm-bicep/)).
