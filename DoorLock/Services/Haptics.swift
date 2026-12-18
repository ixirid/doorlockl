import UIKit

enum Haptics {
    static func impact(_ style: UIImpactFeedbackGenerator.FeedbackStyle = .medium) {
        guard Storage.shared.settings.hapticEnabled else { return }
        UIImpactFeedbackGenerator(style: style).impactOccurred()
    }

    static func success() {
        guard Storage.shared.settings.hapticEnabled else { return }
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }

    static func error() {
        guard Storage.shared.settings.hapticEnabled else { return }
        UINotificationFeedbackGenerator().notificationOccurred(.error)
    }

    static func warning() {
        guard Storage.shared.settings.hapticEnabled else { return }
        UINotificationFeedbackGenerator().notificationOccurred(.warning)
    }
}