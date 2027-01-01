import Combine
import Foundation

enum UpdateChecker {
    static let releases = URL(string: "https://github.com/Bit-Part-Young/MenuClock/releases/latest")!
    static let installed = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""

    enum Status {
        case idle, checking, current, available(String), failed
    }

    static func components(_ version: String) -> [Int]? {
        let parts = version.split(separator: ".", omittingEmptySubsequences: false)
        guard (2...3).contains(parts.count),
              parts.allSatisfy({ !$0.isEmpty && $0.allSatisfy { $0.isASCII && $0.isNumber } }) else { return nil }
        let numbers = parts.compactMap { Int($0) }
        guard numbers.count == parts.count else { return nil }
        return numbers.count == 2 ? numbers + [0] : numbers
    }

    // GitHub redirects /latest to the latest stable tag. No account or asset download is needed.
    static func check(installedVersion: String = installed) async -> Status {
        var request = URLRequest(url: releases, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 15)
        request.httpMethod = "HEAD"
        let session = URLSession(configuration: .ephemeral)
        defer { session.finishTasksAndInvalidate() }
        do {
            let (_, response) = try await session.data(for: request)
            guard let http = response as? HTTPURLResponse, http.statusCode == 200,
                  let url = http.url, url.scheme == "https", url.host == releases.host,
                  url.deletingLastPathComponent().path == "/Bit-Part-Young/MenuClock/releases/tag",
                  url.lastPathComponent.hasPrefix("v") else { return .failed }
            let version = String(url.lastPathComponent.dropFirst())
            guard let latest = components(version), let local = components(installedVersion) else { return .failed }
            return local.lexicographicallyPrecedes(latest) ? .available(version) : .current
        } catch {
            return .failed
        }
    }
}

enum UpdateFrequency: String, CaseIterable {
    case daily, weekly, monthly

    func displayName(in language: AppLanguage) -> String {
        switch self {
        case .daily: return language.text("Daily", "每天")
        case .weekly: return language.text("Weekly", "每周")
        case .monthly: return language.text("Monthly", "每月")
        }
    }

    func next(after date: Date) -> Date {
        let component: Calendar.Component
        switch self {
        case .daily: component = .day
        case .weekly: component = .weekOfYear
        case .monthly: component = .month
        }
        return Calendar.current.date(byAdding: component, value: 1, to: date)
            ?? date.addingTimeInterval(86400)
    }
}

@MainActor
final class UpdateManager: ObservableObject {
    static let shared = UpdateManager()
    @Published private(set) var status: UpdateChecker.Status = .idle
    @Published var automatic: Bool {
        didSet {
            defaults.set(automatic, forKey: "automaticUpdates")
            checkIfDue()
        }
    }
    @Published var frequency: UpdateFrequency {
        didSet {
            defaults.set(frequency.rawValue, forKey: "updateFrequency")
            checkIfDue()
        }
    }

    private let defaults: UserDefaults
    private let check: () async -> UpdateChecker.Status
    private var subscription: AnyCancellable?
    private var retryAfter: Date?

    init(defaults: UserDefaults = .standard,
         check: @escaping () async -> UpdateChecker.Status = { await UpdateChecker.check() }) {
        self.defaults = defaults
        self.check = check
        automatic = defaults.bool(forKey: "automaticUpdates")
        frequency = defaults.string(forKey: "updateFrequency").flatMap(UpdateFrequency.init) ?? .weekly
        if let version = defaults.string(forKey: "availableUpdate"),
           let remote = UpdateChecker.components(version),
           let local = UpdateChecker.components(UpdateChecker.installed),
           local.lexicographicallyPrecedes(remote) {
            status = .available(version)
        }
    }

    func start() {
        // Reuse the clock tick, including the first tick after wake.
        subscription = ClockTicker.shared.$now.sink { [weak self] _ in self?.checkIfDue() }
    }

    func checkIfDue() {
        guard automatic else { return }
        let now = Date()
        if let retryAfter, now < retryAfter { return }
        if let last = defaults.object(forKey: "lastSuccessfulUpdateCheck") as? Date,
           last <= now, now < frequency.next(after: last) { return }
        checkNow(manual: false)
    }

    func checkNow(manual: Bool = true) {
        if case .checking = status { return }
        let previous = status
        status = .checking
        Task {
            let result = await check()
            if case .failed = result {
                retryAfter = Date().addingTimeInterval(3600)
                status = manual ? .failed : previous
                return
            }
            defaults.set(Date(), forKey: "lastSuccessfulUpdateCheck")
            retryAfter = nil
            if case .available(let version) = result {
                defaults.set(version, forKey: "availableUpdate")
            } else {
                defaults.removeObject(forKey: "availableUpdate")
            }
            status = result
        }
    }
}
