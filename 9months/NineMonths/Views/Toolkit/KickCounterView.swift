import SwiftUI

/// Count-to-10 movement tracker. Common practice from 28 weeks:
/// note how long it takes to feel 10 movements, at about the same time each day.
struct KickCounterView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.nmTheme) private var theme
    @Environment(\.dismiss) private var dismiss

    @State private var start: Date?
    @State private var count = 0
    @State private var bump = false

    private let goal = 10

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 22) {
                    Text("Tap each time she feels a kick, roll, or jab. Most babies reach 10 movements well within two hours.")
                        .font(.system(size: 16))
                        .foregroundStyle(Color.nmTextSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 8)

                    ZStack {
                        Ring(progress: Double(count) / Double(goal), lineWidth: 16, color: theme.color)
                            .frame(width: 250, height: 250)
                        Button(action: kick) {
                            VStack(spacing: 4) {
                                Text("\(count)")
                                    .font(.nmNumber(84, weight: .heavy))
                                    .contentTransition(.numericText())
                                Text(count >= goal ? "Done!" : "tap for a kick")
                                    .font(.system(size: 15, weight: .semibold))
                            }
                            .foregroundStyle(theme.ink)
                            .frame(width: 200, height: 200)
                            .background(Circle().fill(theme.gradient))
                            .scaleEffect(bump ? 0.92 : 1)
                        }
                        .buttonStyle(.plain)
                        .disabled(count >= goal)
                    }
                    .padding(.vertical, 10)

                    if let start {
                        TimelineView(.periodic(from: start, by: 1)) { context in
                            Text(elapsed(from: start, to: context.date))
                                .font(.nmNumber(28, weight: .semibold))
                                .foregroundStyle(.white)
                                .monospacedDigit()
                        }
                    } else {
                        Text("Timer starts on the first tap")
                            .font(.system(size: 15))
                            .foregroundStyle(Color.nmTextTertiary)
                    }

                    HStack(spacing: 12) {
                        Button(count >= goal ? "New session" : "Reset") { reset() }
                            .buttonStyle(SoftButtonStyle())
                            .disabled(start == nil && count == 0)
                        if start != nil && count > 0 {
                            Button("Save session") { saveSession() }
                                .buttonStyle(SoftButtonStyle())
                        }
                    }

                    Label("If movement drops off or feels different from her normal, call the care team now. Don't wait until tomorrow.",
                          systemImage: "exclamationmark.triangle.fill")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(Color.nmWarning)
                        .nmCard(padding: 16)

                    if !store.data.kickSessions.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("History")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundStyle(.white)
                            ForEach(store.data.kickSessions.prefix(14)) { s in
                                HStack {
                                    Text(s.start.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day().hour().minute()))
                                        .foregroundStyle(Color.nmTextSecondary)
                                    Spacer()
                                    Text("\(s.count) in \(minutes(s.duration))")
                                        .foregroundStyle(.white)
                                        .fontWeight(.semibold)
                                }
                                .font(.system(size: 15))
                            }
                        }
                        .nmCard()
                    }
                }
                .padding(20)
            }
            .nmScreen()
            .navigationTitle("Kick counter")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close") {
                        if count > 0 { saveSession() }
                        dismiss()
                    }
                }
            }
        }
        .presentationBackground(Color.nmBackground)
    }

    private func kick() {
        if start == nil { start = Date() }
        withAnimation(.spring(response: 0.2, dampingFraction: 0.5)) {
            count += 1
            bump = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
            withAnimation(.spring(response: 0.25, dampingFraction: 0.6)) { bump = false }
        }
        if count >= goal {
            Haptics.success()
            saveSession(keepState: true)
        } else {
            Haptics.thump()
        }
    }

    private func saveSession(keepState: Bool = false) {
        guard let start, count > 0 else { return }
        store.saveKickSession(KickSession(start: start, end: Date(), count: count))
        if !keepState { reset() } else { self.start = nil }
    }

    private func reset() {
        start = nil
        count = 0
    }

    private func elapsed(from: Date, to: Date) -> String {
        let s = max(0, Int(to.timeIntervalSince(from)))
        return String(format: "%d:%02d", s / 60, s % 60)
    }

    private func minutes(_ t: TimeInterval) -> String {
        let m = Int((t / 60).rounded())
        return m < 1 ? "<1 min" : "\(m) min"
    }
}
