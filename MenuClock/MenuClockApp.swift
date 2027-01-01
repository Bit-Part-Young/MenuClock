import SwiftUI

@main
struct MenuClockApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var settings = SettingsManager.shared
    @StateObject private var ticker = ClockTicker.shared

    var body: some Scene {
        MenuBarExtra {
            DropdownView()
                .environmentObject(settings)
                .environment(\.locale, settings.language.locale)
                .environmentObject(ticker)
        } label: {
            MenuBarTitleView()
        }
        .menuBarExtraStyle(.window)

        Window(settings.language.text("MenuClock Settings", "MenuClock 设置"), id: "settings") {
            SettingsView()
                .environmentObject(settings)
                .environment(\.locale, settings.language.locale)
                .environmentObject(ticker)
        }
        .windowResizability(.contentSize)
    }
}

// Select the property wrapper explicitly on SDKs that also export a State macro.
// Standalone Command Line Tools may lack the SwiftUIMacros plugin.
typealias ViewState<Value> = SwiftUI.State<Value>
