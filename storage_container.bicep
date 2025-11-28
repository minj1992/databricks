// Azure Storage Container Bicep Template

@description('Name of the Storage Account')
param storageAccountName string

@description('Name of the Storage Container')
param containerName string

@description('Public access level: None, Blob, or Container')
@allowed([
  'None'
  'Blob'
  'Container'
])
param accessLevel string = 'None'

resource storageContainer 'Microsoft.Storage/storageAccounts/blobServices/containers@2023-01-01' = {
  name: '${storageAccountName}/default/${containerName}'
  properties: {
    publicAccess: accessLevel
  }
}
