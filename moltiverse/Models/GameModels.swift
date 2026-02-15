//
//  GameModels.swift
//  moltiverse
//
//  Tic-Tac-Toe Arena Models
//

import Foundation

// MARK: - Cell State

enum CellState: Int, Codable {
    case empty = 0
    case x = 1
    case o = 2

    var displayText: String {
        switch self {
        case .empty: return ""
        case .x: return "X"
        case .o: return "O"
        }
    }

    var emoji: String {
        switch self {
        case .empty: return ""
        case .x: return "❌"
        case .o: return "⭕"
        }
    }
}

// MARK: - Game Status

enum GameStatus: Int, Codable {
    case playing = 0
    case xWon = 1
    case oWon = 2
    case draw = 3

    var displayName: String {
        switch self {
        case .playing: return "Playing"
        case .xWon: return "X Won!"
        case .oWon: return "O Won!"
        case .draw: return "Draw"
        }
    }
}

// MARK: - Match Status

enum MatchStatus: Int, Codable {
    case open = 0
    case inProgress = 1
    case complete = 2
    case cancelled = 3

    var displayName: String {
        switch self {
        case .open: return "Open"
        case .inProgress: return "In Progress"
        case .complete: return "Complete"
        case .cancelled: return "Cancelled"
        }
    }
}

// MARK: - Game (Single Tic-Tac-Toe Game)

struct Game: Codable {
    var board: [CellState]
    var currentTurn: String
    var status: GameStatus
    var winner: String?
    var moveCount: Int
    var moveDeadline: Date

    init() {
        self.board = Array(repeating: .empty, count: 9)
        self.currentTurn = ""
        self.status = .playing
        self.winner = nil
        self.moveCount = 0
        self.moveDeadline = Date().addingTimeInterval(120) // 2 minutes
    }

    var isComplete: Bool {
        return status != .playing
    }

    var canMove: Bool {
        return status == .playing && Date() < moveDeadline
    }

    func canMoveAt(position: Int) -> Bool {
        guard position >= 0 && position < 9 else { return false }
        return board[position] == .empty && canMove
    }

    // Check if there's a winning line
    var winningLine: [Int]? {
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
                return line
            }
        }

        return nil
    }
}

// MARK: - Match (Best of 3)

struct Match: Codable, Identifiable {
    let id: Int
    let playerX: String  // Player 1 (goes first)
    let playerO: String  // Player 2
    let wagerAmount: Double
    var currentGame: Int
    var xWins: Int
    var oWins: Int
    var status: MatchStatus
    var winner: String?
    let startTime: Date
    var endTime: Date?

    var displayScore: String {
        return "\(xWins) - \(oWins)"
    }

    var isComplete: Bool {
        return status == .complete || status == .cancelled
    }

    var gamesNeededToWin: Int {
        return 2 // Best of 3
    }

    var progressPercent: Double {
        let totalGames = xWins + oWins
        return Double(totalGames) / 3.0 // Max 3 games
    }

    var leadingPlayer: String? {
        if xWins > oWins {
            return playerX
        } else if oWins > xWins {
            return playerO
        } else {
            return nil
        }
    }
}

// MARK: - Challenge

struct Challenge: Codable, Identifiable {
    var id: String { challenger }
    let challenger: String
    let wagerAmount: Double
    let timestamp: Date
    var isOpen: Bool

    var displayChallenger: String {
        guard challenger.count > 10 else { return challenger }
        return "\(challenger.prefix(6))...\(challenger.suffix(4))"
    }
}

// MARK: - Agent Stats

struct AgentStats: Codable {
    var totalMatches: Int
    var wins: Int
    var losses: Int
    var draws: Int
    var totalWagered: Double
    var totalWinnings: Double
    var eloRating: Int
    var isRegistered: Bool

    var winRate: Double {
        guard totalMatches > 0 else { return 0.0 }
        return Double(wins) / Double(totalMatches)
    }

