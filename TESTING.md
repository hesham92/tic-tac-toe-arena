# Tic-Tac-Toe Arena - Testing Guide

## ✅ Current Status

The iOS app is **fully functional** with:
- 3x3 Tic-Tac-Toe gameplay
- Best-of-3 match format
- 4 AI strategies (including Minimax)
- Challenge system
- Leaderboard and match history

---

## 🎯 How to Test

### 1. Open the App in Xcode

```bash
cd /Users/heshamelsherif/Desktop/moltiverse
open moltiverse.xcodeproj
```

### 2. Select Simulator

- In Xcode, select a simulator: **iPhone 17** or **iPhone 17 Pro**
- Press **Cmd + R** to build and run

### 3. Watch Console Output

You should see these logs in Xcode console (Cmd + Shift + Y):

```
🚀 [GameViewModel] Starting initialization...
🔌 [GameViewModel] Connecting wallet...
📝 [GameViewModel] Registering agent...
✅ [GameViewModel] Connected! Loading data...
🔄 [GameViewModel] Refreshing game data...
📊 [GameViewModel] Got agent stats
🏆 [GameViewModel] Got leaderboard
📜 [GameViewModel] Got match history
🎯 [GameViewModel] Got challenges
✅ [GameViewModel] Initialization complete!
```

### 4. Check UI Elements

After initialization (~2-3 seconds), you should see:

**Header:**
- "Tic-Tac-Toe Arena" title
- Your wallet address (0x...)
- Balance (10.000 MON)
- ELO rating (1350)
- Small gray circle (AI inactive) or green dot (AI active)

**Stats Card:**
- Win Rate: 62.5%
- P/L: +1.700 MON
- ELO: 1350
- "Leaderboard" button

**Challenges Section:**
- "Create Challenge" button (0.1 MON default)
- 3 simulated challenges with "Accept" buttons

**AI Agent Section:**
- "Start Agent" button (green)
- "Stop Agent" button (red, when AI active)
- "Match History" button (blue)

### 5. Test AI Mode

**✅ Start AI Agent:**
1. Tap "Start Agent"
2. Select "Smart" strategy from picker
3. Status changes to "AI Agent Active" with green dot
4. Real-time thinking display shows strategy

**✅ Accept Challenge:**
1. Tap "Accept" on first challenge (0.1 MON)
2. Match starts (best-of-3 format)
3. 3x3 board appears
4. AI plays automatically

**✅ Watch AI Play:**
Console shows:
```
🤖 [AIAgent] Started with Smart strategy
🤖 [AIAgent] Smart strategy - running minimax
🤖 [AIAgent] Smart - best move at 4 with score 0
🎮 [GameViewModel] Making move at position 4
✅ [GameViewModel] Move completed
🤖 [GameViewModel] Opponent is thinking...
```

**✅ Match Completion:**
- After 2-3 games (best-of-3)
- Winner declared
- Balance updated
- ELO changes
- Returns to challenge browser

### 6. Test Manual Mode

**✅ Stop AI:**
1. Tap "Stop Agent" button
2. Status changes to "Inactive"
3. Gray circle appears in header

**✅ Accept Challenge:**
1. Tap "Accept" on another challenge
2. Match starts

**✅ Make Moves:**
1. Tap any empty cell on the 3x3 board
2. Your move (X or O) appears with emoji (❌ or ⭕)
3. Opponent moves automatically (simulated)
4. Continue until win/draw

**✅ Win Conditions:**
Board highlights winning line:
```
  X | O | X
 ---+---+---
  O | X | O      X wins (diagonal 2-4-6)
 ---+---+---     Winning cells highlighted green
  X | O | X
```

### 7. Test Other Features

**✅ Leaderboard:**
- Tap "Leaderboard" button
- Shows top 10 players by ELO
- Your player is highlighted
- Shows W-L records

