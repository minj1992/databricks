# Azure Infrastructure Diagrams and Architecture

## 1. Overall Infrastructure Architecture

```
┌─────────────────────────────────────────────────────────────────────┐
│                         AZURE SUBSCRIPTION                          │
│                                                                     │
│  ┌──────────────────────────────────────────────────────────────┐  │
│  │              Resource Group: myResourceGroup                 │  │
│  │              Location: East US                               │  │
│  │              Tags: app:myApp, env:dev, owner:team@ex        │  │
│  │                                                              │  │
│  │  ┌────────────────────────────────────────────────────────┐ │  │
│  │  │         Virtual Network: myVNet                        │ │  │
│  │  │         Address Space: 10.0.0.0/16                     │ │  │
│  │  │                                                        │ │  │
│  │  │  ┌──────────────────────────────────────────────────┐ │ │  │
│  │  │  │ Subnet: AzureBastionSubnet (10.0.3.0/27)         │ │ │  │
│  │  │  │ NSG: bastionNSG                                  │ │ │  │
│  │  │  │ ┌────────────────────────────────────────────┐   │ │ │  │
│  │  │  │ │ Bastion Host: bastionHost                  │   │ │ │  │
│  │  │  │ │ ├─ Public IP: bastionPublicIP (Static)    │   │ │ │  │
│  │  │  │ │ │  IP Address: <dynamic-public-ip>        │   │ │ │  │
│  │  │  │ │ └─ Rules: Allow HTTPS (443)               │   │ │ │  │
│  │  │  │ └────────────────────────────────────────────┘   │ │ │  │
│  │  │  └──────────────────────────────────────────────────┘ │ │  │
│  │  │                                                        │ │  │
│  │  │  ┌──────────────────────────────────────────────────┐ │ │  │
│  │  │  │ Subnet: privateSubnet (10.0.1.0/24)             │ │ │  │
│  │  │  │ NSG: privateNSG                                 │ │ │  │
│  │  │  │ Purpose: Private resources (VMs, Apps)          │ │ │  │
│  │  │  └──────────────────────────────────────────────────┘ │ │  │
│  │  │                                                        │ │  │
│  │  │  ┌──────────────────────────────────────────────────┐ │ │  │
│  │  │  │ Subnet: publicSubnet (10.0.2.0/24)              │ │ │  │
│  │  │  │ NSG: publicNSG                                  │ │ │  │
│  │  │  │ Purpose: Public-facing resources                │ │ │  │
│  │  │  └──────────────────────────────────────────────────┘ │ │  │
│  │  │                                                        │ │  │
│  │  └────────────────────────────────────────────────────────┘ │  │
│  │                                                              │  │
│  │  ┌────────────────────────────────────────────────────────┐ │  │
│  │  │  Storage Account: mystorageaccount<UNIQUE>             │ │  │
│  │  │  ├─ Type: Standard (LRS)                               │ │  │
│  │  │  ├─ Container: mycontainer (Private)                   │ │  │
│  │  │  └─ Private Endpoint: storagePrivateEndpoint           │ │  │
│  │  │     └─ Connected to: privateSubnet                     │ │  │
│  │  │     └─ Service: blob                                   │ │  │
│  │  └────────────────────────────────────────────────────────┘ │  │
│  │                                                              │  │
│  └──────────────────────────────────────────────────────────────┘  │
│                                                                     │
└─────────────────────────────────────────────────────────────────────┘
```

---

## 2. Virtual Network Topology

```
Virtual Network: myVNet (10.0.0.0/16)
│
├─── AzureBastionSubnet (10.0.3.0/27)
│    │
│    ├─ Network Security Group: bastionNSG
│    │  ├─ Inbound: HTTPS (443) - Allow
│    │  └─ Default rules
│    │
│    └─ Bastion Host: bastionHost
│       ├─ Public IP: bastionPublicIP (Static)
│       ├─ Region: East US
│       ├─ Tier: Standard
│       └─ Connection: Available for RDP/SSH to private VMs
│
├─── privateSubnet (10.0.1.0/24)
│    │
│    ├─ Network Security Group: privateNSG
│    │  ├─ Default rules
│    │  └─ Custom rules (to be added based on requirements)
│    │
│    ├─ Connected Resources:
│    │  ├─ Private Endpoint: storagePrivateEndpoint
│    │  │  └─ Target: Storage Account blob service
│    │  │
│    │  └─ VMs/Applications (if deployed)
│    │     └─ Access Storage via Private Endpoint
│    │
│    └─ IP Range: 10.0.1.0 - 10.0.1.255 (256 IPs)
│
└─── publicSubnet (10.0.2.0/24)
     │
     ├─ Network Security Group: publicNSG
     │  ├─ Default rules
     │  └─ Custom rules (to be added)
     │
     ├─ Connected Resources:
     │  └─ Public-facing VMs/Load Balancers (if deployed)
     │
     └─ IP Range: 10.0.2.0 - 10.0.2.255 (256 IPs)
```

