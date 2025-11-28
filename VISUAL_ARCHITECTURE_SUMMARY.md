# Visual Architecture Summary - Azure Infrastructure

## Quick Visual Reference

### Infrastructure at a Glance

```
                     ┌─────────────────────────────────────┐
                     │  Azure Subscription (eastus)        │
                     │                                     │
                     │   Resource Group: myResourceGroup   │
                     └──────────────┬──────────────────────┘
                                    │
                     ┌──────────────┴──────────────────┐
                     │                                 │
        ┌────────────▼──────────────┐    ┌────────────▼──────────┐
        │  Virtual Network: myVNet  │    │  Storage Account      │
        │  10.0.0.0/16              │    │  mystorageaccount<*>  │
        │                           │    │                       │
        │  ┌─────────────────────┐  │    │  ┌─────────────────┐  │
        │  │ AzureBastionSubnet  │  │    │  │ Container:      │  │
        │  │ 10.0.3.0/27         │  │    │  │ mycontainer     │  │
        │  │ NSG: bastionNSG     │  │    │  │ (Private)       │  │
        │  │ ┌─────────────────┐ │  │    │  └──────┬──────────┘  │
        │  │ │ Bastion Host    │ │  │    │         │             │
        │  │ │ + Public IP     │ │  │    │   ┌─────▼─────┐      │
        │  │ └─────────────────┘ │  │    │   │ Blob      │      │
        │  └─────────────────────┘  │    │   │ Service   │      │
        │                           │    │   └───────────┘      │
        │  ┌─────────────────────┐  │    │                       │
        │  │ privateSubnet       │  │    │  ┌─────────────────┐  │
        │  │ 10.0.1.0/24         │  │    │  │ Private         │  │
        │  │ NSG: privateNSG     │  │    │  │ Endpoint:       │  │
        │  │ ┌─────────────────┐ │  │    │  │ storagePrivEP   │  │
        │  │ │ Private VMs     │ │  │    │  └──────┬──────────┘  │
        │  │ │ (if deployed)   │◄─┼────┼────────┐ │             │
        │  │ └─────────────────┘ │  │    │        │ └─────────────┘
        │  │                     │  │    └────────┘
        │  └─────────────────────┘  │
        │                           │
        │  ┌─────────────────────┐  │
        │  │ publicSubnet        │  │
        │  │ 10.0.2.0/24         │  │
        │  │ NSG: publicNSG      │  │
        │  │ ┌─────────────────┐ │  │
        │  │ │ Public-facing   │ │  │
        │  │ │ Resources       │ │  │
        │  │ └─────────────────┘ │  │
        │  └─────────────────────┘  │
        │                           │
        └───────────────────────────┘
```

---

## Component Relationships

### Simplified Interaction Diagram

```
User/Admin on Internet
        │
        │ HTTPS (443)
        ▼
    ┌────────────────────────────┐
    │ bastionPublicIP (Static)   │
    │ 1.2.3.4.x                  │ ◄─── Users can reach via internet
    └────────┬───────────────────┘
             │
             │ Internal connection
             ▼
    ┌────────────────────────────┐
    │ Bastion Host               │
    │ (AzureBastionSubnet)        │
    │ 10.0.3.x                   │
    │ NSG: bastionNSG (443)       │
    └────────┬───────────────────┘
             │
             │ RDP/SSH (encrypted)
             ▼
    ┌────────────────────────────┐
    │ Private VMs                │
    │ (privateSubnet)             │
    │ 10.0.1.x                   │
    │ NSG: privateNSG             │
    └────────┬───────────────────┘
             │
             │ HTTPS (443) - Private routing
             ▼
    ┌────────────────────────────┐
    │ Private Endpoint           │
    │ 10.0.1.y                   │
    │ (Storage Connection)        │
    └────────┬───────────────────┘
             │
             │ Azure internal network
             ▼
    ┌────────────────────────────┐
    │ Storage Account            │
    │ mystorageaccount<*>        │
    │ Container: mycontainer     │
    │ (Private - No internet)    │
    └────────────────────────────┘
```

