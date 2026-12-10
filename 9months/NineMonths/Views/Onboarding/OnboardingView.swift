import SwiftUI

enum DatingMethod: String, CaseIterable, Identifiable {
    case dueDate, weeksAlong, lmp, ivf
    var id: String { rawValue }

    var title: String {
        switch self {
        case .dueDate: return "I know the due date"
        case .weeksAlong: return "I know how far along we are"
        case .lmp: return "I know the first day of the last period"
        case .ivf: return "We did IVF and know the transfer date"
        }
    }

    var symbol: String {
        switch self {
        case .dueDate: return "calendar"
        case .weeksAlong: return "clock"
        case .lmp: return "heart"
        case .ivf: return "sparkles"
        }
    }
}

struct OnboardingView: View {
    @EnvironmentObject private var store: AppStore

    @State private var step = 0
    @State private var forward = true
    @State private var draft = PregnancyProfile(dueDate: Date())

    @State private var method: DatingMethod = .dueDate
    @State private var dueInput = Calendar.current.date(byAdding: .day, value: 180, to: Date()) ?? Date()
    @State private var lmpInput = Calendar.current.date(byAdding: .day, value: -70, to: Date()) ?? Date()
    @State private var weeksInput = 12
    @State private var daysInput = 0
    @State private var transferInput = Calendar.current.date(byAdding: .day, value: -40, to: Date()) ?? Date()
    @State private var embryoDay = 5
    @State private var notificationsOn = false

    private let totalSteps = 8

    private var computedDueDate: Date {
        switch method {
        case .dueDate: return Calendar.current.startOfDay(for: dueInput)
        case .weeksAlong: return Pregnancy.dueDate(weeks: weeksInput, days: daysInput)
        case .lmp: return Pregnancy.dueDate(fromLMP: lmpInput)
        case .ivf: return Pregnancy.dueDate(fromTransfer: transferInput, embryoDay: embryoDay)
        }
    }

    private var previewProfile: PregnancyProfile {
        var p = draft
        p.dueDate = computedDueDate
        return p
    }

    var body: some View {
        VStack(spacing: 0) {
            header
                .padding(.horizontal, 24)
                .padding(.top, 8)
                .frame(height: 70)
                .opacity(step == 0 ? 0 : 1)

            ZStack {
                stepView
                    .id(step)
                    .transition(.asymmetric(
                        insertion: .move(edge: forward ? .trailing : .leading).combined(with: .opacity),
                        removal: .move(edge: forward ? .leading : .trailing).combined(with: .opacity)
                    ))
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .clipped()

            Button(continueTitle, action: advance)
                .buttonStyle(PrimaryButtonStyle())
                .padding(.horizontal, 24)
                .padding(.bottom, 12)
        }
        .nmScreen()
        .environment(\.nmTheme, draft.theme)
        .tint(draft.theme.color)
        .animation(.easeInOut(duration: 0.25), value: draft.theme)
    }

    private var header: some View {
        ZStack {
            ProgressDots(count: totalSteps, index: step)
            HStack {
                CircleIconButton(systemName: "arrow.left", action: back)
                Spacer()
            }
        }
    }

    private var continueTitle: String {
        switch step {
        case 0: return "Get started"
        case totalSteps - 1: return "Let's go"
        default: return "Continue"
        }
    }

    @ViewBuilder
    private var stepView: some View {
        switch step {
        case 0: WelcomeStep()
        case 1: TeamStep(profile: $draft)
        case 2: MethodStep(method: $method)
        case 3: DateInputStep(
            method: method,
            dueInput: $dueInput, lmpInput: $lmpInput,
            weeks: $weeksInput, days: $daysInput,
            transferInput: $transferInput, embryoDay: $embryoDay,
            computedDueDate: computedDueDate)
        case 4: TodayPreviewStep(profile: previewProfile)
        case 5: CalendarPreviewStep(profile: previewProfile)
        case 6: WidgetPreviewStep(profile: previewProfile)
        default: RemindersStep(enabled: $notificationsOn, partner: previewProfile.partnerDisplay)
        }
    }

    private func advance() {
        Haptics.tap()
        if step == totalSteps - 1 {
            finish()
            return
        }
        forward = true
        withAnimation(.spring(response: 0.45, dampingFraction: 0.86)) { step += 1 }
    }

    private func back() {
        guard step > 0 else { return }
        Haptics.tap()
        forward = false
        withAnimation(.spring(response: 0.45, dampingFraction: 0.86)) { step -= 1 }
    }

    private func finish() {
        Haptics.success()
        store.data.notificationsEnabled = notificationsOn
        withAnimation(.easeInOut(duration: 0.4)) {
            store.completeOnboarding(with: previewProfile)
        }
    }
}

// MARK: - Shared step header

struct StepTitle: View {
    let title: String
    let subtitle: String

