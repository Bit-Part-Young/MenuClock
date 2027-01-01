import Foundation

/// Single source of truth for turning a `Date` into a short "time of day"
/// string anywhere in the app, honoring the user's 12h/24h override.
enum TimeFormatting {
    /// Compare civil dates, including across DST transitions and year boundaries.
    static func dayDifference(at date: Date, in zone: TimeZone, from local: TimeZone = .current) -> Int {
        var utc = Calendar(identifier: .gregorian)
        utc.timeZone = TimeZone(secondsFromGMT: 0)!
        // Project both wall times onto UTC so even a 23-hour day counts as one date change.
        func day(_ zone: TimeZone) -> Date {
            utc.startOfDay(for: date.addingTimeInterval(TimeInterval(zone.secondsFromGMT(for: date))))
        }
        return utc.dateComponents([.day], from: day(local), to: day(zone)).day ?? 0
    }

    static func timeString(
        for date: Date,
        in timeZone: TimeZone,
        style: TimeFormatStyle = SettingsManager.shared.timeFormat
    ) -> String {
        let df = DateFormatter()
        df.locale = SettingsManager.shared.language.locale
        df.timeZone = timeZone
        let template = style == .automatic
            ? (DateFormatter.dateFormat(fromTemplate: "j", options: 0, locale: .current)?.contains("a") == true ? "hmm" : "Hmm")
            : style.dateTemplate
        df.setLocalizedDateFormatFromTemplate(template)
        return df.string(from: date)
    }
}
