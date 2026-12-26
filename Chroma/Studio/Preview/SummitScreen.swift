import ChromaCore
import Foundation

enum SummitScreen: String, CaseIterable {
    case list = "List"
    case detail = "Detail"
    case settings = "Settings"

    var title: String {
        switch self {
        case .list: "Trails"
        case .detail: "Overview"
        case .settings: "Settings"
        }
    }

    var symbol: String {
        switch self {
        case .list: "map"
        case .detail: "mountain.2"
        case .settings: "gearshape"
        }
    }

    /// Includes controls revealed by interacting with the example.
    func tokens(desktop: Bool) -> Set<Token> {
        var result: Set<Token> = [.textPrimary, .textSecondary, .actionTint, .separatorStandard]
        if desktop {
            result.formUnion([
                .selectionBackground, .selectionForeground, .surfaceSecondary, .surfaceElevated,
            ])
        }
        switch self {
        case .list:
            result.formUnion([
                .backgroundPrimary, .fillTertiary, .textPlaceholder, .statusSuccess,
                .statusWarning, .statusInformation, .statusError, .actionDestructive,
                .brandPrimary, .brandSecondary, .brandTertiary, .brandAccent, .brandComplementary,
            ])
        case .detail:
            result.formUnion([
                .backgroundPrimary, .surfaceCard, .borderSubtle, .statusError, .statusWarning,
                .statusInformation, .actionPrimary,
                .actionOnPrimary, .actionSecondary, .actionOnSecondary, .statusSuccess,
                .brandPrimary, .brandSecondary, .brandTertiary, .brandAccent, .brandComplementary,
            ])
        case .settings:
            result.formUnion([
                .backgroundGrouped, .backgroundGroupedSecondary, .actionDestructive,
                .textPlaceholder, .statusInformation, .statusSuccess, .brandSecondary,
            ])
        }
        return result
    }
}

struct Trail: Identifiable {
    let id: String
    let location: String
    let distance: Double
    let ascent: Int
    let time: String
    let state: Token
    let status: String

    static let cascade = Trail(
        id: "Cascade Loop", location: "North Cascades", distance: 8.4, ascent: 420,
        time: "2h 35m", state: .statusSuccess, status: "Open")
    static let routes = [
        cascade,
        Trail(
            id: "Mirror Lake", location: "Mount Hood", distance: 6.8, ascent: 190, time: "1h 45m",
            state: .statusInformation, status: "Easy"),
        Trail(
            id: "Skyline Ridge", location: "Mount Rainier", distance: 11.2, ascent: 770, time: "4h 10m",
            state: .statusWarning, status: "Steep"),
        Trail(
            id: "Cedar Falls", location: "Rattlesnake Lake", distance: 4.5, ascent: 126, time: "1h 15m",
            state: .statusSuccess, status: "Open"),
        Trail(
            id: "Glacier Pass", location: "Olympic", distance: 13.7, ascent: 923, time: "5h 10m",
            state: .statusError, status: "Closed"),
    ]
}

struct SummitSession {
    var route = Trail.cascade
    var query = ""
    var favorites: Set<String> = [Trail.cascade.id, "Cedar Falls"]
    var favoritesOnly = false
    var tracking = false
    var offline = true
    var alerts = false
    var metric = true
    var name = "Alex"
    var revealed: String?

    var filtered: [Trail] {
        Trail.routes.filter { trail in
            (!favoritesOnly || favorites.contains(trail.id))
                && (query.isEmpty
                    || (trail.id + " " + trail.location).localizedCaseInsensitiveContains(query))
        }
    }

    /// Show a representative state for inspection without changing the interactive session.
    func revealing(_ token: Token, on screen: SummitScreen) -> Self {
        var sample = self
        switch screen {
        case .list:
            sample.query = ""
            sample.favoritesOnly = false
            sample.revealed = nil
            if token == .actionDestructive {
                let example = Trail.routes.first { favorites.contains($0.id) } ?? Trail.cascade
                sample.favorites.insert(example.id)
                sample.revealed = example.id
            }
        case .detail:
            if let example = Trail.routes.first(where: { $0.state == token }), route.state != token {
                sample.route = example
                sample.tracking = false
            }
        case .settings:
            if token == .textPlaceholder { sample.name = "" }
        }
        return sample
    }

    mutating func favorite(_ trail: Trail) {
        favorites.formSymmetricDifference([trail.id])
        revealed = nil
    }

    func distance(_ trail: Trail) -> String {
        let value = metric ? trail.distance : trail.distance / 1.609344
        return value.formatted(.number.precision(.fractionLength(1))) + (metric ? " km" : " mi")
    }
}

extension Token {
    var componentUsage: String? {
        switch self {
        case .actionPrimary, .actionOnPrimary: "Start hike button"
        case .actionSecondary, .actionOnSecondary: "Save trail button"
        case .actionTint: "Navigation, elevation chart and controls"
        case .actionDestructive: "Remove and clear bookmarks"
        case .brandSecondary: "Trail illustrations and profile icon"
        case .brandPrimary, .brandTertiary, .brandAccent, .brandComplementary: "Trail illustrations"
        case .surfaceCard, .borderSubtle: "Metrics and elevation cards"
        case .backgroundPrimary: "Trails and overview backgrounds"
        case .backgroundGrouped, .backgroundGroupedSecondary: "Settings and form groups"
        case .textPrimary, .textSecondary: "Headings, rows and metrics"
        case .textPlaceholder, .fillTertiary: "Search and field prompts"
        case .selectionForeground, .selectionBackground, .surfaceSecondary: "Mac sidebar"
        case .surfaceElevated: "Mac title bar"
        case .separatorStandard: "Row and metric dividers"
        case .statusInformation, .statusSuccess: "Trail badges and preferences"
        case .statusWarning, .statusError: "Steep and closed trail badges"
        default: nil
        }
    }
}
