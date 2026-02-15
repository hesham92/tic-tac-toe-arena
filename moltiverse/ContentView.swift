//
//  ContentView.swift
//  moltiverse
//
//  Tic-Tac-Toe Arena UI
//

import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = GameViewModel()
    @StateObject private var aiAgent = AIAgent.shared
    @State private var showingStrategyPicker = false
    @State private var showingLeaderboard = false
    @State private var showingHistory = false
    @State private var selectedWager: Double = 0.1

    var body: some View {
        NavigationView {
            ZStack {
                // Background gradient
                LinearGradient(
                    colors: [Color.purple.opacity(0.3), Color.blue.opacity(0.3)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                VStack(spacing: 0) {
                    // Header
                    headerView

                    ScrollView {
                        VStack(spacing: 20) {
                            // Loading state
                            if viewModel.gameState == .connecting || viewModel.gameState == .registering {
                                loadingView
                            }
                            // Error state
                            else if case .error(let message) = viewModel.gameState {
                                errorView(message: message)
                            }
                            // In match - show game board
                            else if viewModel.isInMatch {
                                gameBoard
                            }
                            // Browse challenges
                            else {
                                statsCard
                                challengesSection
                                aiAgentSection
                            }
                        }
                        .padding(.horizontal)
                    }
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showingStrategyPicker) {
                strategyPickerSheet
            }
            .sheet(isPresented: $showingLeaderboard) {
                leaderboardSheet
            }
            .sheet(isPresented: $showingHistory) {
                historySheet
            }
        }
    }

    // MARK: - Header

    private var headerView: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Tic-Tac-Toe Arena")
                    .font(.title2)
                    .fontWeight(.bold)

                Text(viewModel.walletAddress.isEmpty ? "Not connected" : "\(viewModel.walletAddress.prefix(6))...\(viewModel.walletAddress.suffix(4))")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text("\(String(format: "%.3f", viewModel.balance)) MON")
                    .font(.headline)

                Text("ELO: \(viewModel.agentStats?.eloRating ?? 1200)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            // AI Strategy indicator
            if aiAgent.isActive {
                VStack(spacing: 2) {
                    HStack(spacing: 4) {
                        Circle()
                            .fill(Color.green)
                            .frame(width: 8, height: 8)
                        Text("AI Active")
                            .font(.caption2)
                            .foregroundColor(.green)
                    }
                    Text("\(aiAgent.agentStrategy.emoji) \(aiAgent.agentStrategy.rawValue)")
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(.primary)
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color.green.opacity(0.15))
                .cornerRadius(8)
            } else {
                Circle()
                    .fill(Color.gray)
                    .frame(width: 12, height: 12)
            }
        }
        .padding()
        .background(Color.white.opacity(0.1))
    }

    // MARK: - Loading View

    private var loadingView: some View {
        VStack(spacing: 20) {
            ProgressView()
                .scaleEffect(1.5)
            Text(viewModel.gameState.displayText)
                .font(.headline)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 60)
    }

    // MARK: - Error View

    private func errorView(message: String) -> some View {
        VStack(spacing: 20) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 60))
                .foregroundColor(.red)

            Text("Error")
                .font(.title2)
                .fontWeight(.bold)

            Text(message)
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)

            Button("Retry") {
                Task {
                    await viewModel.initialize()
                }
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
    }

    // MARK: - Game Board

    private var gameBoard: some View {
        VStack(spacing: 20) {
            // Match info
            if let match = viewModel.currentMatch {
                VStack(spacing: 8) {
                    Text("Match #\(match.id)")
                        .font(.headline)

                    Text("Score: \(match.displayScore)")
                        .font(.title)
                        .fontWeight(.bold)

                    Text("Best of 3 • First to 2 wins")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding()
                .background(Color.white.opacity(0.1))
                .cornerRadius(12)
            }

            // 3x3 Board
            if let game = viewModel.currentGame {
                VStack(spacing: 2) {
                    ForEach(0..<3, id: \.self) { row in
                        HStack(spacing: 2) {
                            ForEach(0..<3, id: \.self) { col in
                                let position = row * 3 + col
                                let cell = game.board[position]
                                let isWinningCell = game.winningLine?.contains(position) ?? false

                                Button {
                                    Task {
                                        await viewModel.makeMove(position: position)
                                    }
                                } label: {
                                    ZStack {
                                        Rectangle()
                                            .fill(isWinningCell ? Color.green.opacity(0.3) : Color.white.opacity(0.15))

                                        Text(cell.emoji)
                                            .font(.system(size: 48))
                                    }
                                    .frame(height: 100)
                                }
                                .disabled(!game.canMoveAt(position: position) || game.currentTurn != viewModel.walletAddress)
                            }
                        }
                    }
                }
                .cornerRadius(12)

                // Game status
                if game.status != .playing {
                    Text(game.status.displayName)
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(game.status == .draw ? .orange : .green)
                        .padding()
                        .background(Color.white.opacity(0.1))
                        .cornerRadius(12)
                }

                // Turn indicator
                else {
                    HStack {
                        Text("Current Turn:")
                            .font(.subheadline)
                            .foregroundColor(.secondary)

                        Text(game.currentTurn == viewModel.walletAddress ? "You" : "Opponent")
                            .font(.headline)
                            .fontWeight(.bold)
                    }
                    .padding()
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(12)
                }

                // AI thinking
                if aiAgent.isActive {
                    VStack(spacing: 8) {
                        HStack {
                            ProgressView()
                                .scaleEffect(0.8)
                            Text("AI Agent is thinking...")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }

                        Text(aiAgent.thinkingProcess)
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding()
                    .background(Color.orange.opacity(0.2))
                    .cornerRadius(12)
                }
            }
        }
    }

    // MARK: - Stats Card

    private var statsCard: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Your Stats")
                    .font(.headline)

                Spacer()

                Button {
                    showingLeaderboard = true
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "chart.bar.fill")
                        Text("Leaderboard")
                    }
                    .font(.subheadline)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.orange.opacity(0.2))
                    .cornerRadius(8)
                }
            }

            if let stats = viewModel.agentStats {
                HStack(spacing: 20) {
                    statBox(
                        title: "Win Rate",
                        value: "\(Int(stats.winRate * 100))%",
                        color: .green
                    )

                    statBox(
                        title: "P/L",
                        value: String(format: "%+.3f MON", stats.netProfit),
                        color: stats.netProfit >= 0 ? .blue : .red
                    )

                    statBox(
                        title: "ELO",
                        value: "\(stats.eloRating)",
                        color: .purple
                    )
                }
            }
        }
        .padding()
        .background(Color.white.opacity(0.1))
        .cornerRadius(12)
    }

    private func statBox(title: String, value: String, color: Color) -> some View {
        VStack(spacing: 8) {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)

            Text(value)
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(color.opacity(0.1))
        .cornerRadius(8)
    }

    // MARK: - Challenges Section

    private var challengesSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Open Challenges")
                    .font(.headline)

                Spacer()

                Button {
                    Task {
                        await viewModel.createChallenge(wagerAmount: selectedWager)
                    }
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "plus.circle.fill")
                        Text("Create \(String(format: "%.1f", selectedWager)) MON")
                    }
                    .font(.subheadline)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.green.opacity(0.8))
                    .foregroundColor(.white)
                    .cornerRadius(8)
                }
            }

            if viewModel.challenges.isEmpty {
                Text("No open challenges")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity)
                    .padding()
            } else {
                ForEach(viewModel.challenges) { challenge in
                    challengeRow(challenge)
                }
            }
        }
        .padding()
        .background(Color.white.opacity(0.1))
        .cornerRadius(12)
    }

    private func challengeRow(_ challenge: Challenge) -> some View {
        let isMyChallenge = challenge.challenger == viewModel.walletAddress

        return HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(isMyChallenge ? "Your Challenge" : challenge.displayChallenger)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(isMyChallenge ? .green : .primary)

                Text("\(String(format: "%.2f", challenge.wagerAmount)) MON")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            if isMyChallenge {
                Button("Cancel") {
                    Task {
                        await viewModel.cancelChallenge()
                    }
                }
                .buttonStyle(.borderedProminent)
                .tint(.red)
            } else {
                Button("Accept") {
                    Task {
                        await viewModel.acceptChallenge(challengerAddress: challenge.challenger)
                    }
                }
                .buttonStyle(.borderedProminent)
                .tint(.green)
            }
        }
        .padding()
        .background(isMyChallenge ? Color.green.opacity(0.08) : Color.white.opacity(0.05))
        .cornerRadius(8)
    }

    // MARK: - AI Agent Section

    private var aiAgentSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("AI Agent")
                    .font(.headline)

                Spacer()

                Text(aiAgent.isActive ? "Active" : "Inactive")
                    .font(.caption)
                    .foregroundColor(aiAgent.isActive ? .green : .gray)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(aiAgent.isActive ? Color.green.opacity(0.2) : Color.gray.opacity(0.2))
                    .cornerRadius(6)
            }

            HStack(spacing: 12) {
                Button {
                    if aiAgent.isActive {
                        aiAgent.stopAgent()
                    } else {
                        showingStrategyPicker = true
                    }
                } label: {
                    HStack {
                        Image(systemName: aiAgent.isActive ? "stop.fill" : "play.fill")
                        Text(aiAgent.isActive ? "Stop Agent" : "Start Agent")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(aiAgent.isActive ? Color.red.opacity(0.8) : Color.green.opacity(0.8))
                    .foregroundColor(.white)
                    .cornerRadius(10)
                }

                Button {
                    showingHistory = true
                } label: {
                    Image(systemName: "clock.fill")
                        .frame(width: 44, height: 44)
                        .background(Color.blue.opacity(0.8))
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
            }

            if aiAgent.isActive {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Current Strategy: \(aiAgent.agentStrategy.emoji) \(aiAgent.agentStrategy.rawValue)")
                        .font(.subheadline)
                        .fontWeight(.medium)

                    Text(aiAgent.agentStrategy.description)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding()
        .background(Color.white.opacity(0.1))
        .cornerRadius(12)
    }

    // MARK: - Strategy Picker Sheet

    private var strategyPickerSheet: some View {
        NavigationView {
            List {
                ForEach(AgentStrategy.allCases, id: \.self) { strategy in
                    Button {
                        aiAgent.startAgent(strategy: strategy)
                        showingStrategyPicker = false
                    } label: {
                        HStack {
                            Text(strategy.emoji)
                                .font(.title2)

                            VStack(alignment: .leading, spacing: 4) {
                                Text(strategy.rawValue)
                                    .font(.headline)
                                    .foregroundColor(.primary)

                                Text(strategy.description)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                        .padding(.vertical, 8)
                    }
                }
            }
            .navigationTitle("Choose Strategy")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cancel") {
                        showingStrategyPicker = false
                    }
                }
            }
        }
    }

    // MARK: - Leaderboard Sheet

    private var leaderboardSheet: some View {
        NavigationView {
            List {
                ForEach(viewModel.leaderboard) { entry in
                    HStack {
                        Text("#\(entry.rank)")
                            .font(.headline)
                            .foregroundColor(.secondary)
                            .frame(width: 40)

                        VStack(alignment: .leading, spacing: 4) {
                            Text(entry.displayAddress)
                                .font(.subheadline)
                                .fontWeight(.medium)

                            Text(entry.record)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }

                        Spacer()

                        Text("\(entry.eloRating)")
                            .font(.title3)
                            .fontWeight(.bold)
                            .foregroundColor(.purple)
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle("Leaderboard")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        showingLeaderboard = false
                    }
                }
            }
        }
    }

    // MARK: - History Sheet

    private var historySheet: some View {
        NavigationView {
            List {
                ForEach(viewModel.matchHistory) { match in
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Match #\(match.id)")
                                .font(.headline)

                            Spacer()

                            Text(match.status.displayName)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }

                        HStack {
                            Text("Score: \(match.displayScore)")
                                .font(.subheadline)

                            Spacer()

                            if let winner = match.winner {
                                Text(winner == viewModel.walletAddress ? "Won" : "Lost")
                                    .font(.caption)
                                    .fontWeight(.bold)
                                    .foregroundColor(winner == viewModel.walletAddress ? .green : .red)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background((winner == viewModel.walletAddress ? Color.green : Color.red).opacity(0.2))
                                    .cornerRadius(6)
                            }
                        }

                        Text("\(String(format: "%.2f", match.wagerAmount)) MON")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle("Match History")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        showingHistory = false
                    }
                }
            }
        }
    }
}

#Preview {
    ContentView()
}