    var body: some View {
        VStack(spacing: 10) {
            Text(title)
                .font(.system(size: 32, weight: .bold))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            Text(subtitle)
                .font(.system(size: 18))
                .foregroundStyle(Color.nmTextSecondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 24)
        .padding(.top, 24)
    }
}

// MARK: - Step 0: Welcome

private struct WelcomeStep: View {
    @Environment(\.nmTheme) private var theme
    @State private var appear = false

    private let features: [(String, String, String)] = [
        ("calendar", "Week by week", "What's happening with the baby, with her, and what you should do."),
        ("stethoscope", "Appointment Co-Pilot", "The right questions for every major visit."),
        ("shippingbox.fill", "Gear timeline", "Buy and build things in the right order."),
        ("envelope.fill", "Letters to your kid", "A weekly prompt. A book to hand over someday."),
    ]

    var body: some View {
        VStack(spacing: 28) {
            Spacer(minLength: 10)

            ZStack {
                ForEach(0..<3) { i in
                    Circle()
                        .strokeBorder(theme.color.opacity(0.25 - Double(i) * 0.07), lineWidth: 1.5)
                        .frame(width: 130 + CGFloat(i) * 46, height: 130 + CGFloat(i) * 46)
                        .scaleEffect(appear ? 1 : 0.6)
                        .opacity(appear ? 1 : 0)
                        .animation(.spring(response: 0.8, dampingFraction: 0.7).delay(0.1 * Double(i)), value: appear)
                }
                Circle()
                    .fill(theme.gradient)
                    .frame(width: 118, height: 118)
                Text("9")
                    .font(.nmNumber(76, weight: .heavy))
                    .foregroundStyle(theme.ink)
            }
            .frame(height: 230)

            VStack(spacing: 8) {
                Text("9months")
                    .font(.system(size: 40, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white)
                Text("The partner's playbook for the next nine months.")
                    .font(.system(size: 18))
                    .foregroundStyle(Color.nmTextSecondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 24)

            VStack(alignment: .leading, spacing: 16) {
                ForEach(Array(features.enumerated()), id: \.offset) { i, f in
                    HStack(alignment: .top, spacing: 14) {
                        IconBadge(systemName: f.0, color: theme.color, size: 40)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(f.1).font(.system(size: 17, weight: .semibold)).foregroundStyle(.white)
                            Text(f.2).font(.system(size: 15)).foregroundStyle(Color.nmTextSecondary)
                        }
                    }
                    .opacity(appear ? 1 : 0)
                    .offset(y: appear ? 0 : 16)
                    .animation(.easeOut(duration: 0.5).delay(0.35 + 0.08 * Double(i)), value: appear)
                }
            }
            .padding(.horizontal, 32)

            Spacer(minLength: 10)
        }
        .onAppear { appear = true }
    }
}

// MARK: - Step 1: Team

private struct TeamStep: View {
    @Binding var profile: PregnancyProfile
    @Environment(\.nmTheme) private var theme
    @FocusState private var focus: Int?

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                StepTitle(title: "Who's on the team?", subtitle: "All optional. We use names to make the guide feel like yours.")

                VStack(spacing: 14) {
                    field("Your name", text: $profile.dadName, placeholder: "e.g. Wes", tag: 0)
                    field("Your partner's name", text: $profile.partnerName, placeholder: "e.g. Sarah", tag: 1)
                    field("Baby's nickname", text: $profile.babyNickname, placeholder: "e.g. Bean, Peanut, Tiny Boss", tag: 2)
                }
                .padding(.horizontal, 24)

                VStack(alignment: .leading, spacing: 12) {
                    Text("Team color")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Color.nmTextSecondary)
                    HStack(spacing: 14) {
                        ForEach(AccentTheme.allCases) { t in
                            Button {
                                Haptics.tap()
                                profile.theme = t
                            } label: {
                                Circle()
                                    .fill(t.gradient)
                                    .frame(width: 46, height: 46)
                                    .overlay(
                                        Circle().strokeBorder(Color.white, lineWidth: profile.theme == t ? 3 : 0)
                                            .padding(-5)
                                    )
                                    .overlay(
                                        Image(systemName: "checkmark")
                                            .font(.system(size: 16, weight: .bold))
                                            .foregroundStyle(t.ink)
                                            .opacity(profile.theme == t ? 1 : 0)
                                    )
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(t.name)
                        }
                    }
                    Text("Your widget uses this color too.")
                        .font(.system(size: 13))
                        .foregroundStyle(Color.nmTextTertiary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 28)
            }
            .padding(.bottom, 24)
        }
        .scrollDismissesKeyboard(.interactively)
    }

    private func field(_ label: String, text: Binding<String>, placeholder: String, tag: Int) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Color.nmTextSecondary)
            TextField("", text: text, prompt: Text(placeholder).foregroundStyle(Color.nmTextTertiary))
                .font(.system(size: 19))
                .foregroundStyle(.white)
                .textInputAutocapitalization(.words)
                .autocorrectionDisabled()
                .submitLabel(tag < 2 ? .next : .done)
                .focused($focus, equals: tag)
                .onSubmit { focus = tag < 2 ? tag + 1 : nil }
                .padding(.horizontal, 20)
                .frame(height: 60)
                .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Color.nmSurface))
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .strokeBorder(focus == tag ? theme.color : Color.nmStroke, lineWidth: 1)
                )
        }
    }
}

