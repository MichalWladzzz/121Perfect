// GameManager.swift

import Foundation
import Observation

@Observable
class Dart121GameManager {
    private struct GameSnapshot {
        let score: Int
        let round: Int
        let level: Int
        let legsWon: Int
    }

    let player: Player

    var currentScore: Int
    var currentRound: Int = 1
    var level: Int

    var wonTrigger: UUID = UUID()
    var lostTrigger: UUID = UUID()

    var canUndo: Bool = false

    private var history: [GameSnapshot] = [] {
        didSet { canUndo = !history.isEmpty }
    }

    init(player: Player) {
        self.player = player
        self.level = player.currentLevel  // wyliczony z osobnego pola
        self.currentScore = player.currentLevel
    }

    func registerRoundScore(points: Int) {
        guard points > 0 else { return }

        history.append(GameSnapshot(
            score: currentScore,
            round: currentRound,
            level: level,
            legsWon: player.legsWon
        ))

        let newScore = currentScore - points

        if newScore < 0 || newScore == 1 {
            handleFailure()
            return
        }

        currentScore = newScore

        if currentScore == 0 {
            handleSuccess()
            return
        }

        nextRoundOrFailure()
    }

    func undoLastMove() {
        guard let snapshot = history.popLast() else { return }

        currentScore = snapshot.score
        currentRound = snapshot.round
        level = snapshot.level
        player.legsWon = snapshot.legsWon  // przywróć dokładną liczbę wygranych

    }

    private func nextRoundOrFailure() {
        if currentRound < 3 {
            currentRound += 1
        } else {
            handleFailure()
        }
    }

    private func handleSuccess() {
        wonTrigger = UUID()  // zawsze nowa wartość = zawsze odpala onChange
        player.legsWon += 1
        level += 1
        player.currentLevel = level
        startNewAttempt()
    }

    private func handleFailure() {
        lostTrigger = UUID()
        if level > 121 {
            level -= 1
            player.currentLevel = level
        }
        startNewAttempt()
    }

    private func startNewAttempt() {
        currentRound = 1
        currentScore = level
    }
}
