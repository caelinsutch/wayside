import SwiftUI

struct EditorView: View {
    @Environment(SignModel.self) private var model
    @State private var side = WidgetSide.left
    @State private var showsSigns = false
    @State private var showsHelp = false
    @State private var showsDisplay = false
    @State private var showsConfirmation = false
    @State private var confirmationTask: Task<Void, Never>?

    private var isPad: Bool { UIDevice.current.userInterfaceIdiom == .pad }

    var body: some View {
        VStack(spacing: 14) {
            topBar
            SignPreview(sign: model.sign, selection: side) { side = $0 }
                .aspectRatio(2.1, contentMode: .fit)
            SegmentedPill(options: WidgetSide.allCases.map { ($0, $0.label) }, selection: $side)
            ScrollView {
                Group {
                    switch side {
                    case .left: LeftEditor()
                    case .right: RightEditor()
                    }
                }
                .padding(.bottom, 24)
            }
            .scrollIndicators(.hidden)
            .scrollDismissesKeyboard(.interactively)
        }
        .padding(.horizontal, 16)
        .frame(maxWidth: 560)
        .frame(maxWidth: .infinity)
        .background(Color.black.ignoresSafeArea())
        .sheet(isPresented: $showsSigns) {
            SavedSignsView().presentationDetents([.medium, .large])
        }
        .sheet(isPresented: $showsHelp) { HelpView() }
        .fullScreenCover(isPresented: $showsDisplay) {
            DisplayView(sign: model.sign)
        }
        .onChange(of: model.saveCount) { confirmSave() }
        .onAppear(perform: applyLaunchOptions)
    }

    private var topBar: some View {
        HStack(spacing: 10) {
            Button {
                showsSigns = true
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "square.stack").font(.title2)
                    Image(systemName: "chevron.down").font(.footnote.weight(.bold)).foregroundStyle(.white.opacity(0.7))
                }
                .padding(.horizontal, 14)
                .frame(height: 48)
                .background(Theme.card, in: Capsule())
            }
            .accessibilityLabel("Saved signs")

            Spacer(minLength: 0)

            Button {
                showsDisplay = true
            } label: {
                Label("Display", systemImage: "arrow.up.left.and.arrow.down.right")
                    .labelStyle(DisplayLabelStyle(showsTitle: isPad))
                    .font(.body.weight(.semibold))
                    .padding(.horizontal, isPad ? 16 : 0)
                    .frame(minWidth: 48, minHeight: 48)
                    .background(Theme.card, in: Capsule())
            }
            .accessibilityLabel("Display")
            .accessibilityHint("Shows the sign full screen")

            Button {
                showsHelp = true
            } label: {
                Image(systemName: "questionmark.circle")
                    .font(.title2)
                    .frame(width: 48, height: 48)
                    .background(Theme.card, in: Circle())
            }
            .accessibilityLabel("Help")
        }
        .overlay {
            if showsConfirmation {
                Label(isPad ? "Sign updated" : "StandBy updated", systemImage: "checkmark.circle.fill")
                    .font(.callout.weight(.semibold))
                    .foregroundStyle(Color(red: 0.19, green: 0.82, blue: 0.35))
                    .padding(.horizontal, 14)
                    .frame(height: 40)
                    .background(Theme.card, in: Capsule())
                    .transition(.opacity.combined(with: .scale(scale: 0.92)))
                    .accessibilityAddTraits(.updatesFrequently)
            }
        }
        .padding(.top, 6)
    }

    private func confirmSave() {
        confirmationTask?.cancel()
        withAnimation(.snappy(duration: 0.2)) { showsConfirmation = true }
        confirmationTask = Task {
            try? await Task.sleep(for: .seconds(1.6))
            guard !Task.isCancelled else { return }
            withAnimation(.easeOut(duration: 0.3)) { showsConfirmation = false }
        }
    }

    /// Debug builds can open straight to a screen, for screenshots:
    /// `-WaysideSide right`, `-WaysideScreen signs|display|help`.
    private func applyLaunchOptions() {
        #if DEBUG
        let defaults = UserDefaults.standard
        if let raw = defaults.string(forKey: "WaysideSide"), let side = WidgetSide(rawValue: raw) {
            self.side = side
        }
        switch defaults.string(forKey: "WaysideScreen") {
        case "signs": showsSigns = true
        case "display": showsDisplay = true
        case "help": showsHelp = true
        default: break
        }
        #endif
    }
}

private struct DisplayLabelStyle: LabelStyle {
    var showsTitle: Bool

    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 8) {
            configuration.icon
            if showsTitle { configuration.title }
        }
    }
}
