# Parameters Reference Guide

## Overview
This guide maps the Bicep template parameters to Azure Portal field names and provides quick reference values for manual deployment.

---

## Resource Group Parameters

| Bicep Parameter | Azure Portal Field | Value |
|-----------------|-------------------|-------|
| `rgName` | Resource Group name | `myResourceGroup` |
| `location` | Region | `East US` |
| `tags` | Tags (Key-Value pairs) | See Tags section below |

### Tags
```json
{
  "application": "myApp",
  "environment": "dev",
  "owner": "team@example.com"
}
```

---

## Virtual Network Parameters

| Bicep Parameter | Azure Portal Field | Value |
|-----------------|-------------------|-------|
| `vnetName` | Virtual network name | `myVNet` |
| `addressSpace` | IPv4 address space | `10.0.0.0/16` |

---

## Subnet Configuration

### From: `azure_networking.parameters.json`

#### Subnet 1: Private Subnet
```json
{
  "name": "privateSubnet",
  "prefix": "10.0.1.0/24",
  "nsgName": "privateNSG"
}
```

**Portal Fields**:
- Subnet name: `privateSubnet`
- Address range: `10.0.1.0/24`
- Network security group: `privateNSG`

#### Subnet 2: Public Subnet
```json
{
  "name": "publicSubnet",
  "prefix": "10.0.2.0/24",
  "nsgName": "publicNSG"
}
```

**Portal Fields**:
- Subnet name: `publicSubnet`
- Address range: `10.0.2.0/24`
- Network security group: `publicNSG`

#### Subnet 3: Azure Bastion Subnet
```json
{
  "name": "AzureBastionSubnet",
  "prefix": "10.0.3.0/27",
  "nsgName": "bastionNSG"
}
```

**Portal Fields**:
- Subnet name: `AzureBastionSubnet`
- Address range: `10.0.3.0/27`
- Network security group: `bastionNSG`

⚠️ **IMPORTANT**: The Bastion subnet must use `/27` or larger CIDR block

---

## Network Security Groups (NSGs)

| NSG Name | Purpose | Associated Subnet |
|----------|---------|-------------------|
| `privateNSG` | Controls traffic for private resources | `privateSubnet` |
| `publicNSG` | Controls traffic for public-facing resources | `publicSubnet` |
| `bastionNSG` | Controls access to Bastion host | `AzureBastionSubnet` |

### NSG Rule for Bastion (Minimum Required)

| Field | Value |
|-------|-------|
| Source | Any |
| Source port ranges | * |
| Destination | Any |
| Destination port ranges | 443 |
| Protocol | TCP |
| Action | Allow |
| Priority | 100 |
| Name | AllowHttps |

---

## Bastion Host Parameters

| Bicep Parameter | Azure Portal Field | Value |
|-----------------|-------------------|-------|
| `bastionPublicIpName` | Public IP name | `bastionPublicIP` |
| `bastionHostName` | Bastion host name | `bastionHost` |
| - | Bastion Tier | `Standard` |
| - | Virtual network | `myVNet` |
| - | Subnet | `AzureBastionSubnet` |
| - | Public IP address | `bastionPublicIP` |

### Public IP Configuration
- **Name**: `bastionPublicIP`
- **SKU**: Standard
- **Tier**: Regional
- **IP Version**: IPv4
- **Assignment**: Static
- **Region**: East US

---

## Storage Account Parameters

| Bicep Parameter | Azure Portal Field | Value |
|-----------------|-------------------|-------|
| `storageAccountName` | Storage account name | `mystorageaccount[UNIQUE]` |
| `containerName` | Container name | `mycontainer` |
| `accessLevel` | Public access level | `None` (Private) |

### Storage Container Configuration
- **Name**: `mycontainer`
- **Access level**: Private (No anonymous access)
- **Storage account**: `mystorageaccount[UNIQUE]`

⚠️ **IMPORTANT**: Storage account names must be:
- Between 3-24 characters
- Lowercase letters and numbers only
- Globally unique across Azure
- Example: `mystorageaccount123` or `mystoragedev01`

---

## Private Endpoints Parameters

### From: `azure_networking.parameters.json`

```json
{
  "name": "storagePrivateEndpoint",
  "subnetName": "privateSubnet",
  "connectionName": "storageConnection",
  "serviceId": "/subscriptions/<subscription-id>/resourceGroups/myResourceGroup/providers/Microsoft.Storage/storageAccounts/myStorageAccount",
  "groupIds": ["blob"]
}
```

| Bicep Parameter | Azure Portal Field | Value |
|-----------------|-------------------|-------|
| `name` | Private endpoint name | `storagePrivateEndpoint` |
| `subnetName` | Virtual network subnet | `privateSubnet` |
| `connectionName` | Connection name | `storageConnection` |
| `serviceId` | Resource | `mystorageaccount[UNIQUE]` |
| `groupIds` | Target sub-resource | `blob` |

