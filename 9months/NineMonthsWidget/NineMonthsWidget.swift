import WidgetKit
import SwiftUI

// MARK: - Timeline

struct NMEntry: TimelineEntry {
    let date: Date
    let profile: PregnancyProfile?
}

struct NMProvider: TimelineProvider {
    func placeholder(in context: Context) -> NMEntry {
        NMEntry(date: Date(), profile: WidgetSnapshot.sample.profile)
    }

    func getSnapshot(in context: Context, completion: @escaping (NMEntry) -> Void) {
        let profile = SharedStore.loadProfile() ?? (context.isPreview ? WidgetSnapshot.sample.profile : nil)
        completion(NMEntry(date: Date(), profile: profile))
    }

    /// One entry now, then one at each of the next 7 midnights, so the week and day roll over on time.
    func getTimeline(in context: Context, completion: @escaping (Timeline<NMEntry>) -> Void) {
        let profile = SharedStore.loadProfile()
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        var entries = [NMEntry(date: Date(), profile: profile)]
        for offset in 1...7 {
            if let next = cal.date(byAdding: .day, value: offset, to: today) {
                entries.append(NMEntry(date: next, profile: profile))
            }
        }
        completion(Timeline(entries: entries, policy: .atEnd))
    }
}

// MARK: - Main widget

struct NineMonthsWidget: Widget {
    let kind = "NineMonthsWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: NMProvider()) { entry in
            NMWidgetView(entry: entry)
        }
        .configurationDisplayName("This week")
        .description("The current week and day, trimester progress, and baby's size.")
        .supportedFamilies([
            .systemSmall, .systemMedium, .systemLarge,
            .accessoryCircular, .accessoryRectangular, .accessoryInline,
        ])
    }
}

struct NMWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: NMEntry

    var body: some View {
        if let profile = entry.profile {
            let snap = WidgetSnapshot(date: entry.date, profile: profile)
            switch family {
            case .systemMedium:
                MediumWidgetContent(snap: snap)
                    .containerBackground(for: .widget) { profile.theme.gradient }
            case .systemLarge:
                LargeWidgetContent(snap: snap)
                    .containerBackground(for: .widget) { profile.theme.gradient }
            case .accessoryCircular:
                CircularAccessory(snap: snap)
                    .containerBackground(for: .widget) { AccessoryWidgetBackground() }
            case .accessoryRectangular:
                RectangularAccessory(snap: snap)
                    .containerBackground(for: .widget) { Color.clear }
            case .accessoryInline:
                Text("\(snap.ga.weeks)w \(snap.ga.days)d · \(snap.countdownText)")
                    .containerBackground(for: .widget) { Color.clear }
            default:
                SmallWidgetContent(snap: snap)
                    .containerBackground(for: .widget) { profile.theme.gradient }
            }
        } else {
            EmptyWidgetView(family: family)
        }
    }
}

// MARK: - Lock Screen

struct CircularAccessory: View {
    let snap: WidgetSnapshot

    var body: some View {
        Gauge(value: snap.ga.progress) {
            Text("WK")
        } currentValueLabel: {
            Text("\(snap.ga.weeks)")
                .font(.system(size: 20, weight: .bold, design: .rounded))
        }
        .gaugeStyle(.accessoryCircular)
    }
}

struct RectangularAccessory: View {
    let snap: WidgetSnapshot

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 4) {
                Text("Week \(snap.ga.weeks)")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                Text("Day \(snap.ga.days)")
                    .font(.system(size: 14, weight: .medium))
                if let size = snap.size {
                    Text(size.emoji).font(.system(size: 13))
                }
            }
            Text(snap.countdownText)
                .font(.system(size: 13))
            Gauge(value: snap.ga.progress) { EmptyView() }
                .gaugeStyle(.accessoryLinearCapacity)
        }
        .widgetAccentable()
    }
}

// MARK: - Countdown widget

struct CountdownWidget: Widget {
    let kind = "NineMonthsCountdown"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: NMProvider()) { entry in
            CountdownView(entry: entry)
        }
        .configurationDisplayName("Countdown")
        .description("Days until the due date, front and center.")
        .supportedFamilies([.systemSmall])
    }
}

struct CountdownView: View {
    let entry: NMEntry

    var body: some View {
        if let profile = entry.profile {
            let snap = WidgetSnapshot(date: entry.date, profile: profile)
            let ink = profile.theme.ink
            let days = snap.ga.daysToGo
            VStack(spacing: 2) {
                ZStack {
                    Circle().stroke(ink.opacity(0.18), lineWidth: 8)
                    Circle()
                        .trim(from: 0, to: max(0.001, snap.ga.progress))
                        .stroke(ink, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                    VStack(spacing: -2) {
                        Text("\(abs(days))")
                            .font(.system(size: 34, weight: .heavy, design: .rounded))
                            .minimumScaleFactor(0.6)
                        Text(days >= 0 ? "days to go" : "days over")
                            .font(.system(size: 10, weight: .bold))
                            .opacity(0.75)
                    }
                }
                .padding(4)
                Text(profile.personalize("Until {baby}"))
                    .font(.system(size: 11, weight: .semibold))
                    .lineLimit(1)
                    .opacity(0.8)
            }
            .foregroundStyle(ink)
            .containerBackground(for: .widget) { profile.theme.gradient }
        } else {
            EmptyWidgetView(family: .systemSmall)
        }
    }
}

// MARK: - Empty state

struct EmptyWidgetView: View {
    let family: WidgetFamily

    var body: some View {
        Group {
            switch family {
            case .accessoryCircular, .accessoryRectangular, .accessoryInline:
                Text("Open 9months")
            default:
                VStack(spacing: 6) {
                    Text("9")
                        .font(.system(size: 40, weight: .heavy, design: .rounded))
                    Text("Open 9months to set your due date")
                        .font(.system(size: 12, weight: .semibold))
                        .multilineTextAlignment(.center)
                }
                .foregroundStyle(AccentTheme.sky.ink)
            }
        }
        .containerBackground(for: .widget) { AccentTheme.sky.gradient }
    }
}

// MARK: - Bundle

@main
struct NineMonthsWidgetBundle: WidgetBundle {
    var body: some Widget {
        NineMonthsWidget()
        CountdownWidget()
    }
}

// MARK: - Previews

#Preview("Small", as: .systemSmall) {
    NineMonthsWidget()
} timeline: {
    NMEntry(date: .now, profile: WidgetSnapshot.sample.profile)
}

#Preview("Medium", as: .systemMedium) {
    NineMonthsWidget()
} timeline: {
    NMEntry(date: .now, profile: WidgetSnapshot.sample.profile)
}

#Preview("Large", as: .systemLarge) {
    NineMonthsWidget()
} timeline: {
    NMEntry(date: .now, profile: WidgetSnapshot.sample.profile)
}
