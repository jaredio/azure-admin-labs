# Commands I keep looking up

## Deploying templates

| | PowerShell | Azure CLI |
|---|---|---|
| Deploy to a resource group | `New-AzResourceGroupDeployment` | `az deployment group create` |
| Resource group | `-ResourceGroupName` | `--resource-group` |
| Template | `-TemplateFile` | `--template-file` |
| Parameters | `-TemplateParameterFile` | `--parameters` |

```powershell
New-AzResourceGroupDeployment -ResourceGroupName <rg> -TemplateFile template.json -TemplateParameterFile parameters.json

# pass a parameter directly instead of using a parameters file
New-AzResourceGroupDeployment -ResourceGroupName <rg> -TemplateFile template.json -disks_az104_disk1_name az104-disk3
```

```bash
az deployment group create --resource-group <rg> --template-file template.json --parameters parameters.json
az deployment group create --resource-group <rg> --template-file main.bicep

az bicep build --file main.bicep          # Bicep -> JSON
az bicep decompile --file template.json   # JSON -> Bicep
```

## Checking what's there

```powershell
Get-AzContext
Get-AzDisk | ft Name,ResourceGroupName,DiskSizeGb,ProvisioningState
```

```bash
az account show
az group list --output table
az disk list --resource-group <rg> --output table
```

## Azure CLI on my Mac

```bash
brew install azure-cli
az login
az account show --output table
```

I tried PowerShell locally too and gave up. `Connect-AzAccount` kept failing on macOS, even with `-DeviceCode`. Cloud Shell is fine for PowerShell.

## DNS

```bash
nslookup www.example.com ns1-01.azure-dns.com   # ask Azure's name server directly
az network dns record-set a list --resource-group <rg> --zone-name <zone> --output table
```

## Cleaning up

```powershell
Remove-AzResourceGroup -Name <rg>
```

```bash
az group delete --name <rg> --yes --no-wait
```

Remove any locks first or the delete fails.

## Editing files in Cloud Shell without the editor

```powershell
(Get-Content file.json) -replace 'old','new' | Set-Content file.json
```

```bash
sed -i 's/old/new/' file.json
```
