//
//  AddPlayerView.swift
//  121Perfect
//
//  Created by Michał Władziński on 21/05/2026.
//

import SwiftUI

struct AddPlayerView: View{
    @Environment(\.dismiss) private var dismiss
    @State private var playerName = ""
    let emojis = ["🎯", "🎲", "🏆", "👤", "🔥"]
    @State private var selectedEmoji: String = "🎯"
    
    let onSave: (String) -> Void
    var body: some View{
        NavigationStack{
            Form{
                Section(header: Text("Dodaj nowego gracza")){
                    TextField("Wpisz imię", text: $playerName)
                }
                Section(header: Text("Wybierz ikonę gracza")){
                    Picker("Ikona", selection: $selectedEmoji) {
                                // Pętla przechodzi przez wszystkie emotki i tworzy dla nich kafelki
                                ForEach(emojis, id: \.self) { emoji in
                                    Text(emoji)
                                        .tag(emoji)
                                }
                            }
                            .pickerStyle(.segmented)
                            .padding(.vertical, 5)
                }
            }
            .navigationTitle("Nowy gracz")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar{
                ToolbarItem(placement: .cancellationAction){
                    Button("Anuluj"){
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction){
                    Button("Zapisz") {
                        let cleanedName = playerName.trimmingCharacters(in: .whitespacesAndNewlines)
                        
                        if !cleanedName.isEmpty {
                            let fullNameWithEmoji = "\(selectedEmoji) \(cleanedName)"
                            onSave(fullNameWithEmoji)
                            dismiss()
                        }
                    }
                    .disabled(playerName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    
                }
            }
        }
    }
}
