import SwiftUI

struct RightEditor: View {
    @Environment(SignModel.self) private var model
    @State private var iconQuery = ""

    var body: some View {
        @Bindable var model = model
        VStack(alignment: .leading, spacing: 10) {
            WidgetColorCard(side: .right)

            SectionLabel(text: "Direction")
            Card {
                VStack(spacing: 12) {
                    SegmentedPill(
                        options: PointerStyle.allCases.map { ($0, $0.label) },
                        selection: $model.sign.pointer,
                        height: 36,
                        background: Theme.control
                    )
                    if model.sign.pointer == .arrow {
                        arrowRow
                    } else {
                        iconGrid
                    }
                }
            }

            SectionLabel(text: "Time format")
            SegmentedPill(
                options: TimeFormat.allCases.map { ($0, $0.label) },
                selection: $model.sign.timeFormat
            )
            Text(timeFormatNote)
                .font(.subheadline)
                .foregroundStyle(Theme.secondaryText)
                .padding(.leading, 16)
        }
    }

    private var timeFormatNote: String {
        switch model.sign.timeFormat {
        case .system: "System follows your \(UIDevice.current.userInterfaceIdiom == .pad ? "iPad" : "iPhone")’s time format."
        case .twelveHour: "12-Hour shows a small AM or PM beside the time."
        case .twentyFourHour: "24-Hour counts from 00:00 to 23:59."
        }
    }

    private var arrowRow: some View {
        HStack(spacing: 0) {
            ForEach(ArrowDirection.allCases, id: \.self) { direction in
                let isSelected = model.sign.direction == direction
                Button {
                    model.sign.direction = direction
                } label: {
                    ArrowGlyph(direction: direction)
                        .frame(width: 24, height: 24)
                        .foregroundStyle(isSelected ? Color.accentColor : .white)
                        .frame(maxWidth: .infinity, minHeight: 48)
                        .background(
                            isSelected ? Color.accentColor.opacity(0.22) : .clear,
                            in: RoundedRectangle(cornerRadius: 10, style: .continuous)
                        )
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(direction.label)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
    }

    private var iconGrid: some View {
        let icons = IconCatalog.matching(iconQuery)
        return VStack(spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass").foregroundStyle(Theme.secondaryText)
                TextField("Search icons", text: $iconQuery)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
            }
            .padding(.horizontal, 12)
            .frame(height: 40)
            .background(Theme.control, in: RoundedRectangle(cornerRadius: 12, style: .continuous))

            if icons.isEmpty {
                Text("No icons match “\(iconQuery)”.")
                    .font(.subheadline)
                    .foregroundStyle(Theme.secondaryText)
                    .frame(maxWidth: .infinity, minHeight: 48)
            }
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 6), spacing: 4) {
                ForEach(icons, id: \.self) { symbol in
                    let isSelected = model.sign.iconName == symbol
                    Button {
                        model.sign.iconName = symbol
                    } label: {
                        Image(systemName: symbol)
                            .font(.title2)
                            .foregroundStyle(isSelected ? Color.accentColor : .white)
                            .frame(maxWidth: .infinity, minHeight: 48)
                            .background(
                                isSelected ? Color.accentColor.opacity(0.22) : .clear,
                                in: RoundedRectangle(cornerRadius: 10, style: .continuous)
                            )
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(IconCatalog.name(for: symbol))
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                }
            }
        }
    }
}
