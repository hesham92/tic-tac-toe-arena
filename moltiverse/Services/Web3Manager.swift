//
//  Web3Manager.swift
//  moltiverse
//
//  Blockchain Integration for Tic-Tac-Toe Arena
//

import Foundation
import Combine

class Web3Manager: ObservableObject {
    static let shared = Web3Manager()

    @Published var contractAddress: String = "0x6c047837D2F9C005672ec93268d99C402B5858f9"
    @Published var walletAddress: String = ""
    @Published var balance: Double = 10.0 // Simulated balance
    @Published var isConnected: Bool = false

    private let rpcURL = "https://testnet-rpc.monad.xyz"
    private let chainId = 10143 // Monad Testnet

    // Track user-created challenges
    var userChallenge: Challenge?

    private init() {}

    // MARK: - Wallet Management

    func connectWallet() async throws {
        print("🔌 [Web3Manager] Generating wallet...")

        // Generate random wallet address (20 bytes = 40 hex chars)
        var bytes = [UInt8](repeating: 0, count: 20)
        for i in 0..<20 {
            bytes[i] = UInt8.random(in: 0...255)
        }

        let hexString = bytes.map { String(format: "%02x", $0) }.joined()
        walletAddress = "0x" + hexString

        isConnected = true
        print("✅ [Web3Manager] Wallet generated: \(walletAddress.prefix(10))...")
    }

    // MARK: - Agent Registration

    func registerAgent() async throws {
        print("📝 [Web3Manager] Registering agent...")
        try await Task.sleep(nanoseconds: 300_000_000) // 0.3s delay
        print("✅ [Web3Manager] Agent registered")
    }

    // MARK: - Challenge System

    func createChallenge(wagerAmount: Double) async throws {
        guard isConnected else { throw Web3Error.notConnected }
        guard balance >= wagerAmount else { throw Web3Error.insufficientBalance }

        print("🎯 [Web3Manager] Creating challenge: \(wagerAmount) MON")
        try await Task.sleep(nanoseconds: 400_000_000) // 0.4s delay

        balance -= wagerAmount
        userChallenge = Challenge(
            challenger: walletAddress,
            wagerAmount: wagerAmount,
            timestamp: Date(),
            isOpen: true
        )
        print("✅ [Web3Manager] Challenge created")
    }

    func acceptChallenge(challengerAddress: String) async throws -> Int {
        guard isConnected else { throw Web3Error.notConnected }

        print("🤝 [Web3Manager] Accepting challenge from \(challengerAddress.prefix(10))...")
        try await Task.sleep(nanoseconds: 500_000_000) // 0.5s delay

        let matchId = Int.random(in: 1000...9999)
        print("✅ [Web3Manager] Match started: #\(matchId)")
        return matchId
    }

    func cancelChallenge() async throws {
        print("❌ [Web3Manager] Cancelling challenge...")
        try await Task.sleep(nanoseconds: 300_000_000) // 0.3s delay
        if let challenge = userChallenge {
            balance += challenge.wagerAmount
        }
        userChallenge = nil
        print("✅ [Web3Manager] Challenge cancelled, funds refunded")
    }

    func getActiveChallenges() async throws -> [Challenge] {
        print("🔄 [Web3Manager] Fetching active challenges...")
        try await Task.sleep(nanoseconds: 200_000_000) // 0.2s delay

        // Return simulated challenges
        let challenges = [
            Challenge(
                challenger: "0x1234567890abcdef12345678",
                wagerAmount: 0.1,
                timestamp: Date().addingTimeInterval(-300),
                isOpen: true
            ),
            Challenge(
                challenger: "0xabcdef1234567890abcdef12",
                wagerAmount: 0.5,
                timestamp: Date().addingTimeInterval(-180),
                isOpen: true
            ),
            Challenge(
                challenger: "0x9876543210fedcba98765432",
                wagerAmount: 1.0,
                timestamp: Date().addingTimeInterval(-60),
                isOpen: true
            )
        ]

        // Include user's own challenge if it exists
        var allChallenges = challenges
        if let myChallenge = userChallenge, myChallenge.isOpen {
            allChallenges.insert(myChallenge, at: 0)
        }

        print("✅ [Web3Manager] Found \(allChallenges.count) challenges")
        return allChallenges
    }

    // MARK: - Gameplay

    func makeMove(matchId: Int, position: Int) async throws {
        guard isConnected else { throw Web3Error.notConnected }
        guard position >= 0 && position < 9 else { throw Web3Error.invalidMove }

        print("🎮 [Web3Manager] Making move at position \(position)")
        try await Task.sleep(nanoseconds: 400_000_000) // 0.4s delay
        print("✅ [Web3Manager] Move submitted")
    }

