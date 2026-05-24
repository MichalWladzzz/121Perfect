

//
//  EditPlayerVIEW.swift
//  121Perfect
//
//  Created by Michał Władziński on 23/05/2026.
//
import Foundation
import SwiftUI

struct EditPlayerView: View {
    @Bindable var player: Player
    let onSave: () -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("Dane gracza") {
                    TextField("Imię", text: $player.name)
                    Stepper("Legi: \(player.legsWon)", value: $player.legsWon, in: 0...999)
                }
            }
            .navigationTitle("Edytuj gracza")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Gotowe") {
                        onSave()
                        dismiss()
                    }
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Anuluj") {
                        dismiss()
                    }
                }
            }
        }
    }
}
