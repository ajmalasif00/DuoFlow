//
//  DashboardNotifications.swift
//  SpeechCoach
//
//  Posts the dashboard's notifications and opens the right place when one is
//  clicked. The evening "recap ready" notification is still posted by the
//  review itself; clicking it opens Journey.
//

import UserNotifications

@Observable
final class DashboardNotifications: NSObject, UNUserNotificationCenterDelegate {
    enum Kind: String, CaseIterable {
        case upgrade, day, profile, week

        var title: String {
            switch self {
            case .upgrade: "Today's upgrade"
            case .day: "Your day is ready"
            case .profile: "Your profile is ready"
            case .week: "Your week is ready"
            }
        }

        var body: String {
            switch self {
            case .upgrade: "A sharper phrase from your own words is waiting."
            case .day: "See what went well today."
            case .profile: "See your English across 8 areas."
            case .week: "Take a minute to look back."
            }
        }

        var identifier: String { "dashboard.\(rawValue)" }
        init?(identifier: String) { self.init(rawValue: identifier.replacingOccurrences(of: "dashboard.", with: "")) }
    }

    /// Called when a notification is clicked. `nil` is the evening review's own notification.
    @ObservationIgnored var onOpen: (Kind?) -> Void = { _ in }

    private static let announcedKey = "dashboardAnnounced"

    /// Takes over notification clicks. Call after AppState exists.
    func install() { UNUserNotificationCenter.current().delegate = self }

    func post(_ kind: Kind) { send(kind, trigger: nil) }

    /// Keeps the 9 AM upgrade in step with the data, and announces a new profile or week once.
    func update(for snapshot: DashboardSnapshot, waiting: [Moment], now: Date = .now) {
        let isRevealed = snapshot.state != .gettingToKnowYou
        if isRevealed, snapshot.upgrade != nil,
           let nine = Calendar.current.nextDate(after: now, matching: DateComponents(hour: 9), matchingPolicy: .nextTime) {
            let parts = Calendar.current.dateComponents([.year, .month, .day, .hour], from: nine)
            send(.upgrade, trigger: UNCalendarNotificationTrigger(dateMatching: parts, repeats: false))
        } else {
            UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [Kind.upgrade.identifier])
        }

        var announced = UserDefaults.standard.stringArray(forKey: Self.announcedKey) ?? []
        for moment in waiting where !announced.contains(moment.id) {
            guard moment.kind == .profileReveal || moment.kind == .weeklyCheckIn else { continue }
            post(moment.kind == .profileReveal ? .profile : .week)
            announced.append(moment.id)
        }
        UserDefaults.standard.set(announced, forKey: Self.announcedKey)
    }

    private func send(_ kind: Kind, trigger: UNNotificationTrigger?) {
        let center = UNUserNotificationCenter.current()
        Task {
            guard (try? await center.requestAuthorization(options: [.alert, .sound])) == true else { return }
            let content = UNMutableNotificationContent()
            content.title = kind.title
            content.body = kind.body
            try? await center.add(UNNotificationRequest(identifier: kind.identifier, content: content, trigger: trigger))
        }
    }

    nonisolated func userNotificationCenter(_ center: UNUserNotificationCenter,
                                            didReceive response: UNNotificationResponse) async {
        let identifier = response.notification.request.identifier
        await MainActor.run { onOpen(Kind(identifier: identifier)) }
    }

    nonisolated func userNotificationCenter(_ center: UNUserNotificationCenter,
                                            willPresent notification: UNNotification) async -> UNNotificationPresentationOptions {
        [.banner, .sound]
    }
}
