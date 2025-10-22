# DeepBlue

A smart contract platform for tracking deep ocean technology projects, including submersible innovation, seabed mapping, and underwater resource exploration. Built on the Stacks blockchain using Clarity.

## Description

DeepBlue is a decentralized application designed to manage and track deep ocean technology initiatives. The platform enables researchers, organizations, and explorers to register ocean technology projects, document underwater resource discoveries, manage collaborations, and track project milestones in a transparent and immutable manner.

## Features

- **Project Registration**: Register and manage ocean technology projects with detailed metadata including coordinates, depth, and project type
- **Resource Tracking**: Document underwater resource discoveries with location data and quantity estimates
- **Collaborative Management**: Add and remove collaborators with fine-grained access control
- **Milestone Tracking**: Create and track project milestones to monitor progress
- **Multi-Project Types**: Support for three distinct project categories:
  - Submersible Innovation (TYPE-SUBMERSIBLE)
  - Seabed Mapping (TYPE-SEABED-MAPPING)
  - Resource Exploration (TYPE-RESOURCE-EXPLORATION)
- **Status Management**: Track project lifecycle through planned, active, completed, and suspended states
- **Authorization Controls**: Owner-based permissions with collaborative access management

## Technical Specifications

### Blockchain Platform
- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity 3
- **Epoch**: Latest
- **Contract Name**: DeepBlue
- **Version**: 1.0.0

### Data Structures

#### Projects Map
Stores ocean technology project information:
- `project-id`: Unique identifier (uint)
- `project-name`: Project name (string-ascii 100)
- `project-type`: Type constant (uint)
- `owner`: Project owner principal
- `depth-meters`: Target depth in meters (uint)
- `latitude`: Latitude coordinate (int)
- `longitude`: Longitude coordinate (int)
- `status`: Current status (uint)
- `created-at`: Creation block height (uint)
- `updated-at`: Last update block height (uint)
- `description`: Project description (string-utf8 500)

#### Resources Map
Tracks discovered underwater resources:
- `resource-id`: Unique identifier (uint)
- `project-id`: Associated project (uint)
- `resource-type`: Type of resource (string-ascii 50)
- `quantity-estimate`: Estimated quantity (uint)
- `depth-meters`: Discovery depth (uint)
- `latitude`: Latitude coordinate (int)
- `longitude`: Longitude coordinate (int)
- `discovered-by`: Discoverer principal
- `discovered-at`: Discovery block height (uint)
- `notes`: Additional notes (string-utf8 300)

#### Collaborators Map
Manages project access control:
- Key: `{ project-id, collaborator }`
- Value: `{ authorized, added-at }`

#### Milestones Map
Tracks project milestones:
- Key: `{ project-id, milestone-id }`
- Value: `{ description, completed, completed-at }`

### Constants

#### Error Codes
- `ERR-NOT-AUTHORIZED` (100): Unauthorized access attempt
- `ERR-PROJECT-NOT-FOUND` (101): Project does not exist
- `ERR-PROJECT-ALREADY-EXISTS` (102): Project ID conflict
- `ERR-INVALID-DEPTH` (103): Invalid depth value
- `ERR-INVALID-STATUS` (104): Invalid status value
- `ERR-RESOURCE-NOT-FOUND` (105): Resource not found

#### Project Status
- `STATUS-PLANNED` (1): Project in planning phase
- `STATUS-ACTIVE` (2): Project actively running
- `STATUS-COMPLETED` (3): Project completed
- `STATUS-SUSPENDED` (4): Project temporarily suspended

