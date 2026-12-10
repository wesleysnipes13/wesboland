import SwiftUI

struct TodayView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.nmTheme) private var theme

    @State private var showSettings = false
    @State private var letter: LetterTarget?
    @State private var showKicks = false
    @State private var showContractions = false

    var body: some View {
        NavigationStack {
            if let profile = store.profile {
                content(profile)
                    .navigationDestination(for: WeekRoute.self) { WeekDetailView(week: $0.week) }
                    .navigationDestination(for: VisitRoute.self) { AppointmentDetailView(templateID: $0.id) }
            }
        }
        .sheet(isPresented: $showSettings) { SettingsView() }
        .sheet(item: $letter) { LetterEditorView(week: $0.week) }
        .sheet(isPresented: $showKicks) { KickCounterView() }
        .fullScreenCover(isPresented: $showContractions) { ContractionTimerView() }
    }

    private func content(_ profile: PregnancyProfile) -> some View {
        let ga = store.ga
        return ScrollView {
            VStack(spacing: 16) {
                header(profile)

                NavigationLink(value: WeekRoute(week: ga.weeks)) {
                    HeroWeekCard(ga: ga)
                }
                .buttonStyle(.plain)

                statsRow(ga)

                TimelineCard(ga: ga)

                if let size = BabySize.forWeek(ga.weeks) {
                    SizeCard(size: size, metric: profile.useMetric, style: profile.comparison)
                        .id("size-\(ga.weeks)-\(profile.comparison.rawValue)")
                }

                ThisWeekCard(week: ga.weeks)

                if let m = Milestone.next(after: ga) {
                    MilestoneCard(milestone: m, dueDate: profile.dueDate)
                }

                UpNextCard()

                if let visit = store.nextAppointment {
                    NavigationLink(value: VisitRoute(id: visit.id)) {
                        NextVisitCard(template: visit)
                    }
                    .buttonStyle(.plain)
                }

                LetterPromptCard(week: ga.weeks) { letter = LetterTarget(week: ga.weeks) }

                toolkit(ga)

                Text("9months shares general information for expecting partners. Follow your care team's advice for your pregnancy.")
                    .font(.system(size: 12))
                    .foregroundStyle(Color.nmTextTertiary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 32)
        }
        .nmScreen()
        .toolbar(.hidden, for: .navigationBar)
        .refreshable { store.refreshToday() }
    }

    // MARK: Header

    private func header(_ profile: PregnancyProfile) -> some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 2) {
                Text(greeting(profile))
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Text(store.today.nmLong)
                    .font(.system(size: 15))
                    .foregroundStyle(Color.nmTextSecondary)
            }
            Spacer()
            Button { showSettings = true } label: {
                Image(systemName: "gearshape.fill")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(theme.color)
                    .frame(width: 44, height: 44)
                    .background(Circle().fill(Color.nmSurface))
                    .overlay(Circle().strokeBorder(Color.nmStroke, lineWidth: 1))
            }
            .accessibilityLabel("Settings")
        }
        .padding(.top, 8)
    }

    private func greeting(_ profile: PregnancyProfile) -> String {
        let hour = Calendar.current.component(.hour, from: Date())
        let part: String
        switch hour {
        case 5..<12: part = "Morning"
        case 12..<17: part = "Afternoon"
        case 17..<22: part = "Evening"
        default: part = "Late night"
        }
        let name = profile.dadName.trimmingCharacters(in: .whitespaces)
        return name.isEmpty ? "\(part), Dad" : "\(part), \(name)"
    }

    // MARK: Stats

    private func statsRow(_ ga: GestationalAge) -> some View {
        HStack(spacing: 12) {
            StatTile(value: ga.daysToGo >= 0 ? "\(ga.daysToGo)" : "+\(-ga.daysToGo)",
                     label: ga.daysToGo >= 0 ? "days to go" : "days past due",
                     symbol: "hourglass")

            VStack(alignment: .leading, spacing: 6) {
                ZStack {
                    Ring(progress: store.dadScore, lineWidth: 6, color: theme.color)
                        .frame(width: 30, height: 30)
                }
                .frame(height: 30, alignment: .leading)
                Text("\(Int((store.dadScore * 100).rounded()))%")
                    .font(.nmNumber(26))
                    .foregroundStyle(.white)
                    .contentTransition(.numericText())
                Text("dad score")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(Color.nmTextSecondary)
            }
            .nmCard(padding: 16, radius: 20)

            StatTile(value: "T\(ga.trimester)", label: ga.termLabel.lowercased(), symbol: "chart.bar.fill")
        }
    }

    // MARK: Toolkit

    private func toolkit(_ ga: GestationalAge) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Toolkit", subtitle: ga.weeks >= 28 ? "Third trimester tools, ready to go." : "You'll lean on these in the third trimester.")
            HStack(spacing: 12) {
                toolTile("figure.walk.motion", "Kick counter", "Count to 10 together") { showKicks = true }
                toolTile("stopwatch.fill", "Contractions", store.activeContraction != nil ? "Timing now…" : "Time and track") {
                    showContractions = true
                }
            }
        }
        .padding(.top, 8)
    }

    private func toolTile(_ symbol: String, _ title: String, _ subtitle: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 10) {
                IconBadge(systemName: symbol, color: theme.color, size: 42)
                Text(title).font(.system(size: 17, weight: .bold)).foregroundStyle(.white)
                Text(subtitle).font(.system(size: 13)).foregroundStyle(Color.nmTextSecondary)
            }
            .nmCard(padding: 16, radius: 22)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - This week

