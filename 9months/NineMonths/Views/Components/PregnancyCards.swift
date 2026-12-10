import SwiftUI

// MARK: - Hero week card

struct HeroWeekCard: View {
    let ga: GestationalAge
    var compact: Bool = false
    @Environment(\.nmTheme) private var theme

    var body: some View {
        VStack(spacing: compact ? 8 : 12) {
            Text(ga.isOverdue ? "OVERTIME" : "WEEK")
                .font(.system(size: compact ? 14 : 17, weight: .bold))
                .kerning(3)
                .foregroundStyle(theme.ink.opacity(0.7))

            Text("\(ga.weeks)")
                .font(.nmNumber(compact ? 96 : 132, weight: .heavy))
                .foregroundStyle(theme.ink)
                .contentTransition(.numericText())
                .minimumScaleFactor(0.6)
                .lineLimit(1)

            Text("Day \(ga.days)")
                .font(.system(size: compact ? 17 : 21, weight: .semibold))
                .foregroundStyle(theme.ink)
                .padding(.horizontal, 20)
                .padding(.vertical, 9)
                .background(Capsule().fill(theme.deep.opacity(0.45)))
                .overlay(Capsule().strokeBorder(theme.ink.opacity(0.15), lineWidth: 1))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, compact ? 26 : 34)
        .background(
            ZStack {
                theme.gradient
                Circle()
                    .fill(Color.white.opacity(0.10))
                    .frame(width: 240, height: 240)
                    .offset(x: 150, y: -110)
                Circle()
                    .fill(Color.white.opacity(0.06))
                    .frame(width: 180, height: 180)
                    .offset(x: -160, y: 120)
            }
        )
        .clipShape(RoundedRectangle(cornerRadius: compact ? 26 : 32, style: .continuous))
        .overlay(alignment: .topTrailing) {
            if !compact {
                Image(systemName: "heart.fill")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(theme.ink.opacity(0.55))
                    .phaseAnimator([false, true]) { view, beat in
                        view.scaleEffect(beat ? 1.18 : 0.92)
                    } animation: { beat in
                        beat ? .easeOut(duration: 0.18) : .easeIn(duration: 0.24)
                    }
                    .padding(22)
                    .accessibilityHidden(true)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Week \(ga.weeks), day \(ga.days)")
    }
}

// MARK: - Timeline card

struct TimelineCard: View {
    let ga: GestationalAge
    var compact: Bool = false
    @Environment(\.nmTheme) private var theme

    var body: some View {
        VStack(alignment: .leading, spacing: compact ? 14 : 18) {
            HStack(alignment: .firstTextBaseline) {
                Text("Timeline")
                    .font(.system(size: compact ? 22 : 26, weight: .bold))
                    .foregroundStyle(.white)
                Spacer()
                Text("\(Int((ga.progress * 100).rounded(.down)))%")
                    .font(.nmNumber(compact ? 17 : 19, weight: .semibold))
                    .foregroundStyle(Color.nmTextSecondary)
                    .contentTransition(.numericText())
            }
            TrimesterBars(ga: ga, fill: theme.color, track: Color(hex: 0x1E2B40), height: compact ? 9 : 11)
        }
        .nmCard(padding: compact ? 18 : 22)
    }
}

// MARK: - Milestone card

struct MilestoneCard: View {
    let milestone: Milestone
    let dueDate: Date
    var compact: Bool = false
    @Environment(\.nmTheme) private var theme

    var body: some View {
        let date = Pregnancy.date(forGestationalDays: milestone.gaDays, dueDate: dueDate)
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Next milestone")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Color.nmTextSecondary)
                Text(milestone.title)
                    .font(.system(size: compact ? 20 : 22, weight: .bold))
                    .foregroundStyle(.white)
                Text("Week \(milestone.week) · \(date.nmMedium)")
                    .font(.system(size: 16))
                    .foregroundStyle(Color.nmTextSecondary)
            }
            Spacer(minLength: 0)
            if !compact {
                IconBadge(systemName: milestone.symbol, color: theme.color, size: 48)
            }
        }
        .nmCard(padding: compact ? 18 : 22)
    }
}

// MARK: - Size card (tap to flip between produce and dad mode)

struct SizeCard: View {
    let size: BabySize
    let metric: Bool
    var compact: Bool = false
    @State private var style: ComparisonStyle
    @State private var angle: Double = 0

    init(size: BabySize, metric: Bool, style: ComparisonStyle, compact: Bool = false) {
        self.size = size
        self.metric = metric
        self.compact = compact
        _style = State(initialValue: style)
    }

    private var symbol: String {
        if style == .produce { return size.emoji }
        return size.dadThing.contains("weight") ? "⚖️" : "📏"
    }

    var body: some View {
        HStack(alignment: .center, spacing: 16) {
            Text(symbol)
                .font(.system(size: compact ? 40 : 50))
                .frame(width: compact ? 68 : 84, height: compact ? 68 : 84)
                .background(Circle().fill(Color.nmSurfaceHigh))

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("Size")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Color.nmTextSecondary)
                    Spacer()
                    if !compact {
                        Text(style == .produce ? "Produce" : "Dad mode")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(Color.nmTextTertiary)
                    }
                }
                Text(size.headline(style))
                    .font(.system(size: compact ? 19 : 21, weight: .bold))
                    .foregroundStyle(.white)
                    .fixedSize(horizontal: false, vertical: true)
                HStack(spacing: 14) {
                    Label(Units.length(cm: size.lengthCm, metric: metric), systemImage: "ruler")
                    Label(Units.weight(grams: size.weightG, metric: metric), systemImage: "scalemass")
                }
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(Color.nmTextSecondary)
                .labelStyle(.titleAndIcon)
            }
        }
        .nmCard(padding: compact ? 18 : 22)
        .rotation3DEffect(.degrees(angle), axis: (x: 0, y: 1, z: 0), perspective: 0.6)
        .contentShape(Rectangle())
        .onTapGesture(perform: flip)
        .accessibilityAddTraits(.isButton)
        .accessibilityHint("Switches between produce and dad comparisons")
    }

    private func flip() {
        Haptics.tap()
        withAnimation(.easeIn(duration: 0.14)) { angle = 90 }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.14) {
            style = (style == .produce) ? .dad : .produce
            withAnimation(.spring(response: 0.32, dampingFraction: 0.7)) { angle = 0 }
        }
    }
}

// MARK: - Stat tile

struct StatTile: View {
    let value: String
    let label: String
    var symbol: String? = nil
    @Environment(\.nmTheme) private var theme

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            if let symbol {
                Image(systemName: symbol)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(theme.color)
            }
            Text(value)
                .font(.nmNumber(26))
                .foregroundStyle(.white)
                .contentTransition(.numericText())
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            Text(label)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(Color.nmTextSecondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .nmCard(padding: 16, radius: 20)
    }
}
