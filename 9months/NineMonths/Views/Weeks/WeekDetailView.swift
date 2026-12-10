import SwiftUI

struct WeekDetailView: View {
    @State var week: Int
    @EnvironmentObject private var store: AppStore

    var body: some View {
        ScrollView {
            WeekDetailContent(week: week)
                .id(week)
                .padding(.horizontal, 20)
                .padding(.bottom, 32)
        }
        .nmScreen()
        .navigationTitle("Week \(week)")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                Button { step(-1) } label: { Image(systemName: "chevron.left") }
                    .disabled(week <= WeekGuide.firstWeek)
                Button { step(1) } label: { Image(systemName: "chevron.right") }
                    .disabled(week >= WeekGuide.lastWeek)
            }
        }
    }

    private func step(_ d: Int) {
        Haptics.tap()
        withAnimation(.easeInOut(duration: 0.2)) { week += d }
    }
}

struct WeekDetailContent: View {
    let week: Int
    @EnvironmentObject private var store: AppStore
    @Environment(\.nmTheme) private var theme
    @State private var letter: LetterTarget?

    var body: some View {
        if let profile = store.profile {
            let info = WeekGuide.info(for: week)
            let start = Pregnancy.weekStart(week, dueDate: profile.dueDate)
            let end = Pregnancy.weekEnd(week, dueDate: profile.dueDate)
            let isCurrent = week == store.currentWeek
            let visits = AppointmentCatalog.all.filter { week >= $0.startWeek && week < $0.endWeek }
            let prep = store.allPrepItems.filter { $0.targetWeek == week }

            VStack(spacing: 16) {
                // Header
                VStack(spacing: 10) {
                    Text(BabySize.forWeek(week)?.emoji ?? "✨")
                        .font(.system(size: 64))
                    Text("Week \(week)")
                        .font(.nmNumber(40, weight: .heavy))
                        .foregroundStyle(theme.ink)
                    Text(info.headline)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(theme.ink.opacity(0.85))
                    Text("\(start.nmShort) – \(end.nmMedium)")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(theme.ink.opacity(0.7))
                    if isCurrent {
                        Text("You are here")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(theme.color)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 5)
                            .background(Capsule().fill(theme.ink))
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 26)
                .background(theme.gradient)
                .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))

                if let size = BabySize.forWeek(week) {
                    SizeCard(size: size, metric: profile.useMetric, style: profile.comparison)
                }

                VStack(alignment: .leading, spacing: 18) {
                    GuideRow(symbol: "figure.child", title: profile.personalize("{Baby}"), text: profile.personalize(info.baby))
                    GuideRow(symbol: "heart.fill", title: profile.personalize("{Partner}"), text: profile.personalize(info.partner))
                    GuideRow(symbol: "bolt.fill", title: "Your move", text: profile.personalize(info.yourMove), highlight: true)
                }
                .nmCard()

                HStack(alignment: .top, spacing: 14) {
                    Image(systemName: "lightbulb.fill")
                        .font(.system(size: 20))
                        .foregroundStyle(Color.nmWarning)
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Did you know?")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundStyle(.white)
                        Text(profile.personalize(info.fact))
                            .font(.system(size: 16))
                            .foregroundStyle(Color.nmTextSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .nmCard()

                if !visits.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Visits in this window")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundStyle(.white)
                        ForEach(visits) { v in
                            NavigationLink(value: VisitRoute(id: v.id)) {
                                HStack(spacing: 12) {
                                    IconBadge(systemName: v.symbol, color: theme.color, size: 36)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(v.title).font(.system(size: 16, weight: .semibold)).foregroundStyle(.white)
                                        Text(v.windowLabel).font(.system(size: 13)).foregroundStyle(Color.nmTextSecondary)
                                    }
                                    Spacer()
                                    Image(systemName: "chevron.right").foregroundStyle(Color.nmTextTertiary)
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .nmCard()
                }

                if !prep.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Prep due this week")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundStyle(.white)
                        ForEach(prep) { item in
                            PrepRow(item: item, compact: true)
                        }
                    }
                    .nmCard()
                }

                VStack(alignment: .leading, spacing: 12) {
                    Label("Letter prompt", systemImage: "envelope.open.fill")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(theme.color)
                    Text("“\(profile.personalize(JournalPrompts.prompt(for: week)))”")
                        .font(.system(size: 19, weight: .semibold, design: .serif))
                        .foregroundStyle(.white)
                        .fixedSize(horizontal: false, vertical: true)
                    if week <= store.currentWeek {
                        Button(store.entry(for: week) == nil ? "Write it" : "Open letter") {
                            letter = LetterTarget(week: week)
                        }
                        .buttonStyle(SoftButtonStyle())
                    } else {
                        Text("Unlocks in week \(week).")
                            .font(.system(size: 14))
                            .foregroundStyle(Color.nmTextTertiary)
                    }
                }
                .nmCard()
            }
            .sheet(item: $letter) { LetterEditorView(week: $0.week) }
        }
    }
}
