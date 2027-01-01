import SwiftUI
import AppKit

struct DropdownView: View {
    @EnvironmentObject var settings: SettingsManager
    @StateObject private var updates = UpdateManager.shared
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
            if case .available(let version) = updates.status {
                Divider()
                Link(settings.language.text("MenuClock \(version) Available", "发现新版本 \(version)"),
                     destination: UpdateChecker.releases)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
            }
            Divider()
            footer
                .padding(.vertical, 10)
        }
        .frame(width: 260)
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
                NSApp.activate()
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
