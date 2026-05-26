//
//  ContentView.swift
//  ScoreTracker
//
//  Created by Jeremy M. Reed on 5/25/26.
//

import Combine
import SwiftData
import SwiftUI

#if os(iOS)
import UIKit
#elseif os(macOS)
import AppKit
#endif

struct ContentView: View {
    var body: some View {
        NavigationStack {
            HomeView()
        }
    }
}

private struct HomeView: View {
    var body: some View {
        ZStack {
            AppBackground()

            VStack(spacing: 28) {
                VStack(spacing: 10) {
                    Text("ScoreTracker")
                        .font(.system(size: 52, weight: .black, design: .rounded))
                        .minimumScaleFactor(0.7)
                    Text("Two-player scoring, built for fast casual games.")
                        .font(.title3.weight(.medium))
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .accessibilityElement(children: .combine)

                VStack(spacing: 14) {
                    NavigationLink {
                        GameSetupView()
                    } label: {
                        HomeActionLabel(title: "Start Game", systemImage: "play.fill", tint: .orange)
                    }

                    NavigationLink {
                        HistoryView()
                    } label: {
                        HomeActionLabel(title: "Game History", systemImage: "clock.arrow.circlepath", tint: .blue)
                    }
                }
                .frame(maxWidth: 420)
            }
            .padding(32)
        }
        .navigationTitle("")
    }
}

private struct HomeActionLabel: View {
    let title: String
    let systemImage: String
    let tint: Color

    var body: some View {
        Label(title, systemImage: systemImage)
            .font(.title2.bold())
            .frame(maxWidth: .infinity, minHeight: 72)
            .foregroundStyle(.white)
            .background(tint.gradient, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            .shadow(color: tint.opacity(0.3), radius: 14, y: 8)
    }
}

private struct GameSetupView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \PlayerProfile.lastUsedAt, order: .reverse) private var profiles: [PlayerProfile]

    @State private var playerOneName = ""
    @State private var playerTwoName = ""
    @State private var targetScore = 21
    @State private var winBy = 2
    @State private var isGameActive = false

