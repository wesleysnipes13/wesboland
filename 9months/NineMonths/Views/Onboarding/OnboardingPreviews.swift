import SwiftUI

// MARK: - Step 4: "This is where you are today."

struct TodayPreviewStep: View {
    let profile: PregnancyProfile
    @State private var scrolled = false

    var body: some View {
        let ga = Pregnancy.gestationalAge(on: Date(), dueDate: profile.dueDate)
        VStack(spacing: 0) {
            StepTitle(title: "This is where you are today.",
                      subtitle: "Every time you open the app, this is the first thing you see.")
                .opacity(scrolled ? 0 : 1)
                .frame(height: scrolled ? 0 : nil)
                .clipped()

            PhoneFrame {
                VStack(spacing: 14) {
                    HeroWeekCard(ga: ga, compact: true)
                    TimelineCard(ga: ga, compact: true)
                    if let m = Milestone.next(after: ga) {
                        MilestoneCard(milestone: m, dueDate: profile.dueDate, compact: true)
                    }
                    if let size = BabySize.forWeek(ga.weeks) {
                        SizeCard(size: size, metric: profile.useMetric, style: profile.comparison, compact: true)
                    }
                }
                .padding(.top, 34)
                .offset(y: scrolled ? -250 : 0)
            }
            .frame(height: 620)
            .padding(.top, 28)
            .mask(
                LinearGradient(stops: [.init(color: .black, location: 0.82), .init(color: .clear, location: 1)],
                               startPoint: .top, endPoint: .bottom)
            )
        }
        .frame(maxHeight: .infinity, alignment: .top)
        .onAppear {
            withAnimation(.easeInOut(duration: 1.6).delay(1.6)) { scrolled = true }
        }
    }
}

// MARK: - Step 5: "Every week, laid out."

struct CalendarPreviewStep: View {
    let profile: PregnancyProfile
    @State private var month = Date()
    @State private var selected = Date()

    var body: some View {
        VStack(spacing: 0) {
            StepTitle(title: "Every week, laid out.",
                      subtitle: "Flip through the months and see what's coming up.")

            PhoneFrame {
                VStack(spacing: 14) {
                    VStack(spacing: 14) {
                        MonthCalendarView(dueDate: profile.dueDate, month: $month, selected: $selected, compact: true)
                        Divider().overlay(Color.nmStroke)
                        DayDetailCard(date: selected, dueDate: profile.dueDate, compact: true)
                    }
                    .nmCard(padding: 14)
                }
                .padding(.top, 34)
            }
            .frame(height: 560)
            .padding(.top, 28)
            .mask(
                LinearGradient(stops: [.init(color: .black, location: 0.85), .init(color: .clear, location: 1)],
                               startPoint: .top, endPoint: .bottom)
            )
        }
        .frame(maxHeight: .infinity, alignment: .top)
    }
}

// MARK: - Step 6: "Always there" widget preview

struct WidgetPreviewStep: View {
    let profile: PregnancyProfile
    @State private var pop = false

