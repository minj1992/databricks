// Azure Networking Bicep Template

@description('Name of the Resource Group')
param rgName string

@description('Location for resources')
param location string

@description('Tags for resources')
param tags object

@description('Virtual Network name')
param vnetName string

@description('Address space for VNet')
param addressSpace array

@description('Subnet configurations')
param subnets array

@description('Network Security Groups')
param nsgs array

@description('Public IP for Bastion')
param bastionPublicIpName string

@description('Bastion Host name')
param bastionHostName string

@description('Private Endpoints configuration')
param privateEndpoints array

// Resource Group
resource resourceGroup 'Microsoft.Resources/resourceGroups@2021-04-01' = {
  name: rgName
  location: location
  tags: tags
}

// Network Security Groups
var nsgResources = [for nsg in nsgs: {
  name: nsg.name
  resource 'Microsoft.Network/networkSecurityGroups@2023-05-01' = {
    name: nsg.name
    location: location
    tags: tags
  }
}]

// Virtual Network with dynamic subnets
resource vnet 'Microsoft.Network/virtualNetworks@2023-05-01' = {
  name: vnetName
  location: location
  tags: tags
  properties: {
    addressSpace: {
      addressPrefixes: addressSpace
    }
    subnets: [for subnet in subnets: {
      name: subnet.name
      properties: {
        addressPrefix: subnet.prefix
        networkSecurityGroup: {
          id: resourceId('Microsoft.Network/networkSecurityGroups', subnet.nsgName)
        }
      }
    }]
  }
}

// Public IP for Bastion Host
resource bastionPublicIp 'Microsoft.Network/publicIPAddresses@2023-05-01' = {
  name: bastionPublicIpName
  location: location
  sku: {
    name: 'Standard'
  }
  properties: {
    publicIPAllocationMethod: 'Static'
  }
}

// Bastion Host
resource bastionHost 'Microsoft.Network/bastionHosts@2023-05-01' = {
  name: bastionHostName
  location: location
  properties: {
    ipConfigurations: [
      {
        name: 'bastionIpConfig'
        properties: {
          subnet: {
            id: resourceId('Microsoft.Network/virtualNetworks/subnets', vnetName, 'AzureBastionSubnet')
          }
          publicIPAddress: {
            id: bastionPublicIp.id
          }
        }
      }
    ]
  }
}

// Private Endpoints
var privateEndpointResources = [for pe in privateEndpoints: {
  name: pe.name
  resource 'Microsoft.Network/privateEndpoints@2023-05-01' = {
    name: pe.name
    location: location
    properties: {
      subnet: {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', vnetName, pe.subnetName)
      }
      privateLinkServiceConnections: [
        {
          name: pe.connectionName
          properties: {
            privateLinkServiceId: pe.serviceId
            groupIds: pe.groupIds
          }
        }
      ]
    }
  }
}]

// Optional: VNet Peering placeholder
// Add VNet peering resources here if needed