---

## 3. Security and Network Security Groups

```
Network Security Groups Configuration
│
├─ bastionNSG
│  ├─ Associated Subnet: AzureBastionSubnet (10.0.3.0/27)
│  ├─ Inbound Rules:
│  │  ├─ Priority 100: AllowHttps
│  │  │  ├─ Source: Any (*:*)
│  │  │  ├─ Destination: Any (10.0.3.0/27:*)
│  │  │  ├─ Port: 443
│  │  │  ├─ Protocol: TCP
│  │  │  └─ Action: Allow
│  │  │
│  │  └─ Priority 65000: AllowVNetInBound (Default)
│  │     ├─ Source: VirtualNetwork
│  │     └─ Action: Allow
│  │
│  └─ Outbound Rules:
│     └─ Priority 65001: AllowInternetOutBound (Default)
│        ├─ Destination: Internet
│        └─ Action: Allow
│
├─ privateNSG
│  ├─ Associated Subnet: privateSubnet (10.0.1.0/24)
│  ├─ Inbound Rules:
│  │  ├─ Priority 65000: AllowVNetInBound (Default)
│  │  │  ├─ Source: VirtualNetwork
│  │  │  └─ Action: Allow
│  │  │
│  │  └─ (Custom rules to be added)
│  │
│  └─ Outbound Rules:
│     └─ Priority 65001: AllowInternetOutBound (Default)
│        ├─ Destination: Internet
│        └─ Action: Allow
│
└─ publicNSG
   ├─ Associated Subnet: publicSubnet (10.0.2.0/24)
   ├─ Inbound Rules:
   │  ├─ Priority 100: AllowHttp (Recommended)
   │  │  ├─ Port: 80
   │  │  ├─ Protocol: TCP
   │  │  └─ Action: Allow
   │  │
   │  ├─ Priority 101: AllowHttps (Recommended)
   │  │  ├─ Port: 443
   │  │  ├─ Protocol: TCP
   │  │  └─ Action: Allow
   │  │
   │  └─ Priority 65000: AllowVNetInBound (Default)
   │     └─ Action: Allow
   │
   └─ Outbound Rules:
      └─ Priority 65001: AllowInternetOutBound (Default)
         └─ Action: Allow
```

---

## 4. Storage and Private Endpoint Architecture

```
Storage Account Architecture
│
└─ Storage Account: mystorageaccount<UNIQUE>
   ├─ Account Type: StorageV2 (Standard)
   ├─ Redundancy: LRS (Locally Redundant Storage)
   ├─ Region: East US
   ├─ Tier: Hot
   │
   ├─ Blob Services
   │  │
   │  └─ Container: mycontainer
   │     ├─ Access Level: Private (No anonymous access)
   │     ├─ Public URL: https://mystorageaccount<UNIQUE>.blob.core.windows.net/mycontainer
   │     └─ Creation: Manual via Portal
   │
   ├─ Private Endpoint: storagePrivateEndpoint
   │  ├─ Network Interface: (Auto-created)
   │  ├─ Private IP Address: 10.0.1.x (Dynamic from privateSubnet)
   │  ├─ Target Service: blob (Microsoft.Storage/storageAccounts)
   │  ├─ Virtual Network: myVNet
   │  ├─ Subnet: privateSubnet (10.0.1.0/24)
   │  ├─ DNS Resolution: Private endpoint DNS
   │  │  └─ Name: storagePrivateEndpoint.blob.core.windows.net
   │  │
   │  └─ Access Pattern:
   │     └─ VMs in privateSubnet → Storage via Private Endpoint
   │        (No internet traffic required)
   │
   └─ Public Endpoint: Disabled (via Service Endpoint or Private Endpoint)
      └─ Access: Only via Private Endpoint from VNet
```

