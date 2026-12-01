import SwiftUI

struct HelpView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section("Show your sign in StandBy") {
                    step(1, "Charge your iPhone, turn it on its side and let it sit still.")
                    step(2, "When StandBy appears, swipe to the widgets view, then touch and hold a widget.")
                    step(3, "Tap +, search for Wayside and add Left Widget on the left.")
                    step(4, "Do the same on the right for Right Widget.")
                }
                Section("On iPad") {
                    Text("iPad has no StandBy, so tap Display in the editor. Keep Screen On stops the iPad from locking while the sign shows, and Night dims it from 9 PM to 7 AM. Keep the iPad plugged in.")
                }
                Section("Editing") {
                    Text("Sign text can be up to three lines and shrinks to fit. Press Return to choose where a line breaks.")
                    Text("There are always three route bullets. Each holds one or two characters, 0–9 or A–Z, in any color.")
                    Text("Edits reach your widgets on their own, but iOS decides when widgets refresh. If one looks stale, wait a moment or leave StandBy and come back.")
                }
                Section("Privacy") {
                    Text("Wayside has no account, no ads and no tracking, and it never uses the network. Your signs stay on this device.")
                }
            }
            .navigationTitle("Help")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private func step(_ number: Int, _ text: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text("\(number)")
                .font(.body.weight(.bold).monospacedDigit())
                .foregroundStyle(Color.accentColor)
            Text(text)
        }
        .accessibilityElement(children: .combine)
    }
}
