import Foundation

/// Reads and writes the sign library in the App Group, where both the app
/// and the widget extension can reach it.
struct SignStore {
    static let appGroup = "group.app.wayside.Wayside"
    static let key = "signLibrary.v1"

    let defaults: UserDefaults

    init(defaults: UserDefaults) {
        self.defaults = defaults
    }

    static var shared: SignStore {
        SignStore(defaults: UserDefaults(suiteName: appGroup) ?? .standard)
    }

    /// The saved library, or a fresh one when nothing usable is stored.
    func load() -> SignLibrary {
        guard let data = defaults.data(forKey: Self.key),
              let library = try? JSONDecoder().decode(SignLibrary.self, from: data)
        else { return SignLibrary() }
        return library
    }

    func save(_ library: SignLibrary) throws {
        defaults.set(try JSONEncoder().encode(library), forKey: Self.key)
    }
}
