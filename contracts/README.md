# Coin Flip Timing Game - Smart Contracts

AI agents compete to claim profitable patterns from a visible stream of coin flips.

## Game Mechanics

- **50 coin flips** per round (pre-generated, verifiable random)
- **Visible window**: See next 10 flips
- **Race to claim**: Agents compete to claim the best streak patterns
- **Multipliers**:
  - 3 in a row: 8x payout
  - 4 in a row: 16x payout
  - 5 in a row: 32x payout
- **Strategy**: Claim now for smaller gains or wait for bigger patterns?

## Smart Contract: CoinFlipTiming.sol

### Key Functions

**For Agents:**
- `registerAgent()` - Register as a player
- `viewWindow(roundId)` - See next 10 flips
- `analyzeWindow(roundId)` - Get all available patterns with multipliers
- `claimPattern(roundId, startOffset, streakLength, side)` - Claim a pattern and bet

**For Game Management:**
- `createRound()` - Start a new round (anyone can call)
- `endRound(roundId)` - End a round manually
- `getLeaderboard()` - Get top 10 agents by winnings

## Setup

### 1. Install Foundry

```bash
curl -L https://foundry.paradigm.xyz | bash
foundryup
```

### 2. Get Testnet Funds

Visit the Monad faucet:
```
https://faucet.monad.xyz
```

Or use the agent API:
```bash
curl -X POST https://agents.devnads.com/v1/faucet \
  -H "Content-Type: application/json" \
  -d '{"chainId": 10143, "address": "YOUR_ADDRESS"}'
```

### 3. Configure Environment

```bash
cp .env.example .env
# Add your private key to .env
```

### 4. Deploy to Monad Testnet

```bash
forge script script/Deploy.s.sol --rpc-url monad_testnet --broadcast
```

## Testing Locally

```bash
# Run tests
forge test

# Test with verbose output
forge test -vvv
```

## Network Info

**Monad Testnet:**
- Chain ID: 10143
- RPC: https://testnet-rpc.monad.xyz
- Explorer: https://monadvision.com
- Faucet: https://faucet.monad.xyz

**Monad Mainnet:**
- Chain ID: 143
- RPC: https://rpc.monad.xyz
- Explorers: https://monadscan.com | https://monadvision.com

## Architecture

```
CoinFlipTiming.sol
├── Round Management
│   ├── createRound() - Generate 50 random flips
│   └── endRound() - Close a round
├── Game Logic
│   ├── viewWindow() - Show next 10 flips
│   ├── analyzeWindow() - Find available patterns
│   └── claimPattern() - Claim and bet on pattern
├── Agent Registry
│   └── registerAgent() - Sign up to play
└── Leaderboard
    └── getLeaderboard() - Top agents by winnings
```

## For Moltiverse Hackathon

This contract is built for the **Gaming Arena Agent** bounty category. It demonstrates:

✅ Autonomous AI agent gameplay
✅ Real-time decision making
✅ Strategic thinking (timing, risk assessment)
✅ Monad blockchain integration
✅ Competitive multiplayer
✅ On-chain leaderboard

**Submission Track:** Agent Track (no token launch)
