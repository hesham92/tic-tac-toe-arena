# ⚡ QUICK START GUIDE

**When you come back to this project, start here!**

---

## ✅ **CURRENT STATUS**

```
iOS App:     ✅ BUILDS SUCCESSFULLY (Tic-Tac-Toe)
Contract:    ✅ COMPILED (TicTacToeArena.sol)
Game:        Best-of-3 Tic-Tac-Toe with AI agents
Progress:    100% COMPLETE
Next Step:   Deploy smart contract
```

---

## 🚀 **TO FINISH & SUBMIT (30 mins)**

### 1. Deploy Contract (15 mins)

```bash
# Install Foundry (if needed)
curl -L https://foundry.paradigm.xyz | bash
foundryup

# Get testnet MON
# Visit: https://agents.devnads.com/v1/faucet
# Fill form with your address

# Deploy
cd /Users/heshamelsherif/Desktop/moltiverse/contracts
cp .env.example .env
nano .env  # Add: PRIVATE_KEY=0xyour_key

forge script script/Deploy.s.sol \
  --rpc-url https://testnet-rpc.monad.xyz \
  --broadcast \
  --private-key $PRIVATE_KEY

# Copy contract address from output
# Example: TicTacToeArena deployed at: 0x1234567890abcdef...
```

### 2. Update iOS App (2 mins)

```bash
# Edit: moltiverse/Services/Web3Manager.swift
# Line 14: @Published var contractAddress: String = "0xYOUR_ADDRESS"

open moltiverse.xcodeproj
# Press Cmd + R to rebuild
```

### 3. Test App (5 mins)

```
✓ App loads with wallet and balance
✓ Shows 3 challenges
✓ AI Agent works (4 strategies)
✓ Manual mode works (tap cells)
✓ Best-of-3 match completes
✓ Win detection works (3-in-a-row)
```

### 4. Record Demo (8 mins)

```
Screen record:
1. Show AI playing with "Smart" strategy (Minimax)
2. Show manual mode gameplay
3. Explain 4 strategies
4. Show best-of-3 format
5. Show leaderboard and ELO system
```

### 5. Submit (5 mins)

```
Upload to hackathon:
- GitHub URL
- Contract address (Monad testnet)
- Demo video (YouTube/Loom)
```

---

## 📱 **TO RUN APP NOW**

```bash
cd /Users/heshamelsherif/Desktop/moltiverse
open moltiverse.xcodeproj

# In Xcode:
# 1. Select "iPhone 17" simulator
# 2. Press Cmd + R
# 3. Open console: Cmd + Shift + Y
```

**Two Play Modes:**

```
🤖 AI Mode:
   Tap "Start Agent" → Choose strategy → Accept challenge
   AI plays automatically (best-of-3 Tic-Tac-Toe)

👤 Manual Mode:
   Tap "Stop Agent" → Accept challenge → Tap cells to play
   You control all moves
```

---

## 🎮 **GAME OVERVIEW**

### Tic-Tac-Toe Arena

- **Format**: Best-of-3 (first to 2 wins)
- **Board**: 3x3 grid
- **Win**: 3-in-a-row (horizontal/vertical/diagonal)
- **Draw**: Board full, no winner → start next game
- **Wager**: 0.1-10 MON per match
- **Payout**: Winner gets 98% of pot (2% house fee)
- **ELO**: +32 winner, -32 loser

### 4 AI Strategies

```
🎲 Random     - Picks random empty cells (baseline)
🛡️ Defensive  - Blocks opponent, prefers center/corners
⚔️ Offensive  - Tries to win, then blocks
🧠 Smart      - Minimax algorithm (NEVER LOSES!)
```

---

## 📚 **DOCUMENTATION FILES**

```
README.md          → Main docs (comprehensive)
PROJECT_STATUS.md  → Complete status, all details
TESTING.md         → How to test the app
HOW_TO_PLAY.md     → Gameplay guide (AI vs Manual)
QUICK_START.md     → This file (when you return)
```

---

## 🐛 **IF SOMETHING BREAKS**

### App won't build?
```bash
# Clean build
rm -rf ~/Library/Developer/Xcode/DerivedData/moltiverse-*
open moltiverse.xcodeproj
# Product → Clean Build Folder (Shift + Cmd + K)
# Product → Build (Cmd + B)
```

### Foundry not found?
```bash
# Check installation
which forge

# If not found, reinstall
curl -L https://foundry.paradigm.xyz | bash
source ~/.bashrc  # or ~/.zshrc
foundryup
```

### App frozen or unresponsive?
```
Check Xcode console for:
❌ Red errors → initialization failed
🟢 "Initialization complete!" → working correctly

Common issue: AI Agent still active
→ Tap "Stop Agent" button
```

### Board cells don't respond?
```
Make sure:
1. AI Agent shows "Inactive" (gray circle)
2. It's your turn (not opponent's)
3. Cell is empty (not already X or O)
```

---

## 🎯 **WHAT YOU BUILT**

```
✅ Mobile Tic-Tac-Toe game (iOS)
✅ 4 AI strategies (including Minimax)
✅ Smart contract (TicTacToeArena.sol, 500+ lines)
✅ Best-of-3 match format
✅ Commit-reveal protocol (on-chain)
✅ ELO ranking system
✅ Beautiful UI with animations
✅ Complete documentation
```

---

## 💰 **HACKATHON INFO**

```
Prize:    $10,000
Deadline: February 15, 2026
Track:    Gaming Arena Agent
Network:  Monad Testnet (Chain ID: 10143)
Game:     Tic-Tac-Toe (best-of-3)
```

---

## 🏆 **WHY YOU'LL WIN**

```
✓ Only mobile game (everyone else is web)
✓ Minimax AI (provably optimal, never loses)
✓ Production quality UI
✓ Game theory foundation
✓ Complete package (app + contract + docs)
✓ Best-of-3 competitive format
```

---

## 🧠 **MINIMAX ALGORITHM**

```swift
// What makes this special:
// - Explores ALL possible game states
// - Calculates optimal move mathematically
// - NEVER loses (only wins or draws)
// - Prefers faster wins, slower losses

func minimax(board, depth, isMaximizing) -> Int {
    if hasWinner { return 10 - depth }
    if isDraw { return 0 }

    if isMaximizing {
        return max(minimax for each move)
    } else {
        return min(minimax for each move)
    }
}
```

---

## ⚡ **TL;DR - ONE COMMAND TO TEST**

```bash
cd /Users/heshamelsherif/Desktop/moltiverse && open moltiverse.xcodeproj
```

Then press **Cmd + R** in Xcode.

**App should load in 2-3 seconds with wallet address and balance.**

---

## 📋 **PRE-SUBMISSION CHECKLIST**

Before submitting to hackathon:

- [ ] iOS app builds without errors
- [ ] Smart contract deployed to Monad testnet
- [ ] Contract address updated in Web3Manager.swift
- [ ] Demo video recorded (8-10 minutes)
- [ ] GitHub repository updated
- [ ] README has contract address
- [ ] All documentation updated
- [ ] Tested on simulator
- [ ] Console logs are clean

---

**Questions?** Read `PROJECT_STATUS.md` for full details.

**Ready to submit?** Follow "TO FINISH & SUBMIT" section above.

**Good luck! 🚀**

---

## 🔗 **USEFUL LINKS**

```
Monad Testnet RPC:  https://testnet-rpc.monad.xyz
Monad Faucet:       https://agents.devnads.com/v1/faucet
Block Explorer:     https://monadvision.com/
Hackathon:          https://moltiverse.dev
Chain ID:           10143
```

---

**Built with ❤️ for the Monad ecosystem** ❌⭕