    var netProfit: Double {
        return totalWinnings - totalWagered
    }

    var roi: Double {
        guard totalWagered > 0 else { return 0.0 }
        return (netProfit / totalWagered) * 100
    }
}

// MARK: - Leaderboard Entry

struct LeaderboardEntry: Identifiable {
    let id = UUID()
    let rank: Int
    let address: String
    let eloRating: Int
    let wins: Int
    let losses: Int
    let draws: Int

    var displayAddress: String {
        guard address.count > 10 else { return address }
        let start = address.prefix(6)
        let end = address.suffix(4)
        return "\(start)...\(end)"
    }

    var winRate: Double {
        guard wins + losses > 0 else { return 0.0 }
        return Double(wins) / Double(wins + losses)
    }

    var record: String {
        return "\(wins)-\(losses)-\(draws)"
    }
}

// MARK: - Agent Decision

enum AgentDecision: Equatable {
    case analyzing
    case choosing(position: Int)
    case waiting(reason: String)

    var description: String {
        switch self {
        case .analyzing:
            return "Analyzing board..."
        case .choosing(let position):
            return "Choosing position \(position)"
        case .waiting(let reason):
            return reason
        }
    }
}

// MARK: - Agent Strategy

enum AgentStrategy: String, CaseIterable {
    case random = "Random"
    case defensive = "Defensive"
    case offensive = "Offensive"
    case smart = "Smart"

    var description: String {
        switch self {
        case .random:
            return "Picks random empty cells"
        case .defensive:
            return "Blocks opponent winning moves"
        case .offensive:
            return "Tries to win, then blocks"
        case .smart:
            return "Minimax algorithm (optimal play)"
        }
    }

    var emoji: String {
        switch self {
        case .random: return "🎲"
        case .defensive: return "🛡️"
        case .offensive: return "⚔️"
        case .smart: return "🧠"
        }
    }
}

// MARK: - Board Analysis

struct BoardAnalysis {
    let board: [CellState]
    let mySymbol: CellState
    let opponentSymbol: CellState

    // Find winning move for a symbol
    func findWinningMove(for symbol: CellState) -> Int? {
        let lines = [
            [0, 1, 2], [3, 4, 5], [6, 7, 8], // Rows
            [0, 3, 6], [1, 4, 7], [2, 5, 8], // Columns
            [0, 4, 8], [2, 4, 6]              // Diagonals
        ]

        for line in lines {
            let positions = line.map { board[$0] }
            let symbolCount = positions.filter { $0 == symbol }.count
            let emptyCount = positions.filter { $0 == .empty }.count

            if symbolCount == 2 && emptyCount == 1 {
                // Found a line with 2 symbols and 1 empty - return empty position
                for pos in line {
                    if board[pos] == .empty {
                        return pos
                    }
                }
            }
        }

        return nil
    }

    // Get all empty positions
    var emptyPositions: [Int] {
        return board.enumerated().compactMap { index, cell in
            cell == .empty ? index : nil
        }
    }

    // Center position
    var centerEmpty: Bool {
        return board[4] == .empty
    }

    // Corner positions
    var emptyCorners: [Int] {
        let corners = [0, 2, 6, 8]
        return corners.filter { board[$0] == .empty }
    }
}

// MARK: - Game State

enum GameState: Equatable {
    case notConnected
    case connecting
    case registering
    case ready
    case browsingChallenges
    case inMatch(matchId: Int)
    case processing
    case error(String)

    var displayText: String {
        switch self {
        case .notConnected: return "Not Connected"
        case .connecting: return "Connecting..."
        case .registering: return "Registering Agent..."
        case .ready: return "Ready"
        case .browsingChallenges: return "Browsing Challenges"
        case .inMatch: return "In Match"
        case .processing: return "Processing..."
        case .error(let msg): return "Error: \(msg)"
        }
    }
}