---

## Network Layers Visualization

```
NETWORK SEGMENTATION LAYERS

┌────────────────────────────────────────────────────────────────┐
│ LAYER 4: Internet (Public Cloud)                               │
│ Users access via bastionPublicIP (1.2.3.4.x)                  │
│ Only HTTPS:443 allowed                                         │
└────────────────────────────────────────────────────────────────┘
                            │
                            │ Bastion Gateway
                            ▼
┌────────────────────────────────────────────────────────────────┐
│ LAYER 3: Azure Bastion Network                                 │
│ ┌──────────────────────────────────────────────────────────┐  │
│ │ AzureBastionSubnet (10.0.3.0/27)                         │  │
│ │ NSG: bastionNSG [HTTPS:443 Inbound]                      │  │
│ │ ┌────────────────────────────────────────────────────┐   │  │
│ │ │ Bastion Host: bastionHost                          │   │  │
│ │ │ Public IP: bastionPublicIP (Static)                │   │  │
│ │ │ Gateway to private resources                       │   │  │
│ │ └────────────────────────────────────────────────────┘   │  │
│ └──────────────────────────────────────────────────────────┘  │
└────────────────────────────────────────────────────────────────┘
                            │
                   RDP/SSH Tunneling
                            │
        ┌───────────────────┴───────────────────┐
        │                                       │
        ▼                                       ▼
┌──────────────────────┐            ┌──────────────────────┐
│ LAYER 2: Private                  │ LAYER 2: Public      │
│ ┌──────────────────┐              │ ┌──────────────────┐ │
│ │ privateSubnet    │              │ │ publicSubnet     │ │
│ │ 10.0.1.0/24      │              │ │ 10.0.2.0/24      │ │
│ │ NSG: privateNSG  │              │ │ NSG: publicNSG   │ │
│ │ ┌──────────────┐ │              │ │ ┌──────────────┐ │ │
│ │ │ Private VMs  │ │              │ │ │ Public VMs   │ │ │
│ │ │ Apps         │ │              │ │ │ Load Balancer│ │ │
│ │ │ Databases    │ │              │ │ │ Web Servers  │ │ │
│ │ └──────────────┘ │              │ │ └──────────────┘ │ │
│ │ ┌──────────────┐ │              │ │                  │ │
│ │ │ Private      │ │              │ │ Internet Access  │ │
│ │ │ Endpoint     │ │              │ │ (HTTP/HTTPS)     │ │
│ │ │ (Storage)    │ │              │ │                  │ │
│ │ └──────┬───────┘ │              │ └──────────────────┘ │
│ └────────┼──────────┘              └──────────────────────┘
│          │                                  │
│          │ Private Link                     │ NAT/Public IP
│          ▼                                  ▼
│   ┌────────────────────────────┐  Internet
│   │ Storage Account (Private)  │  Egress
│   │ No public endpoint         │
│   └────────────────────────────┘
│
└─────────────────────────────────────────────────────────────────

LAYER 1: Virtual Network (VNet) Core
 └─ Virtual Network: myVNet (10.0.0.0/16)
    └─ Contains all 3 subnets and resources
    └─ Fully isolated from other VNets
```

---

## Traffic Flow Scenarios

### Scenario 1: Admin Access via Bastion

```
ADMIN ACCESSING PRIVATE VM
─────────────────────────────

Step 1: Authentication
┌──────────────┐
│ Admin Client │ (Internet)
│ IP: x.x.x.x  │
└──────┬───────┘
       │ HTTPS:443
       ▼
┌─────────────────────────────────────┐
│ Azure Portal / Bastion Client App   │
│ Authenticates with Azure AD         │
└──────┬────────────────────────────────┘
       │ Bearer Token
       ▼
Step 2: Connect to Bastion
┌─────────────────────────────────┐
│ bastionPublicIP                 │
│ SKU: Standard                   │
│ Tier: Standard                  │
│ Region: East US                 │
└──────┬──────────────────────────┘
       │ VPN/Tunnel over HTTPS:443
       │ (Secure channel)
       ▼
Step 3: Access Private VM
┌──────────────────────────────────┐
│ Private VM in privateSubnet       │
│ IP: 10.0.1.x                     │
│ No direct internet access         │
│ Protocol: RDP/SSH (encrypted)     │
└──────────────────────────────────┘

Result: Secure bastion-mediated access
Status: ✓ Secure tunnel established
```

