//
//  _21PerfectApp.swift
//  121Perfect
//
//  Created by Michał Władziński on 21/05/2026.
//

import SwiftUI
import SwiftData

@main
struct _21PerfectApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        // To jest kluczowe – bez tego SwiftData zgłosi błąd w ContentView!
        .modelContainer(for: Player.self)
    }
}
