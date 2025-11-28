# Azure Infrastructure Deployment Checklist

## Pre-Deployment Checklist

- [ ] Azure subscription is active and accessible
- [ ] User has Owner or Contributor role
- [ ] All parameter values noted from `azure_networking.parameters.json`
- [ ] Azure Portal login verified (portal.azure.com)
- [ ] Unique storage account name identified

### Parameter Values to Use:
```
Resource Group Name: myResourceGroup
Location: East US (eastus)
VNet Name: myVNet
VNet Address Space: 10.0.0.0/16
Storage Account: mystorageaccount[UNIQUE_SUFFIX]
Container Name: mycontainer
Tags:
  - application: myApp
  - environment: dev
  - owner: team@example.com
```

---

## Part 1: Resource Group
- [ ] Navigate to Resource Groups
- [ ] Click "+ Create"
- [ ] Enter name: `myResourceGroup`
- [ ] Select region: `East US`
- [ ] Click "Review + create"
- [ ] Click "Create"
- [ ] Wait for deployment completion

---

## Part 2: Network Security Groups (NSGs)

### Create privateNSG
- [ ] Search "Network Security Groups"
- [ ] Click "+ Create"
- [ ] Name: `privateNSG`
- [ ] Resource Group: `myResourceGroup`
- [ ] Region: `East US`
- [ ] Click "Create"

### Create publicNSG
- [ ] Click "+ Create"
- [ ] Name: `publicNSG`
- [ ] Resource Group: `myResourceGroup`
- [ ] Region: `East US`
- [ ] Click "Create"

### Create bastionNSG
- [ ] Click "+ Create"
- [ ] Name: `bastionNSG`
- [ ] Resource Group: `myResourceGroup`
- [ ] Region: `East US`
- [ ] Click "Create"

### Configure bastionNSG Rules
- [ ] Navigate to `bastionNSG`
- [ ] Click "Inbound security rules"
- [ ] Click "+ Add"
- [ ] Add HTTPS (443) rule:
  - [ ] Source: Any
  - [ ] Destination port: 443
  - [ ] Protocol: TCP
  - [ ] Action: Allow
  - [ ] Priority: 100
- [ ] Click "Add"

---

## Part 3: Virtual Network & Subnets

### Create VNet
- [ ] Search "Virtual Networks"
- [ ] Click "+ Create"
- [ ] Name: `myVNet`
- [ ] Resource Group: `myResourceGroup`
- [ ] Region: `East US`
- [ ] Click "Next: IP Addresses"

### Configure IP Address Space
- [ ] Clear default address space
- [ ] Enter: `10.0.0.0/16`

### Add privateSubnet
- [ ] Click "+ Add subnet"
- [ ] Name: `privateSubnet`
- [ ] Address range: `10.0.1.0/24`
- [ ] Click "Add"

### Add publicSubnet
- [ ] Click "+ Add subnet"
- [ ] Name: `publicSubnet`
- [ ] Address range: `10.0.2.0/24`
- [ ] Click "Add"

### Add AzureBastionSubnet
- [ ] Click "+ Add subnet"
- [ ] Name: `AzureBastionSubnet`
- [ ] Address range: `10.0.3.0/27` (IMPORTANT: /27 required)
- [ ] Click "Add"

### Create VNet
- [ ] Click "Review + create"
- [ ] Click "Create"
- [ ] Wait for deployment

### Associate NSGs with Subnets
**For privateSubnet:**
- [ ] Navigate to `myVNet` → Subnets
- [ ] Click `privateSubnet`
- [ ] Click "Network security group"
- [ ] Select `privateNSG`
- [ ] Click "Save"

**For publicSubnet:**
- [ ] Click `publicSubnet`
- [ ] Click "Network security group"
- [ ] Select `publicNSG`
- [ ] Click "Save"

**For AzureBastionSubnet:**
- [ ] Click `AzureBastionSubnet`
- [ ] Click "Network security group"
- [ ] Select `bastionNSG`
- [ ] Click "Save"

---

## Part 4: Public IP Address

- [ ] Search "Public IP addresses"
- [ ] Click "+ Create"
- [ ] Name: `bastionPublicIP`
- [ ] Resource Group: `myResourceGroup`
- [ ] SKU: `Standard`
- [ ] Assignment: `Static`
- [ ] Region: `East US`
- [ ] Click "Create"

---

## Part 5: Bastion Host

- [ ] Search "Bastions"
- [ ] Click "+ Create"
- [ ] Name: `bastionHost`
- [ ] Resource Group: `myResourceGroup`
- [ ] Region: `East US`
- [ ] Tier: `Standard`
- [ ] Click "Next: IP Configuration"
- [ ] Virtual Network: `myVNet`
- [ ] Subnet: `AzureBastionSubnet`
- [ ] Public IP Address: `bastionPublicIP`
- [ ] Click "Create"
- [ ] ⏳ Wait 5-10 minutes for deployment

