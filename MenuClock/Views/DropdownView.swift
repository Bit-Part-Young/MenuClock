import SwiftUI
import AppKit

struct DropdownView: View {
    @EnvironmentObject var settings: SettingsManager
    @EnvironmentObject var ticker: ClockTicker
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // MenuBarExtra can propose zero height to flexible scroll views.
            if settings.worldClocks.count < 6 {
                worldClockSection
            } else {
                ScrollView { worldClockSection }
                    .frame(height: 332)
            }
            Divider()
            footer
                .padding(.vertical, 10)
        }
        .frame(width: 288)
        .fixedSize(horizontal: false, vertical: true)
    }

    private var worldClockSection: some View {
        VStack(spacing: 0) {
            WorldClockRow(clock: settings.localClock, now: ticker.now, isLocal: true)
            ForEach(settings.worldClocks) { clock in
                Divider().padding(.leading, 38)
                WorldClockRow(clock: clock, now: ticker.now)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 6)
    }

    private var footer: some View {
        HStack(spacing: 12) {
            Button {
                openWindow(id: "settings")
                NSApp.activate(ignoringOtherApps: true)
            } label: {
                Label(settings.language.text("Settings", "设置"), systemImage: "gearshape")
                    .font(.callout)
            }
            .buttonStyle(.borderless)

            Spacer()

            Button {
                NSApp.terminate(nil)
            } label: {
                Label(settings.language.text("Quit", "退出"), systemImage: "power")
                    .font(.callout)
            }
            .buttonStyle(.borderless)
        }
        .padding(.horizontal, 14)
    }
}
