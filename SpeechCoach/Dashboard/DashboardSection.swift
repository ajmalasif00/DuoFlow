import SwiftUI

/// The four sidebar sections.
enum DashboardSection: String, CaseIterable, Identifiable {
    case journey, profile, training, words

    var id: String { rawValue }

    var name: String {
        switch self {
        case .journey: "Journey"
        case .profile: "Profile"
        case .training: "Training"
        case .words: "Words"
        }
    }

    var symbol: String {
        switch self {
        case .journey: "map"
        case .profile: "person.text.rectangle"
        case .training: "target"
        case .words: "book.closed"
        }
    }
}

/// Pages you can drill down to from any section.
enum DashboardRoute: Hashable {
    case area(Area)
    case aspect(String)
    case word(String)
    case trail
}

/// Which section and page the dashboard shows.
@Observable
final class DashboardNavigation {
    var section: DashboardSection = .journey
    var paths: [DashboardSection: [DashboardRoute]] = [:]
    /// Goes up when something outside the window (a notification) wants it open.
    private(set) var openRequests = 0

    func open(_ route: DashboardRoute) { paths[section, default: []].append(route) }

    /// Choosing a section always lands on its first page.
    func show(_ section: DashboardSection) {
        self.section = section
        paths[section] = []
    }

    func requestWindow(on section: DashboardSection = .journey) {
        show(section)
        openRequests += 1
    }

    func move(by step: Int) {
        let all = DashboardSection.allCases
        guard let index = all.firstIndex(of: section) else { return }
        show(all[min(max(index + step, 0), all.count - 1)])
    }
}
