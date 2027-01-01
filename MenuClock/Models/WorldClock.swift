import Foundation

struct WorldClock: Identifiable, Codable, Equatable, Hashable {
    var id: UUID = UUID()
    var timeZoneIdentifier: String
    var label: String
    var timeZone: TimeZone {
        TimeZone(identifier: timeZoneIdentifier) ?? .current
    }

    var displayName: String {
        label.isEmpty ? Self.prettify(identifier: timeZoneIdentifier) : label
    }

    static func prettify(identifier: String) -> String {
        identifier
            .split(separator: "/")
            .last
            .map { $0.replacingOccurrences(of: "_", with: " ") }
            ?? identifier
    }
}
