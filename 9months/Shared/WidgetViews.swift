import SwiftUI

/// Everything a widget needs for one moment in time.
struct WidgetSnapshot {
    let date: Date
    let profile: PregnancyProfile

    var ga: GestationalAge { Pregnancy.gestationalAge(on: date, dueDate: profile.dueDate) }
    var size: BabySize? { BabySize.forWeek(ga.weeks) }
    var nextMilestone: Milestone? { Milestone.next(after: ga) }
    var week: WeekInfo { WeekGuide.info(for: ga.weeks) }
    var theme: AccentTheme { profile.theme }

    var countdownText: String {
        let d = ga.daysToGo
        if d > 1 { return "\(d) days to go" }
        if d == 1 { return "1 day to go" }
        if d == 0 { return "Due today" }
        return "\(-d) days past due"
    }

    static var sample: WidgetSnapshot {
        let due = Calendar.current.date(byAdding: .day, value: 160, to: Date()) ?? Date()
        var p = PregnancyProfile(dueDate: due)
        p.babyNickname = "Bean"
        return WidgetSnapshot(date: Date(), profile: p)
    }
}

// MARK: - Small

struct SmallWidgetContent: View {
    let snap: WidgetSnapshot

    var body: some View {
        let ink = snap.theme.ink
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 1) {
                    Text("Week \(snap.ga.weeks)")
                        .font(.system(size: 23, weight: .bold, design: .rounded))
                    Text("Day \(snap.ga.days)")
                        .font(.system(size: 15, weight: .semibold))
                        .opacity(0.72)
                }
                Spacer(minLength: 0)
                if let size = snap.size {
                    Text(size.emoji).font(.system(size: 24))
                }
            }
            Spacer(minLength: 4)
            Text(snap.countdownText)
                .font(.system(size: 12, weight: .semibold))
                .opacity(0.8)
                .padding(.bottom, 6)
            TrimesterBars(
                ga: snap.ga, fill: ink, track: ink.opacity(0.18),
                height: 6, spacing: 5,
                labelColor: ink.opacity(0.55), activeLabelColor: ink,
                labelFont: .system(size: 10, weight: .bold)
            )
        }
        .foregroundStyle(ink)
    }
}

// MARK: - Medium

struct MediumWidgetContent: View {
    let snap: WidgetSnapshot

    var body: some View {
        let ink = snap.theme.ink
        HStack(spacing: 14) {
            SmallWidgetContent(snap: snap)
                .frame(maxWidth: .infinity)

            Rectangle()
                .fill(ink.opacity(0.15))
                .frame(width: 1)

            VStack(alignment: .leading, spacing: 8) {
                if let size = snap.size {
                    Text("SIZE")
                        .font(.system(size: 10, weight: .bold))
                        .kerning(1.2)
                        .opacity(0.6)
                    Text(size.comparison(snap.profile.comparison).capitalizedFirst)
                        .font(.system(size: 15, weight: .bold))
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                }
                if let m = snap.nextMilestone {
                    Text("NEXT")
                        .font(.system(size: 10, weight: .bold))
                        .kerning(1.2)
                        .opacity(0.6)
                        .padding(.top, 2)
                    Text(m.title)
                        .font(.system(size: 14, weight: .semibold))
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                    Text(Pregnancy.date(forGestationalDays: m.gaDays, dueDate: snap.profile.dueDate)
                        .formatted(.dateTime.month(.abbreviated).day()))
                        .font(.system(size: 12, weight: .medium))
                        .opacity(0.7)
                }
                Spacer(minLength: 0)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .foregroundStyle(ink)
    }
}

// MARK: - Large

struct LargeWidgetContent: View {
    let snap: WidgetSnapshot

    var body: some View {
        let ink = snap.theme.ink
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                Text("\(snap.ga.weeks)")
                    .font(.system(size: 64, weight: .heavy, design: .rounded))
                VStack(alignment: .leading, spacing: 0) {
                    Text("WEEK")
                        .font(.system(size: 12, weight: .bold))
                        .kerning(2)
                        .opacity(0.65)
                    Text("Day \(snap.ga.days)")
                        .font(.system(size: 17, weight: .semibold))
                }
                Spacer()
                if let size = snap.size {
                    Text(size.emoji).font(.system(size: 44))
                }
            }

            TrimesterBars(
                ga: snap.ga, fill: ink, track: ink.opacity(0.18),
                height: 8, spacing: 6,
                labelColor: ink.opacity(0.55), activeLabelColor: ink,
                labelFont: .system(size: 11, weight: .bold)
            )

            Text(snap.countdownText + " · " + snap.ga.termLabel)
                .font(.system(size: 13, weight: .semibold))
                .opacity(0.75)

            Rectangle().fill(ink.opacity(0.15)).frame(height: 1)

            VStack(alignment: .leading, spacing: 4) {
                Text("YOUR MOVE THIS WEEK")
                    .font(.system(size: 10, weight: .bold))
                    .kerning(1.2)
                    .opacity(0.6)
                Text(snap.profile.personalize(snap.week.yourMove))
                    .font(.system(size: 14, weight: .medium))
                    .lineLimit(4)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .foregroundStyle(ink)
    }
}
