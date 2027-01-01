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
