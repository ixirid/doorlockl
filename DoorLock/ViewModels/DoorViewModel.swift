import SwiftUI

enum Screen: Equatable {
    case home
    case passcode
    case nfc
    case success(String)
    case adminUnlock
    case admin
}

final class DoorViewModel: ObservableObject {
    @Published var screen: Screen = .home
    @Published var toast: String? = nil
    @Published var isAuthenticating: Bool = false

    var openDuration: Double {
        Storage.shared.settings.doorOpenDuration
    }

    func authenticateBiometric() {
        guard !isAuthenticating else { return }
        isAuthenticating = true
        AuthService.shared.authenticateBiometric { [weak self] result in
            guard let self = self else { return }
            self.isAuthenticating = false
            self.handle(result)
        }
    }

    func authenticate(passcode: String) {
        handle(AuthService.shared.verify(passcode: passcode))
    }

    func authenticate(card: NFCCard) {
        handle(AuthService.shared.verify(card: card))
    }

    func verifyAdmin(_ code: String) -> Bool {
        AuthService.shared.verifyAdminCode(code)
    }

    func reset() {
        withAnimation(.spring(response: 0.5, dampingFraction: 0.85)) {
            screen = .home
            toast = nil
        }
    }

    func showToast(_ text: String) {
        withAnimation { toast = text }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) { [weak self] in
            withAnimation { self?.toast = nil }
        }
    }

    private func handle(_ result: AuthResult) {
        switch result {
        case .success(let msg):
            Haptics.success()
            withAnimation(.spring(response: 0.55, dampingFraction: 0.8)) {
                screen = .success(msg)
            }
            let duration = openDuration
            DispatchQueue.main.asyncAfter(deadline: .now() + duration) { [weak self] in
                self?.reset()
            }
        case .failure(let msg):
            Haptics.error()
            showToast(msg)
        }
    }
}