---

## Part 6: Storage Account

- [ ] Search "Storage accounts"
- [ ] Click "+ Create"
- [ ] Name: `mystorageaccount[UNIQUE_SUFFIX]` (must be globally unique)
- [ ] Resource Group: `myResourceGroup`
- [ ] Region: `East US`
- [ ] Performance: `Standard`
- [ ] Redundancy: `LRS`
- [ ] Click "Review + create"
- [ ] Click "Create"
- [ ] ⏳ Wait for deployment

---

## Part 7: Private Endpoint for Storage

- [ ] Navigate to created storage account
- [ ] Click "Networking" in left menu
- [ ] Click "Private endpoints" tab
- [ ] Click "+ Create" or "+ Private endpoint"
- [ ] Name: `storagePrivateEndpoint`
- [ ] Resource Group: `myResourceGroup`
- [ ] Region: `East US`
- [ ] Click "Next: Resource"

### Resource Configuration
- [ ] Resource type: `Microsoft.Storage/storageAccounts`
- [ ] Resource: `mystorageaccount[UNIQUE_SUFFIX]`
- [ ] Target sub-resource: `blob`
- [ ] Click "Next: Virtual Network"

### Network Configuration
- [ ] Virtual Network: `myVNet`
- [ ] Subnet: `privateSubnet`
- [ ] Private IP: "Dynamically allocate IP address"
- [ ] Click "Next: DNS"
- [ ] Click "Review + create"
- [ ] Click "Create"

---

## Part 8: Storage Container

- [ ] Navigate to storage account
- [ ] Click "Containers" (under Data storage)
- [ ] Click "+ Container"
- [ ] Name: `mycontainer`
- [ ] Public access level: `Private`
- [ ] Click "Create"

---

## Part 9: Verification

- [ ] ✅ Navigate to `myResourceGroup`
- [ ] ✅ Verify Virtual Network exists: `myVNet`
- [ ] ✅ Verify 3 NSGs exist: `privateNSG`, `publicNSG`, `bastionNSG`
- [ ] ✅ Verify Public IP exists: `bastionPublicIP`
- [ ] ✅ Verify Bastion Host exists: `bastionHost`
- [ ] ✅ Verify Storage Account exists: `mystorageaccount[UNIQUE_SUFFIX]`
- [ ] ✅ Verify Private Endpoint exists: `storagePrivateEndpoint`
- [ ] ✅ Verify Container exists: `mycontainer`

### Test Connectivity (if VMs available)
- [ ] Connect to VM via Bastion
- [ ] Verify Bastion connection works
- [ ] Verify storage access from private subnet

---

## Part 10: Optional - VNet Peering (if needed)

### Create Second VNet (if required)
- [ ] Create `myVNet2` with address space `10.1.0.0/16`
- [ ] Add subnet(s) to `myVNet2`

### Configure Peering
- [ ] Go to `myVNet` → Peerings
- [ ] Click "+ Add"
- [ ] Peering name (myVNet → myVNet2): `vnet1-to-vnet2`
- [ ] Remote VNet: `myVNet2`
- [ ] Peering name (myVNet2 → myVNet): `vnet2-to-vnet1`
- [ ] Allow access: ✓ Both directions
- [ ] Click "Add"

---

## Post-Deployment Tasks

- [ ] Review and add NSG inbound/outbound rules as needed
- [ ] Configure diagnostic logs for all resources
- [ ] Enable Azure Monitor alerts
- [ ] Tag all resources consistently
- [ ] Document VM configurations (if deployed)
- [ ] Test Private Endpoint DNS resolution
- [ ] Document firewall rules and access patterns

---

## Rollback/Cleanup (if needed)

- [ ] Go to Resource Groups
- [ ] Select `myResourceGroup`
- [ ] Click "Delete resource group"
- [ ] Type resource group name to confirm
- [ ] Click "Delete"
- [ ] ⏳ Wait for deletion (5-10 minutes)

---

## Deployment Status

**Status**: Ready
**Last Verified**: November 2025
**Estimated Time**: 30-45 minutes
**Estimated Cost**: Based on your Azure pricing tier

---

## Troubleshooting Quick Links

| Issue | Quick Fix |
|-------|-----------|
| Bastion won't deploy | Ensure subnet is /27 or larger, check NSG allows port 443 |
| Storage account name taken | Add numbers/letters to make globally unique |
| Private Endpoint fails | Verify subnet has IP space, check subnet is in same VNet |
| VNet peering fails | Ensure no overlapping address spaces between VNets |
| NSG rules not working | Verify subnet is associated with correct NSG |

---

**Start Time**: ________________  
**Completion Time**: ________________  
**Deployed By**: ________________  
**Verification Date**: ________________
