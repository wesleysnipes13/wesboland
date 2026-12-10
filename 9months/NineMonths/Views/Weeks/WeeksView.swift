import SwiftUI

struct WeeksView: View {
    enum Mode: String, CaseIterable, Identifiable {
        case calendar = "Calendar"
        case weeks = "Week by week"
        var id: String { rawValue }
    }

    @EnvironmentObject private var store: AppStore
    @Environment(\.nmTheme) private var theme

    @State private var mode: Mode = .calendar
    @State private var month = Date()
    @State private var selectedDay = Date()
    @State private var selectedWeek: Int?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    Picker("View", selection: $mode) {
                        ForEach(Mode.allCases) { Text($0.rawValue).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    .padding(.top, 4)

                    if let profile = store.profile {
                        switch mode {
                        case .calendar: calendarMode(profile)
                        case .weeks: weekMode
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 32)
            }
            .nmScreen()
            .navigationTitle("Weeks")
            .navigationDestination(for: WeekRoute.self) { WeekDetailView(week: $0.week) }
            .navigationDestination(for: VisitRoute.self) { AppointmentDetailView(templateID: $0.id) }
        }
    }

    // MARK: Calendar mode

    private func calendarMode(_ profile: PregnancyProfile) -> some View {
        let events = CalendarEvents(dueDate: profile.dueDate, theme: store.theme,
                                    records: store.data.appointments,
                                    openPrep: store.allPrepItems.filter { !store.isDone($0) })
        let ga = Pregnancy.gestationalAge(on: selectedDay, dueDate: profile.dueDate)
        let dayEvents = events.events(on: selectedDay)

        return VStack(spacing: 16) {
            VStack(spacing: 16) {
                MonthCalendarView(dueDate: profile.dueDate, month: $month, selected: $selectedDay,
                                  markers: { events.colors(on: $0) })
                Divider().overlay(Color.nmStroke)
                DayDetailCard(date: selectedDay, dueDate: profile.dueDate)
            }
            .nmCard(padding: 18)

            HStack(spacing: 16) {
                legend(theme.color, "Milestone")
                legend(Color.nmWarning, "Visit")
                legend(Color.nmSuccess, "Prep due")
            }
            .font(.system(size: 13))
            .foregroundStyle(Color.nmTextSecondary)

            if !dayEvents.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    ForEach(dayEvents) { e in
                        HStack(spacing: 12) {
                            Circle().fill(e.color).frame(width: 10, height: 10)
                            Text(e.title)
                                .font(.system(size: 16, weight: .medium))
                                .foregroundStyle(.white)
                            Spacer()
                        }
                    }
                }
                .nmCard()
            }

            NavigationLink(value: WeekRoute(week: ga.weeks)) {
                HStack {
                    Text("Open week \(ga.weeks)")
                        .font(.system(size: 17, weight: .semibold))
                    Spacer()
                    Image(systemName: "arrow.right")
                }
                .foregroundStyle(theme.ink)
                .padding(.horizontal, 22)
                .frame(height: 56)
                .background(Capsule().fill(theme.color))
            }
            .buttonStyle(.plain)

            Button("Jump to today") {
                withAnimation {
                    selectedDay = Date()
                    month = Date()
                }
            }
            .buttonStyle(SoftButtonStyle())
        }
    }

    private func legend(_ color: Color, _ text: String) -> some View {
        HStack(spacing: 6) {
            Circle().fill(color).frame(width: 7, height: 7)
            Text(text)
        }
    }

    // MARK: Week-by-week mode

    private var weekMode: some View {
        let week = selectedWeek ?? max(store.currentWeek, WeekGuide.firstWeek)
        return VStack(spacing: 16) {
            WeekStrip(selected: Binding(get: { week }, set: { selectedWeek = $0 }), current: store.currentWeek)
            WeekDetailContent(week: week)
                .id(week)
                .transition(.opacity)
        }
        .animation(.easeInOut(duration: 0.2), value: week)
    }
}

// MARK: - Week strip

struct WeekStrip: View {
    @Binding var selected: Int
    let current: Int
    @EnvironmentObject private var store: AppStore
    @Environment(\.nmTheme) private var theme

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(WeekGuide.firstWeek...WeekGuide.lastWeek, id: \.self) { w in
                        let isSel = w == selected
                        Button {
                            Haptics.tap()
                            selected = w
                        } label: {
                            VStack(spacing: 4) {
                                Text("\(w)")
                                    .font(.nmNumber(22))
                                Text(BabySize.forWeek(w)?.emoji ?? "")
                                    .font(.system(size: 16))
                                Circle()
                                    .fill(w == current ? (isSel ? theme.ink : theme.color) : .clear)
                                    .frame(width: 5, height: 5)
                            }
                            .foregroundStyle(isSel ? theme.ink : .white)
                            .frame(width: 56, height: 86)
                            .background(
                                RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    .fill(isSel ? theme.color : Color.nmSurface)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    .strokeBorder(isSel ? .clear : Color.nmStroke, lineWidth: 1)
                            )
                        }
                        .buttonStyle(.plain)
                        .id(w)
                    }
                }
                .padding(.vertical, 2)
            }
            .onAppear { proxy.scrollTo(selected, anchor: .center) }
            .onChange(of: selected) { _, w in
                withAnimation { proxy.scrollTo(w, anchor: .center) }
            }
        }
    }
}

// MARK: - Calendar events

struct CalendarEvent: Identifiable {
    let id: String
    let title: String
    let color: Color
}

/// Precomputes which days carry milestones, visits, and prep deadlines.
struct CalendarEvents {
    private var byDay: [Date: [CalendarEvent]] = [:]

    init(dueDate: Date, theme: AccentTheme, records: [String: AppointmentRecord], openPrep: [PrepItem]) {
        let cal = Calendar.current
        var map: [Date: [CalendarEvent]] = [:]

        func add(_ date: Date, _ event: CalendarEvent) {
            map[cal.startOfDay(for: date), default: []].append(event)
        }

        for m in Milestone.all {
            add(Pregnancy.date(forGestationalDays: m.gaDays, dueDate: dueDate),
                CalendarEvent(id: "m-\(m.id)", title: m.title, color: theme.color))
        }
        for t in AppointmentCatalog.all {
            if let d = records[t.id]?.scheduledDate {
                add(d, CalendarEvent(id: "v-\(t.id)", title: "\(t.title) (booked)", color: .nmWarning))
            } else {
                add(Pregnancy.weekStart(t.startWeek, dueDate: dueDate),
                    CalendarEvent(id: "vw-\(t.id)", title: "Window opens: \(t.title)", color: .nmWarning))
            }
        }
        for item in openPrep {
            add(Pregnancy.weekStart(item.targetWeek, dueDate: dueDate),
                CalendarEvent(id: "p-\(item.id)", title: "Prep: \(item.title)", color: .nmSuccess))
        }
        byDay = map
    }

    func events(on day: Date) -> [CalendarEvent] {
        byDay[Calendar.current.startOfDay(for: day)] ?? []
    }

    func colors(on day: Date) -> [Color] {
        var seen: [Color] = []
        for e in events(on: day) where !seen.contains(e.color) {
            seen.append(e.color)
        }
        return seen
    }
}