---

## 5. Data Flow and Access Patterns

```
ACCESS PATTERNS & DATA FLOW
│
├─ Scenario 1: Bastion to Private VM
│  │
│  ├─ User (Internet)
│  │  │
│  │  └─→ bastionPublicIP (Static IP)
│  │     │
│  │     └─→ Bastion Host (AzureBastionSubnet)
│  │        │
│  │        └─→ Private VM (privateSubnet)
│  │           └─ Connection: RDP/SSH over Bastion
│  │
│  └─ Security: NSG bastionNSG allows HTTPS (443)
│
├─ Scenario 2: Private VM to Storage
│  │
│  ├─ VM in privateSubnet (10.0.1.x)
│  │  │
│  │  └─→ storagePrivateEndpoint (10.0.1.y - same subnet)
│  │     │
│  │     └─→ Storage Account (mystorageaccount<UNIQUE>)
│  │        └─ Container: mycontainer
│  │
│  └─ Security: No internet traffic, stays within VNet
│
├─ Scenario 3: Public Subnet Access
│  │
│  ├─ VM in publicSubnet (10.0.2.x)
│  │  │
│  │  ├─→ Internet (via NSG publicNSG - ports 80, 443)
│  │  │
│  │  └─→ Storage via Private Endpoint (if needed)
│  │     └─ Route: publicSubnet → privateSubnet via VNet peering
│  │
│  └─ Security: NSG publicNSG controls inbound/outbound
│
└─ Scenario 4: Multi-VNet Access (Optional - VNet Peering)
   │
   ├─ VNet1: myVNet (10.0.0.0/16)
   │  └─ Peer to: myVNet2
   │
   └─ VNet2: myVNet2 (10.1.0.0/16) [Optional]
      └─ Access: Enabled after peering configuration
```

---

## 6. Deployment Workflow & Dependency Graph

```
DEPLOYMENT WORKFLOW & DEPENDENCIES
│
Step 1: Foundation
└─→ [Resource Group: myResourceGroup]
    └─ Creates container for all resources
    └─ Location: East US
    └─ Tags applied
    │
    │
Step 2: Network Security Groups (Parallel)
├─→ [bastionNSG]
│  ├─ Region: East US
│  ├─ Default rules
│  └─ Custom rule: HTTPS (443)
│
├─→ [privateNSG]
│  ├─ Region: East US
│  └─ Default rules
│
└─→ [publicNSG]
   ├─ Region: East US
   └─ Default rules
   │
   │
Step 3: Virtual Network & Subnets
└─→ [Virtual Network: myVNet]
    ├─ Address Space: 10.0.0.0/16
    ├─ Region: East US
    ├─ Tags applied
    │
    └─ Create 3 Subnets (must complete before NSG association):
       │
       ├─→ [AzureBastionSubnet] (10.0.3.0/27)
       │  └─ THEN Associate NSG: bastionNSG
       │
       ├─→ [privateSubnet] (10.0.1.0/24)
       │  └─ THEN Associate NSG: privateNSG
       │
       └─→ [publicSubnet] (10.0.2.0/24)
          └─ THEN Associate NSG: publicNSG
       │
       │
Step 4: Public IP Address
└─→ [Public IP: bastionPublicIP]
    ├─ Resource Group: myResourceGroup
    ├─ SKU: Standard
    ├─ Assignment: Static
    ├─ Region: East US
    └─ Status: Ready for Bastion attachment
    │
    │
Step 5: Bastion Host
└─→ [Bastion Host: bastionHost]
    ├─ Dependency: Requires AzureBastionSubnet (exists)
    ├─ Dependency: Requires bastionPublicIP (exists)
    ├─ Virtual Network: myVNet
    ├─ Subnet: AzureBastionSubnet
    ├─ Public IP: bastionPublicIP
    ├─ Tier: Standard
    ├─ Region: East US
    ├─ Deployment Time: 5-10 minutes ⏳
    └─ Status: Enabled for private VM access
    │
    │
Step 6: Storage Account
└─→ [Storage Account: mystorageaccount<UNIQUE>]
    ├─ Resource Group: myResourceGroup
    ├─ Account Type: StorageV2
    ├─ Performance: Standard
    ├─ Redundancy: LRS
    ├─ Region: East US
    ├─ Deployment Time: 1-2 minutes ⏳
    │
    └─ THEN Create Blob Service:
       └─ Container: mycontainer
          ├─ Access Level: Private
          └─ Status: Ready for storage
    │
    │
Step 7: Private Endpoint
└─→ [Private Endpoint: storagePrivateEndpoint]
    ├─ Dependency: Requires Storage Account (exists)
    ├─ Dependency: Requires privateSubnet (exists)
    ├─ Resource Group: myResourceGroup
    ├─ Resource: mystorageaccount<UNIQUE>
    ├─ Sub-resource: blob
    ├─ Virtual Network: myVNet
    ├─ Subnet: privateSubnet (10.0.1.0/24)
    ├─ IP Assignment: Dynamic
    ├─ Region: East US
    ├─ Status: Connected to storage service
    └─ Private DNS: Registered for blob service
    │
    │
Step 8: Verification
└─→ [Verify All Resources]
    ├─ ✓ Resource Group exists
    ├─ ✓ VNet with 3 subnets created
    ├─ ✓ NSGs associated with subnets
    ├─ ✓ Bastion Host deployed and running
    ├─ ✓ Storage Account created
    ├─ ✓ Container created
    ├─ ✓ Private Endpoint connected
    └─ ✓ All resources tagged correctly
    │
    │
Step 9: Optional - VNet Peering
└─→ [Virtual Network Peering] (If needed)
    ├─ Prerequisite: Both VNets must exist
    ├─ Peering 1: myVNet → myVNet2 (vnet1-to-vnet2)
    ├─ Peering 2: myVNet2 → myVNet (vnet2-to-vnet1)
    └─ Status: Enable bidirectional communication
```

