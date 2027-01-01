import Foundation

enum AppLanguage: String, CaseIterable {
    case system
    case english = "en"
    case chinese = "zh-Hans"

    func resolved(for languages: [String] = Locale.preferredLanguages) -> Self {
        guard self == .system else { return self }
        return languages.first?.hasPrefix("zh") == true ? .chinese : .english
    }

    func displayName(in language: AppLanguage) -> String {
        switch self {
        case .system: return language.text("Follow System", "跟随系统")
        case .english: return "English"
        case .chinese: return "简体中文"
        }
    }

    var locale: Locale { Locale(identifier: resolved() == .chinese ? "zh_CN" : "en_US") }

    func text(_ english: String, _ chinese: String) -> String {
        resolved() == .chinese ? chinese : english
    }
}

enum AppAppearance: String, CaseIterable {
    case system, light, dark

    func displayName(in language: AppLanguage) -> String {
        switch self {
        case .system: return language.text("Follow System", "跟随系统")
        case .light: return language.text("Light", "浅色")
        case .dark: return language.text("Dark", "深色")
        }
    }
}

enum MenuBarMode: String, Codable, CaseIterable, Identifiable {
    case primaryOnly
    case secondaryOnly
    case primaryPlusSecondary

    var id: String { rawValue }

    func displayName(in language: AppLanguage) -> String {
        switch self {
        case .primaryOnly: return language.text("Local Only", "仅本地时间")
        case .secondaryOnly: return language.text("Secondary Only", "仅第二时钟")
        case .primaryPlusSecondary: return language.text("Local + Secondary", "本地和第二时钟")
        }
    }
}

enum TimeFormatStyle: String, Codable, CaseIterable, Identifiable {
    case automatic      // follow system locale
    case twelveHour     // always 12h with AM/PM
    case twentyFourHour // always 24h

    var id: String { rawValue }

    func displayName(in language: AppLanguage) -> String {
        switch self {
        case .automatic:      return language.text("Automatic (Follow System)", "自动（跟随系统）")
        case .twelveHour:     return language.text("12-Hour (1:45 PM)", "12小时制（下午1:45）")
        case .twentyFourHour: return language.text("24-Hour (13:45)", "24小时制（13:45）")
        }
    }

    /// DateFormatter template for a short time string under this style.
    /// "jmm" = locale-preferred, "hmm" = forced 12h, "Hmm" = forced 24h.
    var dateTemplate: String {
        switch self {
        case .automatic:      return "jmm"
        case .twelveHour:     return "hmm"
        case .twentyFourHour: return "Hmm"
        }
    }
}

enum MenuBarDateStyle: String, Codable, CaseIterable, Identifiable {
    case hidden          // no date
    case short           // "Thu"
    case medium          // "Thu Apr 10"
    case full            // "Thursday, April 10"

    var id: String { rawValue }

    func displayName(in language: AppLanguage) -> String {
        switch self {
        case .hidden: return language.text("Hidden", "隐藏")
        case .short:  return language.text("Day Only (Thu)", "仅星期（周四）")
        case .medium: return language.text("Day + Date (Thu Apr 10)", "星期和日期（4月10日周四）")
        case .full:   return language.text("Full (Thursday, April 10)", "完整日期（4月10日星期四）")
        }
    }

    var dateTemplate: String? {
        switch self {
        case .hidden: return nil
        case .short:  return "EEE"
        case .medium: return "EEEMMMd"
        case .full:   return "EEEEMMMMd"
        }
    }
}

enum MenuBarClockOrder: String, Codable, CaseIterable, Identifiable {
    case localFirst
    case secondaryFirst

    var id: String { rawValue }
    func displayName(in language: AppLanguage) -> String {
        switch self {
        case .localFirst:     return language.text("Local · Secondary", "本地 · 第二时钟")
        case .secondaryFirst: return language.text("Secondary · Local", "第二时钟 · 本地")
        }
    }
}

enum MenuBarDatePosition: String, Codable, CaseIterable, Identifiable {
    case leading
    case trailing

    var id: String { rawValue }
    func displayName(in language: AppLanguage) -> String {
        switch self {
        case .leading:  return language.text("Before Clocks", "时钟之前")
        case .trailing: return language.text("After Clocks", "时钟之后")
        }
    }
}

enum MenuBarSeparator: String, Codable, CaseIterable, Identifiable {
    case bullet     = "•"
    case middleDot  = "·"
    case pipe       = "|"
    case dash       = "—"
    case slash      = "/"
    case space      = " "

    var id: String { rawValue }

    func displayName(in language: AppLanguage) -> String {
        switch self {
        case .bullet:    return language.text("Bullet  •", "圆点  •")
        case .middleDot: return language.text("Middle Dot  ·", "中点  ·")
        case .pipe:      return language.text("Pipe  |", "竖线  |")
        case .dash:      return language.text("Dash  —", "长横线  —")
        case .slash:     return language.text("Slash  /", "斜线  /")
        case .space:     return language.text("Space", "空格")
        }
    }
}
