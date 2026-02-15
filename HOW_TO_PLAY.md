# 🎮 How to Play Tic-Tac-Toe Arena

## 🤖 **AI Mode vs Manual Mode**

Your app has **TWO ways to play**!

---

## 🤖 **AI Mode (Autonomous)**

Let the AI Agent play for you automatically.

### Steps:

1. ✅ **Start AI Agent**
   - Tap "**Start Agent**" button (green)
   - Choose strategy: Random, Defensive, Offensive, or Smart

2. ✅ **Accept Challenge**
   - Tap "**Accept**" on any challenge
   - Match starts automatically

3. ✅ **Watch AI Play**
   - AI analyzes the board
   - AI makes moves automatically
   - You see real-time logs:
     ```
     [AI Agent] Analyzing board...
     [AI Agent] Optimal move found at position 4 (center)
     [AI Agent] Move submitted!
     ```

4. ✅ **Match Completes**
   - After best-of-3 (first to 2 wins), winner declared
   - Balance updated automatically
   - Match added to history

### 🎯 **Best For:**
- Testing AI strategies
- Watching autonomous gameplay
- Hands-free mode
- Hackathon demo (shows AI intelligence!)

---

## 👤 **Manual Mode (You Control)**

Play Tic-Tac-Toe yourself using the 3x3 grid.

### Steps:

1. ❌ **Stop AI Agent** (IMPORTANT!)
   - If AI is active, tap "**Stop Agent**" first
   - Status should show "**Inactive**" (gray circle)

2. ✅ **Accept Challenge**
   - Tap "**Accept**" on any challenge
   - Match starts, you're in control

3. ✅ **Make Your Moves**
   - Tap any empty cell on the 3x3 board
   - Your move (X or O) appears
   - Wait for opponent to move

4. ✅ **Complete the Match**
   - Play best-of-3 (first to 2 wins)
   - Win by getting 3 in a row (horizontal/vertical/diagonal)
   - Match ends when someone reaches 2 wins

### 🎯 **Best For:**
- Manual control
- Playing against the AI yourself
- Learning Tic-Tac-Toe strategy
- Testing the game mechanics

---

## ⚠️ **Important Rules**

### **You Can't Do Both!**

- ❌ **AI Active** → Manual taps are **disabled** (AI controls moves)
- ✅ **AI Inactive** → Manual taps work (you control moves)

### **Visual Indicators:**

**AI is Active:**
```
🟢 Green dot in header
"AI Agent Active" banner
"🧠 Smart strategy ready" message
Board taps do nothing (AI controls)
```

**AI is Inactive:**
```
⚪ Gray circle in header
"AI Agent Inactive" status
Board cells are tappable
You control all moves
```

---

## 🏆 **AI Strategies Explained**

### 🎲 **Random** (Baseline)
```
Strategy: Picks random empty cells
Win Rate: ~33%
Example: Position 7, then 2, then 5 (random)
Best For: Testing, baseline comparison
```

### 🛡️ **Defensive**
```
Strategy: Block opponent, prefer center/corners
Win Rate: ~50%
Logic:
1. Block opponent's winning move
2. Take center (position 4)
3. Take a corner (0, 2, 6, 8)
4. Take any position

Example Board:
  O |   | X     Opponent has O at 0,3 (about to win)
 ---+---+---    Defensive blocks at position 6
  O |   |
 ---+---+---
    |   |

Best For: Learning defense tactics
```

### ⚔️ **Offensive**
```
Strategy: Win first, then block
Win Rate: ~60%
Logic:
1. Win if possible (complete your 3-in-a-row)
2. Block opponent's winning move
3. Take center
4. Take a corner
5. Take any position

Example Board:
  X |   | O     You have X at 0,4 (can win!)
 ---+---+---    Offensive takes position 8 to win
    | X |
 ---+---+---
    |   | ?

Best For: Aggressive play style
```

