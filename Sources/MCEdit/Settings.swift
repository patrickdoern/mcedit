import Foundation

enum Settings {
    private static let defaults = UserDefaults.standard

    static var scheme: Int {
        get { defaults.integer(forKey: "scheme") }
        set { defaults.set(newValue, forKey: "scheme") }
    }
}
