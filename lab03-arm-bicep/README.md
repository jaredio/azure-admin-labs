# Lab 03 - ARM templates and Bicep

[Microsoft's lab instructions](https://github.com/MicrosoftLearning/AZ-104-MicrosoftAzureAdministrator/blob/master/Instructions/Labs/LAB_03b-Manage_Azure_Resources_by_Using_ARM_Templates.md)

## What I built

The same thing five times: a 32 GiB managed disk in `az104-rg3`, deployed a different way each time.

| Disk | How |
|------|-----|
| az104-disk1 | Portal, then exported the template |
| az104-disk2 | Edited the exported template, deployed with "Deploy a custom template" |
| az104-disk3 | PowerShell in Cloud Shell |
| az104-disk4 | Azure CLI (Bash) in Cloud Shell |
| az104-disk5 | Bicep ([azuredeploydisk.bicep](azuredeploydisk.bicep)) |

Final result:

```
Name         ResourceGroup  Location  Zones  Sku              SizeGb  ProvisioningState
-----------  -------------  --------  -----  ---------------  ------  -----------------
az104-disk1  az104-rg3      eastus    1      Standard_LRS     32      Succeeded
az104-disk2  az104-rg3      eastus    1      Standard_LRS     32      Succeeded
az104-disk3  az104-rg3      eastus    1      Standard_LRS     32      Succeeded
az104-disk4  az104-rg3      eastus    1      Standard_LRS     32      Succeeded
az104-disk5  az104-rg3      eastus           StandardSSD_LRS  32      Succeeded
```

## What went wrong

**The Cloud Shell editor wouldn't open my files.** It kept giving "Unable to open parameters.json in editor". I gave up on it and edited from the command line instead:

```powershell
# PowerShell
(Get-Content parameters.json) -replace '"value": null','"value": "az104-disk3"' | Set-Content parameters.json
```

```bash
# Bash
sed -i 's/az104-disk3/az104-disk4/' parameters.json
```

**The exported parameters file had `"value": null`.** I tried to find and replace the disk name in parameters.json and nothing changed. The name only existed in template.json, as the parameter's `defaultValue`. I set the value in the parameters file directly instead, since a value there overrides the template default.

**I started PowerShell from inside Bash** by typing `pwsh`. It works, but I think that's what broke the editor. `exit` drops you back to Bash.

## Things I noticed

**Disks 1-4 are in zone 1, disk 5 has no zone.** The first four all came from the exported template, which recorded the zone. My Bicep file doesn't mention zones. A template deploys exactly what's written in it.

**The portal makes deployments too.** Under the resource group's Deployments page, the portal-created disk shows up as `CreateDiskBlade-...`. Everything goes through Azure Resource Manager no matter how you deploy.

**Mode: Incremental.** The PowerShell output showed this. Incremental (the default) leaves alone anything in the resource group that isn't in the template, which is why disks 1 and 2 survived. Complete mode would have deleted them.

## Commands

```powershell
New-AzResourceGroupDeployment -ResourceGroupName az104-rg3 -TemplateFile template.json -TemplateParameterFile parameters.json
Get-AzDisk | ft Name,ResourceGroupName,DiskSizeGb,ProvisioningState
```

```bash
az deployment group create --resource-group az104-rg3 --template-file template.json --parameters parameters.json
az deployment group create --resource-group az104-rg3 --template-file azuredeploydisk.bicep
az disk list --resource-group az104-rg3 --output table
az group delete --name az104-rg3 --yes --no-wait
```

## Worth remembering

- ARM templates are declarative JSON. You describe what you want, not the steps.
- The template is what to build. The parameters file is the values that change between deployments.
- Bicep does the same job with much less syntax, has type checking, and compiles to ARM JSON. The same deploy commands work for both.
- `az bicep build` turns Bicep into JSON. `az bicep decompile` goes the other way.
- When a deployment fails, go to the resource group, then Deployments, and open the failed one.
