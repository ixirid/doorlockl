import Foundation
import CryptoKit

struct Passcode: Codable, Identifiable, Equatable {
    var id: UUID = UUID()
    var title: String
    var hash: String
    var maxUses: Int
    var usesCount: Int
    var createdAt: Date = Date()

    var remainingUses: Int { max(0, maxUses - usesCount) }
    var isExhausted: Bool { usesCount >= maxUses }
}

struct NFCCard: Codable, Identifiable, Equatable {
    var id: UUID = UUID()
    var title: String
    var uid: String
    var maxUses: Int
    var usesCount: Int
    var createdAt: Date = Date()

    var remainingUses: Int { max(0, maxUses - usesCount) }
    var isExhausted: Bool { usesCount >= maxUses }
}

struct AppSettings: Codable, Equatable {
    var doorOpenDuration: Double = 3.0
    var hapticEnabled: Bool = true
    var adminCodeHash: String = ""
}

enum Crypto {
    static func sha256(_ text: String) -> String {
        let data = Data(text.utf8)
        let digest = SHA256.hash(data: data)
        return digest.map { String(format: "%02x", $0) }.joined()
    }
}

enum AdminConstants {
    static let adminCode = "5418"
    static var adminCodeHash: String { Crypto.sha256(adminCode) }
}