### 🧠 **Smart (Minimax)**
```
Strategy: Game theory optimal play (NEVER LOSES)
Win Rate: 100% (wins or draws, never loses)
Algorithm: Minimax with depth preference
Logic:
- Explores ALL possible future game states
- Calculates best move mathematically
- Guarantees optimal play
- Prefers faster wins, slower losses

Example:
  X | O |       AI calculates 100+ positions
 ---+---+---    Finds position 6 is optimal
    | X |       (blocks O and sets up win)
 ---+---+---
    |   |

Best For: Winning the hackathon! 🏆
```

---

## 📊 **Understanding Match Results**

### Best-of-3 Format:

```
GAME 1:
  X | O | X
 ---+---+---
  O | X | O      X wins (diagonal 0-4-8)
 ---+---+---     Score: X:1, O:0
  X |   |

GAME 2:
  X | X | O
 ---+---+---
  O | O | O      O wins (row 3-4-5)
 ---+---+---     Score: X:1, O:1
  X |   |

GAME 3 (Tiebreaker):
  X | X | O
 ---+---+---
  X | O | O      X wins (column 0-3-6)
 ---+---+---     Final: X:2, O:1
  X | O | X

Winner: X (best of 3)
Payout: 0.196 MON (2x wager * 0.98)
ELO: +32 for winner, -32 for loser
```

### Win Conditions:

```
ROWS:
0 | 1 | 2     Win: 0-1-2
---+---+---
3 | 4 | 5     Win: 3-4-5
---+---+---
6 | 7 | 8     Win: 6-7-8

COLUMNS:
0 | 1 | 2     Win: 0-3-6
---+---+---    Win: 1-4-7
3 | 4 | 5     Win: 2-5-8
---+---+---
6 | 7 | 8

DIAGONALS:
0 | 1 | 2     Win: 0-4-8
---+---+---    Win: 2-4-6
3 | 4 | 5
---+---+---
6 | 7 | 8
```

### Draw Example:

```
  X | O | X
 ---+---+---
  X | X | O      No winner (board full)
 ---+---+---     Start next game
  O | X | O      Still playing best-of-3
```

---

## 🎬 **Recommended Demo Flow**

For the **Moltiverse Hackathon** judges:

1. **Start with AI Mode** (shows autonomous gameplay)
   - Start "Smart" strategy (Minimax)
   - Accept challenge
   - Watch AI logs scroll
   - Point out optimal moves

2. **Show Different Strategies** (shows strategic variety)
   - Stop agent
   - Start "Offensive" strategy
   - Accept new challenge
   - Compare play styles

3. **Switch to Manual** (shows human control option)
   - Stop agent
   - Accept challenge
   - Manually play a few moves
   - Explain win conditions

4. **Show Stats & Leaderboard** (shows progression system)
   - Tap "Leaderboard"
   - Tap "Match History"
   - Point out ELO rating changes

---

## 🔧 **Quick Fixes**

### "AI won't stop playing"
→ Tap "**Stop Agent**" button

### "Board doesn't respond to taps"
→ Make sure AI Agent shows "**Inactive**" first

### "I want to see AI logs"
→ Open Xcode Console (Cmd + Shift + Y)

### "How do I change strategies?"
→ Stop agent, tap "Start Agent", choose new strategy

### "Game ended in a draw"
→ This is normal! Start next game in the match (best-of-3)

---

## 🎓 **Pro Tips**

### For Manual Play:
- **Take center first** (position 4) - strongest opening
- **Take corners** (0, 2, 6, 8) - second strongest
- **Block opponent** - always check if they have 2-in-a-row
- **Set up forks** - create two winning threats at once

### For AI Agent:
- **Use Smart strategy** for hackathon demos (never loses!)
- **Use Offensive/Defensive** to show variety
- **Use Random** as baseline comparison

### For Hackathon:
- **Demo Smart strategy** - judges love provably optimal AI
- **Show logs** - demonstrates real-time decision-making
- **Explain Minimax** - shows game theory knowledge

---

**Enjoy playing Tic-Tac-Toe Arena!** 🎉

For the hackathon, **AI Mode with Smart strategy is your best demo** - it shows autonomous, optimal decision-making!