struct ThisWeekCard: View {
    let week: Int
    @EnvironmentObject private var store: AppStore
    @Environment(\.nmTheme) private var theme

    var body: some View {
        let info = WeekGuide.info(for: week)
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("This week")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Color.nmTextSecondary)
                    Text(info.headline)
                        .font(.system(size: 24, weight: .bold))
                        .foregroundStyle(.white)
                }
                Spacer()
                NavigationLink(value: WeekRoute(week: week)) {
                    Text("Full week")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(theme.color)
                }
            }

            GuideRow(symbol: "figure.child", title: store.personalize("{Baby}"), text: store.personalize(info.baby))
            GuideRow(symbol: "heart.fill", title: store.personalize("{Partner}"), text: store.personalize(info.partner))
            GuideRow(symbol: "bolt.fill", title: "Your move", text: store.personalize(info.yourMove), highlight: true)
        }
        .nmCard()
    }
}

struct GuideRow: View {
    let symbol: String
    let title: String
    let text: String
    var highlight: Bool = false
    @Environment(\.nmTheme) private var theme

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            IconBadge(systemName: symbol, color: theme.color, size: 38, filled: highlight)
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(highlight ? theme.color : .white)
                Text(text)
                    .font(.system(size: 16))
                    .foregroundStyle(Color.nmTextSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

// MARK: - Up next (prep)

struct UpNextCard: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.nmTheme) private var theme

    var body: some View {
        let items = Array(store.upNextPrep.prefix(3))
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Up next")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(.white)
                Spacer()
                Button("All prep") { store.selectedTab = .prep }
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(theme.color)
            }
            if items.isEmpty {
                Text("Everything's done. Seriously impressive.")
                    .foregroundStyle(Color.nmTextSecondary)
            }
            ForEach(items) { item in
                PrepRow(item: item, compact: true)
                if item.id != items.last?.id {
                    Divider().overlay(Color.nmStroke)
                }
            }
        }
        .nmCard()
    }
}

// MARK: - Next visit

struct NextVisitCard: View {
    let template: AppointmentTemplate
    @EnvironmentObject private var store: AppStore
    @Environment(\.nmTheme) private var theme

    var body: some View {
        let rec = store.record(for: template.id)
        let total = template.questions.count + rec.customQuestions.count
        let dueDate = store.profile?.dueDate ?? Date()
        let windowStart = Pregnancy.weekStart(template.startWeek, dueDate: dueDate)
        let inWindow = store.currentWeek >= template.startWeek
        HStack(spacing: 16) {
            IconBadge(systemName: template.symbol, color: theme.color, size: 52, filled: inWindow)
            VStack(alignment: .leading, spacing: 4) {
                Text(inWindow ? "Visit window open" : "Next visit")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(inWindow ? theme.color : Color.nmTextSecondary)
                Text(template.title)
                    .font(.system(size: 19, weight: .bold))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.leading)
                Group {
                    if let date = rec.scheduledDate {
                        Text("Booked \(date.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day().hour().minute()))")
                    } else {
                        Text("\(template.windowLabel) · from \(windowStart.nmShort)")
                    }
                }
                .font(.system(size: 14))
                .foregroundStyle(Color.nmTextSecondary)
                Text("\(rec.asked.count)/\(total) questions covered")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(Color.nmTextTertiary)
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .foregroundStyle(Color.nmTextTertiary)
        }
        .nmCard()
    }
}

// MARK: - Letter prompt

struct LetterPromptCard: View {
    let week: Int
    var onWrite: () -> Void
    @EnvironmentObject private var store: AppStore
    @Environment(\.nmTheme) private var theme

    var body: some View {
        let existing = store.entry(for: week)
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Label("Letter for week \(week)", systemImage: "envelope.open.fill")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(theme.color)
                Spacer()
                if store.journalStreak > 1 {
                    Label("\(store.journalStreak)-week streak", systemImage: "flame.fill")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Color.nmWarning)
                }
            }
            Text("“\(store.personalize(JournalPrompts.prompt(for: week)))”")
                .font(.system(size: 20, weight: .semibold, design: .serif))
                .foregroundStyle(.white)
                .fixedSize(horizontal: false, vertical: true)
            Button(action: onWrite) {
                Label(existing == nil ? "Write this week's letter" : "Keep writing", systemImage: "pencil")
            }
            .buttonStyle(SoftButtonStyle())
        }
        .nmCard()
    }
}
