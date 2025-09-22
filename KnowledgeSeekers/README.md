# KnowledgeSeekers

An academic research and scholarly achievement smart contract with wisdom-based rewards system built on the Stacks blockchain.

## Overview

KnowledgeSeekers is a decentralized platform that enables academic researchers to create research projects, enroll scholars, and reward participation with wisdom-based tokens. The system uses NFTs to represent research certificates and implements a sophisticated field expertise enhancement system.

## Features

- **Research Project Management**: Create and manage academic research projects with customizable parameters
- **Scholar Enrollment**: Scholars can enroll in research projects and receive NFT certificates
- **Wisdom Token System**: Earn and utilize wisdom points based on academic field expertise
- **Field Enhancement**: Boost rewards based on specific academic disciplines
- **Certificate Tracking**: Track all certificates earned by scholars
- **Expertise Accumulation**: Build field-specific expertise over time

## Smart Contract Components

### Non-Fungible Tokens (NFTs)
- `research-certificate`: Unique certificates awarded to participating scholars
- `wisdom-fragment`: Tokenized wisdom units (referenced but not fully implemented)

### Data Structures

#### Research Projects
```clarity
{
  project-id: uint,
  study-title: string-ascii 50,
  commencement-block: uint,
  max-scholars: uint,
  current-scholars: uint,
  wisdom-allocation: uint,
  academic-fields: list 10 string-ascii 20
}
```

#### Scholar Information
```clarity
{
  scholar: principal,
  certificates: list 100 uint,
  total-wisdom: uint,
  applied-wisdom: uint,
  field-expertise: list 10 uint
}
```

#### Field Enhancers
```clarity
{
  academic-field: string-ascii 20,
  enhancement-factor: uint
}
```

## Core Functions

### Administrative Functions

#### `establish-field-enhancer`
Creates or updates enhancement factors for academic fields.

**Parameters:**
- `academic-field`: Field name (max 20 characters)
- `factor`: Enhancement multiplier (1-5)

**Requirements:**
- Only research director can call
- Valid field name and factor range

#### `initiate-research-project`
Creates a new research project.

**Parameters:**
- `study-title`: Project title (max 50 characters)
- `commencement-block`: Future block when project begins
- `max-scholars`: Maximum number of participants (1-1000)
- `wisdom-allocation`: Base wisdom points to award (1-10000)
- `academic-fields`: List of relevant academic fields

**Returns:** Project ID

### Scholar Functions

#### `enroll-in-research`
Allows scholars to join research projects.

**Parameters:**
- `project-id`: ID of the project to join

**Requirements:**
- Project must have available slots
- Scholar cannot already be enrolled
- Project must exist

**Returns:** Certificate ID

#### `utilize-wisdom`
Spend accumulated wisdom points.

**Parameters:**
- `points`: Number of wisdom points to spend

**Requirements:**
- Scholar must have sufficient available wisdom points

## Validation Constants

```clarity
MAX-STUDY-TITLE-LENGTH: 50
MAX-SCHOLARS: 1000
MAX-WISDOM-ALLOCATION: 10000
MAX-ACADEMIC-FIELDS: 10
MAX-ENHANCEMENT-FACTOR: 5
MAX-FIELD-NAME-LENGTH: 20
```

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| 100 | ERR-PERMISSION-RESTRICTED | Unauthorized access |
| 101 | ERR-PROJECT-CONCLUDED | Project full or ended |
| 102 | ERR-ALREADY-ENROLLED | Scholar already participating |
| 103 | ERR-INSUFFICIENT-WISDOM | Not enough wisdom points |
| 104 | ERR-WISDOM-TRANSFER-FAILED | Wisdom calculation error |
| 105 | ERR-INVALID-PROJECT-PARAMS | Invalid project parameters |
| 106 | ERR-FIELD-NOT-EXISTS | Academic field not found |
| 107 | ERR-INVALID-FIELD-NAME | Invalid field name format |

## Read-Only Functions

### `get-scholar-certificates`
Returns all certificates owned by a scholar.

### `get-scholar-wisdom`
Returns wisdom statistics for a scholar.

### `get-project-details`
Returns complete information about a research project.

### `get-field-enhancer`
Returns enhancement factor for a specific academic field.

## Usage Examples

### Creating a Field Enhancer
```clarity
(contract-call? .knowledgeseekers establish-field-enhancer "Computer Science" u3)
```

### Starting a Research Project
```clarity
(contract-call? .knowledgeseekers initiate-research-project 
  "AI Ethics Study" 
  u1000000 
  u50 
  u500 
  (list "Computer Science" "Philosophy" "Ethics"))
```

### Enrolling in Research
```clarity
(contract-call? .knowledgeseekers enroll-in-research u1)
```

### Using Wisdom Points
```clarity
(contract-call? .knowledgeseekers utilize-wisdom u100)
```

## Wisdom Calculation System

The wisdom system rewards scholars based on:
1. **Base Allocation**: Set per project
2. **Field Bonuses**: Multipliers for relevant academic fields
3. **Accumulated Expertise**: Builds over time through participation

Formula: `Final Wisdom = Base Wisdom × (1 + Field Bonus)`

## Security Features

- **Access Control**: Research director permissions for administrative functions
- **Input Validation**: Comprehensive parameter checking
- **Enrollment Protection**: Prevents duplicate enrollments
- **Resource Limits**: Prevents excessive allocations and spam

## Deployment Notes

1. Deploy the contract to Stacks blockchain
2. Set up field enhancers for relevant academic disciplines
3. Initialize the first research projects
4. Scholars can begin enrolling and earning certificates

## Future Enhancements

- Implement wisdom-fragment NFT functionality
- Add peer review mechanisms
- Integrate with academic publication systems
- Implement reputation scoring
- Add governance mechanisms for field enhancer updates
