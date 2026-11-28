import Foundation

enum UpdateConsent: String {
    case unasked
    case enabled
    case disabled
}

enum Settings {
    private static let defaults = UserDefaults.standard

    static var scheme: Int {
        get { defaults.integer(forKey: "scheme") }
        set { defaults.set(newValue, forKey: "scheme") }
    }

    static var updateCheck: UpdateConsent {
        get { defaults.string(forKey: "updateCheck").flatMap(UpdateConsent.init(rawValue:)) ?? .unasked }
        set { defaults.set(newValue.rawValue, forKey: "updateCheck") }
    }

    static var lastUpdateCheck: Date? {
        get { defaults.object(forKey: "lastUpdateCheck") as? Date }
        set { defaults.set(newValue, forKey: "lastUpdateCheck") }
    }

    static var shownUpdateVersion: String? {
        get { defaults.string(forKey: "shownUpdateVersion") }
        set { defaults.set(newValue, forKey: "shownUpdateVersion") }
    }
}
