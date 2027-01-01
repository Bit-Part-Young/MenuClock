import Foundation
import Combine
import SwiftUI

final class SettingsManager: ObservableObject {
    static let shared = SettingsManager()

    static let localClockID = UUID(uuidString: "00000000-0000-0000-0000-0000000C10CA")!

    @Published var worldClocks: [WorldClock] {
        didSet {
            persistClocks()
            if secondaryClockID != secondaryClock?.id {
                secondaryClockID = secondaryClock?.id
            }
        }
    }

    @Published var menuBarMode: MenuBarMode {
        didSet {
            UserDefaults.standard.set(menuBarMode.rawValue, forKey: Keys.menuBarMode)
        }
    }

    @Published var secondaryClockID: UUID? {
        didSet {
            if let id = secondaryClockID {
                UserDefaults.standard.set(id.uuidString, forKey: Keys.secondaryID)
            } else {
                UserDefaults.standard.removeObject(forKey: Keys.secondaryID)
            }
        }
    }

    @Published var useSecondaryReference: Bool {
        didSet { UserDefaults.standard.set(useSecondaryReference, forKey: Keys.useSecondaryReference) }
    }

    // A single visible clock always supplies its own date and comparison zone.
    var referenceClock: WorldClock? {
        switch menuBarMode {
        case .primaryOnly: return nil
        case .secondaryOnly: return secondaryClock
        case .primaryPlusSecondary: return useSecondaryReference ? secondaryClock : nil
        }
    }

    var referenceZone: TimeZone { referenceClock?.timeZone ?? .current }

    private var localeObserver: AnyCancellable?

    @Published var appearance: AppAppearance {
        didSet { UserDefaults.standard.set(appearance.rawValue, forKey: Keys.appearance) }
    }

    @Published var language: AppLanguage {
        didSet { UserDefaults.standard.set(language.rawValue, forKey: Keys.language) }
    }

    @Published var showPrimaryLabel: Bool {
        didSet { UserDefaults.standard.set(showPrimaryLabel, forKey: Keys.showPrimaryLabel) }
    }

    @Published var menuBarDateStyle: MenuBarDateStyle {
        didSet { UserDefaults.standard.set(menuBarDateStyle.rawValue, forKey: Keys.menuBarDateStyle) }
    }

    @Published var menuBarClockOrder: MenuBarClockOrder {
        didSet { UserDefaults.standard.set(menuBarClockOrder.rawValue, forKey: Keys.menuBarClockOrder) }
    }

    @Published var menuBarDatePosition: MenuBarDatePosition {
        didSet { UserDefaults.standard.set(menuBarDatePosition.rawValue, forKey: Keys.menuBarDatePosition) }
    }

    @Published var menuBarSeparator: MenuBarSeparator {
        didSet { UserDefaults.standard.set(menuBarSeparator.rawValue, forKey: Keys.menuBarSeparator) }
    }

    @Published var timeFormat: TimeFormatStyle {
        didSet { UserDefaults.standard.set(timeFormat.rawValue, forKey: Keys.timeFormat) }
    }

    @Published var hasCompletedOnboarding: Bool {
        didSet { UserDefaults.standard.set(hasCompletedOnboarding, forKey: Keys.hasCompletedOnboarding) }
    }

    var secondaryClock: WorldClock? {
        if let id = secondaryClockID,
           let match = worldClocks.first(where: { $0.id == id }) {
            return match
        }
        return worldClocks.first
    }

    var localClock: WorldClock {
        let tz = TimeZone.current
        let identifier = tz.identifier
        let city = CityDatabase.shared.city(forTimeZone: identifier)
        return WorldClock(
            id: Self.localClockID,
            timeZoneIdentifier: identifier,
            label: city?.name ?? WorldClock.prettify(identifier: identifier)
        )
    }

    private enum Keys {
        static let worldClocks = "worldClocks"
        static let menuBarMode = "menuBarMode"
        static let secondaryID = "secondaryClockID"
        static let useSecondaryReference = "useSecondaryReference"
        static let appearance = "appearance"
        static let language = "language"
        static let showPrimaryLabel = "showPrimaryLabel"
        static let menuBarDateStyle = "menuBarDateStyle"
        static let menuBarClockOrder = "menuBarClockOrder"
        static let menuBarDatePosition = "menuBarDatePosition"
        static let menuBarSeparator = "menuBarSeparator"
        static let timeFormat = "timeFormat"
        static let hasCompletedOnboarding = "hasCompletedOnboarding"
    }