### Scenario 2: Private VM to Storage

```
PRIVATE VM ACCESSING STORAGE VIA PRIVATE ENDPOINT
──────────────────────────────────────────────────

VM in privateSubnet (10.0.1.x)
│
├─ DNS Query: mystorageaccount<*>.blob.core.windows.net
│
├─ DNS Response: 10.0.1.y (Private IP of endpoint)
│  └─ Resolution NOT to public internet IP
│  └─ Private DNS zone configured
│
├─ Network Request:
│  └─ Source: 10.0.1.x
│  └─ Destination: 10.0.1.y (Private Endpoint)
│  └─ Port: HTTPS:443
│
├─ Security:
│  └─ NSG privateNSG: Allows internal traffic
│  └─ No routing to internet required
│  └─ No data leaves Microsoft backbone
│
├─ Connection:
│  └─ Private Endpoint ← (Network Interface in privateSubnet)
│  └─ ↓
│  └─ Storage Service Endpoint
│  └─ ↓
│  └─ blob Service
│  └─ ↓
│  └─ Container: mycontainer
│
└─ Result: ✓ Blob data accessed securely
           ✓ No internet exposure
           ✓ Complete privacy within VNet
```

### Scenario 3: Multi-Region VNet Peering (Optional)

```
INTER-VNET COMMUNICATION (If Peering Enabled)
──────────────────────────────────────────────

VNet1: myVNet (10.0.0.0/16)         VNet2: myVNet2 (10.1.0.0/16)
Region: East US                     Region: East US (or different)
│                                   │
├─ privateSubnet                    ├─ privateSubnet2
│  10.0.1.0/24                      │  10.1.1.0/24
│  VM: 10.0.1.x                     │  VM: 10.1.1.x
│                                   │
├─ publicSubnet                     ├─ publicSubnet2
│  10.0.2.0/24                      │  10.1.2.0/24
│                                   │
└─ AzureBastionSubnet               └─ AzureBastionSubnet2
   10.0.3.0/27                         10.1.3.0/27
   Bastion: bastionHost                Bastion: bastionHost2


        ┌──────────────────┐
        │  VNet Peering    │
        │  (Bidirectional) │
        │                  │
        │ vnet1-to-vnet2   │
        │ vnet2-to-vnet1   │
        └──────────────────┘
                │
        ┌───────┴────────┐
        │                │
        ▼                ▼
    VNet1 ←────────→ VNet2
    
    Route Traffic:
    10.0.0.0/16 ←────→ 10.1.0.0/16
    (No public IPs required for inter-VNet traffic)
    
    Characteristics:
    ✓ Low latency (private backbone)
    ✓ No encryption needed (trusted path)
    ✓ Automatic route propagation
    ✓ Full mesh connectivity
```

---

## Resource Dependencies Tree