---

## 7. Component Dependencies Map

```
COMPONENT DEPENDENCY MATRIX
│
┌─ Resource Group (myResourceGroup)
│  │
│  ├─ Parent: Azure Subscription
│  ├─ Children: All other resources
│  └─ Status: ✓ No dependencies
│
├─ Network Security Groups
│  ├─ bastionNSG
│  │  ├─ Parent: Resource Group
│  │  ├─ Children: AzureBastionSubnet
│  │  └─ Status: ✓ No dependencies (independent creation)
│  │
│  ├─ privateNSG
│  │  ├─ Parent: Resource Group
│  │  ├─ Children: privateSubnet
│  │  └─ Status: ✓ No dependencies (independent creation)
│  │
│  └─ publicNSG
│     ├─ Parent: Resource Group
│     ├─ Children: publicSubnet
│     └─ Status: ✓ No dependencies (independent creation)
│
├─ Virtual Network (myVNet)
│  ├─ Parent: Resource Group
│  ├─ Dependency: ✓ NSGs should exist first (best practice)
│  ├─ Children: 3 Subnets
│  └─ Status: Ready when RG exists
│
├─ Subnets
│  ├─ AzureBastionSubnet
│  │  ├─ Parent: myVNet
│  │  ├─ Dependency: myVNet must exist
│  │  ├─ Then Associate: bastionNSG
│  │  └─ Size: /27 (32 IPs) - REQUIRED
│  │
│  ├─ privateSubnet
│  │  ├─ Parent: myVNet
│  │  ├─ Dependency: myVNet must exist
│  │  ├─ Then Associate: privateNSG
│  │  └─ Size: /24 (256 IPs)
│  │
│  └─ publicSubnet
│     ├─ Parent: myVNet
│     ├─ Dependency: myVNet must exist
│     ├─ Then Associate: publicNSG
│     └─ Size: /24 (256 IPs)
│
├─ Public IP (bastionPublicIP)
│  ├─ Parent: Resource Group
│  ├─ Dependency: None
│  └─ Children: Bastion Host
│
├─ Bastion Host (bastionHost)
│  ├─ Parent: Resource Group
│  ├─ Dependency 1: ✓ myVNet must exist
│  ├─ Dependency 2: ✓ AzureBastionSubnet must exist
│  ├─ Dependency 3: ✓ bastionPublicIP must exist
│  └─ Deployment: 5-10 minutes ⏳
│
├─ Storage Account (mystorageaccount<UNIQUE>)
│  ├─ Parent: Resource Group
│  ├─ Dependency: None
│  ├─ Children: Container, Private Endpoint
│  └─ Deployment: 1-2 minutes ⏳
│
├─ Storage Container (mycontainer)
│  ├─ Parent: Storage Account
│  ├─ Dependency: Storage Account must exist
│  └─ Status: Created after storage account
│
└─ Private Endpoint (storagePrivateEndpoint)
   ├─ Parent: Resource Group
   ├─ Dependency 1: ✓ Storage Account must exist
   ├─ Dependency 2: ✓ myVNet must exist
   ├─ Dependency 3: ✓ privateSubnet must exist
   ├─ Connected Service: Storage Account (blob)
   └─ Status: Created last
```

