import SwiftUI

/// Month grid that follows the user's locale for the first weekday.
/// `markers` returns up to three dot colors to draw under a day.
struct MonthCalendarView: View {
    let dueDate: Date
    @Binding var month: Date
    @Binding var selected: Date
    var markers: (Date) -> [Color] = { _ in [] }
    var compact: Bool = false

    @Environment(\.nmTheme) private var theme
    private let cal = Calendar.current

    private var firstOfMonth: Date {
        cal.date(from: cal.dateComponents([.year, .month], from: month)) ?? month
    }

    private var gridDays: [Date] {
        let first = firstOfMonth
        let leading = (cal.component(.weekday, from: first) - cal.firstWeekday + 7) % 7
        let daysInMonth = cal.range(of: .day, in: .month, for: first)?.count ?? 30
        let cells = Int((Double(leading + daysInMonth) / 7).rounded(.up)) * 7
        guard let start = cal.date(byAdding: .day, value: -leading, to: first) else { return [] }
        return (0..<cells).compactMap { cal.date(byAdding: .day, value: $0, to: start) }
    }

    private var weekdaySymbols: [String] {
        let symbols = cal.shortWeekdaySymbols
        let shift = cal.firstWeekday - 1
        return Array(symbols[shift...] + symbols[..<shift]).map { $0.uppercased() }
    }

    var body: some View {
        VStack(spacing: compact ? 8 : 14) {
            HStack {
                Button { shift(-1) } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: compact ? 18 : 22, weight: .semibold))
                        .frame(width: 44, height: 44)
                }
                Spacer()
                Text(firstOfMonth.formatted(.dateTime.month(.wide).year()))
                    .font(.system(size: compact ? 20 : 24, weight: .bold))
                    .foregroundStyle(.white)
                    .contentTransition(.numericText())
                Spacer()
                Button { shift(1) } label: {
                    Image(systemName: "chevron.right")
                        .font(.system(size: compact ? 18 : 22, weight: .semibold))
                        .frame(width: 44, height: 44)
                }
            }
            .foregroundStyle(theme.color)

            HStack(spacing: 0) {
                ForEach(weekdaySymbols, id: \.self) { s in
                    Text(s)
                        .font(.system(size: compact ? 10 : 12, weight: .semibold))
                        .foregroundStyle(Color.nmTextSecondary)
                        .frame(maxWidth: .infinity)
                }
            }

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 0), count: 7),
                      spacing: compact ? 4 : 8) {
                ForEach(gridDays, id: \.self) { day in
                    dayCell(day)
                }
            }
        }
        .simultaneousGesture(
            DragGesture(minimumDistance: 30).onEnded { value in
                let dx = value.translation.width
                guard abs(dx) > abs(value.translation.height) * 1.5 else { return }
                if dx < -40 { shift(1) }
                if dx > 40 { shift(-1) }
            }
        )
    }

    @ViewBuilder
    private func dayCell(_ day: Date) -> some View {
        let inMonth = cal.isDate(day, equalTo: firstOfMonth, toGranularity: .month)
        let isSelected = cal.isDate(day, inSameDayAs: selected)
        let isToday = cal.isDateInToday(day)
        let isDue = cal.isDate(day, inSameDayAs: dueDate)
        let dots = markers(day).prefix(3)
        let side: CGFloat = compact ? 34 : 42

        Button {
            Haptics.tap()
            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                selected = day
                if !inMonth { month = day }
            }
        } label: {
            VStack(spacing: 2) {
                ZStack {
                    RoundedRectangle(cornerRadius: side * 0.36, style: .continuous)
                        .fill(isSelected ? theme.color : Color.clear)
                    if isToday && !isSelected {
                        RoundedRectangle(cornerRadius: side * 0.36, style: .continuous)
                            .strokeBorder(theme.color, lineWidth: 1.5)
                    }
                    Text("\(cal.component(.day, from: day))")
                        .font(.system(size: compact ? 15 : 18, weight: isSelected ? .bold : .medium, design: .rounded))
                        .foregroundStyle(isSelected ? theme.ink : (inMonth ? Color.white : Color.nmTextTertiary))
                    if isDue {
                        Image(systemName: "star.fill")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundStyle(isSelected ? theme.ink : Color.nmWarning)
                            .offset(x: side * 0.32, y: -side * 0.32)
                    }
                }
                .frame(width: side, height: side)

                HStack(spacing: 3) {
                    ForEach(Array(dots.enumerated()), id: \.offset) { _, c in
                        Circle().fill(c).frame(width: 4, height: 4)
                    }
                }
                .frame(height: 4)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
    }

    private func shift(_ months: Int) {
        Haptics.tap()
        withAnimation(.easeInOut(duration: 0.25)) {
            month = cal.date(byAdding: .month, value: months, to: firstOfMonth) ?? month
        }
    }
}

/// Shows the gestational age and trimester on a chosen calendar day.
struct DayDetailCard: View {
    let date: Date
    let dueDate: Date
    var compact: Bool = false
    @Environment(\.nmTheme) private var theme

    var body: some View {
        let ga = Pregnancy.gestationalAge(on: date, dueDate: dueDate)
        let beforeStart = Pregnancy.daysBetween(Pregnancy.lmp(for: dueDate), date) < 0
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(date.formatted(.dateTime.month(.wide).day()))
                    .font(.system(size: compact ? 20 : 24, weight: .bold))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Text(beforeStart ? "Before the pregnancy began" : ga.longLabel)
                    .font(.system(size: compact ? 14 : 16))
                    .foregroundStyle(Color.nmTextSecondary)
            }
            Spacer(minLength: 8)
            if !beforeStart {
                Text(ga.termLabel)
                    .font(.system(size: compact ? 13 : 15, weight: .semibold))
                    .foregroundStyle(theme.color)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 9)
                    .background(Capsule().fill(theme.color.opacity(0.12)))
                    .overlay(Capsule().strokeBorder(theme.color.opacity(0.6), lineWidth: 1.2))
                    .lineLimit(1)
                    .fixedSize()
            }
        }
    }
}
