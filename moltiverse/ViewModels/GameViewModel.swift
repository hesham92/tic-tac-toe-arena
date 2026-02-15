//
//  GameViewModel.swift
//  moltiverse
//
//  Main Game State Management for Tic-Tac-Toe Arena
//

import Foundation
import Combine

@MainActor
class GameViewModel: ObservableObject {
    // Services
    let web3 = Web3Manager.shared

    // Game State
    @Published var gameState: GameState = .notConnected
    @Published var challenges: [Challenge] = []
    @Published var currentMatch: Match?
    @Published var currentGame: Game?
    @Published var matchHistory: [Match] = []
    @Published var agentStats: AgentStats?
    @Published var leaderboard: [LeaderboardEntry] = []

    // Computed properties
    var walletAddress: String {
        web3.walletAddress
    }

    var balance: Double {
        web3.balance
    }

    var isInMatch: Bool {
        if case .inMatch = gameState {
            return true
        }
        return false
    }

    private var cancellables = Set<AnyCancellable>()
    private var refreshTimer: Timer?

    init() {
        Task {
            await initialize()
        }
    }

    // MARK: - Initialization

    func initialize() async {
        print("🚀 [GameViewModel] Starting initialization...")
        gameState = .connecting

        do {
            print("🔌 [GameViewModel] Connecting wallet...")
            try await web3.connectWallet()

            print("📝 [GameViewModel] Registering agent...")
            gameState = .registering
            try await web3.registerAgent()

            print("✅ [GameViewModel] Connected! Loading data...")
            gameState = .ready

            // Load initial data
            await refreshGameData()
            print("✅ [GameViewModel] Initialization complete!")

            // Start auto-refresh
            startAutoRefresh()

        } catch {
            print("❌ [GameViewModel] Initialization failed: \(error.localizedDescription)")
            gameState = .error(error.localizedDescription)
        }
    }

    // MARK: - Data Refresh

    func refreshGameData() async {
        print("🔄 [GameViewModel] Refreshing game data...")

        do {
            async let statsTask = web3.getAgentStats()
            async let leaderboardTask = web3.getLeaderboard()
            async let historyTask = web3.getMatchHistory()
            async let challengesTask = web3.getActiveChallenges()

            agentStats = try await statsTask
            print("📊 [GameViewModel] Got agent stats")

            leaderboard = try await leaderboardTask
            print("🏆 [GameViewModel] Got leaderboard")

            matchHistory = try await historyTask
            print("📜 [GameViewModel] Got match history")

            challenges = try await challengesTask
            print("🎯 [GameViewModel] Got challenges")

        } catch {
            print("❌ [GameViewModel] Refresh failed: \(error.localizedDescription)")
        }
    }

    private func startAutoRefresh() {
        refreshTimer = Timer.scheduledTimer(withTimeInterval: 5.0, repeats: true) { [weak self] _ in
            Task { @MainActor in
                await self?.refreshGameData()
            }
        }
    }

    // MARK: - Challenge Management

    func createChallenge(wagerAmount: Double) async {
        print("🎯 [GameViewModel] Creating challenge...")
        gameState = .processing

        do {
            try await web3.createChallenge(wagerAmount: wagerAmount)
            await refreshGameData()
            gameState = .ready
            print("✅ [GameViewModel] Challenge created")
        } catch {
            print("❌ [GameViewModel] Challenge creation failed: \(error.localizedDescription)")
            gameState = .error(error.localizedDescription)
        }
    }

    func acceptChallenge(challengerAddress: String) async {
        print("🤝 [GameViewModel] Accepting challenge...")
        gameState = .processing

        do {
            let matchId = try await web3.acceptChallenge(challengerAddress: challengerAddress)
            currentMatch = try await web3.getMatch(matchId: matchId)
            currentGame = try await web3.getGame(matchId: matchId, gameNumber: 0)
            gameState = .inMatch(matchId: matchId)
            print("✅ [GameViewModel] Match started: #\(matchId)")

            // Start game loop
            await playGameLoop()
        } catch {
            print("❌ [GameViewModel] Challenge acceptance failed: \(error.localizedDescription)")
            gameState = .error(error.localizedDescription)
        }
    }

    func cancelChallenge() async {
        print("❌ [GameViewModel] Cancelling challenge...")

        do {
            try await web3.cancelChallenge()
            await refreshGameData()
            print("✅ [GameViewModel] Challenge cancelled")
        } catch {
            print("❌ [GameViewModel] Challenge cancellation failed: \(error.localizedDescription)")
        }
    }

    // MARK: - Gameplay

