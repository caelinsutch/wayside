import Foundation

/// The user's saved signs and which one is showing.
struct SignLibrary: Codable, Equatable, Sendable {
    static let maxSigns = 20

    private(set) var signs: [Sign]
    private(set) var selectedID: UUID

    init() {
        let first = Sign()
        signs = [first]
        selectedID = first.id
    }

    init(signs: [Sign], selectedID: UUID? = nil) {
        var seen = Set<UUID>()
        let unique = signs.filter { seen.insert($0.id).inserted }
        let kept = Array(unique.prefix(Self.maxSigns))
        self.signs = kept.isEmpty ? [Sign()] : kept
        self.selectedID = self.signs.first { $0.id == selectedID }?.id ?? self.signs[0].id
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            signs: try container.decode([Sign].self, forKey: .signs),
            selectedID: try container.decodeIfPresent(UUID.self, forKey: .selectedID)
        )
    }

    var selected: Sign {
        get { signs.first { $0.id == selectedID } ?? signs[0] }
        set {
            guard let index = signs.firstIndex(where: { $0.id == selectedID }) else { return }
            var sign = newValue
            sign.id = selectedID
            sign.text = Sign.sanitizeText(sign.text)
            sign.bullets = Sign.normalize(sign.bullets)
            signs[index] = sign
        }
    }

    var canAdd: Bool { signs.count < Self.maxSigns }
    var canDelete: Bool { signs.count > 1 }

    /// Adds a sign and selects it. Returns false when the library is full.
    @discardableResult
    mutating func add(_ sign: Sign = Sign(text: "New\nSign")) -> Bool {
        guard canAdd else { return false }
        var sign = sign
        if signs.contains(where: { $0.id == sign.id }) { sign.id = UUID() }
        signs.append(sign)
        selectedID = sign.id
        return true
    }

    /// Copies a sign next to the original and selects the copy.
    @discardableResult
    mutating func duplicate(_ id: UUID) -> Bool {
        guard canAdd, let index = signs.firstIndex(where: { $0.id == id }) else { return false }
        var copy = signs[index]
        copy.id = UUID()
        signs.insert(copy, at: index + 1)
        selectedID = copy.id
        return true
    }

    @discardableResult
    mutating func select(_ id: UUID) -> Bool {
        guard signs.contains(where: { $0.id == id }) else { return false }
        selectedID = id
        return true
    }

    /// Removes a sign. The last remaining sign cannot be removed.
    @discardableResult
    mutating func delete(_ id: UUID) -> Bool {
        guard canDelete, let index = signs.firstIndex(where: { $0.id == id }) else { return false }
        signs.remove(at: index)
        if selectedID == id {
            selectedID = signs[min(index, signs.count - 1)].id
        }
        return true
    }
}
