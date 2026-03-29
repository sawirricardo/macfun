import AppKit

enum FunEffect: String, CaseIterable {
    case confetti
    case rain
    case thunder
    case earthquake
    case blushing
    case snow
    case aurora
    case sakura
    case fireworks
    case applause
    case levelUp
    case matrix
    case disco
    case hearts
    case rage
    case bubbles
    case sparkle
    case glitch
    case glassBreaking

    var displayName: String {
        switch self {
        case .levelUp: return "Level Up"
        case .glassBreaking: return "Glass Breaking"
        default: return rawValue.capitalized
        }
    }

    var icon: String {
        switch self {
        case .confetti: return "🎉"
        case .rain: return "🌧"
        case .thunder: return "⛈"
        case .earthquake: return "🌍"
        case .blushing: return "😊"
        case .snow: return "❄️"
        case .aurora: return "🌌"
        case .sakura: return "🌸"
        case .fireworks: return "🎆"
        case .applause: return "👏"
        case .levelUp: return "⬆️"
        case .matrix: return "🟩"
        case .disco: return "🪩"
        case .hearts: return "💕"
        case .rage: return "🔥"
        case .bubbles: return "🫧"
        case .sparkle: return "✨"
        case .glitch: return "📺"
        case .glassBreaking: return "💔"
        }
    }

    var shortcut: String {
        switch self {
        case .confetti: return "1"
        case .rain: return "2"
        case .thunder: return "3"
        case .earthquake: return "4"
        case .blushing: return "5"
        case .snow: return "6"
        case .aurora: return "7"
        case .sakura: return "8"
        case .fireworks: return "9"
        case .applause: return "0"
        case .levelUp: return ""
        case .matrix: return ""
        case .disco: return ""
        case .hearts: return ""
        case .rage: return ""
        case .bubbles: return ""
        case .sparkle: return ""
        case .glitch: return ""
        case .glassBreaking: return ""
        }
    }

    var duration: TimeInterval {
        switch self {
        case .confetti: return 3.0
        case .rain: return 4.0
        case .thunder: return 2.0
        case .earthquake: return 1.5
        case .blushing: return 2.5
        case .snow: return 5.0
        case .aurora: return 5.0
        case .sakura: return 4.5
        case .fireworks: return 3.5
        case .applause: return 3.0
        case .levelUp: return 2.0
        case .matrix: return 4.0
        case .disco: return 4.0
        case .hearts: return 3.0
        case .rage: return 2.5
        case .bubbles: return 4.0
        case .sparkle: return 3.0
        case .glitch: return 1.5
        case .glassBreaking: return 2.5
        }
    }
}

class EffectManager {
    private var activeEffects: [UUID: [OverlayWindow]] = [:]

    func play(_ effect: FunEffect) {
        let effectID = UUID()
        let windows = NSScreen.screens.map { screen in
            OverlayWindow(screen: screen)
        }

        activeEffects[effectID] = windows
        windows.forEach { $0.show(effect: effect) }

        DispatchQueue.main.asyncAfter(deadline: .now() + effect.duration + 0.5) { [weak self] in
            self?.cleanup(effectID)
        }
    }

    private func cleanup(_ effectID: UUID) {
        guard let windows = activeEffects.removeValue(forKey: effectID) else { return }
        windows.forEach { $0.dismiss() }
    }
}
