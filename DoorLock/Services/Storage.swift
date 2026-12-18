import Foundation

final class Storage {
    static let shared = Storage()

    private let defaults = UserDefaults.standard
    private let passcodesKey = "doorlock.passcodes.v1"
    private let cardsKey = "doorlock.cards.v1"
    private let settingsKey = "doorlock.settings.v1"

    private let encoder: JSONEncoder = {
        let e = JSONEncoder()
        e.outputFormatting = [.prettyPrinted]
        e.dateEncodingStrategy = .iso8601
        return e
    }()

    private let decoder: JSONDecoder = {
        let d = JSONDecoder()
        d.dateDecodingStrategy = .iso8601
        return d
    }()

    var passcodes: [Passcode] {
        get { load([Passcode].self, key: passcodesKey) ?? [] }
        set { save(newValue, key: passcodesKey) }
    }

    var cards: [NFCCard] {
        get { load([NFCCard].self, key: cardsKey) ?? [] }
        set { save(newValue, key: cardsKey) }
    }

    var settings: AppSettings {
        get {
            if let s = load(AppSettings.self, key: settingsKey) { return s }
            var s = AppSettings()
            s.adminCodeHash = AdminConstants.adminCodeHash
            return s
        }
        set { save(newValue, key: settingsKey) }
    }

    private func load<T: Decodable>(_ type: T.Type, key: String) -> T? {
        guard let data = defaults.data(forKey: key) else { return nil }
        return try? decoder.decode(type, from: data)
    }

    private func save<T: Encodable>(_ value: T, key: String) {
        if let data = try? encoder.encode(value) {
            defaults.set(data, forKey: key)
        }
    }

    func resetAll() {
        defaults.removeObject(forKey: passcodesKey)
        defaults.removeObject(forKey: cardsKey)
        defaults.removeObject(forKey: settingsKey)
    }
}