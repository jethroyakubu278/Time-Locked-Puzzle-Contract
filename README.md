# 🧩 Time-Locked Puzzle Contract

> 🔐 A Clarity smart contract that demonstrates hash-locked timelock challenges on the Stacks blockchain

## 🚀 Overview

The Time-Locked Puzzle Contract is an educational smart contract that combines cryptographic hash puzzles with time-based constraints. Players must solve hash-locked challenges within specific time windows to earn STX rewards! 

### ✨ Key Features

- 🕒 **Time-locked puzzles**: Challenges unlock after a specified block height
- 🔒 **Hash-locked solutions**: Solutions verified using SHA256 hashing
- 💰 **STX rewards**: Winners earn the puzzle creator's deposited STX
- ⏰ **Expiration mechanism**: Unclaimed puzzles can be reclaimed by creators
- 📊 **User statistics**: Track puzzle creation and solving history
- 🔍 **Puzzle discovery**: View active puzzles and their status

## 🎯 How It Works

1. **Create a Puzzle** 🎨
   - Choose a secret solution (preimage)
   - Generate its SHA256 hash
   - Deposit STX as reward
   - Set unlock time and expiry blocks

2. **Solve a Puzzle** 🧠
   - Wait for the unlock time
   - Find the preimage that matches the hash
   - Submit the solution before expiry
   - Claim the STX reward

3. **Reclaim Expired Puzzles** ♻️
   - Creators can reclaim rewards from expired, unsolved puzzles

## 🛠 Contract Functions

### Public Functions

#### `create-puzzle`
```clarity
(create-puzzle puzzle-hash timelock-blocks expiry-blocks)
```
Creates a new time-locked puzzle with the specified parameters.

**Parameters:**
- `puzzle-hash`: SHA256 hash of the solution (buff 32)
- `timelock-blocks`: Blocks to wait before puzzle becomes solvable
- `expiry-blocks`: Additional blocks before puzzle expires

#### `solve-puzzle`
```clarity
(solve-puzzle puzzle-id solution)
```
Attempts to solve a puzzle with the provided solution.

**Parameters:**
- `puzzle-id`: The unique identifier of the puzzle
- `solution`: The preimage that should hash to the puzzle's hash

#### `reclaim-puzzle`
```clarity
(reclaim-puzzle puzzle-id)
```
Allows puzzle creators to reclaim rewards from expired, unsolved puzzles.

### Read-Only Functions

#### `get-puzzle`
Returns complete puzzle data for a given puzzle ID.

#### `get-active-puzzles`
Returns a list of currently active (solvable) puzzle IDs.

#### `get-user-stats`
Returns puzzle statistics for a user (created, solved, rewards).

#### `get-puzzle-info`
Returns detailed information about a puzzle including timing status.

#### `verify-solution`
Tests if a solution matches a puzzle's hash without submitting it.

## 📋 Usage Examples

### Creating a Puzzle

```bash
# Generate a solution hash (example: "hello world")
# SHA256("hello world") = 0xb94d27b9934d3e08a52e52d7da7dabfac484efe37a5380ee9088f7ace2efcde9

clarinet console
```

```clarity
(contract-call? .time-locked-puzzle-contract create-puzzle 
  0xb94d27b9934d3e08a52e52d7da7dabfac484efe37a5380ee9088f7ace2efcde9
  u10    ; Unlock in 10 blocks
  u144   ; Expire after 144 more blocks (24 hours)
)
```

### Solving a Puzzle

```clarity
(contract-call? .time-locked-puzzle-contract solve-puzzle
  u1                    ; Puzzle ID
  "hello world"         ; Solution
)
```

### Checking Puzzle Status

```clarity
(contract-call? .time-locked-puzzle-contract get-puzzle-info u1)
```

## 🔧 Development Setup

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) CLI tool
- Node.js (for testing)

### Installation

```bash
# Clone the repository
git clone <your-repo-url>
cd time-locked-puzzle-contract

# Install dependencies
npm install

# Check contract syntax
clarinet check

# Run tests
clarinet test
```

### Testing

```bash
# Run all tests
npm test

# Run with coverage
npm run test:coverage

# Start local development
clarinet console
```

## 🎮 Game Mechanics

### Timing System
- **Creation**: Puzzle is created but not yet solvable
- **Timelock**: Puzzle becomes solvable after unlock height
- **Active**: Players can submit solutions
- **Expired**: No more solutions accepted, creator can reclaim

### Economic Model
- Minimum reward: 1 STX (configurable by contract owner)
- Winners receive the full reward amount
- Expired puzzles return rewards to creators
- Gas costs are paid by transaction senders

## 🔒 Security Considerations

- Solutions are stored on-chain after successful solving
- Hash verification prevents brute force attacks on-chain
- Time constraints prevent indefinite puzzle hoarding
- Only puzzle creators can reclaim expired rewards

## 📊 Error Codes

| Code | Description |
|------|-------------|
| u100 | Owner only operation |
| u101 | Puzzle not found |
| u102 | Puzzle already solved |
| u103 | Puzzle still locked |
| u104 | Incorrect solution |
| u105 | Insufficient reward |
| u106 | Unauthorized operation |
| u107 | Puzzle expired |
| u108 | Puzzle not yet expired |
| u109 | Invalid timelock parameters |

## 🎓 Learning Objectives

This contract teaches:
- Hash-locked payment channels
- Time-based smart contract logic
- Cryptographic puzzle solving
- Economic incentive design
- Stacks/Clarity development patterns

## 📄 License

MIT License - see LICENSE file for details

## 🤝 Contributing

Contributions welcome! Please read the contributing guidelines and submit pull requests for any improvements.

---

Built with ❤️ on Stacks blockchain using Clarity smart contracts