---

## 8. Network Address Space Planning

```
CIDR BLOCK ALLOCATION & SUBNETTING
│
├─ VNet: myVNet (10.0.0.0/16)
│  │
│  │  Total IP Range: 10.0.0.0 - 10.0.255.255 (65,536 IPs)
│  │
│  ├─ ALLOCATED SUBNETS:
│  │
│  ├─ Subnet 1: privateSubnet
│  │  ├─ CIDR: 10.0.1.0/24
│  │  ├─ IP Range: 10.0.1.0 - 10.0.1.255
│  │  ├─ Total IPs: 256
│  │  ├─ Usable IPs: 251 (5 reserved by Azure)
│  │  ├─ Network Address: 10.0.1.0
│  │  ├─ Broadcast Address: 10.0.1.255
│  │  ├─ First Usable: 10.0.1.1
│  │  ├─ Last Usable: 10.0.1.254
│  │  └─ NSG: privateNSG
│  │
│  ├─ Subnet 2: publicSubnet
│  │  ├─ CIDR: 10.0.2.0/24
│  │  ├─ IP Range: 10.0.2.0 - 10.0.2.255
│  │  ├─ Total IPs: 256
│  │  ├─ Usable IPs: 251 (5 reserved by Azure)
│  │  ├─ Network Address: 10.0.2.0
│  │  ├─ Broadcast Address: 10.0.2.255
│  │  ├─ First Usable: 10.0.2.1
│  │  ├─ Last Usable: 10.0.2.254
│  │  └─ NSG: publicNSG
│  │
│  ├─ Subnet 3: AzureBastionSubnet
│  │  ├─ CIDR: 10.0.3.0/27
│  │  ├─ IP Range: 10.0.3.0 - 10.0.3.31
│  │  ├─ Total IPs: 32
│  │  ├─ Usable IPs: 27 (5 reserved by Azure)
│  │  ├─ Network Address: 10.0.3.0
│  │  ├─ Broadcast Address: 10.0.3.31
│  │  ├─ First Usable: 10.0.3.1
│  │  ├─ Last Usable: 10.0.3.30
│  │  ├─ NSG: bastionNSG
│  │  ├─ Reserved Purpose: Azure Bastion Host
│  │  └─ Note: /27 is MINIMUM size requirement
│  │
│  └─ RESERVED/UNALLOCATED:
│     │
│     ├─ 10.0.4.0/22 (1,024 IPs) - Available for future expansion
│     ├─ 10.0.8.0/21 (2,048 IPs) - Available for future expansion
│     ├─ 10.0.16.0/20 (4,096 IPs) - Available for future expansion
│     ├─ 10.0.32.0/19 (8,192 IPs) - Available for future expansion
│     └─ 10.0.64.0/18 (16,384 IPs) - Available for future expansion
│
│  Total Allocated: 544 IPs (0.83% of 65,536)
│  Available for Future: 65,536 - 544 = 64,992 IPs (99.17%)
│
│
└─ PRIVATE ENDPOINT IP ALLOCATION:
   │
   └─ storagePrivateEndpoint
      ├─ Subnet: privateSubnet (10.0.1.0/24)
      ├─ Private IP: 10.0.1.x (Dynamically assigned)
      ├─ Example: 10.0.1.4 (illustrative, actual varies)
      ├─ DNS Name: storagePrivateEndpoint.blob.core.windows.net
      └─ Service: Storage Account (mystorageaccount<UNIQUE>)
```

---

## 9. Services and Naming Convention

