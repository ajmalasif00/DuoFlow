import SwiftUI

/// A full-window celebration, like a page of the chalkboard.
struct MomentView: View {
    let moment: Moment

    @Environment(DashboardStore.self) private var store
    @Environment(DashboardNavigation.self) private var navigation
    @State private var profession = ""

    var body: some View {
        ZStack(alignment: .topTrailing) {
            background.ignoresSafeArea()

            GeometryReader { geometry in
                ScrollView {
                    VStack(spacing: Theme.Space.xl) {
                        VStack(spacing: Theme.Space.s) {
                            Text(title).font(Theme.Fonts.display).accessibilityAddTraits(.isHeader)
                            if let message { Text(message).font(Theme.Fonts.body) }
                        }
                        content
                        buttons
                    }
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: 620)
                    .padding(Theme.Space.xxl)
                    .frame(maxWidth: .infinity, minHeight: geometry.size.height)
                }
                .scrollBounceBehavior(.basedOnSize)
            }

            Button { store.dismissMoment() } label: {
                Image(systemName: "xmark").font(Theme.Fonts.headline)
                    .frame(width: Theme.hitArea, height: Theme.hitArea)
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .keyboardShortcut(.cancelAction)
            .accessibilityLabel("Close")
            .padding(Theme.Space.m)
        }
        .foregroundStyle(Theme.Colors.reward)
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isModal)
    }

    private var growth: Growth { store.growth }
    private var animal: String { growth.current.animal.lowercased() }
    private var snapshot: DashboardSnapshot? { store.snapshot }

    @ViewBuilder private var background: some View {
        Theme.Colors.boardSurface
        // A new world brings its own background, once the art exists.
        if moment.kind == .newChapter, let image = NSImage(named: "world-\(growth.current.world + 1)") {
            Image(nsImage: image).resizable().scaledToFill().opacity(Theme.Opacity.artwork)
        }
    }

    // MARK: Words

    private var title: String {
        switch moment.kind {
        case .welcome: "Welcome to DuoFlow"
        case .profileReveal: "This is your English"
        case .upgradeComplete: "You used it for real"
        case .aspectAchieved: "You achieved \(latestAchieved?.name ?? "an aspect")"
        case .levelUp: "Your \(store.previousLevel.animal.lowercased()) became a \(animal)"
        case .newChapter: "Welcome to \(growth.current.worldName.lowercased())"
        case .weeklyCheckIn: "Your week"
        case .refresh: "A little refresh"
        }
    }

    private var message: String? {
        switch moment.kind {
        case .welcome:
            "Hold a key, speak, and your words appear where your cursor is.\nAs you talk, you'll see your English grow."
        case .profileReveal: "Strengths first, then what we'll work on together."
        case .upgradeComplete: nil
        case .aspectAchieved: latestAchieved?.beforeAfter
        case .levelUp: "You're moving faster."
        case .newChapter: "You're a \(animal) now, and your English is \(GrowthLevel.worlds[growth.current.world].motion)."
        case .weeklyCheckIn: snapshot?.headline
        case .refresh: "\(refreshName) is slipping a bit. Let's give it 3 days of refresh."
        }
    }

    private var primaryTitle: String {
        switch moment.kind {
        case .welcome: "Start talking"
        case .profileReveal: "Start training"
        case .upgradeComplete: "See tomorrow's at 9 AM"
        case .aspectAchieved: "Pick the next aspect"
        case .levelUp: "Keep going"
        case .newChapter: "Explore the trail"
        case .weeklyCheckIn: "Start next week"
        case .refresh: "Start refresh"
        }
    }

    private var latestAchieved: AchievedAspect? { snapshot?.achieved.max { $0.date < $1.date } }

    private var refreshName: String {
        let name = snapshot?.achieved.first { $0.needsRefresh }?.name ?? "One aspect"
        return name.prefix(1).uppercased() + name.dropFirst()
    }

    // MARK: Middle content

    @ViewBuilder private var content: some View {
        switch moment.kind {
        case .welcome: WelcomeContent(profession: $profession, onSubmit: finish)
        case .profileReveal: if let snapshot { ProfileRevealContent(snapshot: snapshot) }
        case .upgradeComplete: UpgradeCompleteContent(sentence: snapshot?.upgrade?.usedSentence, owned: store.ownedCount)
        case .aspectAchieved: if let snapshot { AspectAchievedContent(snapshot: snapshot, aspectID: latestAchieved?.id) }
        case .levelUp: LevelChangeContent(from: store.previousLevel, to: growth.current)
        case .newChapter: LevelChangeContent(from: store.previousLevel, to: growth.current, size: 220)
        case .weeklyCheckIn: if let snapshot { WeeklyContent(snapshot: snapshot, animal: animal, owned: store.ownedCount) }
        case .refresh: EmptyView()
        }
    }

    // MARK: Buttons

    private var buttons: some View {
        VStack(spacing: Theme.Space.xxs) {
            Button(primaryTitle, action: finish)
                .buttonStyle(PrimaryButtonStyle(onBoardSurface: true))
                .keyboardShortcut(.defaultAction)
            if moment.kind == .profileReveal { quiet("Swap one") }
            if moment.kind == .weeklyCheckIn { quiet("Change the pair") }
        }
    }

    private func quiet(_ title: String) -> some View {
        Button(title) {
            navigation.show(.training)
            store.dismissMoment()
        }
        .buttonStyle(QuietButtonStyle(color: Theme.Colors.reward))
    }

    private func finish() {
        switch moment.kind {
        case .welcome:
            let answer = profession.trimmingCharacters(in: .whitespaces)
            if !answer.isEmpty { Task { await store.setProfession(answer) } }
        case .aspectAchieved, .refresh:
            navigation.show(.training)
        case .newChapter:
            navigation.show(.journey)
            navigation.open(.trail)
        case .profileReveal, .upgradeComplete, .levelUp, .weeklyCheckIn:
            break
        }
        store.dismissMoment()
    }
}

#Preview("Level up") { DashboardPreview(.evening) { _ in MomentView(moment: Moment(id: "p", kind: .levelUp)) } }
#Preview("Profile reveal") { DashboardPreview(.evening) { _ in MomentView(moment: Moment(id: "p", kind: .profileReveal)) } }
#Preview("Week") { DashboardPreview(.weekEnd) { _ in MomentView(moment: Moment(id: "p", kind: .weeklyCheckIn)) } }
