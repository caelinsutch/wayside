import SwiftUI

@main
struct WaysideApp: App {
    @State private var model = SignModel()

    var body: some Scene {
        WindowGroup {
            EditorView()
                .environment(model)
                .preferredColorScheme(.dark)
                .tint(Color(red: 0.04, green: 0.52, blue: 1))
        }
    }
}