```
NAMING CONVENTION & ACTUAL RESOURCE NAMES
│
├─ Resource Group
│  └─ Name: myResourceGroup
│     └─ Pattern: {environment}ResourceGroup
│
├─ Virtual Network
│  └─ Name: myVNet
│     └─ Pattern: {application}VNet
│
├─ Subnets
│  ├─ Name: privateSubnet
│  │  └─ Pattern: {tier}Subnet
│  ├─ Name: publicSubnet
│  │  └─ Pattern: {tier}Subnet
│  └─ Name: AzureBastionSubnet
│     └─ Pattern: AzureBastionSubnet (Standard Azure Name)
│
├─ Network Security Groups
│  ├─ Name: privateNSG
│  │  └─ Pattern: {tier}NSG
│  ├─ Name: publicNSG
│  │  └─ Pattern: {tier}NSG
│  └─ Name: bastionNSG
│     └─ Pattern: {tier}NSG
│
├─ Public IP Address
│  └─ Name: bastionPublicIP
│     └─ Pattern: {service}PublicIP
│
├─ Bastion Host
│  └─ Name: bastionHost
│     └─ Pattern: {service}Host
│
├─ Storage Account
│  └─ Name: mystorageaccount<UNIQUE>
│     └─ Pattern: {application}storageaccount{suffix}
│     └─ Rules: Lowercase letters and numbers only, 3-24 chars
│
├─ Storage Container
│  └─ Name: mycontainer
│     └─ Pattern: {application}container
│
├─ Private Endpoint
│  └─ Name: storagePrivateEndpoint
│     └─ Pattern: {service}PrivateEndpoint
│
└─ Connection Names
   └─ Name: storageConnection
      └─ Pattern: {service}Connection
```

---

## 10. Tag Hierarchy and Organization

```
TAGGING STRATEGY
│
├─ Standard Tags Applied to All Resources
│  │
│  ├─ application: myApp
│  │  └─ Purpose: Identify which business application this resource supports
│  │
│  ├─ environment: dev
│  │  ├─ Valid Values: dev, test, staging, prod
│  │  └─ Purpose: Identify deployment environment
│  │
│  └─ owner: team@example.com
│     └─ Purpose: Track responsible team/person
│
├─ Resource-Specific Tags (Optional, can be added)
│  │
│  ├─ costCenter: IT-001
│  │  └─ Purpose: Cost allocation and tracking
│  │
│  ├─ project: NetworkInfra
│  │  └─ Purpose: Project identification
│  │
│  ├─ createdDate: 2025-11-28
│  │  └─ Purpose: Track resource creation time
│  │
│  └─ backupPolicy: daily
│     └─ Purpose: Backup and disaster recovery
│
└─ Tag Application Matrix
   │
   ├─ Resource Group (myResourceGroup)
   │  ├─ application: myApp ✓
   │  ├─ environment: dev ✓
   │  └─ owner: team@example.com ✓
   │
   ├─ Virtual Network (myVNet)
   │  ├─ application: myApp ✓
   │  ├─ environment: dev ✓
   │  └─ owner: team@example.com ✓
   │
   ├─ NSGs (privateNSG, publicNSG, bastionNSG)
   │  ├─ application: myApp ✓
   │  ├─ environment: dev ✓
   │  └─ owner: team@example.com ✓
   │
   ├─ Public IP (bastionPublicIP)
   │  ├─ application: myApp ✓
   │  ├─ environment: dev ✓
   │  └─ owner: team@example.com ✓
   │
   ├─ Bastion Host (bastionHost)
   │  ├─ application: myApp ✓
   │  ├─ environment: dev ✓
   │  └─ owner: team@example.com ✓
   │
   └─ Storage Account (mystorageaccount<UNIQUE>)
      ├─ application: myApp ✓
      ├─ environment: dev ✓
      └─ owner: team@example.com ✓
```

---

## 11. Service Communication Flow

