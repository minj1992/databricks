// VNet Peering Bicep Template

@description('Name of the first VNet')
param vnet1Name string

@description('Resource Group of the first VNet')
param vnet1ResourceGroup string

@description('Name of the second VNet')
param vnet2Name string

@description('Resource Group of the second VNet')
param vnet2ResourceGroup string

@description('Location for peering resources')
param location string

@description('Peering name from VNet1 to VNet2')
param peering1Name string

@description('Peering name from VNet2 to VNet1')
param peering2Name string

var vnet1Id = resourceId('Microsoft.Network/virtualNetworks', vnet1Name)
var vnet2Id = resourceId(vnet2ResourceGroup, 'Microsoft.Network/virtualNetworks', vnet2Name)

resource vnet1Peering 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings@2023-05-01' = {
  name: '${vnet1Name}/${peering1Name}'
  location: location
  properties: {
    remoteVirtualNetwork: {
      id: vnet2Id
    }
    allowVirtualNetworkAccess: true
    allowForwardedTraffic: true
    allowGatewayTransit: false
    useRemoteGateways: false
  }
}

resource vnet2Peering 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings@2023-05-01' = {
  name: '${vnet2Name}/${peering2Name}'
  scope: resourceGroup(vnet2ResourceGroup)
  location: location
  properties: {
    remoteVirtualNetwork: {
      id: vnet1Id
    }
    allowVirtualNetworkAccess: true
    allowForwardedTraffic: true
    allowGatewayTransit: false
    useRemoteGateways: false
  }
}
