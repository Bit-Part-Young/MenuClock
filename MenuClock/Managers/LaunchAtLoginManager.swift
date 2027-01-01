import Foundation
import ServiceManagement

@MainActor
final class LaunchAtLoginManager: ObservableObject {
    static let shared = LaunchAtLoginManager()

    private let service = SMAppService.mainApp
    @Published private(set) var status: SMAppService.Status = .notRegistered
    @Published private(set) var registrationFailed = false
    var isEnabled: Bool { status == .enabled }
    var needsApproval: Bool { status == .requiresApproval }

    private init() { refreshStatus() }

    func refreshStatus() {
        let current = service.status
        if current != status { registrationFailed = false }
        status = current
    }

    func openLoginItems() {
        SMAppService.openSystemSettingsLoginItems()
    }

    func setEnabled(_ wanted: Bool) {
        refreshStatus()
        guard wanted != isEnabled else { return }
        if wanted && needsApproval {
            openLoginItems()
            return
        }
        do {
            if wanted {
                try service.register()
            } else {
                try service.unregister()
            }
        } catch {
            let failure = error as NSError
            NSLog("MenuClock login item: %@ (%ld)", failure.domain, failure.code)
        }
        refreshStatus()
        registrationFailed = !needsApproval && wanted != isEnabled
    }
}
