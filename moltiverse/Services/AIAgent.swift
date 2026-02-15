//
//  AIAgent.swift
//  moltiverse
//
//  AI Agent Logic for Tic-Tac-Toe
//

import Foundation
import Combine

class AIAgent: ObservableObject {
    static let shared = AIAgent()

    @Published var isActive: Bool = false
    @Published var currentDecision: AgentDecision = .analyzing
    @Published var thinkingProcess: String = ""
    @Published var agentStrategy: AgentStrategy = .smart

    private let web3 = Web3Manager.shared

    private init() {}

    // MARK: - Agent Control

    func startAgent(strategy: AgentStrategy = .smart) {
        self.agentStrategy = strategy
        isActive = true
        thinkingProcess = "\(strategy.emoji) \(strategy.rawValue) strategy ready"
        currentDecision = .analyzing
        print("🤖 [AIAgent] Started with \(strategy.rawValue) strategy")

        // Decision loop will be triggered by GameViewModel when in a match
        // No need for a timer - the ViewModel handles game state
    }

    func stopAgent() {
        isActive = false
        thinkingProcess = "Agent stopped"
        currentDecision = .analyzing
        print("🤖 [AIAgent] Stopped")
    }

    // MARK: - Strategy Implementation

    func chooseMove(board: [CellState], mySymbol: CellState) -> Int? {
        let analysis = BoardAnalysis(
            board: board,
            mySymbol: mySymbol,
            opponentSymbol: mySymbol == .x ? .o : .x
        )

        switch agentStrategy {
        case .random:
            return randomStrategy(analysis: analysis)
        case .defensive:
            return defensiveStrategy(analysis: analysis)
        case .offensive:
            return offensiveStrategy(analysis: analysis)
        case .smart:
            return smartStrategy(analysis: analysis)
        }
    }

    // MARK: - Random Strategy (🎲)

    private func randomStrategy(analysis: BoardAnalysis) -> Int? {
        thinkingProcess = "🎲 Picking random empty cell..."
        print("🤖 [AIAgent] Random strategy - choosing random position")

        let empty = analysis.emptyPositions
        guard !empty.isEmpty else { return nil }

        return empty.randomElement()
    }

    // MARK: - Defensive Strategy (🛡️)

    private func defensiveStrategy(analysis: BoardAnalysis) -> Int? {
        thinkingProcess = "🛡️ Looking for opponent threats to block..."

        // 1. Block opponent's winning move
        if let block = analysis.findWinningMove(for: analysis.opponentSymbol) {
            thinkingProcess = "🛡️ Blocking opponent at position \(block)"
            print("🤖 [AIAgent] Defensive - blocking at \(block)")
            return block
        }

        // 2. Take center if available
        if analysis.centerEmpty {
            thinkingProcess = "🛡️ Taking center position"
            print("🤖 [AIAgent] Defensive - taking center")
            return 4
        }

        // 3. Take a corner
        if let corner = analysis.emptyCorners.randomElement() {
            thinkingProcess = "🛡️ Taking corner at position \(corner)"
            print("🤖 [AIAgent] Defensive - taking corner \(corner)")
            return corner
        }

        // 4. Take any position
        thinkingProcess = "🛡️ Taking available position"
        return analysis.emptyPositions.randomElement()
    }

    // MARK: - Offensive Strategy (⚔️)

    private func offensiveStrategy(analysis: BoardAnalysis) -> Int? {
        thinkingProcess = "⚔️ Looking for winning opportunities..."

        // 1. Win if possible
        if let win = analysis.findWinningMove(for: analysis.mySymbol) {
            thinkingProcess = "⚔️ Winning move at position \(win)!"
            print("🤖 [AIAgent] Offensive - winning at \(win)")
            return win
        }

        // 2. Block opponent's winning move
        if let block = analysis.findWinningMove(for: analysis.opponentSymbol) {
            thinkingProcess = "⚔️ Blocking opponent at position \(block)"
            print("🤖 [AIAgent] Offensive - blocking at \(block)")
            return block
        }

        // 3. Take center if available
        if analysis.centerEmpty {
            thinkingProcess = "⚔️ Taking center position"
            print("🤖 [AIAgent] Offensive - taking center")
            return 4
        }

        // 4. Take a corner
        if let corner = analysis.emptyCorners.randomElement() {
            thinkingProcess = "⚔️ Taking corner at position \(corner)"
            print("🤖 [AIAgent] Offensive - taking corner \(corner)")
            return corner
        }

        // 5. Take any position
        thinkingProcess = "⚔️ Taking available position"
        return analysis.emptyPositions.randomElement()
    }

