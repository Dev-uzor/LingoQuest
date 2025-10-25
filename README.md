# LingoQuest Smart Contract

A decentralized language learning game built on the Stacks blockchain using Clarity smart contracts. Players solve language puzzles and translation challenges to earn tokens and points.

## Overview

LingoQuest gamifies language learning by allowing players to:
- Solve language puzzles and translation challenges
- Earn tokens based on puzzle difficulty
- Track their progress and compete with others
- Build their language skills while earning rewards

## Features

### Core Functionality
- **Puzzle Creation**: Contract owner can add language puzzles with varying difficulty levels
- **Answer Verification**: Secure answer checking using SHA256 hashing
- **Reward System**: Automatic token distribution based on difficulty
- **Player Tracking**: Comprehensive statistics for each player
- **Duplicate Prevention**: Players cannot solve the same puzzle twice

### Reward Structure
- **Tokens**: 100 × difficulty level per puzzle
- **Points**: 10 × difficulty level per puzzle
- Example: A difficulty 3 puzzle rewards 300 tokens and 30 points

## Smart Contract Functions

### Public Functions

#### `create-puzzle`
```clarity
(create-puzzle (question (string-ascii 200)) (answer (string-ascii 100)) (difficulty uint))
```
Creates a new language puzzle. Only callable by contract owner.

**Parameters:**
- `question`: The puzzle question (max 200 characters)
- `answer`: The correct answer (max 100 characters)
- `difficulty`: Difficulty level (1-10 recommended)

**Returns:** Puzzle ID on success

**Example:**
```clarity
(contract-call? .lingoquest create-puzzle "Translate 'Hello' to Spanish" "Hola" u1)
```

#### `submit-answer`
```clarity
(submit-answer (puzzle-id uint) (answer (string-ascii 100)))
```
Submit an answer to solve a puzzle.

**Parameters:**
- `puzzle-id`: The ID of the puzzle to solve
- `answer`: Your answer to the puzzle

**Returns:** Points and tokens earned on success

**Example:**
```clarity
(contract-call? .lingoquest submit-answer u1 "Hola")
```

#### `deactivate-puzzle`
```clarity
(deactivate-puzzle (puzzle-id uint))
```
Deactivate a puzzle. Only callable by contract owner.

**Parameters:**
- `puzzle-id`: The ID of the puzzle to deactivate

### Read-Only Functions

#### `get-puzzle`
```clarity
(get-puzzle (puzzle-id uint))
```
Retrieve puzzle details (question, difficulty, reward, status).

#### `get-player-score`
```clarity
(get-player-score (player principal))
```
Get a player's complete statistics.

**Returns:**
- `total-points`: Total points earned
- `puzzles-solved`: Number of puzzles completed
- `tokens-earned`: Total tokens earned

#### `has-solved-puzzle`
```clarity
(has-solved-puzzle (player principal) (puzzle-id uint))
```
Check if a player has solved a specific puzzle.

#### `get-puzzle-count`
```clarity
(get-puzzle-count)
```
Get the total number of puzzles created.

#### `get-leaderboard-stats`
```clarity
(get-leaderboard-stats (player principal))
```
Get formatted leaderboard statistics for a player.

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | `err-owner-only` | Action requires contract owner |
| u101 | `err-puzzle-not-found` | Puzzle doesn't exist or is inactive |
| u102 | `err-already-solved` | Player already solved this puzzle |
| u103 | `err-incorrect-answer` | Submitted answer is incorrect |
| u104 | `err-insufficient-balance` | Not enough tokens (reserved for future use) |

## Deployment

### Prerequisites
- Stacks blockchain node or access to testnet/mainnet
- Clarinet for local testing
- STX tokens for deployment

### Steps

1. **Clone and setup:**
```bash
clarinet new lingoquest-project
cd lingoquest-project
```

2. **Add the contract:**
Save the LingoQuest contract to `contracts/lingoquest.clar`

3. **Test locally:**
```bash
clarinet test
clarinet console
```

4. **Deploy to testnet:**
```bash
clarinet deploy --testnet
```

5. **Deploy to mainnet:**
```bash
clarinet deploy --mainnet
```

## Usage Examples

### For Contract Owner

**Create a beginner puzzle:**
```clarity
(contract-call? .lingoquest create-puzzle 
  "What is 'goodbye' in French?" 
  "au revoir" 
  u1)
```

**Create an advanced puzzle:**
```clarity
(contract-call? .lingoquest create-puzzle 
  "Translate: 'The quick brown fox jumps over the lazy dog' to Spanish" 
  "El rapido zorro marron salta sobre el perro perezoso" 
  u5)
```

**Deactivate a puzzle:**
```clarity
(contract-call? .lingoquest deactivate-puzzle u1)
```

### For Players

**View a puzzle:**
```clarity
(contract-call? .lingoquest get-puzzle u1)
```

**Submit an answer:**
```clarity
(contract-call? .lingoquest submit-answer u1 "au revoir")
```

**Check your score:**
```clarity
(contract-call? .lingoquest get-player-score tx-sender)
```

**Check if you've solved a puzzle:**
```clarity
(contract-call? .lingoquest has-solved-puzzle tx-sender u1)
```

## Security Considerations

### Answer Security
- Answers are stored as SHA256 hashes, preventing direct access to correct answers
- Players cannot reverse-engineer answers from the blockchain

### Access Control
- Only the contract owner can create or deactivate puzzles
- All ownership checks use the `tx-sender` principal

### Duplicate Prevention
- The contract tracks which puzzles each player has solved
- Players cannot earn rewards multiple times for the same puzzle

## Future Enhancements

Potential improvements for future versions:

1. **Token Integration**: Connect with an actual fungible token (SIP-010)
2. **NFT Badges**: Award NFT achievements for milestones
3. **Time-Limited Challenges**: Add expiring puzzles for extra rewards
4. **Multiplayer Competitions**: Head-to-head translation battles
5. **Difficulty Adjustment**: Dynamic difficulty based on player performance
6. **Hint System**: Allow players to spend tokens for hints
7. **Community Puzzles**: Let players submit puzzles for approval
8. **Streak Bonuses**: Extra rewards for consecutive daily play

## Contributing

Contributions are welcome! Please ensure:
- Code follows Clarity best practices
- All functions include proper error handling
- New features include documentation
- Test coverage for new functionality

## License

This smart contract is open source and available for educational purposes.

## Support

For issues, questions, or suggestions:
- Open an issue on the repository

## Acknowledgments

Built with Clarity on the Stacks blockchain, bringing language learning to Web3.

---

**Happy Learning! 🌍📚✨**