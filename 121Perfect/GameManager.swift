import Foundation
import Observation

@Observable
final class Dart121GameManager {
    private struct GameSnapshot {
        let currentScore: Int
        let currentRound: Int
        let level: Int
        let legsWon: Int
        let highestSingleRoundCheckout: Int
    }

    let player: Player

    private(set) var currentScore: Int
    private(set) var currentRound = 1
    private(set) var level: Int
    private(set) var lastScore: Int?

    var wonTrigger = UUID()
    var lostTrigger = UUID()

    var canUndo: Bool {
        !history.isEmpty
    }

    private var history: [GameSnapshot] = []

    init(player: Player) {
        self.player = player
        self.level = player.currentLevel
        self.currentScore = player.currentLevel
    }

    func registerRoundScore(points: Int) {
        guard isValidScore(points) else { return }
        lastScore = points
        saveSnapshot()

        let remainingScore = currentScore - points

        if isBust(remainingScore) {
            finishAttemptAsFailure()
            return
        }

        currentScore = remainingScore

        if remainingScore == 0 {
            finishAttemptAsSuccess(closedWith: points)
            return
        }

        advanceRoundOrFail()
    }

    func undoLastMove() {
        guard let snapshot = history.popLast() else { return }
        restore(snapshot)
    } 

    private func isValidScore(_ points: Int) -> Bool {
        points >= 0 && points <= 180
    }

    private func isBust(_ score: Int) -> Bool {
        score < 0 || score == 1
    }

    private func saveSnapshot() {
        history.append(
            GameSnapshot(
                currentScore: currentScore,
                currentRound: currentRound,
                level: level,
                legsWon: player.legsWon,
                highestSingleRoundCheckout: player.highestSingleRoundCheckout
            )
        )
    }

    private func restore(_ snapshot: GameSnapshot) {
        currentScore = snapshot.currentScore
        currentRound = snapshot.currentRound
        level = snapshot.level

        player.legsWon = snapshot.legsWon
        player.highestSingleRoundCheckout = snapshot.highestSingleRoundCheckout
        player.currentLevel = snapshot.level
    }

    private func advanceRoundOrFail() {
        if currentRound < 3 {
            currentRound += 1
        } else {
            finishAttemptAsFailure()
        }
    }

    private func finishAttemptAsSuccess(closedWith points: Int) {
        wonTrigger = UUID()

        updateHighestSingleRoundCheckout(with: points)

        player.legsWon += 1
        level += 1
        player.currentLevel = level

        startNextAttempt()
    }

    private func finishAttemptAsFailure() {
        lostTrigger = UUID()

        if level > 121 {
            level -= 1
        }

        player.currentLevel = level
        startNextAttempt()
    }

    private func updateHighestSingleRoundCheckout(with points: Int) {
        guard points > player.highestSingleRoundCheckout else { return }
        player.highestSingleRoundCheckout = points
    }

    private func startNextAttempt() {
        currentRound = 1
        currentScore = level
    }
}
