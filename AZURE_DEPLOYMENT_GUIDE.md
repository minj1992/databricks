# Azure Infrastructure Deployment Guide (Manual Steps)

## Overview
This guide provides step-by-step instructions to manually deploy the Azure infrastructure defined in the Bicep templates. The infrastructure includes:
- Resource Group
- Virtual Network (VNet) with subnets
- Network Security Groups (NSGs)
- Bastion Host with Public IP
- Private Endpoints
- Storage Container

---

## Prerequisites

1. **Azure Subscription**: Active Azure subscription with appropriate permissions
2. **Azure Portal Access**: https://portal.azure.com
3. **Account Permissions**: Owner or Contributor role on the subscription
4. **Parameter Values**: Update values from `azure_networking.parameters.json`

### Default Parameter Values:
- **Resource Group Name**: myResourceGroup
- **Location**: East US (eastus)
- **VNet Name**: myVNet
- **VNet Address Space**: 10.0.0.0/16
- **Tags**: application: myApp, environment: dev, owner: team@example.com

---

## Part 1: Create Resource Group

### Step 1.1: Navigate to Resource Groups
1. Open **Azure Portal** (portal.azure.com)
2. Search for **"Resource Groups"** in the search bar
3. Click on **Resource Groups** service

### Step 1.2: Create New Resource Group
1. Click **+ Create** button
2. Select your **Subscription** (if multiple subscriptions exist)
3. Enter **Resource Group name**: `myResourceGroup`
4. Select **Region**: `East US`
5. Click **Review + create**
6. Click **Create** to finalize

### Step 1.3: Wait for Deployment
- Resource Group creation typically takes less than 1 minute
- You'll see a "Deployment succeeded" notification

---

## Part 2: Create Network Security Groups (NSGs)

NSGs will be created first as they're referenced by subnets.

### Step 2.1: Create First NSG (privateNSG)

1. Search for **"Network Security Groups"** in the portal
2. Click **+ Create** button
3. Fill in the details:
   - **Subscription**: Select your subscription
   - **Resource Group**: Select `myResourceGroup` (created in Part 1)
   - **Name**: `privateNSG`
   - **Region**: `East US`
4. Click **Review + create** → **Create**

### Step 2.2: Create Second NSG (publicNSG)

1. Click **+ Create** button again
2. Fill in the details:
   - **Subscription**: Select your subscription
   - **Resource Group**: `myResourceGroup`
   - **Name**: `publicNSG`
   - **Region**: `East US`
3. Click **Review + create** → **Create**

### Step 2.3: Create Third NSG (bastionNSG)

1. Click **+ Create** button
2. Fill in the details:
   - **Subscription**: Select your subscription
   - **Resource Group**: `myResourceGroup`
   - **Name**: `bastionNSG`
   - **Region**: `East US`
3. Click **Review + create** → **Create**

### Step 2.4: Add Inbound Rules to bastionNSG (Required)

1. Navigate to the created `bastionNSG` resource
2. In the left menu, click **Inbound security rules**
3. Click **+ Add** to add this rule:
   - **Source**: Any
   - **Source port ranges**: *
   - **Destination**: Any
   - **Destination port ranges**: 443
   - **Protocol**: TCP
   - **Action**: Allow
   - **Priority**: 100
   - **Name**: `AllowHttps`
4. Click **Add**

---

## Part 3: Create Virtual Network (VNet) and Subnets

### Step 3.1: Create Virtual Network

1. Search for **"Virtual Networks"** in the portal
2. Click **+ Create** button
3. Fill in the basic details:
   - **Subscription**: Select your subscription
   - **Resource Group**: `myResourceGroup`
   - **Name**: `myVNet`
   - **Region**: `East US`
4. Click **Next: IP Addresses** button

### Step 3.2: Configure IP Address Space

1. Under **IPv4 address space**, clear the default and enter: `10.0.0.0/16`
2. Click **+ Add subnet** to create the first subnet

### Step 3.3: Add Private Subnet

1. In the Add subnet panel:
   - **Subnet name**: `privateSubnet`
   - **Subnet address range**: `10.0.1.0/24`
2. Click **Add**

### Step 3.4: Add Public Subnet

1. Click **+ Add subnet**
2. In the Add subnet panel:
   - **Subnet name**: `publicSubnet`
   - **Subnet address range**: `10.0.2.0/24`
3. Click **Add**

### Step 3.5: Add Bastion Subnet