// MARK: - Step 2: Method

private struct MethodStep: View {
    @Binding var method: DatingMethod
    @Environment(\.nmTheme) private var theme

    var body: some View {
        ScrollView {
            VStack(spacing: 28) {
                StepTitle(title: "One question to get started.", subtitle: "Just tell us what you know.")

                VStack(spacing: 16) {
                    ForEach(DatingMethod.allCases) { m in
                        let selected = m == method
                        Button {
                            Haptics.tap()
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) { method = m }
                        } label: {
                            HStack(spacing: 18) {
                                Image(systemName: m.symbol)
                                    .font(.system(size: 22, weight: .medium))
                                    .foregroundStyle(selected ? theme.ink : theme.color)
                                    .frame(width: 56, height: 56)
                                    .background(Circle().fill(selected ? theme.color : Color.clear))
                                    .overlay(Circle().strokeBorder(theme.color.opacity(selected ? 0 : 0.6), lineWidth: 1.2))
                                Text(m.title)
                                    .font(.system(size: 19, weight: .semibold))
                                    .foregroundStyle(.white)
                                    .multilineTextAlignment(.leading)
                                    .fixedSize(horizontal: false, vertical: true)
                                Spacer(minLength: 8)
                                CheckCircle(isOn: selected)
                            }
                            .padding(.horizontal, 18)
                            .padding(.vertical, 20)
                            .background(
                                RoundedRectangle(cornerRadius: 28, style: .continuous)
                                    .fill(selected ? theme.color.opacity(0.12) : Color.nmSurface)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 28, style: .continuous)
                                    .strokeBorder(selected ? theme.color.opacity(0.7) : Color.nmStroke, lineWidth: 1.2)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 20)
            }
            .padding(.bottom, 24)
        }
    }
}

// MARK: - Step 3: Date input

private struct DateInputStep: View {
    let method: DatingMethod
    @Binding var dueInput: Date
    @Binding var lmpInput: Date
    @Binding var weeks: Int
    @Binding var days: Int
    @Binding var transferInput: Date
    @Binding var embryoDay: Int
    let computedDueDate: Date

    @Environment(\.nmTheme) private var theme

    private var today: Date { Calendar.current.startOfDay(for: Date()) }
    private func offset(_ d: Int) -> Date { Calendar.current.date(byAdding: .day, value: d, to: today) ?? today }

    private var title: String {
        switch method {
        case .dueDate: return "When is the due date?"
        case .weeksAlong: return "How far along are you?"
        case .lmp: return "When did the last period start?"
        case .ivf: return "When was the transfer?"
        }
    }

    private var subtitle: String {
        switch method {
        case .dueDate: return "The care team usually gives this at the first appointment."
        case .weeksAlong: return "Use the number from the last scan or visit."
        case .lmp: return "We add 280 days to get the due date."
        case .ivf: return "We count from the embryo's age at transfer."
        }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 22) {
                StepTitle(title: title, subtitle: subtitle)

                Group {
                    switch method {
                    case .dueDate:
                        DatePicker("Due date", selection: $dueInput, in: offset(-42)...offset(300), displayedComponents: .date)
                            .datePickerStyle(.graphical)
                    case .lmp:
                        DatePicker("Last period", selection: $lmpInput, in: offset(-300)...today, displayedComponents: .date)
                            .datePickerStyle(.graphical)
                    case .weeksAlong:
                        HStack(spacing: 0) {
                            Picker("Weeks", selection: $weeks) {
                                ForEach(0...42, id: \.self) { Text("\($0) weeks").tag($0) }
                            }
                            Picker("Days", selection: $days) {
                                ForEach(0...6, id: \.self) { Text("\($0) days").tag($0) }
                            }
                        }
                        .pickerStyle(.wheel)
                        .frame(height: 200)
                    case .ivf:
                        VStack(spacing: 14) {
                            Picker("Embryo age", selection: $embryoDay) {
                                Text("Day 3 embryo").tag(3)
                                Text("Day 5 embryo").tag(5)
                            }
                            .pickerStyle(.segmented)
                            DatePicker("Transfer date", selection: $transferInput, in: offset(-280)...today, displayedComponents: .date)
                                .datePickerStyle(.graphical)
                        }
                    }
                }
                .colorScheme(.dark)
                .nmCard(padding: 14)
                .padding(.horizontal, 20)

                HStack {
                    Image(systemName: "star.fill").foregroundStyle(theme.color)
                    Text("Due date: ")
                        .foregroundStyle(Color.nmTextSecondary)
                    + Text(computedDueDate.nmMedium)
                        .foregroundStyle(.white)
                        .bold()
                }
                .font(.system(size: 17))
                .contentTransition(.numericText())
                .animation(.default, value: computedDueDate)
            }
            .padding(.bottom, 24)
        }
    }
}