```
INTER-SERVICE COMMUNICATION FLOWS
│
├─ Flow 1: User → Bastion → Private VM
│  │
│  └─ Path:
│     Internet User
│        ↓
│        [bastionPublicIP - Static IP]
│        ↓
│        [Bastion Host] (AzureBastionSubnet)
│        ├─ Protocol: HTTPS (443)
│        ├─ NSG: bastionNSG (Allow)
│        ↓
│        [Private VM] (privateSubnet)
│        ├─ Protocol: RDP/SSH
│        └─ No direct internet exposure
│
│
├─ Flow 2: Private VM → Storage Account via Private Endpoint
│  │
│  └─ Path:
│     [VM in privateSubnet] (10.0.1.x)
│        ↓
│        [Private Endpoint] (10.0.1.y)
│        ├─ DNS: storagePrivateEndpoint.blob.core.windows.net
│        ├─ Service: blob
│        ├─ Protocol: HTTPS (443) - Private routing
│        ├─ NSG: privateNSG (Allow internal)
│        ↓
│        [Storage Account blob service]
│        └─ Container: mycontainer (Private)
│
│
├─ Flow 3: Public VM → Internet
│  │
│  └─ Path:
│     [VM in publicSubnet] (10.0.2.x)
│        ↓
│        [NSG: publicNSG]
│        ├─ Allow HTTP (80)
│        ├─ Allow HTTPS (443)
│        └─ Allow/Deny as configured
│        ↓
│        [Azure Internet Egress]
│        └─ Internet traffic
│
│
├─ Flow 4: Intra-VNet Communication (Private-Public)
│  │
│  └─ Path:
│     [VM in publicSubnet] (10.0.2.x)
│        ↓
│        [VNet Routing - Internal]
│        ├─ Source: 10.0.2.0/24
│        ├─ Destination: 10.0.1.0/24 (privateSubnet)
│        ├─ No internet traversal
│        └─ NSG rules must permit
│        ↓
│        [VM in privateSubnet] (10.0.1.x)
│
│
└─ Flow 5: Multi-VNet Communication (Optional - Peering)
   │
   └─ Path:
      [VNet1: myVNet (10.0.0.0/16)]
         ↓
         [VNet Peering: vnet1-to-vnet2]
         ├─ Bidirectional
         ├─ No internet gateway required
         └─ Peering routes automatically created
         ↓
      [VNet2: myVNet2 (10.1.0.0/16)]
```

---

## 12. Deployment Timeline Visualization

```
DEPLOYMENT TIMELINE & ESTIMATED DURATIONS
│
├─ Total Estimated Time: 30-45 minutes
│
├─ 0:00 - 0:05  ▓▓▓░ Resource Group & NSGs (Parallel)
│  │              └─ Concurrent: 5 min
│  ├─ Create Resource Group: 1-2 min
│  ├─ Create privateNSG: 1 min
│  ├─ Create publicNSG: 1 min
│  ├─ Create bastionNSG: 1 min
│  └─ Add NSG rules (Bastion): 1 min
│
├─ 5:00 - 10:00 ▓▓░░ Virtual Network & Subnets
│  │              └─ Sequential: 5 min
│  ├─ Create VNet: 2 min
│  ├─ Add 3 subnets: 2 min
│  └─ Associate NSGs: 1 min
│
├─ 10:00 - 12:00 ▓░░░ Public IP Address
│   │              └─ Duration: 2 min
│   └─ Create Static Public IP: 2 min
│
├─ 12:00 - 22:00 ▓▓▓▓░ Bastion Host ⏳⏳⏳ (Longest)
│  │              └─ Duration: 10 min
│  ├─ Deploy Bastion: 5-10 min
│  └─ Configure IP: 0-5 min
│
├─ 22:00 - 24:00 ▓░░░ Storage Account
│   │              └─ Duration: 2 min
│   ├─ Create Storage Account: 1-2 min
│   └─ Wait for provisioning: 0-1 min
│
├─ 24:00 - 26:00 ▓░░░ Storage Container
│   │              └─ Duration: 2 min
│   └─ Create Container: 1-2 min
│
├─ 26:00 - 30:00 ▓▓░░ Private Endpoint
│  │              └─ Duration: 4 min
│  ├─ Create Private Endpoint: 2-3 min
│  ├─ DNS Configuration: 1 min
│  └─ Verification: 1 min
│
└─ 30:00 - 45:00 ▓░░░ Verification & Testing (Optional)
   │              └─ Duration: 5-15 min
   ├─ Verify all resources created: 5 min
   ├─ Test Bastion connectivity: 5 min
   ├─ Test Storage access: 5 min
   └─ Document configuration: varies
│
│
Legend:
  ▓ = Completed time
  ░ = Remaining time
  ⏳ = Longest wait time
```

---

## 13. Security Posture Summary

