import Observation
import SwiftUI
import WidgetKit

/// The app's single source of truth. Every change is saved to the App Group
/// and the widgets are asked to reload.
@MainActor
@Observable
final class SignModel {
    private(set) var library: SignLibrary
    /// Counts saves, so the editor can confirm each one.
    private(set) var saveCount = 0

    @ObservationIgnored private let store: SignStore
    @ObservationIgnored private let reloadWidgets: () -> Void

    init(
        store: SignStore = .shared,
        reloadWidgets: @escaping () -> Void = { WidgetCenter.shared.reloadAllTimelines() }
    ) {
        self.store = store
        self.reloadWidgets = reloadWidgets
        library = store.load()
    }

    var sign: Sign {
        get { library.selected }
        set {
            let before = library.selected
            library.selected = newValue
            if library.selected != before { persist() }
        }
    }

    func add() {
        if library.add() { persist() }
    }

    func duplicate(_ id: UUID) {
        if library.duplicate(id) { persist() }
    }

    func select(_ id: UUID) {
        guard id != library.selectedID, library.select(id) else { return }
        persist()
    }

    func delete(_ id: UUID) {
        if library.delete(id) { persist() }
    }

    private func persist() {
        do {
            try store.save(library)
            reloadWidgets()
            saveCount += 1
        } catch {
            assertionFailure("Could not save signs: \(error)")
        }
    }
}
