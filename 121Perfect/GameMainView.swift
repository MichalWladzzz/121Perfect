import SwiftUI
import UIKit
import AVFoundation

struct GameMainView: View {
    let player: Player

    @State private var gameManager: Dart121GameManager
    @State private var inputScore = ""
    @State private var flashState: FlashState?

    // Animacja — wyświetlana wartość oddzielona od źródłowej
    @State private var displayedScore: Int = 0
    @State private var scoreOffset: CGFloat = 0
    @State private var scoreOpacity: Double = 1
    @State private var scoreBlur: Double = 0

    @State private var audioPlayer: AVAudioPlayer?
    
    init(player: Player) {
        self.player = player
        let gm = Dart121GameManager(player: player)
        _gameManager = State(initialValue: gm)
        _displayedScore = State(initialValue: gm.currentScore)
    }

    var body: some View {
        ScrollView {
            ZStack {
                backgroundGradient

                VStack {
                    topBar
                    scoreCard
                    inputPanel
                }
                .padding()
            }
            .navigationTitle(player.name)
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                UIApplication.shared.isIdleTimerDisabled = true
            }
            .onDisappear {
                UIApplication.shared.isIdleTimerDisabled = false
            }
            .onChange(of: gameManager.lostTrigger) { _, _ in
                triggerFlash(.lost)
            }
            .onChange(of: gameManager.wonTrigger) { _, _ in
                triggerFlash(.won)
            }
            .onChange(of: gameManager.currentScore) {
                animateScoreChange(to: gameManager.currentScore)
            }
        }
    }

    // MARK: - Score Card

    private var scoreCard: some View {
        VStack(spacing: 10) {
            Text("\(displayedScore)")
                .font(.system(size: 92, weight: .black, design: .rounded))
                .foregroundStyle(scoreGradient)
                .shadow(color: scoreShadowColor, radius: flashState == nil ? 18 : 22, y: 8)
                .offset(y: scoreOffset)
                .opacity(scoreOpacity)
                .blur(radius: scoreBlur)

            Text(bestCheckout(for: displayedScore))
                .font(.subheadline.bold())
                .foregroundStyle(.white.opacity(0.75))
            
            Text("Ostatni wynik: \(gameManager.lastScore ?? 0)")
                .font(.subheadline.bold())
                .foregroundStyle(.white.opacity(0.75))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 42)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 28))
    }

    // MARK: - Animacja

    private func animateScoreChange(to newScore: Int) {
        // Faza 1: stara cyfra wylatuje w dół i znika
        withAnimation(.easeIn(duration: 0.15)) {
            scoreOffset = 30
            scoreOpacity = 0
            scoreBlur = 6
        }

        // Faza 2: podmień wartość gdy jest niewidoczna, teleportuj na górę
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            displayedScore = newScore
            scoreOffset = -40
            scoreBlur = 8
            scoreOpacity = 0

            // Faza 3: nowa cyfra wjeżdża z góry ze sprężyną
            withAnimation(.spring(response: 0.42, dampingFraction: 0.68)) {
                scoreOffset = 0
                scoreOpacity = 1
                scoreBlur = 0
            }
        }
    }

    // MARK: - Reszta widoków (bez zmian)

    private var topBar: some View {
        HStack(spacing: 12) {
            infoLabel(title: "RUNDA \(gameManager.currentRound) / 3", icon: "target", alignment: .leading)
            infoLabel(title: "Legi \(player.legsWon)", icon: "bolt.fill", alignment: .trailing)
        }
        .font(.subheadline.bold())
        .foregroundStyle(.white.opacity(0.78))
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }

    private var inputPanel: some View {
        VStack(spacing: 14) {
            scoreInputDisplay
            customKeyboard
            actionButtons
        }
        .padding(16)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 24))
    }

    private var scoreInputDisplay: some View {
        Text(inputScore.isEmpty ? "Wpisz wynik" : inputScore)
            .font(.system(size: 32, weight: .bold, design: .rounded))
            .foregroundStyle(inputScore.isEmpty ? .secondary : .primary)
            .frame(maxWidth: .infinity)
            .padding()
            .background(.regularMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 18))
            .overlay {
                RoundedRectangle(cornerRadius: 18)
                    .stroke(.white.opacity(0.18), lineWidth: 1)
            }
    }

    private var customKeyboard: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 10) {
            ForEach(keyboardKeys, id: \.self) { key in
                keyboardButton(key)
            }
        }
    }

    private var actionButtons: some View {
        HStack(spacing: 12) {
            Button { gameManager.undoLastMove() } label: {
                actionLabel("Cofnij", icon: "arrow.uturn.backward")
            }
            .background(gameManager.canUndo ? Color.secondary.opacity(0.45) : Color.gray.opacity(0.25))
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .disabled(!gameManager.canUndo)

            Button {
                submitScore()
                playSound(named: "pop")
            } label: {
                actionLabel("Zatwierdź", icon: "checkmark.circle.fill")
            }
            .background(canSubmitScore ? profileColor : Color.gray.opacity(0.45))
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .disabled(!canSubmitScore)
        }
    }

    private func infoLabel(title: String, icon: String, alignment: Alignment) -> some View {
        Label(title, systemImage: icon)
            .frame(maxWidth: .infinity, alignment: alignment)
    }

    private func keyboardButton(_ key: String) -> some View {
        Button { handleKeyboardTap(key) } label: {
            Text(key)
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .frame(maxWidth: .infinity)
                .frame(height: 46)
                .background(keyBackground(for: key))
                .foregroundStyle(keyForeground(for: key))
                .clipShape(RoundedRectangle(cornerRadius: 14))
        }
        .buttonStyle(.plain)
    }

    private func actionLabel(_ title: String, icon: String) -> some View {
        Label(title, systemImage: icon)
            .font(.headline)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 15)
    }

    private func handleKeyboardTap(_ key: String) {
        switch key {
        case "⌫":
            guard !inputScore.isEmpty else { return }
            inputScore.removeLast()
        case "C":
            inputScore = ""
        default:
            guard inputScore.count < 3 else { return }
            inputScore = inputScore == "0" ? key : inputScore + key
        }
    }

    private func submitScore() {
        guard let points = Int(inputScore) else { return }
        gameManager.registerRoundScore(points: points)
        inputScore = ""
    }

    private func triggerFlash(_ state: FlashState) {
        flashState = state
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
            flashState = nil
        }
    }
    
    private func playSound(named soundName: String) {
        guard let url = Bundle.main.url(forResource: soundName, withExtension: "mp3") else {
            print("Nie znaleziono pliku dźwięku")
            return
        }

        do {
            audioPlayer = try AVAudioPlayer(contentsOf: url)
            audioPlayer?.play()
        } catch {
            print("Nie udało się odtworzyć dźwięku: \(error)")
        }
    }

    // MARK: - Helpers

    private var keyboardKeys: [String] { ["1","2","3","4","5","6","7","8","9","C","0","⌫"] }

    private var canSubmitScore: Bool {
        guard !inputScore.isEmpty, let points = Int(inputScore) else { return false }
        return points >= 0 && points <= 180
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

    private var backgroundGradient: LinearGradient {
        LinearGradient(
            colors: [Color(red: 0.07, green: 0.09, blue: 0.14), profileColor.opacity(0.38)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    private var scoreGradient: LinearGradient {
        switch flashState {
        case .lost: return LinearGradient(colors: [.red, .orange], startPoint: .top, endPoint: .bottom)
        case .won:  return LinearGradient(colors: [.green, .mint], startPoint: .top, endPoint: .bottom)
        case nil:   return LinearGradient(colors: [.white, profileColor], startPoint: .top, endPoint: .bottom)
        }
    }

    private var scoreShadowColor: Color {
        switch flashState {
        case .lost: return .red.opacity(0.55)
        case .won:  return .green.opacity(0.55)
        case nil:   return profileColor.opacity(0.45)
        }
    }

    private func keyBackground(for key: String) -> Color {
        switch key {
        case "⌫": return .orange.opacity(0.22)
        case "C":  return .red.opacity(0.22)
        default:   return profileColor.opacity(0.18)
        }
    }

    private func keyForeground(for key: String) -> Color {
        switch key {
        case "⌫": return .orange
        case "C":  return .red
        default:   return .white
        }
    }

    private enum FlashState { case won, lost }

    func bestCheckout(for score: Int) -> String {
        let checkouts: [Int: String] = [
            130: "T20 T20 D5",  129: "T19 T16 D12", 128: "T18 T14 D16",
            127: "T20 T17 D8",  126: "T19 T19 D6",  125: "25 T20 D20",
            124: "T20 T16 D8",  123: "T19 T16 D9",  122: "T18 T18 D7",
            121: "T20 T11 D14", 120: "T20 20 D20",  119: "T19 T12 D13",
            118: "T20 18 D20",  117: "T20 17 D20",  116: "T20 16 D20",
            115: "T20 15 D20",  114: "T20 14 D20",  113: "T20 13 D20",
            112: "T20 12 D20",  111: "T20 11 D20",  110: "T20 10 D20",
            109: "T19 12 D20",  108: "T20 8 D20",   107: "T19 10 D20",
            106: "T20 6 D20",   105: "T19 8 D20",   104: "T18 10 D20",
            103: "T19 6 D20",   102: "T20 10 D16",  101: "T17 10 D20",
            100: "T20 D20",     99: "T19 10 D16",   98: "T20 D19",
            97: "T19 D20",      96: "T20 D18",      95: "T19 D19",
            94: "T18 D20",      93: "T19 D18",      92: "T20 D16",
            91: "T17 D20",      90: "T18 D18",      89: "T19 D16",
            88: "T16 D20",      87: "T17 D18",      86: "T18 D16",
            85: "T15 D20",      84: "T20 D12",      83: "T17 D16",
            82: "T14 D20",      81: "T19 D12",      80: "T20 D10",
            79: "T19 D11",      78: "T18 D12",      77: "T19 D10",
            76: "T20 D8",       75: "T17 D12",      74: "T14 D16",
            73: "T19 D8",       72: "T16 D12",      71: "T13 D16",
            70: "T18 D8",       69: "T19 D6",       68: "T20 D4",
            67: "T17 D8",       66: "T10 D18",      65: "T15 D10",
            64: "T16 D8",       63: "T13 D12",      62: "T10 D16",
            61: "T15 D8",       60: "20 D20",       59: "19 D20",
            58: "18 D20",       57: "17 D20",       56: "16 D20",
            55: "15 D20",       54: "14 D20",       53: "13 D20",
            52: "12 D20",       51: "11 D20",       50: "Bull",
            49: "9 D20",        48: "16 D16",       47: "15 D16",
            46: "6 D20",        45: "13 D16",       44: "4 D20",
            43: "3 D20",        42: "10 D16",       41: "9 D16",
            40: "D20",          39: "7 D16",        38: "D19",
            37: "5 D16",        36: "D18",          35: "3 D16",
            34: "D17",          33: "1 D16",        32: "D16",
            31: "15 D8",        30: "D15",          29: "13 D8",
            28: "D14",          27: "11 D8",        26: "D13",
            25: "9 D8",         24: "D12",          23: "7 D8",
            22: "D11",          21: "5 D8",         20: "D10",
            19: "3 D8",         18: "D9",           17: "1 D8",
            16: "D8",           15: "7 D4",         14: "D7",
            13: "5 D4",         12: "D6",           11: "3 D4",
            10: "D5",           9: "1 D4",          8: "D4",
            7: "3 D2",          6: "D3",            5: "1 D2",
            4: "D2",            3: "1 D1",          2: "D1"
        ]
        return checkouts[score] ?? "Brak checkoutu"
    }
}

#Preview{
    let player = Player(name: "Janusko")
    GameMainView(player: player)
}
