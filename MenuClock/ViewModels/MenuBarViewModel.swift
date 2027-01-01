import Foundation
import Combine

@MainActor
final class MenuBarViewModel: ObservableObject {
    @Published private(set) var title: String = ""

    private var cancellables = Set<AnyCancellable>()
    private let settings: SettingsManager
    private let ticker: ClockTicker

    init(settings: SettingsManager = .shared, ticker: ClockTicker = .shared) {
        self.settings = settings
        self.ticker = ticker

        let recompute: () -> Void = { [weak self] in
            guard let self else { return }
            self.title = Self.compute(now: self.ticker.now, settings: self.settings)
        }

        ticker.$now
            .receive(on: RunLoop.main)
            .sink { _ in recompute() }
            .store(in: &cancellables)

        settings.objectWillChange
            .receive(on: RunLoop.main)
            .sink { _ in recompute() }
            .store(in: &cancellables)

        recompute()
    }

    static func compute(now: Date, settings: SettingsManager) -> String {
        let style = settings.timeFormat

        // Build the clock portion(s)
        let clockString: String
        let dateZone = settings.referenceZone
        switch settings.menuBarMode {
        case .primaryOnly:
            clockString = TimeFormatting.timeString(for: now, in: .current, style: style)

        case .secondaryOnly:
            clockString = TimeFormatting.timeString(for: now, in: dateZone, style: style)

        case .primaryPlusSecondary:
            let primaryTime = TimeFormatting.timeString(for: now, in: .current, style: style)
            guard let secondary = settings.secondaryClock else {
                clockString = primaryTime
                break
            }

            let secondaryTZ = TimeZone(identifier: secondary.timeZoneIdentifier) ?? .current
            let secondaryTime = TimeFormatting.timeString(for: now, in: secondaryTZ, style: style)

            var primaryPart: String
            if settings.showPrimaryLabel {
                primaryPart = "\(shortCode(forTimeZone: .current)) \(primaryTime)"
            } else {
                primaryPart = primaryTime
            }

            let secondaryCode = shortCode(fromLabel: secondary.label)
                ?? shortCode(forTimeZone: secondaryTZ)
            var secondaryPart = "\(secondaryCode) \(secondaryTime)"

            let comparingLocal = settings.referenceClock != nil
            let days = TimeFormatting.dayDifference(at: now, in: comparingLocal ? .current : secondaryTZ,
                                                    from: dateZone)
            if days != 0 {
                let sign = days > 0 ? "+" : "−"
                let unit = settings.language.text("d", " 天")
                let marker = " (\(sign)\(abs(days))\(unit))"
                if comparingLocal {
                    primaryPart += marker
                } else {
                    secondaryPart += marker
                }
            }

            let rawSep = settings.menuBarSeparator.rawValue
            let separator = settings.menuBarSeparator == .space ? "  " : " \(rawSep) "

            // Order the two clocks
            switch settings.menuBarClockOrder {
            case .localFirst:
                clockString = primaryPart + separator + secondaryPart
            case .secondaryFirst:
                clockString = secondaryPart + separator + primaryPart
            }
        }

        // Build the date string (if any)
        guard let template = settings.menuBarDateStyle.dateTemplate else {
            return clockString
        }
        let df = DateFormatter()
        df.locale = settings.language.locale
        df.timeZone = dateZone
        df.setLocalizedDateFormatFromTemplate(template)
        let dateString = df.string(from: now)

        // Place date before or after clocks
        switch settings.menuBarDatePosition {
        case .leading:  return dateString + "  " + clockString
        case .trailing: return clockString + "  " + dateString
        }
    }


    /// Derive a 3-letter code from an IANA identifier's city component,
    /// e.g. "America/New_York" → "NEW", "Asia/Tokyo" → "TOK".
    private static func shortCode(forTimeZone tz: TimeZone) -> String {
        if let city = tz.identifier.split(separator: "/").last {
            let cleaned = city.replacingOccurrences(of: "_", with: " ")
            return String(cleaned.prefix(3)).uppercased()
        }
        return tz.abbreviation() ?? ""
    }

    /// Derive a compact code from a user-provided label.
    /// Multi-word labels → initials ("New York" → "NY", "San Francisco" → "SF").
    /// Single-word labels → first 3 characters ("Meridian" → "MER").
    /// Returns nil for empty labels so the caller can fall back.
    private static func shortCode(fromLabel label: String) -> String? {
        let trimmed = label.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }

        let words = trimmed
            .split(whereSeparator: { $0.isWhitespace })
            .filter { !$0.isEmpty }

        if words.count >= 2 {
            let initials = words
                .prefix(3)
                .compactMap { $0.first.map { String($0) } }
                .joined()
            return initials.uppercased()
        }
        return String(trimmed.prefix(3)).uppercased()
    }
}