    private init() {
        let defaults = UserDefaults.standard

        if let data = defaults.data(forKey: Keys.worldClocks),
           let decoded = try? JSONDecoder().decode([WorldClock].self, from: data) {
            self.worldClocks = decoded
        } else {
            self.worldClocks = SettingsManager.defaultClocks()
        }

        if let raw = defaults.string(forKey: Keys.menuBarMode),
           let mode = MenuBarMode(rawValue: raw) {
            self.menuBarMode = mode
        } else {
            self.menuBarMode = .primaryOnly
        }

        if let idStr = defaults.string(forKey: Keys.secondaryID),
           let uuid = UUID(uuidString: idStr) {
            self.secondaryClockID = uuid
        } else {
            self.secondaryClockID = nil
        }

        self.useSecondaryReference = defaults.bool(forKey: Keys.useSecondaryReference)
        self.appearance = defaults.string(forKey: Keys.appearance)
            .flatMap(AppAppearance.init(rawValue:)) ?? .system
        self.language = defaults.string(forKey: Keys.language)
            .flatMap(AppLanguage.init(rawValue:)) ?? .system

        if defaults.object(forKey: Keys.showPrimaryLabel) != nil {
            self.showPrimaryLabel = defaults.bool(forKey: Keys.showPrimaryLabel)
        } else {
            self.showPrimaryLabel = true
        }

        if let raw = defaults.string(forKey: Keys.menuBarDateStyle),
           let style = MenuBarDateStyle(rawValue: raw) {
            self.menuBarDateStyle = style
        } else {
            self.menuBarDateStyle = .hidden
        }

        if let raw = defaults.string(forKey: Keys.menuBarClockOrder),
           let order = MenuBarClockOrder(rawValue: raw) {
            self.menuBarClockOrder = order
        } else {
            self.menuBarClockOrder = .localFirst
        }

        if let raw = defaults.string(forKey: Keys.menuBarDatePosition),
           let pos = MenuBarDatePosition(rawValue: raw) {
            self.menuBarDatePosition = pos
        } else {
            self.menuBarDatePosition = .leading
        }

        if let raw = defaults.string(forKey: Keys.menuBarSeparator),
           let sep = MenuBarSeparator(rawValue: raw) {
            self.menuBarSeparator = sep
        } else {
            self.menuBarSeparator = .middleDot
        }

        if let raw = defaults.string(forKey: Keys.timeFormat),
           let style = TimeFormatStyle(rawValue: raw) {
            self.timeFormat = style
        } else {
            self.timeFormat = .automatic
        }

        self.hasCompletedOnboarding = defaults.bool(forKey: Keys.hasCompletedOnboarding)
        self.secondaryClockID = secondaryClock?.id
        persistClocks() // Keep generated IDs stable across launches.

        localeObserver = NotificationCenter.default.publisher(for: NSLocale.currentLocaleDidChangeNotification)
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                guard let self, self.language == .system else { return }
                self.language = .system
            }
    }

    // MARK: - Mutations

    func add(_ clock: WorldClock) {
        worldClocks.append(clock)
    }

    func remove(at offsets: IndexSet) {
        worldClocks.remove(atOffsets: offsets)
    }

    func move(from: IndexSet, to: Int) {
        worldClocks.move(fromOffsets: from, toOffset: to)
    }

    func updateLabel(id: UUID, label: String) {
        guard let i = worldClocks.firstIndex(where: { $0.id == id }) else { return }
        worldClocks[i].label = label
    }

    // MARK: - Persistence

    private func persistClocks() {
        guard let data = try? JSONEncoder().encode(worldClocks) else { return }
        UserDefaults.standard.set(data, forKey: Keys.worldClocks)
    }

    private static func defaultClocks() -> [WorldClock] {
        [
            WorldClock(timeZoneIdentifier: "America/New_York", label: "New York"),
            WorldClock(timeZoneIdentifier: "Europe/London", label: "London"),
            WorldClock(timeZoneIdentifier: "Asia/Tokyo", label: "Tokyo")
        ]
    }
}