### Private Endpoint Deployment Steps
1. **Name**: `storagePrivateEndpoint`
2. **Resource Group**: `myResourceGroup`
3. **Region**: `East US`
4. **Resource type**: `Microsoft.Storage/storageAccounts`
5. **Resource**: Select your storage account
6. **Target sub-resource**: `blob`
7. **Virtual Network**: `myVNet`
8. **Subnet**: `privateSubnet`
9. **Private IP Configuration**: Dynamically allocate IP address

---

## VNet Peering Parameters

### From: `vnet_peering.parameters.json` (if needed)

| Bicep Parameter | Azure Portal Field | Value |
|-----------------|-------------------|-------|
| `vnet1Name` | Virtual network 1 | `myVNet` |
| `vnet1ResourceGroup` | Resource group 1 | `myResourceGroup` |
| `vnet2Name` | Virtual network 2 | `myVNet2` (if created) |
| `vnet2ResourceGroup` | Resource group 2 | `myResourceGroup` |
| `peering1Name` | Peering name (VNet1→VNet2) | `vnet1-to-vnet2` |
| `peering2Name` | Peering name (VNet2→VNet1) | `vnet2-to-vnet1` |
| `location` | Location | `East US` |

### Peering Configuration
- **Allow access from myVNet to myVNet2**: ✓ Checked
- **Allow forwarded traffic**: ✓ Checked
- **Allow gateway transit**: ☐ Unchecked
- **Use remote gateways**: ☐ Unchecked

---

## Complete Parameter Values Summary

### Minimum Set Required

```
RESOURCE GROUP:
  Name: myResourceGroup
  Location: eastus

VIRTUAL NETWORK:
  Name: myVNet
  Address Space: 10.0.0.0/16

SUBNETS:
  1. Name: privateSubnet
     Address: 10.0.1.0/24
     NSG: privateNSG
  
  2. Name: publicSubnet
     Address: 10.0.2.0/24
     NSG: publicNSG
  
  3. Name: AzureBastionSubnet
     Address: 10.0.3.0/27
     NSG: bastionNSG

NSGS:
  Names: privateNSG, publicNSG, bastionNSG

PUBLIC IP:
  Name: bastionPublicIP
  SKU: Standard
  Assignment: Static

BASTION HOST:
  Name: bastionHost
  Tier: Standard
  Virtual Network: myVNet
  Subnet: AzureBastionSubnet

STORAGE ACCOUNT:
  Name: mystorageaccount[UNIQUE]
  Redundancy: LRS
  
STORAGE CONTAINER:
  Name: mycontainer
  Access: Private

PRIVATE ENDPOINT:
  Name: storagePrivateEndpoint
  Subnet: privateSubnet
  Service: blob
```

---

## Key Considerations

### Address Space Planning
- **VNet Address Space**: `10.0.0.0/16` (65,536 addresses)
- **Private Subnet**: `10.0.1.0/24` (256 addresses)
- **Public Subnet**: `10.0.2.0/24` (256 addresses)
- **Bastion Subnet**: `10.0.3.0/27` (32 addresses) ⚠️ Minimum size

### IP Address Calculation
```
10.0.0.0/16 breakdown:
├── 10.0.1.0/24 = 10.0.1.0 - 10.0.1.255
├── 10.0.2.0/24 = 10.0.2.0 - 10.0.2.255
└── 10.0.3.0/27 = 10.0.3.0 - 10.0.3.31

Available for future expansion:
└── 10.0.4.0/22 through 10.0.255.0/24
```

---

## Customization Examples

### For Different Region
Change `location` parameter:
- **West US**: `westus`
- **UK South**: `uksouth`
- **Southeast Asia**: `southeastasia`
- **Europe North**: `northeurope`

### For Different Environment
Update `tags`:
```json
{
  "application": "myApp",
  "environment": "prod",
  "owner": "team@example.com",
  "costCenter": "IT-001"
}
```

### For Larger Address Space
Modify `addressSpace`:
```
Original: 10.0.0.0/16 (65,536 addresses)
Larger:   10.0.0.0/8  (16,777,216 addresses)
```

---

## Important Notes

1. ⚠️ **Bastion Subnet Size**: Must be `/27` or larger
2. ⚠️ **Storage Account Name**: Must be globally unique, lowercase only
3. ⚠️ **Subscription ID**: Required for service ID in Private Endpoints
4. ⚠️ **Region Consistency**: All resources must be in the same region initially
5. ⚠️ **NSG Association**: Subnets must be explicitly associated with NSGs

---

## Quick Copy-Paste Values

**Storage Account Name Options** (choose one and make globally unique):
```
mystorageaccount001
mystorageaccount123
mystoragedev001
mystoragetest01
mystoragestorage99
```

**Common Region Values**:
```
East US: eastus
West US 2: westus2
North Europe: northeurope
West Europe: westeurope
Southeast Asia: southeastasia
```

---

**Last Updated**: November 2025  
**Version**: 1.0
