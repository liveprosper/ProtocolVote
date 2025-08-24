# ProtocolVote

A decentralized voting system smart contract for DeFi protocol parameter changes built on the Stacks blockchain using Clarity smart contract language.

## Overview

ProtocolVote enables governance token holders to propose and vote on protocol parameter changes in a decentralized manner. The contract implements a robust voting mechanism with quorum requirements, majority thresholds, and time-bounded voting periods to ensure fair and secure governance decisions.

## Features

- **Proposal Creation**: Users can create proposals for protocol parameter changes
- **Weighted Voting**: Voting power is proportional to governance token holdings
- **Quorum Requirements**: Proposals must meet minimum participation thresholds
- **Majority Voting**: 50% majority required for proposal approval
- **Time-bounded Voting**: Fixed voting periods (1440 blocks ≈ 1 day)
- **Execution Control**: Automatic validation before proposal execution
- **Vote Tracking**: Transparent tracking of individual votes and results
- **Proposal Management**: Creators and contract owners can cancel proposals

## Technical Specifications

### Blockchain
- **Network**: Stacks Blockchain
- **Language**: Clarity v2.5
- **Epoch**: 2.5

### Key Parameters
- **Voting Period**: 1440 blocks (~24 hours)
- **Quorum Threshold**: 1,000,000 microSTX
- **Majority Threshold**: 50%
- **Title Length**: Up to 256 UTF-8 characters
- **Description Length**: Up to 1024 UTF-8 characters
- **Parameter Name**: Up to 64 ASCII characters

### Error Codes
- `u100`: Not authorized
- `u101`: Proposal not found
- `u102`: Proposal expired
- `u103`: Proposal not active
- `u104`: Already voted
- `u105`: Insufficient balance
- `u106`: Proposal already executed
- `u107`: Quorum not met
- `u108`: Majority not reached

## Installation

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) v2.0+
- Node.js v18+
- npm or yarn

### Setup
1. Clone the repository:
```bash
git clone <repository-url>
cd ProtocolVote
```

2. Install dependencies:
```bash
cd ProtocolVote_contract
npm install
```

3. Run tests:
```bash
npm test
```

4. Start local development:
```bash
clarinet console
```

## Usage Examples

### Creating a Proposal
```clarity
;; Create a new proposal to change a protocol parameter
(contract-call? .ProtocolVote create-proposal 
    u"Increase Transaction Fee"
    u"Proposal to increase the transaction fee from 0.1% to 0.2%"
    "tx-fee-rate"
    u200) ;; New value: 0.2% (200 basis points)
```

### Voting on a Proposal
```clarity
;; Vote in favor of proposal #1
(contract-call? .ProtocolVote vote u1 true)

;; Vote against proposal #1
(contract-call? .ProtocolVote vote u1 false)
```

### Executing a Proposal
```clarity
;; Execute proposal #1 after voting period ends
(contract-call? .ProtocolVote execute-proposal u1)
```

### Querying Proposal Information
```clarity
;; Get proposal details
(contract-call? .ProtocolVote get-proposal u1)

;; Get proposal results
(contract-call? .ProtocolVote get-proposal-results u1)

;; Check if proposal can be executed
(contract-call? .ProtocolVote can-execute-proposal u1)
```

## Contract Functions Documentation

### Public Functions

#### `set-voting-power (user principal) (power uint)`
**Authorization**: Contract owner only  
**Purpose**: Set voting power for a user (simulates governance token balance)  
**Returns**: `(ok bool)` on success

#### `create-proposal (title string-utf8) (description string-utf8) (parameter-name string-ascii) (new-value uint)`
**Authorization**: Any user with voting power  
**Purpose**: Create a new governance proposal  
**Returns**: `(ok uint)` with proposal ID on success

#### `vote (proposal-id uint) (vote-for bool)`
**Authorization**: Any user with voting power  
**Purpose**: Cast a vote on an active proposal  
**Parameters**:
- `proposal-id`: ID of the proposal to vote on
- `vote-for`: `true` for yes, `false` for no
**Returns**: `(ok bool)` on success

#### `execute-proposal (proposal-id uint)`
**Authorization**: Any user  
**Purpose**: Execute a proposal that has passed all requirements  
**Returns**: `(ok bool)` on success

#### `cancel-proposal (proposal-id uint)`
**Authorization**: Proposal creator or contract owner  
**Purpose**: Cancel an active proposal  
**Returns**: `(ok bool)` on success

### Read-Only Functions

#### `get-proposal (proposal-id uint)`
**Purpose**: Retrieve complete proposal information  
**Returns**: `(optional proposal-data)`

#### `get-user-vote (proposal-id uint) (user principal)`
**Purpose**: Get a user's vote on a specific proposal  
**Returns**: `(optional vote-data)`

#### `get-voting-power (user principal)`
**Purpose**: Get a user's current voting power  
**Returns**: `uint`

#### `get-proposal-counter()`
**Purpose**: Get the total number of proposals created  
**Returns**: `uint`

#### `can-execute-proposal (proposal-id uint)`
**Purpose**: Check if a proposal meets execution requirements  
**Returns**: `bool`

#### `get-proposal-results (proposal-id uint)`
**Purpose**: Get detailed voting results for a proposal  
**Returns**: `(optional results-data)`

## Deployment Guide

### Local Development
1. Use Clarinet console for testing:
```bash
clarinet console
```

2. Deploy contract in console:
```clarity
(contract-call? 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM.ProtocolVote set-voting-power tx-sender u1000000)
```

### Testnet Deployment
1. Configure testnet in `settings/Testnet.toml`
2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

### Mainnet Deployment
1. Configure mainnet settings in `settings/Mainnet.toml`
2. Thoroughly test on testnet first
3. Deploy to mainnet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

## Security Considerations

### Access Control
- **Voting Power Management**: Only contract owner can set voting power (placeholder implementation)
- **Proposal Cancellation**: Restricted to proposal creators and contract owner
- **Double Voting Prevention**: Users cannot vote multiple times on the same proposal

### Validation Checks
- **Quorum Requirements**: Ensures minimum participation before execution
- **Majority Thresholds**: Requires majority support for proposal passage
- **Time Bounds**: Prevents voting after expiration and execution before completion
- **State Validation**: Comprehensive checks for proposal status and execution state

### Known Limitations
1. **Governance Token Integration**: Currently uses simulated voting power; requires integration with actual governance token
2. **Parameter Updates**: Execution marking only; actual parameter changes need implementation
3. **Centralized Voting Power**: Owner controls voting power assignment in current implementation

### Security Recommendations
- Integrate with a real governance token contract for voting power
- Implement actual parameter update mechanisms
- Add proposal deposit requirements to prevent spam
- Consider implementing delegation mechanisms
- Add time delays between proposal passage and execution
- Implement emergency pause functionality

## Testing

Run the test suite:
```bash
npm test
```

Run tests with coverage:
```bash
npm run test:report
```

Watch mode for development:
```bash
npm run test:watch
```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Add tests for new functionality
4. Ensure all tests pass
5. Submit a pull request

## License

[Add your license information here]

## Support

[Add support contact information or links here]