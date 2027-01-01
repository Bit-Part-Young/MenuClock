import AppKit
import Combine
import SwiftUI

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var onboardingWindow: NSWindow?

    private var appearanceObserver: AnyCancellable?
    private var languageObserver: AnyCancellable?

    func applicationDidFinishLaunching(_ notification: Notification) {
        appearanceObserver = SettingsManager.shared.$appearance.sink { mode in
            switch mode {
            case .system: NSApp.appearance = nil
            case .light: NSApp.appearance = NSAppearance(named: .aqua)
            case .dark: NSApp.appearance = NSAppearance(named: .darkAqua)
            }
        }
        languageObserver = SettingsManager.shared.$language.sink { [weak self] language in
            self?.onboardingWindow?.title = language.text("Welcome to MenuClock", "欢迎使用 MenuClock")
        }

        // Show onboarding on first launch.
        if !SettingsManager.shared.hasCompletedOnboarding {
            // Defer slightly so the menu bar item appears first.
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) { [weak self] in
                self?.showOnboarding()
            }
        }
    }

    func showOnboarding() {
        if let existing = onboardingWindow {
            NSApp.activate(ignoringOtherApps: true)
            existing.makeKeyAndOrderFront(nil)
            return
        }

        let view = OnboardingView { [weak self] in
            self?.onboardingWindow?.close()
            self?.onboardingWindow = nil
        }
        .environmentObject(SettingsManager.shared)

        let hosting = NSHostingController(rootView: view)
        let window = NSWindow(contentViewController: hosting)
        window.title = SettingsManager.shared.language.text("Welcome to MenuClock", "欢迎使用 MenuClock")
        window.styleMask = [.titled, .closable, .fullSizeContentView]
        window.titlebarAppearsTransparent = true
        window.isReleasedWhenClosed = false
        window.center()
        window.setContentSize(NSSize(width: 480, height: 360))
        onboardingWindow = window

        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
    }
}
