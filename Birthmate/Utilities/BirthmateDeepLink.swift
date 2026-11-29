import Foundation

/// Custom URL scheme for invite + share growth (`birthmate://`).
enum BirthmateDeepLink {
    enum Action: Equatable {
        case friendInvite(userID: String)
        case birthdate(month: Int, day: Int)
    }

    static let scheme = "birthmate"

    static func birthdateURL(month: Int, day: Int) -> URL? {
        guard isValid(month: month, day: day) else { return nil }
        var components = URLComponents()
        components.scheme = scheme
        components.host = "day"
        components.queryItems = [
            URLQueryItem(name: "month", value: String(month)),
            URLQueryItem(name: "day", value: String(day))
        ]
        return components.url
    }

    static func parse(_ url: URL) -> Action? {
        if url.scheme == scheme {
            return parseCustomScheme(url)
        }
        if url.scheme == "https" || url.scheme == "http" {
            return parseHTTPS(url)
        }
        return nil
    }

    static func isValid(month: Int, day: Int) -> Bool {
        guard (1 ... 12).contains(month) else { return false }
        var components = DateComponents()
        components.year = 2024
        components.month = month
        components.day = day
        let calendar = Calendar.current
        guard let date = calendar.date(from: components),
              calendar.component(.month, from: date) == month,
              calendar.component(.day, from: date) == day else {
            return false
        }
        return true
    }

    private static func parseCustomScheme(_ url: URL) -> Action? {
        switch url.host {
        case "friend":
            return parseFriendInvite(url)
        case "day":
            return parseBirthdate(url)
        default:
            return parseBirthdate(url)
        }
    }

    private static func parseHTTPS(_ url: URL) -> Action? {
        let path = url.path.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        guard path == "day" || path.hasPrefix("day/") || url.host?.lowercased().contains("birthmate") == true else {
            return nil
        }
        return parseBirthdate(url)
    }

    private static func parseFriendInvite(_ url: URL) -> Action? {
        guard let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
              let userID = components.queryItems?.first(where: { $0.name == "user" })?.value,
              !userID.isEmpty else {
            return nil
        }
        return .friendInvite(userID: userID)
    }

    private static func parseBirthdate(_ url: URL) -> Action? {
        if let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
           let monthItem = components.queryItems?.first(where: { $0.name == "month" }),
           let dayItem = components.queryItems?.first(where: { $0.name == "day" }),
           let month = Int(monthItem.value ?? ""),
           let day = Int(dayItem.value ?? ""),
           isValid(month: month, day: day) {
            return .birthdate(month: month, day: day)
        }

        let parts = url.path.split(separator: "/").compactMap { Int($0) }
        if parts.count >= 2, isValid(month: parts[0], day: parts[1]) {
            return .birthdate(month: parts[0], day: parts[1])
        }

        return nil
    }
}