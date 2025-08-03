# Academic Research Impact Tracker

A decentralized blockchain platform that revolutionizes academic publishing and research impact measurement through transparent, immutable scholarly reputation systems.

## Overview

The Academic Research Impact Tracker (ARIT) is a comprehensive smart contract built on the Stacks blockchain that creates an immutable registry of scholarly publications while establishing verifiable citation networks. The platform automatically calculates research impact metrics and rewards researchers with tokens based on the quality and impact of their work.

## Key Features

- **Immutable Publication Registry**: Permanent record of academic publications with rich metadata and DOI integration
- **Automated Citation Tracking**: Real-time citation network analysis with contextual impact weighting
- **Dynamic Reputation Scoring**: Merit-based reputation system based on peer recognition and citation quality
- **Token-Based Incentive System**: Researchers earn tokens for impactful contributions that receive citations
- **Institutional Verification**: Trusted institutions can verify publication authenticity
- **Advanced Analytics**: Comprehensive metrics including h-index calculation and discipline comparisons
- **Multi-Author Support**: Flexible collaboration models with proper attribution tracking

## Technical Architecture

### Core Data Structures

- **Publications**: Complete manuscript information with metadata, abstracts, and DOI references
- **Citations**: Bidirectional relationship mapping with context and impact weighting
- **Researcher Profiles**: Comprehensive academic profiles with reputation scores and statistics
- **Impact Metrics**: Publication-specific analytics including citation counts and impact factors
- **Token Rewards**: Merit-based token distribution system for quality research
- **Institutional Registry**: Authorized verification entities with credential tracking

### Security Features

- Input validation for all user-submitted data
- Authorization controls for critical operations
- Prevention of self-citation and duplicate entries
- Multi-layered verification system
- Comprehensive error handling

## Public Functions

### Publication Management

#### `register-academic-publication`
Registers a new academic publication in the system.

**Parameters:**
- `unique-publication-id` (string-ascii 64): Unique identifier for the publication
- `manuscript-title` (string-ascii 256): Title of the academic work
- `research-discipline` (string-ascii 64): Academic field/discipline
- `publication-abstract` (string-utf8 1024): Research abstract
- `doi-reference` (optional string-ascii 128): Digital Object Identifier

**Returns:** `(response string-ascii err)`

#### `create-scholarly-citation`
Creates a citation relationship between two publications.

**Parameters:**
- `citing-publication-id` (string-ascii 64): ID of the citing publication
- `referenced-publication-id` (string-ascii 64): ID of the referenced publication
- `citation-context-annotation` (optional string-utf8 256): Context note for the citation
- `citation-impact-weight` (uint): Impact weight (1-10)
- `citation-type-classification` (string-ascii 32): Type of citation

**Returns:** `(response bool err)`

### Institutional Verification

#### `verify-publication-authenticity`
Allows authorized institutions to verify publication authenticity.

**Parameters:**
- `target-publication-id` (string-ascii 64): Publication to verify

**Returns:** `(response bool err)`

#### `authorize-verification-institution`
Grants verification authority to qualified institutions (owner only).

**Parameters:**
- `institution-wallet-address` (principal): Institution's wallet address
- `institution-display-name` (string-ascii 128): Institution name

**Returns:** `(response bool err)`

### Token System

#### `claim-accumulated-research-rewards`
Allows researchers to claim their earned reward tokens.

**Returns:** `(response uint err)`

## Read-Only Functions

### Data Retrieval

- `get-publication-comprehensive-details`: Retrieve complete publication information
- `get-citation-relationship-details`: Get detailed citation relationship data
- `get-publication-impact-analytics`: Access publication impact metrics
- `get-researcher-comprehensive-profile`: Get researcher's academic profile
- `get-discipline-comprehensive-analytics`: Retrieve discipline-specific statistics
- `get-researcher-token-reward-balance`: Check available token rewards

### Analytics Functions

- `calculate-researcher-h-index`: Calculate researcher's h-index with enhanced precision
- `calculate-comprehensive-impact-score`: Generate overall academic impact score
- `analyze-comprehensive-citation-network`: Advanced citation network analysis
- `check-institution-verification-status`: Verify institutional authorization status

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | ERR-UNAUTHORIZED-ACCESS | Insufficient permissions for operation |
| u101 | ERR-DUPLICATE-PUBLICATION | Publication already exists |
| u102 | ERR-PUBLICATION-NOT-FOUND | Referenced publication doesn't exist |
| u103 | ERR-SELF-CITATION-PROHIBITED | Self-citations not allowed |
| u104 | ERR-INVALID-CITATION-WEIGHT | Citation weight outside valid range (1-10) |
| u105 | ERR-MALFORMED-INPUT-DATA | Invalid input format or constraints |
| u106 | ERR-INSUFFICIENT-TOKEN-BALANCE | Not enough tokens to claim |
| u107 | ERR-INSTITUTION-NOT-AUTHORIZED | Institution lacks verification authority |
| u108 | ERR-CITATION-ALREADY-EXISTS | Citation relationship already recorded |

## Usage Examples

### Register a Publication

```clarity
(contract-call? .arit register-academic-publication
  "pub-2024-001"
  "Revolutionary Blockchain Applications in Academic Publishing"
  "Computer Science"
  u"This research explores the transformative potential of blockchain technology in creating transparent, immutable academic publishing systems..."
  (some "10.1000/example.doi.2024.001"))
```

### Create a Citation

```clarity
(contract-call? .arit create-scholarly-citation
  "pub-2024-002"
  "pub-2024-001"
  (some u"This foundational work demonstrates the core principles we build upon")
  u8
  "foundational")
```

### Claim Rewards

```clarity
(contract-call? .arit claim-accumulated-research-rewards)
```

## Configuration Constants

- `minimum-citation-weight`: u1 (minimum impact weight for citations)
- `maximum-citation-weight`: u10 (maximum impact weight for citations)
- `initial-researcher-reputation`: u100 (starting reputation score)
- `institutional-verification-reward`: u50 (bonus for verified publications)

## Data Validation

The contract implements comprehensive input validation including:

- Publication ID format and uniqueness
- Title length and content requirements
- Abstract length constraints (50-1024 characters)
- Research discipline validation
- Citation weight range validation (1-10)
- DOI format verification
- Principal address validation

## Token Economics

Researchers earn tokens through:
- **Citations Received**: Tokens equal to citation impact weight (1-10 per citation)
- **Institutional Verification**: 50 token bonus for verified publications
- **Quality Metrics**: Additional reputation scoring based on citation context and frequency

## Security Considerations

- All critical functions include authorization checks
- Input validation prevents malformed data entry
- Duplicate prevention mechanisms for publications and citations
- Self-citation prohibition maintains academic integrity
- Institutional verification requires pre-authorized entities

## Installation and Deployment

1. Deploy the contract to Stacks blockchain
2. Initialize with contract owner address
3. Authorize trusted verification institutions
4. Begin accepting publication registrations

## Contributing

This smart contract is designed to be extensible and welcomes contributions from the academic and blockchain communities. Areas for enhancement include:

- Additional validation mechanisms
- Extended analytics functions
- Integration with academic standards
- Performance optimizations