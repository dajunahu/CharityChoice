# CharityChoice

CharityChoice is a decentralized voting system smart contract built on the Stacks blockchain that enables transparent and democratic allocation of charitable donations through community voting.

## Overview

CharityChoice allows communities to collectively decide how charitable funds should be distributed among different charitable organizations. Users can vote for their preferred charities, and the contract owner can allocate donations based on the voting results.

## Features

- **Democratic Voting**: Community members can cast votes for their preferred charities
- **Transparent Allocation**: Track donation allocation based on voting results
- **One Vote Per User**: Ensures fair voting by preventing multiple votes from the same user
- **Owner-Controlled Management**: Contract owner can add charities, end voting, and allocate funds
- **Real-time Tracking**: View voting statistics and charity information in real-time
- **Voting Period Management**: Clear start and end periods for voting sessions

## Technical Specifications

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity 2
- **Epoch**: 2.5
- **Testing Framework**: Vitest with Clarinet SDK
- **Development Environment**: Clarinet

## Installation

### Prerequisites

- [Clarinet](https://docs.hiro.so/clarinet/) - Stacks smart contract development framework
- [Node.js](https://nodejs.org/) (for testing)
- [Git](https://git-scm.com/)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd CharityChoice
```

2. Navigate to the contract directory:
```bash
cd CharityChoice_contract
```

3. Install dependencies:
```bash
npm install
```

4. Check contract syntax:
```bash
clarinet check
```

## Usage Examples

### Adding a Charity (Owner Only)

```clarity
(contract-call? .CharityChoice add-charity u1 "Red Cross" "International humanitarian organization providing emergency assistance")
```

### Voting for a Charity

```clarity
(contract-call? .CharityChoice vote-for-charity u1)
```

### Getting Charity Information

```clarity
(contract-call? .CharityChoice get-charity-info u1)
```

### Checking Voting Status

```clarity
(contract-call? .CharityChoice is-voting-active)
```

### Getting Voting Summary

```clarity
(contract-call? .CharityChoice get-voting-summary)
```

## Contract Functions

### Public Functions

#### `add-charity`
**Description**: Adds a new charity to the voting system (owner only)
**Parameters**:
- `charity-id` (uint): Unique identifier for the charity
- `name` (string-ascii 50): Charity name
- `description` (string-ascii 200): Charity description
**Returns**: `(response bool uint)`

#### `vote-for-charity`
**Description**: Allows a user to vote for a specific charity
**Parameters**:
- `charity-id` (uint): ID of the charity to vote for
**Returns**: `(response bool uint)`
**Constraints**:
- Voting must be active
- User can only vote once
- Charity must exist

#### `end-voting`
**Description**: Ends the voting period (owner only)
**Returns**: `(response bool uint)`

#### `allocate-donations`
**Description**: Allocates donation amounts to charities based on voting results (owner only)
**Parameters**:
- `charity-id` (uint): ID of the charity receiving allocation
- `amount` (uint): Amount to allocate
**Returns**: `(response bool uint)`
**Constraints**:
- Voting must be ended
- Charity must exist

### Read-Only Functions

#### `get-charity-info`
**Description**: Retrieves information about a specific charity
**Parameters**:
- `charity-id` (uint): ID of the charity
**Returns**: `(optional { name: string-ascii, description: string-ascii, vote-count: uint, total-allocated: uint })`

#### `get-user-vote`
**Description**: Gets the vote cast by a specific user
**Parameters**:
- `voter` (principal): Address of the voter
**Returns**: `(optional { charity-id: uint, block-height: uint })`

#### `is-voting-active`
**Description**: Checks if voting is currently active
**Returns**: `bool`

#### `get-total-votes`
**Description**: Gets the total number of votes cast
**Returns**: `uint`

#### `get-voting-summary`
**Description**: Provides a summary of the voting session
**Returns**: `{ total-votes: uint, voting-active: bool, voting-end-block: uint }`

#### `charity-exists?`
**Description**: Checks if a charity with the given ID exists
**Parameters**:
- `charity-id` (uint): ID to check
**Returns**: `bool`

## Data Structures

### Charities Map
```clarity
{
  name: (string-ascii 50),
  description: (string-ascii 200),
  vote-count: uint,
  total-allocated: uint
}
```

### User Votes Map
```clarity
{
  charity-id: uint,
  block-height: uint
}
```

## Error Codes

- `u100`: ERR-OWNER-ONLY - Function can only be called by contract owner
- `u101`: ERR-NOT-FOUND - Requested resource not found
- `u102`: ERR-ALREADY-VOTED - User has already cast a vote
- `u103`: ERR-VOTING-ENDED - Voting period has ended
- `u104`: ERR-VOTING-NOT-ENDED - Voting period has not ended yet
- `u105`: ERR-INVALID-CHARITY - Charity does not exist
- `u106`: ERR-INSUFFICIENT-FUNDS - Insufficient funds for operation

## Testing

Run the test suite:

```bash
npm test
```

Run tests with coverage and cost analysis:

```bash
npm run test:report
```

Watch mode for continuous testing:

```bash
npm run test:watch
```

## Deployment Guide

### Local Development (Devnet)

1. Start the Clarinet console:
```bash
clarinet console
```

2. Deploy the contract:
```clarity
::deploy_contracts
```

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deployments apply --devnet
```

### Mainnet Deployment

1. Configure your mainnet settings in `settings/Mainnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deployments apply --mainnet
```

## Security Considerations

### Access Control
- Only the contract owner can add charities, end voting, and allocate donations
- Users can only vote once per voting session
- Voting can only occur during active voting periods

### Data Integrity
- All votes are recorded with block height for auditability
- Charity information is immutable once voting begins
- Allocation amounts are tracked and cannot be modified once set

### Best Practices
- Always verify charity existence before voting
- Monitor voting periods to ensure timely participation
- Contract owner should end voting before allocating donations
- Regular auditing of allocation records is recommended

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Ensure all tests pass
6. Submit a pull request

## License

This project is licensed under the ISC License.

## Support

For questions, issues, or contributions, please open an issue in the project repository.