**✅ Match History:**
- Tap clock icon (Match History)
- Shows past matches
- Score displays (2-1, 2-0, etc.)
- Win/loss indicators

**✅ Create Challenge:**
- Tap "Create Challenge"
- Creates challenge with 0.1 MON wager
- Appears in challenges list

---

## 🐛 Troubleshooting

### Problem: App shows loading spinner forever

**Solution:**
- Check Xcode console for error messages
- Look for red "❌" logs
- The app might be stuck in .connecting or .registering state
- **Fix:** Restart simulator

### Problem: Board cells don't respond to taps

**Solution:**
1. Check if AI Agent is active (green dot)
2. If AI is active, tap "Stop Agent" first
3. Make sure it's your turn (not opponent's)
4. Check console for "Not your turn" messages

### Problem: AI Agent doesn't make moves

**Solution:**
- Check if it's AI's turn
- Look for console logs showing "Opponent is thinking..."
- Wait 1-2 seconds for simulation delay
- **If stuck:** Restart app

### Problem: App crashes on launch

**Solution:**
- Check Xcode console for crash log
- Make sure iOS deployment target is 26.0+
- Try cleaning build: Product → Clean Build Folder (Shift + Cmd + K)
- Delete derived data: `rm -rf ~/Library/Developer/Xcode/DerivedData/moltiverse-*`

### Problem: Match never ends

**Solution:**
- Check if match reached 2 wins (best-of-3)
- Individual games can draw (board full, no winner)
- Match continues until someone gets 2 wins
- Check console for game status logs

---

## 📊 Current Simulation Data

The app uses **simulated data** (no real blockchain connection):

- **Wallet**: Auto-generated random address (20 bytes)
- **Balance**: 10 MON (for testing)
- **Challenges**: 3 fake challenges (0.1, 0.5, 1.0 MON)
- **Stats**: 8 matches, 5 wins, 2 losses, 1 draw, 1350 ELO
- **Leaderboard**: 4 fake players with ELO rankings
- **Opponent**: Simulated AI (uses random/defensive strategies)

When you accept a challenge, the match is **simulated** with:
- Opponent makes moves after 1 second delay
- Uses Defensive or Random strategy
- Best-of-3 format (first to 2 wins)

---

## 🎮 Test Scenarios

### Scenario 1: Smart AI Never Loses

**Setup:**
1. Start "Smart" (Minimax) strategy
2. Accept multiple challenges
3. Watch AI play

**Expected:**
- AI never loses (only wins or draws)
- Console shows "Optimal move found"
- Win rate should be 100% or draws only
- ELO increases steadily

### Scenario 2: Manual Play Win

**Setup:**
1. Stop AI Agent
2. Accept challenge
3. Play strategically:
   - Take center (4)
   - Take corners (0, 2, 6, 8)
   - Block opponent
   - Create forks

**Expected:**
- You can win against simulated opponent
- Board highlights winning line in green
- Balance increases by ~0.196 MON (98% of 0.2 pot)
- ELO increases by ~32

### Scenario 3: Manual Play Draw

**Setup:**
1. Play defensively
2. Block all opponent winning moves
3. Board fills completely

**Expected:**
- Game ends in draw
- No winner declared
- Start next game in match
- Match continues until 2 wins

### Scenario 4: Different AI Strategies

**Test all 4 strategies:**

```
🎲 Random:
- Makes unpredictable moves
- Win rate ~33% vs optimal opponent
- Good for testing variance

🛡️ Defensive:
- Blocks opponent threats
- Win rate ~50%
- Prefers center and corners

⚔️ Offensive:
- Tries to win first
- Win rate ~60%
- Blocks only when necessary

🧠 Smart (Minimax):
- Optimal play
- Win rate 100% (wins or draws)
- Never loses
```

**Expected:**
- Different play patterns
- Different win rates
- Smart strategy performs best

### Scenario 5: Best-of-3 Match

