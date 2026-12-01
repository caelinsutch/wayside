import SwiftUI

/// The sign, full screen. This is how iPad shows it, and where the folding-iPhone layouts live.
struct DisplayView: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("display.keepScreenOn") private var keepScreenOn = true
    @AppStorage("display.night") private var night = false
    @State private var showsControls = true
    @State private var hideTask: Task<Void, Never>?

    var sign: Sign

    var body: some View {
        GeometryReader { proxy in
            // The whole screen, not the safe area, decides the layout.
            let screen = CGSize(
                width: proxy.size.width + proxy.safeAreaInsets.leading + proxy.safeAreaInsets.trailing,
                height: proxy.size.height + proxy.safeAreaInsets.top + proxy.safeAreaInsets.bottom
            )
            let layout = Self.layout(for: screen)
            TimelineView(.everyMinute) { context in
                ZStack {
                    SignLayoutView(layout: layout, sign: sign, date: context.date)
                        .padding(min(proxy.size.width, proxy.size.height) * 0.04)
                    if night && NightSchedule.isNight(context.date) {
                        Color.black.opacity(0.7).ignoresSafeArea().allowsHitTesting(false)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .background(Color.black.ignoresSafeArea())
        .contentShape(Rectangle())
        .onTapGesture { setControls(visible: !showsControls) }
        .overlay(alignment: .top) {
            if showsControls { controls.transition(.opacity) }
        }
        .statusBarHidden()
        .persistentSystemOverlays(.hidden)
        .onAppear {
            UIApplication.shared.isIdleTimerDisabled = keepScreenOn
            setControls(visible: true)
        }
        .onChange(of: keepScreenOn) { UIApplication.shared.isIdleTimerDisabled = keepScreenOn }
        .onDisappear {
            hideTask?.cancel()
            UIApplication.shared.isIdleTimerDisabled = false
        }
    }

    private var controls: some View {
        HStack(spacing: 10) {
            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.body.weight(.bold))
                    .frame(width: 48, height: 48)
                    .background(Theme.control, in: Circle())
            }
            .accessibilityLabel("Close Display")

            Spacer(minLength: 0)

            toggle("Keep Screen On", systemImage: "lock.open.display", isOn: $keepScreenOn)
            toggle("Night", systemImage: "moon.fill", isOn: $night)
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 20)
        .padding(.top, 12)
    }

    private func toggle(_ title: String, systemImage: String, isOn: Binding<Bool>) -> some View {
        Button {
            isOn.wrappedValue.toggle()
            setControls(visible: true)
        } label: {
            Label(title, systemImage: systemImage)
                .font(.callout.weight(.semibold))
                .padding(.horizontal, 16)
                .frame(height: 48)
                .foregroundStyle(isOn.wrappedValue ? .black : .white)
                .background(isOn.wrappedValue ? Color.white : Theme.control, in: Capsule())
        }
        .accessibilityValue(isOn.wrappedValue ? "On" : "Off")
        .accessibilityAddTraits(.isToggle)
    }

    private func setControls(visible: Bool) {
        hideTask?.cancel()
        withAnimation(.easeInOut(duration: 0.2)) { showsControls = visible }
        guard visible else { return }
        hideTask = Task {
            try? await Task.sleep(for: .seconds(5))
            guard !Task.isCancelled else { return }
            withAnimation(.easeInOut(duration: 0.4)) { showsControls = false }
        }
    }

    static func layout(for screen: CGSize) -> DisplayLayout {
        #if DEBUG
        // `-WaysideLayout tent|book|standBy|pad` forces a layout, for devices the Simulator lacks.
        if let raw = UserDefaults.standard.string(forKey: "WaysideLayout"),
           let forced = DisplayLayout(rawValue: raw) {
            return forced
        }
        #endif
        let idiom: DisplayLayout.Idiom = UIDevice.current.userInterfaceIdiom == .pad ? .pad : .phone
        return DisplayLayout.resolve(idiom: idiom, screen: screen)
    }
}
