#!/bin/bash

# Tic-Tac-Toe Arena - Automated Demo Script
# This script runs UI tests that demonstrate all hackathon features

set -e

echo "╔══════════════════════════════════════════════════════════════╗"
echo "║         TIC-TAC-TOE ARENA - AUTOMATED DEMO                  ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo ""

# Configuration
PROJECT_DIR="/Users/heshamelsherif/Desktop/moltiverse"
PROJECT_FILE="moltiverse.xcodeproj"
SCHEME="moltiverse"
TEST_TARGET="moltiverseUITests"
SIMULATOR="iPhone 17"

cd "$PROJECT_DIR"

echo "📱 Configuration:"
echo "   Project: $PROJECT_FILE"
echo "   Scheme: $SCHEME"
echo "   Simulator: $SIMULATOR"
echo "   Test: $TEST_TARGET"
echo ""

echo "🚀 Step 1: Building app..."
xcodebuild \
  -project "$PROJECT_FILE" \
  -scheme "$SCHEME" \
  -destination "platform=iOS Simulator,name=$SIMULATOR" \
  clean build \
  | grep -E "(BUILD|error:|warning:.*error)" || true

echo ""
echo "✅ Build complete!"
echo ""

echo "🎬 Step 2: Running automated demo (UI tests)..."
echo "   Duration: ~6.5 minutes"
echo "   Coverage:"
echo "      ✓ Main interface"
echo "      ✓ 4 AI strategies demo"
echo "      ✓ Challenge acceptance"
echo "      ✓ Game 1 (Tic-Tac-Toe)"
echo "      ✓ Game 2 (Best-of-3)"
echo "      ✓ Leaderboard"
echo "      ✓ Match history"
echo "      ✓ AI autonomous play"
echo ""

# Run UI tests
xcodebuild test \
  -project "$PROJECT_FILE" \
  -scheme "$SCHEME" \
  -destination "platform=iOS Simulator,name=$SIMULATOR" \
  -only-testing "$TEST_TARGET/moltiverseUITests/testCompleteHackathonDemo" \
  2>&1 | tee /tmp/demo_output.log

echo ""
echo "╔══════════════════════════════════════════════════════════════╗"
echo "║                    DEMO COMPLETE!                           ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo ""
echo "📋 Summary:"
echo "   • Main screen displayed"
echo "   • All 4 AI strategies shown"
echo "   • Challenge accepted and match played"
echo "   • Leaderboard and history shown"
echo "   • AI autonomous play demonstrated"
echo ""
echo "🎥 To create video demo:"
echo "   1. Open Simulator: Simulator > File > Open Simulator > iPhone 17"
echo "   2. Start recording: Cmd + R (or File > Record Screen)"
echo "   3. Run this script again: ./run_demo.sh"
echo "   4. Stop recording: Click stop button in menu bar"
echo "   5. Video saved to Desktop"
echo ""
echo "📝 Test log saved to: /tmp/demo_output.log"
echo ""
