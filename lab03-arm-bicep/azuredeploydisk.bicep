param managedDiskName string = 'az104-disk5'
param location string = resourceGroup().location
param diskSizeinGiB int = 32
param sku string = 'StandardSSD_LRS'

resource managedDisk 'Microsoft.Compute/disks@2022-07-02' = {
  name: managedDiskName
  location: location
  sku: {
    name: sku
  }
  properties: {
    creationData: {
      createOption: 'Empty'
    }
    diskSizeGB: diskSizeinGiB
  }
}
