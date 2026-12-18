import Foundation
import LocalAuthentication

enum AuthResult {
    case success(String)
    case failure(String)
}

final class AuthService {
    static let shared = AuthService()

    func verify(passcode input: String) -> AuthResult {
        let hash = Crypto.sha256(input)
        var all = Storage.shared.passcodes

        guard let idx = all.firstIndex(where: { $0.hash == hash }) else {
            return .failure("Неверный пароль")
        }
        if all[idx].isExhausted {
            return .failure("Лимит использований пароля исчерпан")
        }
        all[idx].usesCount += 1
        Storage.shared.passcodes = all
        return .success("Вход по паролю «\(all[idx].title)»")
    }

    func verify(card: NFCCard) -> AuthResult {
        var all = Storage.shared.cards
        guard let idx = all.firstIndex(where: { $0.id == card.id }) else {
            return .failure("Карта не найдена")
        }
        if all[idx].isExhausted {
            return .failure("Лимит использований карты исчерпан")
        }
        all[idx].usesCount += 1
        Storage.shared.cards = all
        return .success("Вход по карте «\(all[idx].title)»")
    }

    func authenticateBiometric(completion: @escaping (AuthResult) -> Void) {
        let ctx = LAContext()
        var error: NSError?
        guard ctx.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            DispatchQueue.main.async {
                completion(.failure("Биометрия не настроена на устройстве"))
            }
            return
        }
        ctx.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: "Разблокировка двери") { success, _ in
            DispatchQueue.main.async {
                if success {
                    completion(.success("Вход по отпечатку пальца"))
                } else {
                    completion(.failure("Аутентификация не пройдена"))
                }
            }
        }
    }

    func verifyAdminCode(_ input: String) -> Bool {
        input == AdminConstants.adminCode
    }
}