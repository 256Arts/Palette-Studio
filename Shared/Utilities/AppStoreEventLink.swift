import Foundation

/// Parses the universal link a published App Store event points at: `https://www.256arts.com/palettestudio/appstoreevent`,
/// with optional `title` and `destination` query items. Any other host, path, or malformed URL parses to `nil` so the
/// caller falls back to its generic handling.
enum AppStoreEventLink {

    static let host = "www.256arts.com"
    // /palette3d/ is the slug from before the rename; published event links still use it.
    static let paths = ["/palettestudio/appstoreevent", "/palette3d/appstoreevent"]

    struct Parameters: Equatable {
        /// The decoded, user-visible heading to show above the event's intro. `nil` when the link omitted it.
        var title: String?
        /// The screen to bring forward, from the allowlist in `MainView.Screen`. `nil` on a bare or unrecognized value.
        var destination: MainView.Screen?
    }

    static func parse(_ url: URL) -> Parameters? {
        guard url.scheme?.lowercased() == "https", url.host()?.lowercased() == host, paths.contains(url.path()) else { return nil }
        let queryItems = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems ?? []
        // A duplicated param could arrive from a hand-edited link; the first occurrence wins deterministically.
        let title = queryItems.first { $0.name == "title" }?.value
        let destination = queryItems.first { $0.name == "destination" }?.value
            .flatMap(MainView.Screen.init(rawValue:))
        return Parameters(title: title, destination: destination)
    }
}