    func playGameLoop() async {
        // Auto-play opponent moves
        while let game = currentGame, game.status == .playing, let match = currentMatch {
            if game.currentTurn != walletAddress {
                // Opponent's turn - simulate move after 1 second
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                await makeOpponentMove()
            } else {
                // Player's turn - wait for them to move
                break
            }
        }
    }

    func makeOpponentMove() async {
        guard let match = currentMatch else { return }
        guard let game = currentGame else { return }
        guard game.currentTurn != walletAddress else { return }

        print("🤖 [GameViewModel] Opponent is thinking...")

        let aiAgent = AIAgent.shared
        let opponentSymbol: CellState = (match.playerX == walletAddress) ? .o : .x

        if let position = aiAgent.chooseMove(board: game.board, mySymbol: opponentSymbol) {
            print("🤖 [GameViewModel] Opponent chose position \(position)")

            var updatedGame = game
            updatedGame.board[position] = opponentSymbol
            updatedGame.moveCount += 1
            updatedGame.currentTurn = walletAddress // Switch to player

            // Check for win/draw
            updatedGame = checkGameEnd(game: updatedGame, match: match)
            currentGame = updatedGame

            // If game is over, handle it
            if updatedGame.isComplete {
                await handleGameComplete()
            } else {
                // Continue game loop
                await playGameLoop()
            }
        }
    }

    func makeMove(position: Int) async {
        guard let match = currentMatch else {
            print("❌ [GameViewModel] No active match")
            return
        }

        guard let game = currentGame else {
            print("❌ [GameViewModel] No active game")
            return
        }

        guard game.canMoveAt(position: position) else {
            print("❌ [GameViewModel] Invalid move at position \(position)")
            return
        }

        print("🎮 [GameViewModel] Making move at position \(position)")

        do {
            try await web3.makeMove(matchId: match.id, position: position)

            // Update local game state
            var updatedGame = game
            let mySymbol: CellState = (match.playerX == walletAddress) ? .x : .o
            updatedGame.board[position] = mySymbol
            updatedGame.moveCount += 1

            // Switch turn
            updatedGame.currentTurn = (updatedGame.currentTurn == walletAddress) ? match.playerO : match.playerX

            // Check for win/draw
            updatedGame = checkGameEnd(game: updatedGame, match: match)

            currentGame = updatedGame

            // If game is over, handle it
            if updatedGame.isComplete {
                await handleGameComplete()
            } else {
                // Trigger opponent's move
                await playGameLoop()
            }

            print("✅ [GameViewModel] Move completed")

        } catch {
            print("❌ [GameViewModel] Move failed: \(error.localizedDescription)")
        }
    }

    private func checkGameEnd(game: Game, match: Match) -> Game {
        var updatedGame = game

        // Check for win
        if let _ = updatedGame.winningLine {
            let mySymbol: CellState = (match.playerX == walletAddress) ? .x : .o
            if updatedGame.board[updatedGame.winningLine![0]] == mySymbol {
                updatedGame.status = mySymbol == .x ? .xWon : .oWon
                updatedGame.winner = walletAddress
            } else {
                updatedGame.status = mySymbol == .x ? .oWon : .xWon
                updatedGame.winner = match.playerO
            }
        }
        // Check for draw
        else if updatedGame.moveCount == 9 {
            updatedGame.status = .draw
        }

        return updatedGame
    }

    private func handleGameComplete() async {
        guard let match = currentMatch else { return }
        guard let game = currentGame else { return }

        print("🎮 [GameViewModel] Game complete: \(game.status.displayName)")

        // Update match score
        var updatedMatch = match
        if game.status == .xWon {
            updatedMatch.xWins += 1
        } else if game.status == .oWon {
            updatedMatch.oWins += 1
        }

        // Check if match is over (best of 3)
        if updatedMatch.xWins == 2 {
            updatedMatch.status = .complete
            updatedMatch.winner = updatedMatch.playerX
            await handleMatchComplete()
        } else if updatedMatch.oWins == 2 {
            updatedMatch.status = .complete
            updatedMatch.winner = updatedMatch.playerO
            await handleMatchComplete()
        } else {
            // Start next game
            updatedMatch.currentGame += 1
            currentMatch = updatedMatch

            // Start new game
            var newGame = Game()
            newGame.currentTurn = updatedMatch.playerX // X always starts
            currentGame = newGame
            print("🎮 [GameViewModel] Starting game #\(updatedMatch.currentGame)")

            // Start game loop for next game
            await playGameLoop()
        }
    }

    private func handleMatchComplete() async {
        guard let match = currentMatch else { return }

        print("🏆 [GameViewModel] Match complete! Winner: \(match.winner ?? "Draw")")

        // Refresh data
        await refreshGameData()

        // Exit match
        currentMatch = nil
        currentGame = nil
        gameState = .ready
    }
}
