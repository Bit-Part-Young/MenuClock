import SwiftUI

struct WorldClockRow: View {
    let clock: WorldClock
    let now: Date
    @EnvironmentObject var settings: SettingsManager
    var isLocal: Bool = false

    private var remoteHour: Int {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = clock.timeZone
        return cal.component(.hour, from: now)
    }

    private var dayNightSymbol: String {
        switch remoteHour {
        case 6..<8:   return "sunrise.fill"
        case 8..<18:  return "sun.max.fill"
        case 18..<21: return "sunset.fill"
        default:      return "moon.fill"
        }
    }

    private var dayNightColor: Color {
        switch remoteHour {
        case 6..<8:   return .orange
        case 8..<18:  return .yellow
        case 18..<21: return .orange
        default:      return .indigo
        }
    }

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: dayNightSymbol)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(dayNightColor)
                .frame(width: 28, height: 28)
                .background(dayNightColor.opacity(0.13), in: Circle())
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text(clock.displayName)
                    .font(.system(size: 13, weight: .semibold))
                    .lineLimit(1)
                    .help(clock.displayName)
                Text(subtitle)
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
            VStack(alignment: .trailing, spacing: 2) {
                Text(TimeFormatting.timeString(for: now, in: clock.timeZone))
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .monospacedDigit()
                Text(dateLabel)
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
            }
            .fixedSize()
        }
        .padding(.vertical, 9)
        .accessibilityElement(children: .combine)
    }

    private var subtitle: String {
        let language = settings.language
        if let reference = settings.referenceClock {
            if clock.id == reference.id { return language.text("Reference Time", "基准时间") }
        } else if isLocal {
            return language.text("Local Time", "本地时间")
        }
        let minutes = (clock.timeZone.secondsFromGMT(for: now) - settings.referenceZone.secondsFromGMT(for: now)) / 60
        if minutes == 0 {
            return language.text("Same Time", "相同时间")
        }
        let sign = minutes < 0 ? "−" : "+"
        let hours = abs(minutes) / 60
        let remainder = abs(minutes) % 60
        let offset = remainder == 0
            ? language.text("\(hours)h", "\(hours) 小时")
            : String(format: "%d:%02d", hours, remainder)
        return "\(dayLabel) · \(sign)\(offset)"
    }

    private var dateLabel: String {
        let formatter = DateFormatter()
        formatter.locale = settings.language.locale
        formatter.timeZone = clock.timeZone
        formatter.setLocalizedDateFormatFromTemplate("EEEMMMd")
        return formatter.string(from: now)
    }

    private var dayLabel: String {
        let language = settings.language
        switch TimeFormatting.dayDifference(at: now, in: clock.timeZone, from: settings.referenceZone) {
        case 0: return language.text("Today", "今天")
        case 1: return language.text("Tomorrow", "明天")
        case -1: return language.text("Yesterday", "昨天")
        case let days: return language.text("\(days)d", "\(days) 天")
        }
    }
}