    func getMatch(matchId: Int) async throws -> Match {
        print("🔄 [Web3Manager] Fetching match #\(matchId)...")
        try await Task.sleep(nanoseconds: 200_000_000) // 0.2s delay

        // Return simulated match
        let match = Match(
            id: matchId,
            playerX: walletAddress,
            playerO: "0xopponent12345678",
            wagerAmount: 0.1,
            currentGame: 0,
            xWins: 0,
            oWins: 0,
            status: .inProgress,
            winner: nil,
            startTime: Date(),
            endTime: nil
        )

        print("✅ [Web3Manager] Match data loaded")
        return match
    }

    func getGame(matchId: Int, gameNumber: Int) async throws -> Game {
        print("🔄 [Web3Manager] Fetching game #\(gameNumber) in match #\(matchId)...")
        try await Task.sleep(nanoseconds: 200_000_000) // 0.2s delay

        var game = Game()
        game.currentTurn = walletAddress // Your turn

        print("✅ [Web3Manager] Game data loaded")
        return game
    }

    // MARK: - Stats & Leaderboard

    func getAgentStats() async throws -> AgentStats {
        print("📊 [Web3Manager] Fetching agent stats...")
        try await Task.sleep(nanoseconds: 200_000_000) // 0.2s delay

        let stats = AgentStats(
            totalMatches: 8,
            wins: 5,
            losses: 2,
            draws: 1,
            totalWagered: 2.5,
            totalWinnings: 4.2,
            eloRating: 1350,
            isRegistered: true
        )

        print("✅ [Web3Manager] Stats: \(stats.wins)W-\(stats.losses)L-\(stats.draws)D, ELO: \(stats.eloRating)")
        return stats
    }

    func getLeaderboard() async throws -> [LeaderboardEntry] {
        print("🏆 [Web3Manager] Fetching leaderboard...")
        try await Task.sleep(nanoseconds: 200_000_000) // 0.2s delay

        let entries = [
            LeaderboardEntry(rank: 1, address: walletAddress, eloRating: 1350, wins: 5, losses: 2, draws: 1),
            LeaderboardEntry(rank: 2, address: "0x1111111111111111", eloRating: 1320, wins: 7, losses: 3, draws: 0),
            LeaderboardEntry(rank: 3, address: "0x2222222222222222", eloRating: 1280, wins: 4, losses: 2, draws: 2),
            LeaderboardEntry(rank: 4, address: "0x3333333333333333", eloRating: 1250, wins: 6, losses: 5, draws: 1)
        ]

        print("✅ [Web3Manager] Leaderboard loaded: \(entries.count) players")
        return entries
    }

    func getMatchHistory() async throws -> [Match] {
        print("📜 [Web3Manager] Fetching match history...")
        try await Task.sleep(nanoseconds: 200_000_000) // 0.2s delay

        let matches = [
            Match(
                id: 1001,
                playerX: walletAddress,
                playerO: "0xopponent12345678",
                wagerAmount: 0.1,
                currentGame: 2,
                xWins: 2,
                oWins: 0,
                status: .complete,
                winner: walletAddress,
                startTime: Date().addingTimeInterval(-3600),
                endTime: Date().addingTimeInterval(-3400)
            ),
            Match(
                id: 1002,
                playerX: "0xopponent87654321",
                playerO: walletAddress,
                wagerAmount: 0.5,
                currentGame: 2,
                xWins: 0,
                oWins: 2,
                status: .complete,
                winner: walletAddress,
                startTime: Date().addingTimeInterval(-7200),
                endTime: Date().addingTimeInterval(-7000)
            )
        ]

        print("✅ [Web3Manager] Found \(matches.count) matches in history")
        return matches
    }

    // MARK: - Simulation Helper

    func simulateMatch(matchId: Int, playerSymbol: CellState) async throws -> Game {
        print("🎮 [Web3Manager] Simulating Tic-Tac-Toe game...")

        var game = Game()
        game.currentTurn = playerSymbol == .x ? walletAddress : "0xopponent"
        game.status = .playing

        // Simulate a few moves
        try await Task.sleep(nanoseconds: 500_000_000)

        // Make some random moves for simulation
        game.board[0] = .x
        game.board[4] = .o
        game.board[2] = .x
        game.moveCount = 3

        // Check for win/draw (simplified)
        if let _ = game.winningLine {
            game.status = game.board[0] == .x ? .xWon : .oWon
            game.winner = game.status == .xWon ? walletAddress : "0xopponent"
        } else if game.moveCount == 9 {
            game.status = .draw
        }

        print("✅ [Web3Manager] Game simulation complete")
        return game
    }
}

// MARK: - Error Types

enum Web3Error: LocalizedError {
    case notConnected
    case insufficientBalance
    case invalidMove
    case contractNotDeployed
    case transactionFailed(String)

    var errorDescription: String? {
        switch self {
        case .notConnected:
            return "Wallet not connected"
        case .insufficientBalance:
            return "Insufficient balance"
        case .invalidMove:
            return "Invalid move"
        case .contractNotDeployed:
            return "Smart contract not deployed yet"
        case .transactionFailed(let reason):
            return "Transaction failed: \(reason)"
        }
    }
}
