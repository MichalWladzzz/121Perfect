//
//  PlayerProfileView.swift
//  121Perfect
//
//  Created by Michał Władziński on 24/05/2026.
//

import SwiftUI

struct PlayerProfileView: View{
    let player: Player
    private var playerInitial: String{
        String(player.name.prefix(1)).uppercased()
    }
    
    private var playerRank: String{
        switch player.currentLevel{
        case 140...:
            return "Koxunio"
        case 130...:
            return "Snajper"
        case 125...:
            return "Pan tufny"
        default:
            return "Żółtodziób"
        }
    }
    
    private var profileColor: Color {
        switch player.themeColorName {
        case "green": return .green
        case "red": return .red
        case "purple": return .purple
        case "orange": return .orange
        case "pink": return .pink
        default: return .blue
        }
    }
    
    var body: some View{
        ZStack{
            LinearGradient(
                colors: [
                    Color(red: 0.07, green: 0.09, blue: 0.14),
                    Color(red: 0.13, green: 0.16, blue: 0.24)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            ScrollView{
                VStack(spacing: 24){
                    headerSection
                    statSection
                    actionSection
                }
            }
        }
    }
    
    private var headerSection: some View{
        VStack{
            	Text(playerEmoji)
                .font(.system(size: 54, weight: .black, design: .rounded))
                .foregroundStyle(.white)
                .frame(width: 110, height: 110)
                .background(
                    Circle()
                        .fill(profileColor.gradient)
                        .shadow(color: profileColor.opacity(0.45), radius: 18, y: 8)
                )
            
            VStack{
                Text(displayName)
                    .font(.system(size: 32, weight: .black, design: .rounded))
                    .foregroundStyle(profileColor)
                Text(playerRank)
                    .font(.headline)
                    .foregroundStyle(profileColor)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 26)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 28))
    }
    
    private var statSection: some View{
        LazyVGrid(
        columns: [
            GridItem(.flexible()),
            GridItem(.flexible())
        ],
        spacing: 14
        ) {
            statCard(
                title: "Poziom",
                value: "\(player.currentLevel)",
                icon: "target"
            )
            statCard(
                title: "Wygrane legi",
                value: "\(player.legsWon)",
                icon: "bolt.fill"
            )
            statCard(
                title: "Najlepsze zamknięcie",
                value: player.highestSingleRoundCheckout > 0 ? "\(player.highestSingleRoundCheckout)" : "-",
                icon: "scope"
            )
        }
        
    }
    
    private func statCard(title: String, value: String, icon: String) -> some View {
            VStack(alignment: .leading, spacing: 10) {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundStyle(profileColor)

                Text(title)
                    .font(.caption.bold())
                    .foregroundStyle(.white.opacity(0.6))

                Text(value)
                    .font(.headline.bold())
                    .foregroundStyle(.white)
                    .lineLimit(2)
                    .minimumScaleFactor(0.75)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .frame(height: 118)
            .padding(16)
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 20))
        }
    private var actionSection: some View {
        NavigationLink {
            GameMainView(player: player)
        } label: {
            Label("Graj teraz", systemImage: "play.fill")
                .font(.headline)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(profileColor)
                .clipShape(RoundedRectangle(cornerRadius: 18))
        }
    }
    private var playerEmoji: String {
        let firstPart = player.name.split(separator: " ").first.map(String.init) ?? ""

        if firstPart.unicodeScalars.contains(where: { $0.properties.isEmojiPresentation || $0.properties.isEmoji }) {
            return firstPart
        }

        return "🎯"
    }

    private var displayName: String {
        let parts = player.name.split(separator: " ", maxSplits: 1).map(String.init)

        if parts.count == 2,
           parts[0].unicodeScalars.contains(where: { $0.properties.isEmojiPresentation || $0.properties.isEmoji }) {
            return parts[1]
        }

        return player.name
    }
}

#Preview{
    PlayerProfileView(player: Player(name: "Ziutek"))
}
