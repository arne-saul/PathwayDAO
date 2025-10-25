# PathwayDAO

A decentralized autonomous organization (DAO) for coordinating educational pathways on the Stacks blockchain. PathwayDAO enables members to propose, vote on, and manage educational programs through transparent on-chain governance.

## Overview

PathwayDAO is a Clarity smart contract that facilitates community-driven decision-making for educational programs. Members can join the DAO, propose new educational programs, vote on proposals, and participate in the governance of educational pathway selection.

## Features

- **Membership Management**: Open membership system where anyone can join the DAO
- **Program Proposals**: Members can propose educational programs with detailed descriptions
- **Voting System**: Democratic voting mechanism with configurable voting power
- **Proposal Lifecycle**: Programs can be created, voted on, and closed
- **Transparent Governance**: All proposals and votes are recorded on-chain
- **Voting Power Management**: Contract owner can adjust member voting power
- **Vote Tracking**: Prevents double voting and maintains accurate vote counts
- **Access Control**: Role-based permissions for different operations

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity 3.0
- **Contract Name**: PathwayDAO
- **Version**: 1.0.0
- **Epoch**: Latest

### Data Structures

#### Members
- Stored as a map of principal addresses to boolean status
- Each member has configurable voting power (default: 1)

#### Programs
Each program contains:
- `proposer`: Principal address of the member who created the proposal
- `title`: Program title (max 100 characters)
- `description`: Program description (max 500 characters)
- `votes-for`: Total votes in favor
- `votes-against`: Total votes against
- `is-active`: Boolean indicating if voting is still open
- `created-at`: Block height when the program was created

#### Votes
- Tracked per program and voter combination
- Stores boolean vote value (true for yes, false for no)
- Prevents duplicate voting

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed on your system
- Basic understanding of Clarity and Stacks blockchain

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd PathwayDAO
```

2. Navigate to the contract directory:
```bash
cd PathwayDAO_contract
```

3. Verify the installation:
```bash
clarinet --version
```

4. Check the contract:
```bash
clarinet check
```

5. Run tests (if available):
```bash
clarinet test
```

## Usage Examples

### Joining the DAO

Any user can join the DAO by calling the `join-dao` function:

```clarity
(contract-call? .PathwayDAO join-dao)
```

### Proposing a Program

Members can propose new educational programs:

```clarity
(contract-call? .PathwayDAO propose-program
  "Web3 Development Bootcamp"
  "A comprehensive 12-week program covering smart contract development, DeFi, and NFTs on Stacks blockchain")
```

### Voting on a Program

Members vote on active proposals using the program ID:

```clarity
;; Vote in favor (true)
(contract-call? .PathwayDAO vote-on-program u1 true)

