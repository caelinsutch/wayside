import SwiftUI

struct WidgetColorCard: View {
    @Environment(SignModel.self) private var model
    var side: WidgetSide
    @State private var isExpanded = false

    var body: some View {
        let background = model.sign.background(for: side)
        Card {
            VStack(spacing: 12) {
                Button {
                    withAnimation(.snappy(duration: 0.2)) { isExpanded.toggle() }
                } label: {
                    HStack(spacing: 14) {
                        Circle()
                            .fill(background.color)
                            .overlay { Circle().strokeBorder(Color(white: 0.3), lineWidth: 1) }
                            .frame(width: 34, height: 34)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Widget color").font(.title3)
                            Text(side.contents).font(.subheadline).foregroundStyle(Theme.secondaryText)
                        }
                        Spacer()
                        Image(systemName: "chevron.down")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Theme.secondaryText)
                            .rotationEffect(.degrees(isExpanded ? 180 : 0))
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityHint(isExpanded ? "Hides the colors" : "Shows the colors")

                if isExpanded {
                    SwatchRow(
                        presets: Palette.backgrounds,
                        names: ["Black", "Blue", "Green", "Pink", "Burgundy", "Orange", "Purple"],
                        selection: background,
                        customLabel: "Custom widget color"
                    ) { color in
                        model.sign.setBackground(color, for: side)
                    }
                }
            }
        }
    }
}

struct LeftEditor: View {
    @Environment(SignModel.self) private var model
    @State private var text = ""
    @State private var selectedBullet = 0
    @FocusState private var focus: Field?

    enum Field: Hashable {
        case text
        case bullet(Int)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            WidgetColorCard(side: .left)

            SectionLabel(text: "Sign text")
            Card {
                HStack(alignment: .top, spacing: 8) {
                    // TextEditor, not a vertical TextField: Return must insert a line break, not end editing.
                    TextEditor(text: $text)
                        .font(.title.weight(.semibold))
                        .scrollContentBackground(.hidden)
                        .scrollDisabled(true)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, -5)
                        .padding(.vertical, -8)
                        .focused($focus, equals: .text)
                        .autocorrectionDisabled()
                        .accessibilityLabel("Sign text")
                        .overlay(alignment: .topLeading) {
                            if text.isEmpty {
                                Text("Sign text")
                                    .font(.title.weight(.semibold))
                                    .foregroundStyle(Theme.secondaryText)
                                    .allowsHitTesting(false)
                                    .accessibilityHidden(true)
                            }
                        }
                    if !text.isEmpty {
                        Button {
                            text = ""
                            focus = .text
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .font(.title2)
                                .symbolRenderingMode(.hierarchical)
                                .foregroundStyle(Theme.secondaryText)
                                .frame(width: 44, height: 44)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .padding(.trailing, -10)
                        .padding(.top, -6)
                        .accessibilityLabel("Clear sign text")
                    }
                }
            }
            Text("Up to 3 lines. Press Return to choose a break.")
                .font(.subheadline)
                .foregroundStyle(Theme.secondaryText)
                .padding(.leading, 16)

            SectionLabel(text: "Route bullets")
            Card {
                VStack(spacing: 12) {
                    HStack(spacing: 22) {
                        ForEach(0..<Sign.bulletCount, id: \.self) { index in
                            BulletField(
                                index: index,
                                isSelected: selectedBullet == index,
                                focus: $focus
                            )
                            .simultaneousGesture(TapGesture().onEnded { selectedBullet = index })
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 6)

                    (Text("Tap a bullet, type ") + Text("up to 2 letters or numbers").bold() + Text("."))
                        .font(.subheadline)
                        .foregroundStyle(Theme.secondaryText)

                    SwatchRow(
                        presets: Palette.bullets,
                        names: ["Red", "Orange", "Yellow", "Green", "Blue", "Purple", "Gray"],
                        selection: model.sign.bullets[selectedBullet].color,
                        customLabel: "Custom bullet color"
                    ) { color in
                        model.sign.setBulletColor(color, at: selectedBullet)
                    }
                }
            }
        }
        .onAppear { text = model.sign.text }
        .onChange(of: model.sign.id) { text = model.sign.text }
        .onChange(of: text) { _, newValue in
            let clean = Sign.sanitizeText(newValue)
            if clean != newValue { text = clean }
            model.sign.text = clean
        }
        .onChange(of: focus) { _, newValue in
            if case .bullet(let index) = newValue { selectedBullet = index }
        }
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") { focus = nil }
            }
        }
    }
}

/// A route bullet that is edited where it stands.
private struct BulletField: View {
    @Environment(SignModel.self) private var model
    var index: Int
    var isSelected: Bool
    var focus: FocusState<LeftEditor.Field?>.Binding
    @State private var text = ""

    private let diameter: CGFloat = 78

    var body: some View {
        let bullet = model.sign.bullets[index]
        TextField("", text: $text)
            .font(text.count > 1 ? SignFont.condensed(diameter * 0.62) : SignFont.bold(diameter * 0.66))
            .multilineTextAlignment(.center)
            .foregroundStyle(bullet.color.legibleForeground.color)
            .tint(bullet.color.legibleForeground.color)
            .keyboardType(.asciiCapable)
            .textInputAutocapitalization(.characters)
            .autocorrectionDisabled()
            .submitLabel(.done)
            .focused(focus, equals: .bullet(index))
            .frame(width: diameter, height: diameter)
            .background(bullet.color.color, in: Circle())
            .padding(5)
            .overlay { Circle().strokeBorder(isSelected ? Color.accentColor : .clear, lineWidth: 3) }
            .contentShape(Circle())
            .accessibilityLabel("Route bullet \(index + 1)")
            .accessibilityValue(text.isEmpty ? "Empty" : text)
            .onAppear { text = bullet.text }
            .onChange(of: model.sign.id) { text = model.sign.bullets[index].text }
            .onChange(of: text) { _, newValue in
                let clean = RouteBullet.sanitize(newValue)
                if clean != newValue { text = clean }
                model.sign.setBulletText(clean, at: index)
            }
    }
}