```
DEPLOYMENT DEPENDENCY CHAIN
(→ indicates dependency)

Azure Subscription
    │
    └─→ Resource Group (myResourceGroup)
        │
        ├─→ Network Security Groups (Can create in parallel)
        │   ├─ bastionNSG
        │   ├─ privateNSG
        │   └─ publicNSG
        │
        ├─→ Virtual Network (myVNet)
        │   │
        │   ├─→ Subnet 1: AzureBastionSubnet
        │   │   └─→ Associate bastionNSG
        │   │
        │   ├─→ Subnet 2: privateSubnet
        │   │   └─→ Associate privateNSG
        │   │
        │   └─→ Subnet 3: publicSubnet
        │       └─→ Associate publicNSG
        │
        ├─→ Public IP Address (bastionPublicIP)
        │   │
        │   └─→ Bastion Host (bastionHost)
        │       ├─ Requires: myVNet (exists)
        │       ├─ Requires: AzureBastionSubnet (exists)
        │       └─ Requires: bastionPublicIP (exists)
        │
        ├─→ Storage Account (mystorageaccount<*>)
        │   │
        │   ├─→ Blob Service (automatic)
        │   │   │
        │   │   └─→ Container (mycontainer)
        │   │
        │   └─→ Private Endpoint (storagePrivateEndpoint)
        │       ├─ Requires: Storage Account (exists)
        │       ├─ Requires: myVNet (exists)
        │       └─ Requires: privateSubnet (exists)
        │
        └─→ VNet Peering (Optional - myVNet2)
            ├─ Requires: myVNet (exists)
            └─ Requires: myVNet2 (exists)

PARALLEL CREATION OPPORTUNITIES:
├─ NSGs: privateNSG, publicNSG, bastionNSG → Create together (0 dependencies)
├─ VNet + 3 Subnets → After NSGs created (wait for NSGs)
├─ Public IP + Bastion Host → After VNet created
├─ Storage Account → Independent (parallel with networking)
├─ Storage Container → After Storage Account
└─ Private Endpoint → After Storage + privateSubnet

CRITICAL PATH:
RG → NSGs (parallel) → VNet + Subnets → Public IP + Bastion (longest wait)
                   ↓
           Storage Account → Storage Container
                   ↓
                Private Endpoint
```

---

## Configuration Checklist Map

```
RESOURCE CONFIGURATION HIERARCHY
─────────────────────────────────

┌─ SUBSCRIPTION LEVEL
│  ├─ ✓ Subscription selected
│  └─ ✓ User has Owner/Contributor role
│
├─ RESOURCE GROUP LEVEL
│  └─ myResourceGroup (East US)
│     ├─ ✓ Name: myResourceGroup
│     ├─ ✓ Location: eastus
│     ├─ ✓ Tags: application, environment, owner
│     └─ ✓ Status: Created
│
├─ NETWORKING LEVEL
│  ├─ NSG LAYER
│  │  ├─ ✓ bastionNSG (Bastion rules configured)
│  │  ├─ ✓ privateNSG (Default rules)
│  │  └─ ✓ publicNSG (Default rules)
│  │
│  ├─ VNET LAYER
│  │  ├─ ✓ myVNet created
│  │  ├─ ✓ Address space: 10.0.0.0/16
│  │  ├─ ✓ Tags applied
│  │  │
│  │  └─ SUBNET LAYER
│  │     ├─ ✓ AzureBastionSubnet
│  │     │  ├─ CIDR: 10.0.3.0/27
│  │     │  └─ NSG: bastionNSG (associated)
│  │     │
│  │     ├─ ✓ privateSubnet
│  │     │  ├─ CIDR: 10.0.1.0/24
│  │     │  └─ NSG: privateNSG (associated)
│  │     │
│  │     └─ ✓ publicSubnet
│  │        ├─ CIDR: 10.0.2.0/24
│  │        └─ NSG: publicNSG (associated)
│  │
│  └─ BASTION LAYER
│     ├─ ✓ bastionPublicIP
│     │  ├─ SKU: Standard
│     │  └─ Assignment: Static
│     │
│     └─ ✓ bastionHost
│        ├─ Tier: Standard
│        ├─ VNet: myVNet
│        ├─ Subnet: AzureBastionSubnet
│        └─ Public IP: bastionPublicIP
│
├─ STORAGE LAYER
│  ├─ ✓ Storage Account: mystorageaccount<*>
│  │  ├─ Type: StorageV2
│  │  ├─ Redundancy: LRS
│  │  ├─ Region: East US
│  │  └─ Tags applied
│  │
│  ├─ ✓ Blob Container: mycontainer
│  │  ├─ Access: Private
│  │  └─ Status: Created
│  │
│  └─ ✓ Private Endpoint: storagePrivateEndpoint
│     ├─ Service: blob
│     ├─ VNet: myVNet
│     ├─ Subnet: privateSubnet
│     ├─ IP: Dynamic (10.0.1.x)
│     └─ DNS: Configured
│
└─ OPTIONAL: VNET PEERING
   ├─ ✓ VNet2: myVNet2 (if needed)
   └─ ✓ Peering configuration:
      ├─ Peering 1: vnet1-to-vnet2
      └─ Peering 2: vnet2-to-vnet1
```

