# Extra - ReadOnly vs. Delete locks

Not one of the official labs. I wasn't confident on how the two lock types actually behave, so I set up a storage account and tried the same three things under each lock.

## Setup

- Resource group `az104-rg-locktest`
- Storage account `locktest472347` (Standard, LRS)
- Lock on the resource group, first ReadOnly, then Delete

## Results

| Action | No lock | ReadOnly | Delete (CanNotDelete) |
|--------|---------|----------|-----------------------|
| Open the Overview page | works | works | works |
| Show access keys | works | **blocked** | works |
| Add a tag | works | **blocked** | works |
| Delete the storage account | works | blocked | **blocked** |

Error with ReadOnly:

```
ScopeLocked (409)
... cannot perform write operation because following scope(s) are locked ...
Cannot access the data plane because of a read lock on the resource or its parent.
```

## Gotcha: the portal cached the keys

Right after adding the ReadOnly lock I could still see the access keys, which threw me off. The portal had loaded them before the lock existed. After a hard refresh (Cmd+Shift+R) I got the ScopeLocked error above.

## Why ReadOnly blocks listing keys

ReadOnly only allows real reads (GET). Listing storage keys is a POST action in Azure, even though it feels like reading. Starting or restarting a VM is the same. So ReadOnly ends up breaking a lot more than you'd expect.

## Takeaway

Use **Delete** locks to protect important stuff. ReadOnly is rarely what you actually want.
