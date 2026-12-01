import SwiftUI

/// The saved-signs switcher: pick, add, duplicate or delete a sign.
struct SavedSignsView: View {
    @Environment(SignModel.self) private var model
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(model.library.signs) { sign in
                        row(sign)
                    }
                } footer: {
                    Text("\(model.library.signs.count) of \(SignLibrary.maxSigns) signs. The selected sign is the one your widgets show.")
                }
            }
            .navigationTitle("Signs")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("New Sign", systemImage: "plus") { model.add() }
                        .disabled(!model.library.canAdd)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private func row(_ sign: Sign) -> some View {
        let isSelected = sign.id == model.library.selectedID
        return Button {
            model.select(sign.id)
        } label: {
            HStack(spacing: 14) {
                SignPreview(sign: sign, selection: nil)
                    .frame(width: 132, height: 62)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
                Text(sign.title)
                    .font(.body.weight(.medium))
                    .foregroundStyle(.white)
                    .lineLimit(2)
                Spacer(minLength: 0)
                if isSelected {
                    Image(systemName: "checkmark")
                        .fontWeight(.semibold)
                        .foregroundStyle(Color.accentColor)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .swipeActions(edge: .trailing) {
            if model.library.canDelete {
                Button("Delete", systemImage: "trash", role: .destructive) { model.delete(sign.id) }
            }
            if model.library.canAdd {
                Button("Duplicate", systemImage: "plus.square.on.square") { model.duplicate(sign.id) }
            }
        }
    }
}