    // MARK: - Smart Strategy (🧠) - Minimax

    private func smartStrategy(analysis: BoardAnalysis) -> Int? {
        thinkingProcess = "🧠 Calculating optimal move using minimax..."
        print("🤖 [AIAgent] Smart strategy - running minimax")

        let empty = analysis.emptyPositions
        guard !empty.isEmpty else { return nil }

        // Use minimax to find best move
        var bestScore = Int.min
        var bestMove: Int?

        for position in empty {
            // Try this move
            var testBoard = analysis.board
            testBoard[position] = analysis.mySymbol

            // Calculate score using minimax
            let score = minimax(
                board: testBoard,
                depth: 0,
                isMaximizing: false,
                mySymbol: analysis.mySymbol,
                opponentSymbol: analysis.opponentSymbol
            )

            if score > bestScore {
                bestScore = score
                bestMove = position
            }
        }

        if let move = bestMove {
            thinkingProcess = "🧠 Optimal move found at position \(move) (score: \(bestScore))"
            print("🤖 [AIAgent] Smart - best move at \(move) with score \(bestScore)")
        }

        return bestMove
    }

    // MARK: - Minimax Algorithm

    private func minimax(
        board: [CellState],
        depth: Int,
        isMaximizing: Bool,
        mySymbol: CellState,
        opponentSymbol: CellState
    ) -> Int {
        // Check terminal states
        if let winner = checkWinner(board: board) {
            if winner == mySymbol {
                return 10 - depth // Prefer faster wins
            } else if winner == opponentSymbol {
                return depth - 10 // Prefer slower losses
            } else {
                return 0 // Draw
            }
        }

        // Check if board is full (draw)
        if !board.contains(.empty) {
            return 0
        }

        // Minimax recursion
        if isMaximizing {
            var maxScore = Int.min

            for i in 0..<9 {
                if board[i] == .empty {
                    var newBoard = board
                    newBoard[i] = mySymbol

                    let score = minimax(
                        board: newBoard,
                        depth: depth + 1,
                        isMaximizing: false,
                        mySymbol: mySymbol,
                        opponentSymbol: opponentSymbol
                    )

                    maxScore = max(maxScore, score)
                }
            }

            return maxScore
        } else {
            var minScore = Int.max

            for i in 0..<9 {
                if board[i] == .empty {
                    var newBoard = board
                    newBoard[i] = opponentSymbol

                    let score = minimax(
                        board: newBoard,
                        depth: depth + 1,
                        isMaximizing: true,
                        mySymbol: mySymbol,
                        opponentSymbol: opponentSymbol
                    )

                    minScore = min(minScore, score)
                }
            }

            return minScore
        }
    }

    // MARK: - Helper Functions

    private func checkWinner(board: [CellState]) -> CellState? {
        let lines = [
            [0, 1, 2], [3, 4, 5], [6, 7, 8], // Rows
            [0, 3, 6], [1, 4, 7], [2, 5, 8], // Columns
            [0, 4, 8], [2, 4, 6]              // Diagonals
        ]

        for line in lines {
            let a = board[line[0]]
            let b = board[line[1]]
            let c = board[line[2]]

            if a != .empty && a == b && b == c {
                return a
            }
        }

        return nil
    }

    // MARK: - Public Interface

    func getRecommendation(board: [CellState], mySymbol: CellState) -> String {
        let analysis = BoardAnalysis(
            board: board,
            mySymbol: mySymbol,
            opponentSymbol: mySymbol == .x ? .o : .x
        )

        // Check for immediate win
        if let win = analysis.findWinningMove(for: mySymbol) {
            return "Win at position \(win)!"
        }

        // Check for opponent threat
        if let block = analysis.findWinningMove(for: analysis.opponentSymbol) {
            return "Block opponent at position \(block)"
        }

        // Strategic recommendation
        if analysis.centerEmpty {
            return "Center is available - strong strategic position"
        }

        if !analysis.emptyCorners.isEmpty {
            return "Corners available - good for control"
        }

        return "Play defensively and look for opportunities"
    }
}