    var body: some View {
        ZStack {
            AppBackground()

            Form {
                Section("Players") {
                    TextField("Player One", text: $playerOneName)
                    TextField("Player Two", text: $playerTwoName)
                }

                if !profiles.isEmpty {
                    Section("Recent Players") {
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 130), spacing: 8)], spacing: 8) {
                            ForEach(profiles.prefix(8)) { profile in
                                Button(profile.name) {
                                    assignRecentPlayer(profile.name)
                                }
                                .buttonStyle(.bordered)
                            }
                        }
                        .padding(.vertical, 6)
                    }
                }

                Section("Winning Rule") {
                    Stepper("Target Score: \(targetScore)", value: $targetScore, in: 1...999)
                    Stepper("Win By: \(winBy)", value: $winBy, in: 1...99)
                }

                Section {
                    Button {
                        rememberPlayers()
                        isGameActive = true
                    } label: {
                        Label("Start Game", systemImage: "play.fill")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                    }
                    .disabled(trimmedPlayerOne.isEmpty || trimmedPlayerTwo.isEmpty)
                }
            }
            .scrollContentBackground(.hidden)
            .frame(maxWidth: 640)
        }
        .navigationTitle("New Game")
        .navigationDestination(isPresented: $isGameActive) {
            ScoreboardView(
                playerOneName: trimmedPlayerOne,
                playerTwoName: trimmedPlayerTwo,
                targetScore: targetScore,
                winBy: winBy
            )
        }
        .onAppear(perform: prefillNames)
    }

    private var trimmedPlayerOne: String {
        playerOneName.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var trimmedPlayerTwo: String {
        playerTwoName.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func prefillNames() {
        guard playerOneName.isEmpty, playerTwoName.isEmpty else { return }
        playerOneName = profiles.first?.name ?? "Player One"
        playerTwoName = profiles.dropFirst().first?.name ?? "Player Two"
    }

    private func assignRecentPlayer(_ name: String) {
        if trimmedPlayerOne.isEmpty || trimmedPlayerOne == "Player One" {
            playerOneName = name
        } else {
            playerTwoName = name
        }
    }

    private func rememberPlayers() {
        for name in [trimmedPlayerOne, trimmedPlayerTwo] where !name.isEmpty {
            if let profile = profiles.first(where: { $0.name.localizedCaseInsensitiveCompare(name) == .orderedSame }) {
                profile.name = name
                profile.lastUsedAt = .now
            } else {
                modelContext.insert(PlayerProfile(name: name))
            }
        }
    }
}

private struct ScoreboardView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let playerOneName: String
    let playerTwoName: String
    let targetScore: Int
    let winBy: Int

    @State private var playerOneScore = 0
    @State private var playerTwoScore = 0
    @State private var startedAt = Date.now
    @State private var elapsedBeforePause: TimeInterval = 0
    @State private var runningSince = Date.now
    @State private var isPaused = false
    @State private var events: [ScoreEventDraft] = []
    @State private var winnerName: String?
    @State private var showingResetConfirmation = false
    @State private var didSave = false
    @State private var pulsePlayerIndex: Int?
    @State private var now = Date.now

    var body: some View {
        ZStack {
            AppBackground()

            VStack(spacing: 18) {
                ScoreboardHeader(
                    elapsedSeconds: currentElapsed,
                    isPaused: isPaused,
                    targetScore: targetScore,
                    winBy: winBy,
                    onPauseToggle: togglePause,
                    onReset: { showingResetConfirmation = true }
                )

                GeometryReader { proxy in
                    let isWide = proxy.size.width > 760
                    Group {
                        if isWide {
                            HStack(spacing: 16) {
                                playerPanel(index: 1, name: playerOneName, score: playerOneScore, tint: .orange)
                                playerPanel(index: 2, name: playerTwoName, score: playerTwoScore, tint: .blue)
                            }
                        } else {
                            VStack(spacing: 16) {
                                playerPanel(index: 1, name: playerOneName, score: playerOneScore, tint: .orange)
                                playerPanel(index: 2, name: playerTwoName, score: playerTwoScore, tint: .blue)
                            }
                        }
                    }
                }
            }
            .padding()

            if let winnerName {
                WinnerOverlay(winnerName: winnerName, onDone: finishAndDismiss)
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .navigationBarBackButtonHidden()
        .alert("Reset this game?", isPresented: $showingResetConfirmation) {
            Button("Cancel", role: .cancel) {}
            Button("Reset", role: .destructive) {
                dismiss()
            }
        } message: {
            Text("This game has not been saved. The current scores and timeline will be discarded.")
        }
        .onAppear {
            startedAt = .now
            runningSince = .now
            now = .now
        }
        .onReceive(Timer.publish(every: 1, on: .main, in: .common).autoconnect()) { date in
            guard !isPaused else { return }
            now = date
        }
    }

    private var currentElapsed: TimeInterval {
        if isPaused {
            elapsedBeforePause
        } else {
            elapsedBeforePause + Date.now.timeIntervalSince(runningSince)
        }
    }

    private func playerPanel(index: Int, name: String, score: Int, tint: Color) -> some View {
        PlayerScorePanel(
            name: name,
            score: score,
            tint: tint,
            isWinner: winnerName == name,
            shouldPulse: pulsePlayerIndex == index,
            isLocked: winnerName != nil,
            onIncrement: { changeScore(for: index, delta: 1) },
            onDecrement: { changeScore(for: index, delta: -1) }
        )
    }

    private func changeScore(for playerIndex: Int, delta: Int) {
        guard winnerName == nil else { return }
        if isPaused { togglePause() }

        if playerIndex == 1 {
            playerOneScore += delta
        } else {
            playerTwoScore += delta
        }

        let name = playerIndex == 1 ? playerOneName : playerTwoName
        events.append(
            ScoreEventDraft(
                playerIndex: playerIndex,
                playerName: name,
                delta: delta,
                playerOneScore: playerOneScore,
                playerTwoScore: playerTwoScore,
                occurredAt: .now,
                elapsedSeconds: currentElapsed
            )
        )

        GameFeedback.scoreChanged()
        animateScoreChange(for: playerIndex)
        evaluateWinner()
    }

    private func animateScoreChange(for playerIndex: Int) {
        guard !reduceMotion else { return }
        withAnimation(.spring(response: 0.28, dampingFraction: 0.38)) {
            pulsePlayerIndex = playerIndex
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.34) {
            withAnimation(.easeOut(duration: 0.18)) {
                pulsePlayerIndex = nil
            }
        }
    }

    private func evaluateWinner() {
        let lead = abs(playerOneScore - playerTwoScore)
        guard lead >= winBy else { return }

        if playerOneScore >= targetScore, playerOneScore > playerTwoScore {
            declareWinner(playerOneName)
        } else if playerTwoScore >= targetScore, playerTwoScore > playerOneScore {
            declareWinner(playerTwoName)
        }
    }

    private func declareWinner(_ name: String) {
        guard winnerName == nil else { return }
        if !isPaused { togglePause() }
        withAnimation(.spring(response: 0.45, dampingFraction: 0.72)) {
            winnerName = name
        }
        GameFeedback.winner()
        saveGame(winner: name)
    }

    private func togglePause() {
        if isPaused {
            runningSince = .now
            now = .now
            isPaused = false
        } else {
            elapsedBeforePause = currentElapsed
            now = .now
            isPaused = true
        }
    }

    private func saveGame(winner: String) {
        guard !didSave else { return }
        didSave = true

        let record = GameRecord(
            playerOneName: playerOneName,
            playerTwoName: playerTwoName,
            playerOneScore: playerOneScore,
            playerTwoScore: playerTwoScore,
            targetScore: targetScore,
            winBy: winBy,
            winnerName: winner,
            startedAt: startedAt,
            endedAt: .now,
            durationSeconds: currentElapsed
        )

        record.events = events.map {
            ScoreEvent(
                playerIndex: $0.playerIndex,
                playerName: $0.playerName,
                delta: $0.delta,
                playerOneScore: $0.playerOneScore,
                playerTwoScore: $0.playerTwoScore,
                occurredAt: $0.occurredAt,
                elapsedSeconds: $0.elapsedSeconds
            )
        }

        modelContext.insert(record)
    }

    private func finishAndDismiss() {
        dismiss()
    }
}

private struct ScoreboardHeader: View {
    let elapsedSeconds: TimeInterval
    let isPaused: Bool
    let targetScore: Int
    let winBy: Int
    let onPauseToggle: () -> Void
    let onReset: () -> Void

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Target \(targetScore)")
                        .font(.headline)
                    Text("Win by \(winBy)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Text(formatDuration(elapsedSeconds))
                .font(.system(.title, design: .monospaced, weight: .bold))
                .contentTransition(.numericText())
                .accessibilityLabel("Elapsed time \(formatAccessibleDuration(elapsedSeconds))")

                Spacer()

                HStack(spacing: 10) {
                    Button(action: onPauseToggle) {
                        Image(systemName: isPaused ? "play.fill" : "pause.fill")
                            .frame(width: 36, height: 36)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(isPaused ? .green : .secondary)
                    .accessibilityLabel(isPaused ? "Resume game" : "Pause game")

                    Button(role: .destructive, action: onReset) {
                        Image(systemName: "arrow.counterclockwise")
                            .frame(width: 36, height: 36)
                    }
                    .buttonStyle(.bordered)
                    .accessibilityLabel("Reset game")
                }
            }
            .padding(14)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
        }
    }
}

private struct PlayerScorePanel: View {
    let name: String
    let score: Int
    let tint: Color
    let isWinner: Bool
    let shouldPulse: Bool
    let isLocked: Bool
    let onIncrement: () -> Void
    let onDecrement: () -> Void

    var body: some View {
        VStack(spacing: 18) {
            Text(name)
                .font(.title2.bold())
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .foregroundStyle(.secondary)

            Text(score.formatted())
                .font(.system(size: 104, weight: .black, design: .rounded))
                .minimumScaleFactor(0.35)
                .lineLimit(1)
                .foregroundStyle(shouldPulse ? Color.white : tint)
                .scaleEffect(shouldPulse ? 1.18 : 1)
                .shadow(color: shouldPulse ? tint.opacity(0.65) : .clear, radius: 22)
                .contentTransition(.numericText())
                .accessibilityLabel("\(name) score \(score)")

            HStack(spacing: 14) {
                Button(action: onDecrement) {
                    Image(systemName: "minus")
                        .font(.title2.bold())
                        .frame(maxWidth: .infinity, minHeight: 62)
                }
                .buttonStyle(.bordered)
                .disabled(isLocked)
                .accessibilityLabel("Subtract one point from \(name)")

                Button(action: onIncrement) {
                    Image(systemName: "plus")
                        .font(.title2.bold())
                        .frame(maxWidth: .infinity, minHeight: 62)
                }
                .buttonStyle(.borderedProminent)
                .tint(tint)
                .disabled(isLocked)
                .accessibilityLabel("Add one point to \(name)")
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .stroke(isWinner ? tint : tint.opacity(0.35), lineWidth: isWinner ? 5 : 1)
        }
    }
}

private struct WinnerOverlay: View {
    let winnerName: String
    let onDone: () -> Void

    var body: some View {
        ZStack {
            Rectangle()
                .fill(.black.opacity(0.5))
                .ignoresSafeArea()

            VStack(spacing: 18) {
                Image(systemName: "trophy.fill")
                    .font(.system(size: 64))
                    .foregroundStyle(.yellow)
                Text("\(winnerName) Wins")
                    .font(.system(size: 44, weight: .black, design: .rounded))
                    .multilineTextAlignment(.center)
                    .minimumScaleFactor(0.55)
                Button("Done", action: onDone)
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
            }
            .padding(32)
            .frame(maxWidth: 440)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            .padding()
        }
        .accessibilityElement(children: .contain)
    }
}

private struct HistoryView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \GameRecord.endedAt, order: .reverse) private var games: [GameRecord]
    @State private var showingDeleteAllConfirmation = false

    var body: some View {
        ZStack {
            AppBackground()

            if games.isEmpty {
                ContentUnavailableView("No Games Yet", systemImage: "clock", description: Text("Finished games will appear here."))
            } else {
                List {
                    ForEach(games) { game in
                        NavigationLink {
                            GameDetailView(game: game)
                        } label: {
                            GameHistoryRow(game: game)
                        }
                    }
                    .onDelete(perform: deleteGames)
                }
                .scrollContentBackground(.hidden)
            }
        }
        .navigationTitle("History")
        .toolbar {
            if !games.isEmpty {
                Button(role: .destructive) {
                    showingDeleteAllConfirmation = true
                } label: {
                    Label("Delete History", systemImage: "trash")
                }
            }
        }
        .alert("Delete all history?", isPresented: $showingDeleteAllConfirmation) {
            Button("Cancel", role: .cancel) {}
            Button("Delete", role: .destructive, action: deleteAllGames)
        } message: {
            Text("This permanently removes every saved game and timeline from this device.")
        }
    }

    private func deleteGames(at offsets: IndexSet) {
        for offset in offsets {
            modelContext.delete(games[offset])
        }
    }

    private func deleteAllGames() {
        for game in games {
            modelContext.delete(game)
        }
    }
}

