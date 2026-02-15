# 🎬 TIC-TAC-TOE ARENA - DEMO INSTRUCTIONS

## ✅ YOU'RE READY! Everything is set up and deployed.

**Contract Address:** `0x6c047837D2F9C005672ec93268d99C402B5858f9`
**Network:** Monad Testnet (Chain ID: 10143)
**Deadline:** February 15, 2026 (Tomorrow!)

---

## 🎥 OPTION 1: Automated Demo (Recommended - 8 minutes)

This will run all UI tests that demonstrate every hackathon feature automatically.

### Quick Start:
```bash
cd /Users/heshamelsherif/Desktop/moltiverse
./run_demo.sh
```

### What You'll See (8 minute automated demo):
1. **App Launch** - Main screen, wallet, balance, stats
2. **AI Strategies** - All 4 strategies explained (🎲 Random, 🛡️ Defensive, ⚔️ Offensive, 🧠 Smart)
3. **Smart Strategy** - Selecting the Minimax AI
4. **Challenge** - Accepting a challenge from the list
5. **Game 1** - Full AI autonomous gameplay (Best-of-3)
6. **Game 2** - Second game of the match
7. **Game 3** - If needed to win match
8. **Manual Mode** - Stopping AI and playing manually
9. **Manual Game** - Human vs AI gameplay
10. **Leaderboard** - ELO rankings and stats
11. **Match History** - Past games with results
12. **All Strategies** - Cycling through all 4 AI types
13. **Create Challenge** - Creating a new challenge
14. **Final Overview** - Summary of all features

### To Record Video:
```bash
# 1. Open the iPhone 17 simulator
open -a Simulator
# (File > Open Simulator > iPhone 17)

# 2. Start screen recording
# Cmd + R or File > Record Screen

# 3. Run the demo in a NEW terminal window
cd /Users/heshamelsherif/Desktop/moltiverse
./run_demo.sh

# 4. Watch the magic happen for 8 minutes

# 5. Stop recording (click red button in menu bar)
# Video saves to Desktop automatically
```

---

## 🎮 OPTION 2: Manual Demo (If you want to play yourself)

### Quick Start:
```bash
cd /Users/heshamelsherif/Desktop/moltiverse
open moltiverse.xcodeproj
# Press Cmd+R in Xcode to run
```

### What to Show (10-15 minutes):

1. **Main Screen** (1 min)
   - Point out wallet address
   - Show MON balance
   - Explain Win Rate, P/L, ELO stats
   - Show 3 open challenges

2. **AI Agent Demo** (3 min)
   - Tap "Start Agent" button
   - Show all 4 strategies:
     - 🎲 **Random** - Unpredictable moves
     - 🛡️ **Defensive** - Blocks opponent
     - ⚔️ **Offensive** - Aggressive play
     - 🧠 **Smart** - Minimax (never loses!)
   - Select Smart strategy

3. **Play a Match** (5 min)
   - Accept first challenge (0.01 MON wager)
   - Let AI play autonomously
   - Show Best-of-3 format:
     - Game 1 result
     - Game 2 result
     - Game 3 if needed
   - Show match results and ELO change

4. **Manual Mode** (2 min)
   - Stop AI agent
   - Accept another challenge
   - Play manually by tapping cells
   - Show AI responds to your moves

5. **Leaderboard** (1 min)
   - Scroll to leaderboard section
   - Show ELO rankings
   - Explain K-factor = 32

6. **Match History** (1 min)
   - Scroll to history section
   - Show past matches
   - Point out wins/losses/wagers

7. **Create Challenge** (1 min)
   - Tap "+ Create New Challenge"
   - Set wager amount
   - Submit to blockchain

---

## 📋 HACKATHON SUBMISSION CHECKLIST

Before submitting, make sure you have:

- ✅ **Video Demo** (recorded using either option above)
- ✅ **GitHub Repo** (current code is ready)
- ✅ **README.md** (complete with setup instructions)
- ✅ **Smart Contract Address:** `0x6c047837D2F9C005672ec93268d99C402B5858f9`
- ✅ **Live on Testnet** (deployed and working)

---

## 🏆 WHAT MAKES YOUR PROJECT SPECIAL

1. **Only Mobile Entry** - iOS native app (SwiftUI)
2. **Minimax AI** - Provably optimal, never loses
3. **Production Quality** - Polished UI, smooth animations
4. **Smart Contract** - Deployed on Monad Testnet
5. **Best-of-3 Format** - Competitive tournament structure
6. **Commit-Reveal** - Prevents cheating/front-running
7. **ELO System** - Professional ranking system
8. **Complete Docs** - README, guides, testing docs

---

## 🚀 SUBMISSION INFO

**Prize:** $10,000
**Deadline:** February 15, 2026
**Track:** Gaming Arena Agent
**Website:** https://moltiverse.dev

**Your Details:**
- Contract: `0x6c047837D2F9C005672ec93268d99C402B5858f9`
- Network: Monad Testnet
- Game: Tic-Tac-Toe Arena (Best-of-3)
- Platform: iOS (SwiftUI)

---

## ⚠️ TROUBLESHOOTING

**If simulator doesn't launch:**
```bash
xcrun simctl list devices | grep "iPhone 17"
# If not found, use any available iPhone simulator
```

**If build fails:**
```bash
cd /Users/heshamelsherif/Desktop/moltiverse
xcodebuild clean -project moltiverse.xcodeproj -scheme moltiverse
xcodebuild build -project moltiverse.xcodeproj -scheme moltiverse
```

**If tests fail:**
- Make sure iPhone 17 simulator is available
- Try running from Xcode instead (Cmd+U for tests)
- Check Xcode > Preferences > Locations > Command Line Tools is set

---

## ✨ GOOD LUCK! YOU'VE GOT THIS! 🏆

Your project is **production-ready** and **fully functional**.
Just record the demo and submit before the deadline!

**Need help?** Check these files:
- `README.md` - Full project documentation
- `HOW_TO_PLAY.md` - Game rules and strategies
- `PROJECT_STATUS.md` - Current status and features
- `TESTING.md` - Testing guide