    var body: some View {
        let snap = WidgetSnapshot(date: Date(), profile: profile)
        VStack(spacing: 0) {
            StepTitle(title: "Always there",
                      subtitle: "Add a widget to your Home Screen, and the current week is a glance away.")

            PhoneFrame {
                VStack(alignment: .leading, spacing: 18) {
                    HStack {
                        Text("9:41").font(.system(size: 15, weight: .semibold))
                        Spacer()
                        Image(systemName: "wifi")
                        Image(systemName: "battery.100")
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, 18)
                    .padding(.top, 2)

                    HStack(alignment: .top, spacing: 18) {
                        VStack(spacing: 6) {
                            SmallWidgetContent(snap: snap)
                                .padding(14)
                                .frame(width: 130, height: 130)
                                .background(
                                    RoundedRectangle(cornerRadius: 24, style: .continuous).fill(profile.theme.gradient)
                                )
                                .scaleEffect(pop ? 1 : 0.7)
                                .opacity(pop ? 1 : 0)
                            Text("9months")
                                .font(.system(size: 11, weight: .medium))
                                .foregroundStyle(.white)
                        }
                        LazyVGrid(columns: [GridItem(.fixed(56)), GridItem(.fixed(56))], spacing: 18) {
                            fakeIcon("calendar", Color(hex: 0xF2F2F7), .red, "Calendar")
                            fakeIcon("photo.on.rectangle", Color(hex: 0x2C2C2E), .orange, "Photos")
                            fakeIcon("note.text", Color(hex: 0xFFD60A), .white, "Notes")
                            fakeIcon("checklist", Color(hex: 0xF2F2F7), .blue, "Reminders")
                        }
                    }
                    .padding(.horizontal, 14)

                    HStack(spacing: 18) {
                        fakeIcon("clock.fill", Color(hex: 0x1C1C1E), .white, "Clock")
                        fakeIcon("cloud.sun.fill", Color(hex: 0x3A82F7), .white, "Weather")
                        fakeIcon("map.fill", Color(hex: 0x34C759), .white, "Maps")
                    }
                    .padding(.horizontal, 14)
                    Spacer()
                }
                .padding(.top, 14)
                .background(
                    LinearGradient(colors: [Color(hex: 0x1B2230), Color(hex: 0x0D1117)], startPoint: .top, endPoint: .bottom)
                )
            }
            .frame(height: 470)
            .padding(.top, 24)
            .mask(
                LinearGradient(stops: [.init(color: .black, location: 0.8), .init(color: .clear, location: 1)],
                               startPoint: .top, endPoint: .bottom)
            )

            HowToAddWidget()
                .padding(.horizontal, 28)
                .padding(.top, 4)
        }
        .frame(maxHeight: .infinity, alignment: .top)
        .onAppear {
            withAnimation(.spring(response: 0.55, dampingFraction: 0.6).delay(0.35)) { pop = true }
        }
    }

    private func fakeIcon(_ symbol: String, _ bg: Color, _ fg: Color, _ label: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: symbol)
                .font(.system(size: 24, weight: .medium))
                .foregroundStyle(fg)
                .frame(width: 56, height: 56)
                .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(bg))
            Text(label)
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(.white)
                .lineLimit(1)
        }
    }
}

struct HowToAddWidget: View {
    @Environment(\.nmTheme) private var theme

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            row(1, "Touch and hold an empty spot on your Home Screen.")
            row(2, "Tap Edit, then Add Widget.")
            row(3, "Search for 9months and pick a size.")
        }
    }

    private func row(_ n: Int, _ text: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Text("\(n)")
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .foregroundStyle(theme.ink)
                .frame(width: 22, height: 22)
                .background(Circle().fill(theme.color))
            Text(text)
                .font(.system(size: 15))
                .foregroundStyle(Color.nmTextSecondary)
        }
    }
}

// MARK: - Step 7: Reminders

struct RemindersStep: View {
    @Binding var enabled: Bool
    let partner: String
    @Environment(\.nmTheme) private var theme
    @State private var requesting = false

    var body: some View {
        ScrollView {
            VStack(spacing: 28) {
                StepTitle(title: "Stay a step ahead.",
                          subtitle: "A nudge when each new week starts, and a heads-up the night before a visit.")

                VStack(spacing: 14) {
                    reminderRow("sparkles", "New week, new size", "A 9 a.m. update on the day each new week starts.")
                    reminderRow("stethoscope", "Visit tomorrow", "Your question list, the evening before.")
                    reminderRow("envelope.fill", "Letter prompt", "One question a week for the book you'll hand over.")
                }
                .padding(.horizontal, 20)

                Toggle(isOn: Binding(
                    get: { enabled },
                    set: { newValue in
                        if newValue {
                            requesting = true
                            Task {
                                let granted = await NotificationService.requestPermission()
                                await MainActor.run {
                                    enabled = granted
                                    requesting = false
                                }
                            }
                        } else {
                            enabled = false
                        }
                    }
                )) {
                    Text("Turn on reminders")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(.white)
                }
                .tint(theme.color)
                .disabled(requesting)
                .nmCard()
                .padding(.horizontal, 20)

                Text("You can change this anytime in Settings.")
                    .font(.system(size: 14))
                    .foregroundStyle(Color.nmTextTertiary)
            }
            .padding(.bottom, 24)
        }
    }

    private func reminderRow(_ symbol: String, _ title: String, _ detail: String) -> some View {
        HStack(spacing: 14) {
            IconBadge(systemName: symbol, color: theme.color, size: 44)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.system(size: 17, weight: .semibold)).foregroundStyle(.white)
                Text(detail).font(.system(size: 14)).foregroundStyle(Color.nmTextSecondary)
            }
            Spacer(minLength: 0)
        }
        .nmCard(padding: 16)
    }
}
