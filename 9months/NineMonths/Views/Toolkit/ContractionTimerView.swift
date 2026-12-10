import SwiftUI

/// Big-button contraction timer with a 5-1-1 check
/// (about 5 minutes apart, about 1 minute long, for 1 hour).
struct ContractionTimerView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.nmTheme) private var theme
    @Environment(\.dismiss) private var dismiss
    @State private var confirmClear = false

    private var contractions: [Contraction] { store.data.contractions }
    private var active: Contraction? { store.activeContraction }

    var body: some View {
        NavigationStack {
            VStack(spacing: 18) {
                summary

                Button {
                    if active == nil { Haptics.thump() } else { Haptics.success() }
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) { store.toggleContraction() }
                } label: {
                    ZStack {
                        Circle()
                            .fill(active == nil ? AnyShapeStyle(theme.gradient) : AnyShapeStyle(Color.nmDanger))
                            .frame(width: 210, height: 210)
                            .shadow(color: (active == nil ? theme.color : Color.nmDanger).opacity(0.45), radius: 24)
                        VStack(spacing: 6) {
                            if let active {
                                TimelineView(.periodic(from: active.start, by: 1)) { ctx in
                                    Text(clock(ctx.date.timeIntervalSince(active.start)))
                                        .font(.nmNumber(52, weight: .heavy))
                                        .monospacedDigit()
                                }
                                Text("Tap when it ends")
                                    .font(.system(size: 16, weight: .semibold))
                            } else {
                                Image(systemName: "play.fill").font(.system(size: 40, weight: .bold))
                                Text("Contraction started")
                                    .font(.system(size: 16, weight: .semibold))
                            }
                        }
                        .foregroundStyle(active == nil ? theme.ink : .white)
                    }
                }
                .buttonStyle(.plain)
                .padding(.vertical, 8)

                List {
                    ForEach(Array(contractions.enumerated().reversed()), id: \.element.id) { index, c in
                        HStack {
                            Text(c.start.formatted(date: .omitted, time: .shortened))
                                .foregroundStyle(.white)
                            Spacer()
                            VStack(alignment: .trailing, spacing: 2) {
                                Text(c.duration.map { "lasted \(clock($0))" } ?? "in progress")
                                    .foregroundStyle(.white)
                                if index > 0 {
                                    Text("\(clock(c.start.timeIntervalSince(contractions[index - 1].start))) apart")
                                        .font(.system(size: 13))
                                        .foregroundStyle(Color.nmTextSecondary)
                                }
                            }
                        }
                        .listRowBackground(Color.nmSurface)
                    }
                }
                .scrollContentBackground(.hidden)
                .listStyle(.insetGrouped)
                .overlay {
                    if contractions.isEmpty {
                        Text("Your contractions will show here.\nThe interval is start to start.")
                            .multilineTextAlignment(.center)
                            .font(.system(size: 15))
                            .foregroundStyle(Color.nmTextTertiary)
                    }
                }
            }
            .padding(.top, 8)
            .nmScreen()
            .navigationTitle("Contractions")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Clear") { confirmClear = true }
                        .disabled(contractions.isEmpty)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close") { dismiss() }
                }
            }
            .confirmationDialog("Clear all contractions?", isPresented: $confirmClear, titleVisibility: .visible) {
                Button("Clear", role: .destructive) { store.clearContractions() }
            }
        }
    }

    // MARK: Summary (last hour)

    private var summary: some View {
        let hourAgo = Date().addingTimeInterval(-3600)
        let recent = contractions.filter { $0.start >= hourAgo && $0.end != nil }
        let avgDuration = recent.isEmpty ? nil : recent.compactMap(\.duration).reduce(0, +) / Double(recent.count)
        let starts = contractions.filter { $0.start >= hourAgo }.map(\.start)
        let intervals = zip(starts.dropFirst(), starts).map { $0.timeIntervalSince($1) }
        let avgInterval = intervals.isEmpty ? nil : intervals.reduce(0, +) / Double(intervals.count)
        let span = (starts.last ?? Date()).timeIntervalSince(starts.first ?? Date())
        let fiveOneOne = (avgInterval ?? .infinity) <= 5.5 * 60 && (avgDuration ?? 0) >= 50 && span >= 50 * 60

        return VStack(spacing: 12) {
            HStack(spacing: 12) {
                metric(avgDuration.map(clock) ?? "–", "avg length")
                metric(avgInterval.map(clock) ?? "–", "avg apart")
                metric("\(recent.count)", "last hour")
            }
            HStack(spacing: 10) {
                Image(systemName: fiveOneOne ? "exclamationmark.circle.fill" : "info.circle")
                Text(fiveOneOne
                     ? "This looks like 5-1-1. Call the provider or labor and delivery now."
                     : "Common first-baby rule: call at 5-1-1. Call right away for bleeding, fluid leaking, or less movement.")
                    .fixedSize(horizontal: false, vertical: true)
            }
            .font(.system(size: 14, weight: .medium))
            .foregroundStyle(fiveOneOne ? Color.nmDanger : Color.nmTextSecondary)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 20)
    }

    private func metric(_ value: String, _ label: String) -> some View {
        VStack(spacing: 2) {
            Text(value).font(.nmNumber(22)).foregroundStyle(.white).monospacedDigit()
            Text(label).font(.system(size: 12, weight: .medium)).foregroundStyle(Color.nmTextSecondary)
        }
        .frame(maxWidth: .infinity)
        .nmCard(padding: 12, radius: 16)
    }

    private func clock(_ t: TimeInterval) -> String {
        let s = max(0, Int(t))
        return s >= 3600 ? String(format: "%d:%02d:%02d", s / 3600, (s % 3600) / 60, s % 60)
                         : String(format: "%d:%02d", s / 60, s % 60)
    }
}