1. Click **+ Add subnet**
2. In the Add subnet panel:
   - **Subnet name**: `AzureBastionSubnet`
   - **Subnet address range**: `10.0.3.0/27`
3. Click **Add**

### Step 3.6: Review and Create VNet

1. Click **Review + create**
2. Verify all settings are correct
3. Click **Create**

### Step 3.7: Associate NSGs with Subnets

Once VNet is created:

**For privateSubnet:**
1. Navigate to `myVNet` → Subnets
2. Click on `privateSubnet`
3. Click on **Network security group**
4. Select `privateNSG` from the dropdown
5. Click **Save**

**For publicSubnet:**
1. Click on `publicSubnet`
2. Click on **Network security group**
3. Select `publicNSG` from the dropdown
4. Click **Save**

**For AzureBastionSubnet:**
1. Click on `AzureBastionSubnet`
2. Click on **Network security group**
3. Select `bastionNSG` from the dropdown
4. Click **Save**

---

## Part 4: Create Public IP Address for Bastion

### Step 4.1: Create Public IP

1. Search for **"Public IP addresses"** in the portal
2. Click **+ Create** button
3. Fill in the details:
   - **Subscription**: Select your subscription
   - **Resource Group**: `myResourceGroup`
   - **Name**: `bastionPublicIP`
   - **SKU**: Standard
   - **Tier**: Regional
   - **IP Version**: IPv4
   - **Assignment**: Static
   - **Region**: `East US`
4. Click **Review + create** → **Create**

---

## Part 5: Create Bastion Host

### Step 5.1: Deploy Bastion Host

1. Search for **"Bastions"** (or "Bastion hosts") in the portal
2. Click **+ Create** button
3. Fill in the details:
   - **Subscription**: Select your subscription
   - **Resource Group**: `myResourceGroup`
   - **Name**: `bastionHost`
   - **Region**: `East US`
   - **Tier**: Standard
4. Click **Next: IP Configuration**

### Step 5.2: Configure Bastion IP

1. **Virtual network**: Select `myVNet`
2. **Subnet**: `AzureBastionSubnet` (should auto-populate)
3. **Public IP address**: Select `bastionPublicIP` (created in Part 4)
4. Click **Review + create**
5. Click **Create**

### Step 5.3: Wait for Bastion Deployment

- Bastion deployment typically takes 5-10 minutes
- You'll receive a notification when complete

---

## Part 6: Create Storage Account (for Private Endpoints)

### Step 6.1: Create Storage Account

1. Search for **"Storage accounts"** in the portal
2. Click **+ Create** button
3. Fill in the basics:
   - **Subscription**: Select your subscription
   - **Resource Group**: `myResourceGroup`
   - **Storage account name**: `mystorageaccount` (must be globally unique)
   - **Region**: `East US`
   - **Performance**: Standard
   - **Redundancy**: Locally-redundant storage (LRS)
4. Click **Next: Advanced**

### Step 6.2: Configure Storage Account

1. Leave default settings for Advanced, Networking tabs
2. Click **Review + create**
3. Click **Create**

### Step 6.3: Wait for Storage Account Creation

- Storage account creation typically takes 1-2 minutes

---

## Part 7: Create Private Endpoint for Storage Account

### Step 7.1: Navigate to Storage Account

1. Once the storage account is created, go to the created storage account
2. In the left menu, click **Networking**
3. Click on the **Private endpoints** tab

### Step 7.2: Create Private Endpoint

1. Click **+ Create** or **+ Private endpoint**
2. Fill in the basic details:
   - **Subscription**: Select your subscription
   - **Resource Group**: `myResourceGroup`
   - **Name**: `storagePrivateEndpoint`
   - **Region**: `East US`
3. Click **Next: Resource**

### Step 7.3: Configure Resource

1. **Resource type**: Microsoft.Storage/storageAccounts
2. **Resource**: `mystorageaccount` (the storage account created earlier)
3. **Target sub-resource**: blob
4. Click **Next: Virtual Network**

### Step 7.4: Configure Virtual Network

1. **Virtual network**: `myVNet`
2. **Subnet**: `privateSubnet`
3. **Private IP Configuration**: Select "Dynamically allocate IP address"
4. Click **Next: DNS**

### Step 7.5: Configure DNS

1. Leave default settings for DNS
2. Click **Review + create**
3. Click **Create**

---

## Part 8: Create Storage Container

### Step 8.1: Navigate to Storage Account

1. Go to the storage account (`mystorageaccount`)
2. In the left menu under **Data storage**, click **Containers**

### Step 8.2: Create Container