```
SECURITY ARCHITECTURE OVERVIEW
│
├─ Network Layer Security
│  │
│  ├─ Virtual Network Isolation
│  │  └─ VNet: myVNet (10.0.0.0/16)
│  │     └─ Completely isolated from internet traffic
│  │
│  ├─ Subnet Segmentation
│  │  ├─ privateSubnet: Internal resources only
│  │  ├─ publicSubnet: Internet-facing resources (if any)
│  │  └─ AzureBastionSubnet: Bastion access only
│  │
│  └─ Network Security Groups (3-layer defense)
│     ├─ Layer 1: bastionNSG
│     │  └─ Whitelist: Only HTTPS (443) inbound allowed
│     │
│     ├─ Layer 2: privateNSG
│     │  └─ Default: VNet internal allowed, Internet blocked
│     │
│     └─ Layer 3: publicNSG
│        └─ Custom: HTTP/HTTPS + internal VNet traffic
│
├─ Access Control
│  │
│  ├─ Bastion Host (Jump Server)
│  │  ├─ Eliminates need for RDP/SSH ports exposed to internet
│  │  ├─ Static public IP for controlled access
│  │  ├─ HTTPS encryption (443)
│  │  └─ Security benefit: No direct VM exposure
│  │
│  ├─ Private Endpoint
│  │  ├─ Eliminates storage account public endpoints
│  │  ├─ Private connectivity within VNet only
│  │  ├─ DNS resolution to private IP (10.0.1.x)
│  │  └─ Security benefit: No internet traffic to storage
│  │
│  └─ Resource Group Scope
│     └─ RBAC controls applied at Resource Group level
│        └─ All resources inherit permissions
│
├─ Data Protection
│  │
│  ├─ Storage Account
│  │  ├─ Container Access: Private (No anonymous access)
│  │  ├─ Encryption: At-rest (default)
│  │  ├─ Endpoint: Private endpoint only
│  │  └─ Network: No public internet exposure
│  │
│  └─ In-Transit Encryption
│     ├─ Bastion: HTTPS (443) - TLS 1.2+
│     ├─ Storage: HTTPS (443) via Private Endpoint
│     └─ VNet: Internal Microsoft backbone network
│
├─ Monitoring & Logging (Recommended)
│  │
│  ├─ NSG Flow Logs
│  │  └─ Enable for all 3 NSGs
│  │
│  ├─ Bastion Host Logs
│  │  └─ Monitor for unauthorized access attempts
│  │
│  ├─ Storage Account Logs
│  │  └─ Track blob access via private endpoint
│  │
│  └─ Azure Monitor Alerts
│     └─ Alert on suspicious activity
│
└─ Compliance Considerations
   │
   ├─ Data Residency
   │  └─ Region: East US (meets US data residency requirements)
   │
   ├─ Network Isolation
   │  └─ No direct internet paths except Bastion
   │
   ├─ Access Audit Trail
   │  └─ All access via Bastion (centralized logging point)
   │
   └─ Encryption Status
      ├─ In-Transit: ✓ TLS 1.2+ (HTTPS)
      ├─ At-Rest: ✓ Default Azure encryption
      └─ Endpoint Encryption: ✓ Private endpoint
```

---

## Summary Table: All Resources

```
RESOURCE INVENTORY
│
┌────────────────────────────────────────────────────────────────────────┐
│ RESOURCE NAME                │ TYPE              │ QUANTITY │ STATUS   │
├────────────────────────────────────────────────────────────────────────┤
│ myResourceGroup              │ Resource Group    │    1     │ ✓ Create │
│ myVNet                       │ Virtual Network   │    1     │ ✓ Create │
│ privateSubnet                │ Subnet            │    1     │ ✓ Create │
│ publicSubnet                 │ Subnet            │    1     │ ✓ Create │
│ AzureBastionSubnet           │ Subnet            │    1     │ ✓ Create │
│ privateNSG                   │ NSG               │    1     │ ✓ Create │
│ publicNSG                    │ NSG               │    1     │ ✓ Create │
│ bastionNSG                   │ NSG               │    1     │ ✓ Create │
│ bastionPublicIP              │ Public IP         │    1     │ ✓ Create │
│ bastionHost                  │ Bastion Host      │    1     │ ✓ Create │
│ mystorageaccount<UNIQUE>     │ Storage Account   │    1     │ ✓ Create │
│ mycontainer                  │ Blob Container    │    1     │ ✓ Create │
│ storagePrivateEndpoint       │ Private Endpoint  │    1     │ ✓ Create │
│ ─────────────────────────────────────────────────────────────────────  │
│ TOTAL RESOURCES              │                   │   13     │          │
└────────────────────────────────────────────────────────────────────────┘
```

---

**Infrastructure Diagram Version**: 1.0  
**Last Updated**: November 2025  
**Status**: Ready for Deployment