---

## IP Address Space Allocation

```
ADDRESS SPACE BREAKDOWN
───────────────────────

10.0.0.0/16 (VNET)
│
├─ 10.0.0.0/24        │ RESERVED (first subnet space)
│  ├─ 10.0.0.0        │ ├─ Network address
│  ├─ 10.0.0.1-.254   │ ├─ Available IPs
│  └─ 10.0.0.255      │ └─ Broadcast address
│
├─ 10.0.1.0/24        │ ALLOCATED: privateSubnet ✓
│  ├─ 10.0.1.0        │ ├─ Network address (reserved)
│  ├─ 10.0.1.1-.4     │ ├─ Azure reserved (gateway, DNS, etc.)
│  ├─ 10.0.1.5-.254   │ ├─ Available for VMs (250 IPs)
│  │  │                │ │
│  │  ├─ 10.0.1.10+   │ │ ├─ Private VMs (if deployed)
│  │  ├─ 10.0.1.y     │ │ └─ Private Endpoint (storagePrivateEndpoint)
│  │
│  └─ 10.0.1.255      │ └─ Broadcast address (reserved)
│
├─ 10.0.2.0/24        │ ALLOCATED: publicSubnet ✓
│  ├─ 10.0.2.0        │ ├─ Network address (reserved)
│  ├─ 10.0.2.1-.4     │ ├─ Azure reserved
│  ├─ 10.0.2.5-.254   │ ├─ Available for VMs (250 IPs)
│  └─ 10.0.2.255      │ └─ Broadcast address (reserved)
│
├─ 10.0.3.0/27        │ ALLOCATED: AzureBastionSubnet ✓
│  ├─ 10.0.3.0        │ ├─ Network address (reserved)
│  ├─ 10.0.3.1-.4     │ ├─ Azure reserved
│  ├─ 10.0.3.5-.30    │ ├─ Available for Bastion (26 IPs)
│  └─ 10.0.3.31       │ └─ Broadcast address (reserved)
│
├─ 10.0.4.0/22        │ AVAILABLE for future expansion (1,024 IPs)
├─ 10.0.8.0/21        │ AVAILABLE for future expansion (2,048 IPs)
├─ 10.0.16.0/20       │ AVAILABLE for future expansion (4,096 IPs)
├─ 10.0.32.0/19       │ AVAILABLE for future expansion (8,192 IPs)
├─ 10.0.64.0/18       │ AVAILABLE for future expansion (16,384 IPs)
└─ ...                │ More space available


UTILIZATION SUMMARY:
────────────────────
Used:          544 IPs  (0.83% of 65,536)
Available:     64,992 IPs  (99.17%)
Largest Block: 16,384 IPs  (10.0.64.0/18)
```

---

## Security Layers Visualization