1. Click **+ Container** button
2. Fill in the details:
   - **Name**: `mycontainer`
   - **Public access level**: Private (No anonymous access)
3. Click **Create**

---

## Part 9: Configure NSG Rules (Optional but Recommended)

### Step 9.1: Configure privateNSG Rules

1. Navigate to `privateNSG`
2. Click **Inbound security rules** in the left menu
3. Add rules as needed for your requirements:
   - Example: Allow traffic from publicSubnet

### Step 9.2: Configure publicNSG Rules

1. Navigate to `publicNSG`
2. Click **Inbound security rules** in the left menu
3. Add rules for incoming traffic:
   - Example: Allow HTTP (80) and HTTPS (443)

---

## Part 10: Verification and Testing

### Step 10.1: Verify Resource Group

1. Go to Resource Groups
2. Click on `myResourceGroup`
3. Verify all resources are listed:
   - ✓ Virtual Network (myVNet)
   - ✓ Network Security Groups (privateNSG, publicNSG, bastionNSG)
   - ✓ Public IP Address (bastionPublicIP)
   - ✓ Bastion Host (bastionHost)
   - ✓ Storage Account (mystorageaccount)
   - ✓ Private Endpoint (storagePrivateEndpoint)

### Step 10.2: Test Bastion Connection

1. Navigate to any VM in the VNet (if available)
2. Click **Connect** → **Bastion**
3. Verify Bastion connection works

### Step 10.3: Verify Private Endpoint

1. Go to Storage Account → Networking → Private endpoints
2. Confirm `storagePrivateEndpoint` is listed and connected

### Step 10.4: Verify Storage Container

1. Go to Storage Account → Containers
2. Confirm `mycontainer` is listed

---

## Part 11: VNet Peering (Optional)

If you need to connect multiple VNets, follow these steps:

### Step 11.1: Create Second VNet (if needed)

1. Repeat Part 3 with different parameters:
   - **Name**: `myVNet2`
   - **Address Space**: `10.1.0.0/16`
   - **Create at least one subnet**

### Step 11.2: Create VNet Peering

1. Go to first VNet (`myVNet`) → Peerings
2. Click **+ Add**
3. Fill in the details:
   - **Peering link name from myVNet to remote virtual network**: `vnet1-to-vnet2`
   - **Virtual network deployment model**: Resource Manager
   - **Subscription**: Select your subscription
   - **Virtual network**: `myVNet2`
   - **Peering link name from myVNet2 to myVNet**: `vnet2-to-vnet1`
   - **Allow access from myVNet to myVNet2**: ✓ Checked
   - **Allow access from myVNet2 to myVNet**: ✓ Checked
4. Click **Add**

---

## Troubleshooting Guide

| Issue | Solution |
|-------|----------|
| **Bastion deployment fails** | Verify AzureBastionSubnet has /27 CIDR block. Remove conflicting NSG rules. |
| **Private Endpoint creation fails** | Ensure subnet is in the same VNet and region. Check subnet has available IP addresses. |
| **Cannot access Storage via Private Endpoint** | Verify private endpoint DNS is configured. Check NSG rules allow traffic from VM to private subnet. |
| **NSG rules not applying** | Confirm subnet is associated with correct NSG. Check rule priority and order. |
| **Storage account name error** | Storage account names must be globally unique and lowercase. Add random suffix (e.g., `mystorageaccount123`). |

---

## Clean Up Resources

### Step 1: Delete Resource Group
1. Navigate to **Resource Groups**
2. Select `myResourceGroup`
3. Click **Delete resource group**
4. Confirm deletion

**Note**: Deleting the resource group will delete all resources within it.

---

## Post-Deployment Considerations

1. **Add NSG Rules**: Configure inbound/outbound rules per security requirements
2. **Enable Diagnostics**: Enable diagnostic logs for resources
3. **Setup Monitoring**: Configure Azure Monitor alerts for critical metrics
4. **Configure Backup**: Setup backup policies for critical resources
5. **Review Tags**: Ensure all resources have consistent tags for cost tracking

---

## Support and Documentation

- **Azure Portal**: https://portal.azure.com
- **Azure Documentation**: https://docs.microsoft.com/azure/
- **Bicep Documentation**: https://docs.microsoft.com/azure/azure-resource-manager/bicep/
- **Network Security Groups**: https://docs.microsoft.com/azure/virtual-network/network-security-groups-overview

---

**Last Updated**: November 2025  
**Infrastructure Version**: 1.0  
**Status**: Ready for Deployment
