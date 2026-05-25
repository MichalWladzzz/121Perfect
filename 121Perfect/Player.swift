import Foundation
import SwiftData

@Model
final class Player {
    @Attribute(.unique) var id: UUID
    var name: String
    var emoji: String
    var themeColorName: String
    var favoriteDouble: String
    var note: String
    var legsWon: Int
    var currentLevel: Int
    var highestSingleRoundCheckout: Int

    init(
        name: String,
        emoji: String = "🎯",
        themeColorName: String = "blue",
        favoriteDouble: String = "D20",
        note: String = "",
        currentLevel: Int = 121
    ) {
        self.id = UUID()
        self.name = name
        self.emoji = emoji
        self.themeColorName = themeColorName
        self.favoriteDouble = favoriteDouble
        self.note = note
        self.legsWon = 0
        self.currentLevel = currentLevel
        self.highestSingleRoundCheckout = 0
    }
}