```
SECURITY DEFENSE LAYERS (Defense in Depth)
──────────────────────────────────────────

LAYER 7: Application Level
├─ Not shown (Application-specific security)
└─ Should implement: API authentication, encryption, input validation

LAYER 6: Access Control
├─ ✓ RBAC at Resource Group level
├─ ✓ Role-based access controls
└─ ✓ Service principals for automation

LAYER 5: Monitoring & Detection
├─ ✓ NSG Flow Logs (recommended to enable)
├─ ✓ Azure Monitor alerts
└─ ✓ Bastion session logging

LAYER 4: Bastion Host (Jump Server)
├─ ✓ Single entry point for RDP/SSH
├─ ✓ Eliminates direct internet exposure
├─ ✓ HTTPS:443 only
├─ ✓ Static Public IP
├─ ✓ Central logging point
└─ ✓ Authentication required

LAYER 3: Network Security Groups
├─ ✓ bastionNSG (Allow HTTPS:443 only)
├─ ✓ privateNSG (Default VNet allow, block internet)
├─ ✓ publicNSG (Customizable, control HTTP/HTTPS)
└─ ✓ Stateful filtering

LAYER 2: Network Segmentation
├─ ✓ 3 separate subnets with different purposes
├─ ✓ VNet isolation (10.0.0.0/16)
├─ ✓ Private Endpoint (no public storage endpoint)
└─ ✓ No direct internet paths except Bastion

LAYER 1: Virtual Network Perimeter
├─ ✓ Complete isolation from internet (except Bastion)
├─ ✓ No direct public IPs on resources
├─ ✓ Private endpoint for storage
└─ ✓ Azure backbone network protection

────────────────────────────────────────────

ATTACK SURFACE ANALYSIS:
────────────────────────

WITHOUT Bastion (Vulnerable):
├─ VMs exposed with Public IPs
├─ Multiple RDP/SSH ports open (22, 3389)
├─ Large attack surface
└─ Status: ✗ HIGH RISK

WITH Bastion (Hardened):
├─ Only bastionPublicIP exposed
├─ Only HTTPS:443 port open
├─ Single audit point
└─ Status: ✓ LOW RISK

WITHOUT Private Endpoint (Vulnerable):
├─ Storage accessible from internet
├─ Public storage URL active
├─ No network isolation
└─ Status: ✗ HIGH RISK

WITH Private Endpoint (Hardened):
├─ Storage only accessible within VNet
├─ Private DNS resolution
├─ Network isolation enforced
└─ Status: ✓ LOW RISK
```

---

## Complete Resource Mapping

```
RESOURCE NAME MAPPING & VALUES
───────────────────────────────

PROJECT IDENTIFIERS:
├─ Application: myApp
├─ Environment: dev
├─ Owner: team@example.com
└─ Region: East US (eastus)

RESOURCE MAPPING TABLE:

┌─ RESOURCE NAMING
│
├─ Naming Convention: {purpose}{type}{environment}
│
├─ Resource Group
│  └─ Name: myResourceGroup
│     └─ Convention: {app}ResourceGroup
│
├─ Virtual Network
│  └─ Name: myVNet
│     └─ Convention: {app}VNet
│
├─ Subnets
│  ├─ Name: privateSubnet
│  │  └─ Convention: {tier}Subnet
│  ├─ Name: publicSubnet
│  │  └─ Convention: {tier}Subnet
│  └─ Name: AzureBastionSubnet
│     └─ Convention: Azure standard name
│
├─ Network Security Groups
│  ├─ Name: privateNSG
│  │  └─ Convention: {tier}NSG
│  ├─ Name: publicNSG
│  │  └─ Convention: {tier}NSG
│  └─ Name: bastionNSG
│     └─ Convention: {purpose}NSG
│
├─ Public IP
│  └─ Name: bastionPublicIP
│     └─ Convention: {service}PublicIP
│
├─ Bastion Host
│  └─ Name: bastionHost
│     └─ Convention: {service}Host
│
├─ Storage Account
│  └─ Name: mystorageaccount<UNIQUE>
│     └─ Convention: {app}storageaccount{suffix}
│     └─ Rules: lowercase, 3-24 chars, globally unique
│
├─ Storage Container
│  └─ Name: mycontainer
│     └─ Convention: {app}container
│
└─ Private Endpoint
   └─ Name: storagePrivateEndpoint
      └─ Convention: {service}PrivateEndpoint

DEPLOYMENT VALUES:
├─ Subscription: [Your Azure Subscription]
├─ Region: eastus (East US)
├─ VNet Address: 10.0.0.0/16
├─ Private Subnet: 10.0.1.0/24
├─ Public Subnet: 10.0.2.0/24
├─ Bastion Subnet: 10.0.3.0/27
├─ Bastion Tier: Standard
├─ Storage Type: Standard (LRS)
├─ Container Access: Private
└─ Endpoint Service: blob
```

---

**Version**: 1.0  
**Status**: Complete  
**Date**: November 2025