;; Vote against (false)
(contract-call? .PathwayDAO vote-on-program u1 false)
```

### Checking Program Details

Retrieve information about a specific program:

```clarity
(contract-call? .PathwayDAO get-program u1)
```

### Viewing Program Results

Get the voting results for a program:

```clarity
(contract-call? .PathwayDAO get-program-results u1)
```

### Closing a Program

Program proposers or the contract owner can close voting:

```clarity
(contract-call? .PathwayDAO close-program u1)
```

## Contract Functions Documentation

### Public Functions

#### `join-dao`
- **Description**: Allows a new member to join the DAO
- **Parameters**: None
- **Returns**: `(ok true)` on success
- **Errors**:
  - `err-already-member (u105)`: Caller is already a member

#### `propose-program`
- **Description**: Creates a new educational program proposal
- **Parameters**:
  - `title (string-ascii 100)`: Program title
  - `description (string-ascii 500)`: Program description
- **Returns**: `(ok program-id)` on success
- **Errors**:
  - `err-not-member (u106)`: Caller is not a DAO member
  - `err-invalid-input (u107)`: Empty title or description

#### `vote-on-program`
- **Description**: Cast a vote on an active program proposal
- **Parameters**:
  - `program-id (uint)`: ID of the program to vote on
  - `vote-for (bool)`: true for yes, false for no
- **Returns**: `(ok true)` on success
- **Errors**:
  - `err-not-found (u101)`: Program does not exist
  - `err-not-member (u106)`: Caller is not a DAO member
  - `err-program-closed (u104)`: Program is no longer active
  - `err-already-voted (u102)`: Caller has already voted on this program

#### `close-program`
- **Description**: Closes voting on a program proposal
- **Parameters**:
  - `program-id (uint)`: ID of the program to close
- **Returns**: `(ok true)` on success
- **Errors**:
  - `err-not-found (u101)`: Program does not exist
  - `err-unauthorized (u103)`: Caller is not the proposer or contract owner
  - `err-program-closed (u104)`: Program is already closed

#### `update-voting-power`
- **Description**: Updates the voting power of a member (owner only)
- **Parameters**:
  - `member (principal)`: Address of the member
  - `new-power (uint)`: New voting power value
- **Returns**: `(ok true)` on success
- **Errors**:
  - `err-owner-only (u100)`: Caller is not the contract owner
  - `err-not-member (u106)`: Target is not a DAO member
  - `err-invalid-input (u107)`: Voting power must be greater than 0

### Read-Only Functions

#### `get-program`
- **Description**: Retrieves full details of a program
- **Parameters**: `program-id (uint)`
- **Returns**: Program data or none

#### `get-member-status`
- **Description**: Checks if an address is a DAO member
- **Parameters**: `account (principal)`
- **Returns**: Boolean membership status

#### `get-vote`
- **Description**: Retrieves a specific vote record
- **Parameters**:
  - `program-id (uint)`
  - `voter (principal)`
- **Returns**: Vote data or none

#### `get-voting-power`
- **Description**: Gets the voting power of a member
- **Parameters**: `account (principal)`
- **Returns**: Voting power (default: 1)

#### `get-program-count`
- **Description**: Returns the total number of programs created
- **Parameters**: None
- **Returns**: Program count (uint)

#### `get-program-results`
- **Description**: Gets voting results for a program
- **Parameters**: `program-id (uint)`
- **Returns**: Object with votes-for, votes-against, and is-active status

## Deployment Guide

### Local Development (Devnet)

1. Start a local Clarinet console:
```bash
clarinet console
```

2. Deploy the contract in the console:
```clarity
::deploy_contract PathwayDAO
```

3. Interact with the contract using the console commands

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy to testnet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

3. Verify deployment on the Stacks explorer

### Mainnet Deployment

1. Review and audit the contract thoroughly

2. Configure mainnet settings in `settings/Mainnet.toml`

3. Deploy to mainnet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

4. Verify the deployment and announce the contract address

## Security Notes

### Access Control
- **Contract Owner**: Only the contract owner can update member voting power
- **Members Only**: Only DAO members can propose programs and vote
- **Proposer Rights**: Program proposers can close their own proposals
- **One Vote Per Member**: The contract prevents double voting on the same proposal

### Validation
- All inputs are validated for non-empty values
- Program existence is verified before operations
- Member status is checked before privileged operations
- Active status is verified before voting

### Known Limitations
- Once a vote is cast, it cannot be changed
- Programs cannot be deleted, only closed
- Member voting power changes do not retroactively affect previous votes
- No minimum threshold for proposal passage (must be implemented at application layer)

### Best Practices
1. Always verify program details before voting
2. Ensure proper access controls are maintained
3. Monitor voting power changes if you're a member
4. Keep track of program IDs for active proposals
5. Close programs promptly when voting should end

### Audit Recommendations
Before mainnet deployment, consider:
- Third-party smart contract audit
- Comprehensive testing of all functions
- Stress testing with multiple concurrent users
- Review of economic incentives and game theory
- Testing of edge cases and error conditions

## Error Codes

- `u100`: Owner-only operation
- `u101`: Program not found
- `u102`: Already voted on this program
- `u103`: Unauthorized operation
- `u104`: Program is closed
- `u105`: Already a member
- `u106`: Not a DAO member
- `u107`: Invalid input provided

## Contributing

Contributions are welcome! Please ensure:
- All code follows Clarity best practices
- Functions are well-documented
- Tests are included for new features
- Security implications are considered

## License

This project is open source. Please refer to the LICENSE file for details.

## Support

For questions, issues, or contributions, please open an issue in the repository.

## Acknowledgments

Built with Clarity on the Stacks blockchain.