#### Project Types
- `TYPE-SUBMERSIBLE` (1): Submersible innovation projects
- `TYPE-SEABED-MAPPING` (2): Seabed mapping initiatives
- `TYPE-RESOURCE-EXPLORATION` (3): Resource exploration activities

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) (v2.0 or higher)
- [Node.js](https://nodejs.org/) (v16 or higher)
- [Stacks Wallet](https://www.hiro.so/wallet) for deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd DeepBlue
```

2. Navigate to the contract directory:
```bash
cd DeepBlue_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify contract syntax:
```bash
clarinet check
```

5. Run tests:
```bash
clarinet test
```

## Usage Examples

### Register a New Project

```clarity
(contract-call? .DeepBlue register-project
    "Mariana Trench Exploration"
    u3  ;; TYPE-RESOURCE-EXPLORATION
    u10994  ;; depth in meters
    11  ;; latitude
    142  ;; longitude
    u"Exploring the deepest ocean trench for mineral resources")
```

### Update Project Status

```clarity
(contract-call? .DeepBlue update-project-status
    u1  ;; project-id
    u2) ;; STATUS-ACTIVE
```

### Register a Discovered Resource

```clarity
(contract-call? .DeepBlue register-resource
    u1  ;; project-id
    "Manganese Nodules"
    u50000  ;; quantity estimate
    u5000  ;; depth in meters
    11  ;; latitude
    142  ;; longitude
    u"Large deposit of polymetallic nodules discovered")
```

### Add a Collaborator

```clarity
(contract-call? .DeepBlue add-collaborator
    u1  ;; project-id
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)  ;; collaborator principal
```

### Add a Milestone

```clarity
(contract-call? .DeepBlue add-milestone
    u1  ;; project-id
    u1  ;; milestone-id
    u"Complete initial survey of target area")
```

### Complete a Milestone

```clarity
(contract-call? .DeepBlue complete-milestone
    u1  ;; project-id
    u1) ;; milestone-id
```

### Query Project Details

```clarity
(contract-call? .DeepBlue get-project u1)
```

### Query Resource Information

```clarity
(contract-call? .DeepBlue get-resource u1)
```

### Check Project Count

```clarity
(contract-call? .DeepBlue get-project-count)
```

## Contract Functions Documentation

### Public Functions

#### register-project
```clarity
(register-project (project-name (string-ascii 100))
                 (project-type uint)
                 (depth-meters uint)
                 (latitude int)
                 (longitude int)
                 (description (string-utf8 500)))
```
Registers a new ocean technology project. Returns the new project ID.

**Validations:**
- Project type must be valid (1, 2, or 3)
- Depth must be greater than 0

**Returns:** `(ok uint)` with new project ID or error

---

#### update-project-status
```clarity
(update-project-status (project-id uint) (new-status uint))
```
Updates the status of an existing project. Only project owner or authorized collaborators can update.

**Validations:**
- Project must exist
- Caller must be owner or authorized collaborator
- Status must be valid (1, 2, 3, or 4)

**Returns:** `(ok true)` or error

---

#### register-resource
```clarity
(register-resource (project-id uint)
                  (resource-type (string-ascii 50))
                  (quantity-estimate uint)
                  (depth-meters uint)
                  (latitude int)
                  (longitude int)
                  (notes (string-utf8 300)))
```
Registers a newly discovered underwater resource. Returns the new resource ID.

**Validations:**
- Project must exist
- Caller must be owner or authorized collaborator
- Depth must be greater than 0

**Returns:** `(ok uint)` with new resource ID or error

---

#### add-collaborator
```clarity
(add-collaborator (project-id uint) (collaborator principal))
```
Adds a collaborator to a project. Only project owner can add collaborators.

**Validations:**
- Project must exist
- Caller must be project owner

**Returns:** `(ok true)` or error

---

#### remove-collaborator
```clarity
(remove-collaborator (project-id uint) (collaborator principal))
```
Removes a collaborator from a project. Only project owner can remove collaborators.

**Validations:**
- Project must exist
- Caller must be project owner

**Returns:** `(ok true)` or error

---

#### add-milestone
```clarity
(add-milestone (project-id uint)
              (milestone-id uint)
              (description (string-utf8 200)))
```
Adds a milestone to a project.

**Validations:**
- Project must exist
- Caller must be owner or authorized collaborator

**Returns:** `(ok true)` or error

---

#### complete-milestone
```clarity
(complete-milestone (project-id uint) (milestone-id uint))
```
Marks a milestone as completed.

**Validations:**
- Project must exist
- Milestone must exist
- Caller must be owner or authorized collaborator

**Returns:** `(ok true)` or error

---

### Read-Only Functions

#### get-project
```clarity
(get-project (project-id uint))
```
Returns project details for the specified project ID.

**Returns:** `(ok (optional project-data))`

---

#### get-resource
```clarity
(get-resource (resource-id uint))
```
Returns resource details for the specified resource ID.

**Returns:** `(ok (optional resource-data))`

---

#### get-project-count
```clarity
(get-project-count)
```
Returns the total number of registered projects.

**Returns:** `(ok uint)`

---

#### get-resource-count
```clarity
(get-resource-count)
```
Returns the total number of registered resources.

**Returns:** `(ok uint)`

---

#### is-authorized-collaborator
```clarity
(is-authorized-collaborator (project-id uint) (collaborator principal))
```
Checks if a principal is an authorized collaborator for a project.

**Returns:** `bool`

---

#### get-collaborator-info
```clarity
(get-collaborator-info (project-id uint) (collaborator principal))
```
Returns collaborator information for a specific project and principal.

**Returns:** `(ok (optional collaborator-data))`

---

#### get-milestone
```clarity
(get-milestone (project-id uint) (milestone-id uint))
```
Returns milestone information for a specific project and milestone ID.

**Returns:** `(ok (optional milestone-data))`

---

#### is-contract-owner
```clarity
(is-contract-owner)
```
Checks if the caller is the contract owner.

**Returns:** `(ok bool)`

---

## Deployment Guide

### Testnet Deployment

1. Configure your Stacks wallet and ensure you have testnet STX tokens

2. Update the testnet configuration in `settings/Testnet.toml` if needed

3. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply -p deployments/default.testnet-plan.yaml
```

### Mainnet Deployment

1. Ensure you have sufficient STX tokens for deployment fees

2. Review and update `settings/Mainnet.toml` configuration

3. Generate deployment plan:
```bash
clarinet deployments generate --mainnet
```

4. Review the deployment plan carefully

5. Deploy to mainnet:
```bash
clarinet deployments apply -p deployments/default.mainnet-plan.yaml
```

### Devnet Testing

For local development and testing:

```bash
clarinet integrate
```

This will start a local Stacks blockchain where you can test contract interactions.

## Security Notes

### Access Control
- The contract implements owner-based access control for critical operations
- Collaborators have limited permissions (cannot add/remove other collaborators)
- Only project owners can manage collaborator lists
- Both owners and authorized collaborators can update project status and register resources

### Input Validation
- All depth values are validated to be greater than 0
- Project types and status values are validated against defined constants
- Project and resource existence is verified before operations

### Immutability Considerations
- Project and resource data cannot be deleted once created
- Updates are limited to specific fields (status, milestone completion)
- Block height timestamps provide immutable audit trail

### Best Practices
- Always validate project existence before operations
- Use appropriate project type constants (1, 2, or 3)
- Use appropriate status constants (1, 2, 3, or 4)
- Ensure depth measurements are in meters and greater than 0
- Latitude and longitude use integer representation (consider scaling factor)
- Keep descriptions and notes within character limits

### Known Limitations
- No built-in data deletion mechanism
- Latitude/longitude stored as integers (requires application-level scaling)
- Milestone IDs must be managed by the caller (no auto-increment)
- No built-in data migration or upgrade path

### Recommendations
- Implement comprehensive testing before mainnet deployment
- Consider adding events/logging for better off-chain tracking
- Maintain off-chain backup of critical project data
- Use multi-signature wallets for high-value project ownership
- Regularly audit collaborator lists
- Implement rate limiting at the application layer if needed

## License

Please refer to the project license file for licensing information.

## Contributing

Contributions are welcome. Please ensure all tests pass and follow the existing code style.

## Support

For issues, questions, or contributions, please open an issue in the project repository.
