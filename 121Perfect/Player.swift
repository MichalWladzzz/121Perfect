// Player.swift

import Foundation
import SwiftData

@Model
final class Player {
    @Attribute(.unique) var id: UUID
    var name: String
    var legsWon: Int    // tylko rośnie — licznik wygranych legów
    var currentLevel: Int  // aktualny poziom gry (121, 122, 123...), może maleć

    init(name: String) {
        self.id = UUID()
        self.name = name
        self.legsWon = 0
        self.currentLevel = 121
    }
}