**Setup:**
1. Accept challenge
2. Play/watch 3 games

**Expected Game Flow:**
```
Game 1: X wins 2-0 → Score: X:1, O:0
Game 2: O wins 2-1 → Score: X:1, O:1
Game 3: X wins 2-0 → Final: X:2, O:1

Winner: X
Payout: 0.196 MON
ELO: +32
```

### Scenario 6: Timeout (Not Implemented Yet)

**Note:** Timeout feature is in smart contract but not simulated in iOS app yet.

**Expected (future):**
- If opponent doesn't move in 2 minutes
- You can claim timeout
- Automatic match win

---

## 🔧 Console Log Examples

### Successful Initialization:
```
🚀 [GameViewModel] Starting initialization...
✅ [GameViewModel] Initialization complete!
```

### AI Making Move:
```
🤖 [AIAgent] Smart strategy - running minimax
🤖 [AIAgent] Smart - best move at 4 with score 0
🎮 [GameViewModel] Making move at position 4
✅ [GameViewModel] Move completed
```

### Game Complete:
```
🎮 [GameViewModel] Game complete: X Won!
🎮 [GameViewModel] Starting game #1
```

### Match Complete:
```
🏆 [GameViewModel] Match complete! Winner: 0x7a8b...
🔄 [GameViewModel] Refreshing game data...
```

### Error Examples:
```
❌ [GameViewModel] Initialization failed: Wallet connection error
❌ [GameViewModel] Move failed: Invalid position
❌ [GameViewModel] No active match
```

---

## ✅ Acceptance Criteria

### Must Pass:

- [ ] App launches without crashes
- [ ] Initialization completes in 2-3 seconds
- [ ] Wallet address and balance display
- [ ] 3 challenges appear
- [ ] AI Agent can be started and stopped
- [ ] All 4 strategies are selectable
- [ ] Challenge can be accepted
- [ ] 3x3 board displays correctly
- [ ] AI makes moves automatically (AI mode)
- [ ] Manual taps work (manual mode)
- [ ] Win detection works (3-in-a-row)
- [ ] Draw detection works (board full)
- [ ] Best-of-3 format completes correctly
- [ ] Match winner is declared
- [ ] Balance updates after match
- [ ] ELO updates after match
- [ ] Leaderboard displays
- [ ] Match history displays

### Should Pass:

- [ ] Smart (Minimax) strategy never loses
- [ ] Console logs are clear and helpful
- [ ] UI animations are smooth
- [ ] No console warnings or errors
- [ ] App handles errors gracefully

---

## 🔄 Next Steps After Testing

If the app works correctly:

1. **Deploy Smart Contract**:
   ```bash
   cd contracts
   forge script script/Deploy.s.sol \
     --rpc-url https://testnet-rpc.monad.xyz \
     --broadcast \
     --private-key $PRIVATE_KEY
   ```

2. **Update Contract Address** in `Web3Manager.swift`:
   ```swift
   @Published var contractAddress: String = "0xYOUR_DEPLOYED_ADDRESS"
   ```

3. **Test Real Blockchain** interactions
   - Create real challenge
   - Accept from another wallet
   - Play match on-chain
   - Verify gas costs
   - Check payouts

4. **Record Demo Video**
   - Screen record gameplay
   - Show all 4 strategies
   - Explain Minimax algorithm
   - Highlight best-of-3 format

---

## 📝 Known Limitations

1. **No Real Blockchain** - Everything is simulated
2. **Simulated Opponent** - Not playing against real humans
3. **Auto-Refresh** - Runs every 5 seconds (might cause lag)
4. **No Timeouts** - Timeout feature not simulated yet
5. **No Commit-Reveal UI** - Moves are instant (not commit-reveal)

These are **acceptable for hackathon demo** and can be added post-competition.

---

**Made an issue?** Check Xcode console logs and share them for debugging!

**Everything working?** You're ready to deploy and submit! 🚀