private struct GameHistoryRow: View {
    let game: GameRecord

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("\(game.playerOneName) vs \(game.playerTwoName)")
                    .font(.headline)
                    .lineLimit(1)
                Spacer()
                Text("\(game.playerOneScore)-\(game.playerTwoScore)")
                    .font(.headline.monospacedDigit())
            }

            HStack {
                Label(game.winnerName, systemImage: "trophy.fill")
                    .foregroundStyle(.secondary)
                Spacer()
                Text(game.endedAt, style: .date)
                    .foregroundStyle(.secondary)
            }
            .font(.subheadline)
        }
        .padding(.vertical, 6)
    }
}

private struct GameDetailView: View {
    let game: GameRecord

    private var orderedEvents: [ScoreEvent] {
        game.events.sorted { $0.occurredAt < $1.occurredAt }
    }

    var body: some View {
        List {
            Section {
                LabeledContent("Winner", value: game.winnerName)
                LabeledContent("Final Score", value: "\(game.playerOneScore)-\(game.playerTwoScore)")
                LabeledContent("Duration", value: formatDuration(game.durationSeconds))
                LabeledContent("Target", value: "\(game.targetScore), win by \(game.winBy)")
                LabeledContent("Finished", value: game.endedAt.formatted(date: .abbreviated, time: .shortened))
            }

            Section("Timeline") {
                if orderedEvents.isEmpty {
                    Text("No score changes were recorded.")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(orderedEvents) { event in
                        HStack(spacing: 12) {
                            Text(event.delta > 0 ? "+1" : "-1")
                                .font(.headline.monospacedDigit())
                                .foregroundStyle(event.playerIndex == 1 ? .orange : .blue)
                                .frame(width: 42, alignment: .leading)

                            VStack(alignment: .leading, spacing: 4) {
                                Text(event.playerName)
                                    .font(.headline)
                                Text(formatDuration(event.elapsedSeconds))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }

                            Spacer()

                            Text("\(event.playerOneScore)-\(event.playerTwoScore)")
                                .font(.headline.monospacedDigit())
                        }
                    }
                }
            }
        }
        .navigationTitle("Game Detail")
    }
}

private struct AppBackground: View {
    var body: some View {
        LinearGradient(
            colors: [
                Color.orange.opacity(0.18),
                platformBackgroundColor,
                Color.blue.opacity(0.18)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }
}

private var platformBackgroundColor: Color {
    #if os(iOS)
    Color(uiColor: .systemBackground)
    #elseif os(macOS)
    Color(nsColor: .windowBackgroundColor)
    #else
    Color(.background)
    #endif
}

private func formatDuration(_ seconds: TimeInterval) -> String {
    let totalSeconds = max(0, Int(seconds.rounded(.down)))
    let minutes = totalSeconds / 60
    let seconds = totalSeconds % 60
    return "\(minutes):\(String(format: "%02d", seconds))"
}

private func formatAccessibleDuration(_ seconds: TimeInterval) -> String {
    let totalSeconds = max(0, Int(seconds.rounded(.down)))
    let minutes = totalSeconds / 60
    let seconds = totalSeconds % 60
    return "\(minutes) minutes, \(seconds) seconds"
}

#Preview {
    ContentView()
        .modelContainer(for: [
            PlayerProfile.self,
            GameRecord.self,
            ScoreEvent.self
        ], inMemory: true)
}
