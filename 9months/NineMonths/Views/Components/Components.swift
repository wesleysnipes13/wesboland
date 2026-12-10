import SwiftUI
import UIKit

// MARK: - Card

struct CardModifier: ViewModifier {
    var padding: CGFloat = 20
    var radius: CGFloat = 24

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(Color.nmSurface)
            )
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .strokeBorder(Color.nmStroke.opacity(0.7), lineWidth: 1)
            )
    }
}

extension View {
    func nmCard(padding: CGFloat = 20, radius: CGFloat = 24) -> some View {
        modifier(CardModifier(padding: padding, radius: radius))
    }

    /// Standard dark screen background.
    func nmScreen() -> some View {
        background(Color.nmBackground.ignoresSafeArea())
    }
}

// MARK: - Buttons

struct PrimaryButtonStyle: ButtonStyle {
    @Environment(\.nmTheme) private var theme
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 18, weight: .semibold))
            .foregroundStyle(theme.ink)
            .frame(maxWidth: .infinity)
            .frame(height: 60)
            .background(Capsule().fill(theme.color))
            .opacity(isEnabled ? 1 : 0.4)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

struct SoftButtonStyle: ButtonStyle {
    @Environment(\.nmTheme) private var theme

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 15, weight: .semibold))
            .foregroundStyle(theme.color)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(Capsule().fill(theme.color.opacity(0.14)))
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

struct CircleIconButton: View {
    let systemName: String
    var action: () -> Void
    @Environment(\.nmTheme) private var theme

    var body: some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(theme.ink)
                .frame(width: 52, height: 52)
                .background(Circle().fill(theme.color))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Small pieces

struct SectionHeader: View {
    let title: String
    var subtitle: String? = nil
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil
    @Environment(\.nmTheme) private var theme

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(.white)
                if let subtitle {
                    Text(subtitle)
                        .font(.system(size: 14))
                        .foregroundStyle(Color.nmTextSecondary)
                }
            }
            Spacer()
            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(theme.color)
            }
        }
        .padding(.horizontal, 4)
    }
}

struct Pill: View {
    let text: String
    var color: Color
    var filled: Bool = false

    var body: some View {
        Text(text)
            .font(.system(size: 13, weight: .semibold))
            .foregroundStyle(filled ? Color.nmBackground : color)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(Capsule().fill(filled ? color : color.opacity(0.15)))
    }
}

struct CheckCircle: View {
    let isOn: Bool
    var size: CGFloat = 26
    @Environment(\.nmTheme) private var theme

    var body: some View {
        ZStack {
            Circle()
                .strokeBorder(isOn ? theme.color : Color.nmTextTertiary, lineWidth: 2)
                .background(Circle().fill(isOn ? theme.color : .clear))
            if isOn {
                Image(systemName: "checkmark")
                    .font(.system(size: size * 0.46, weight: .bold))
                    .foregroundStyle(theme.ink)
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .frame(width: size, height: size)
        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isOn)
    }
}

struct Ring: View {
    let progress: Double
    var lineWidth: CGFloat = 8
    var color: Color
    var track: Color = .nmSurfaceHigh

    var body: some View {
        ZStack {
            Circle().stroke(track, lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: max(0.001, min(progress, 1)))
                .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
        }
        .animation(.easeOut(duration: 0.8), value: progress)
    }
}

struct IconBadge: View {
    let systemName: String
    var color: Color
    var size: CGFloat = 44
    var filled: Bool = false

    var body: some View {
        Image(systemName: systemName)
            .font(.system(size: size * 0.42, weight: .semibold))
            .foregroundStyle(filled ? Color.nmBackground : color)
            .frame(width: size, height: size)
            .background(Circle().fill(filled ? color : color.opacity(0.14)))
            .overlay(Circle().strokeBorder(color.opacity(filled ? 0 : 0.35), lineWidth: 1))
    }
}

// MARK: - Onboarding progress dots

struct ProgressDots: View {
    let count: Int
    let index: Int
    @Environment(\.nmTheme) private var theme

    var body: some View {
        HStack(spacing: 8) {
            ForEach(0..<count, id: \.self) { i in
                Capsule()
                    .fill(i == index ? theme.color : theme.color.opacity(0.3))
                    .frame(width: i == index ? 32 : 9, height: 9)
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: index)
    }
}

// MARK: - Phone frame for onboarding previews

struct PhoneFrame<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        ZStack(alignment: .top) {
            RoundedRectangle(cornerRadius: 54, style: .continuous)
                .fill(Color.black)
                .overlay(
                    RoundedRectangle(cornerRadius: 54, style: .continuous)
                        .strokeBorder(
                            LinearGradient(colors: [Color(hex: 0x5A5F68), Color(hex: 0x1E2126), Color(hex: 0x4A4F57)],
                                           startPoint: .topLeading, endPoint: .bottomTrailing),
                            lineWidth: 4)
                )

            content
                .padding(.top, 14)
                .padding(.horizontal, 12)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                .background(Color.nmBackground)
                .clipShape(RoundedRectangle(cornerRadius: 44, style: .continuous))
                .padding(10)

            Capsule()
                .fill(Color.black)
                .frame(width: 110, height: 32)
                .padding(.top, 20)
        }
        .frame(width: 300)
    }
}

// MARK: - Share sheet

struct ActivityView: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}

/// Identifiable wrapper so a URL can drive `.sheet(item:)`.
struct ShareTarget: Identifiable {
    let id = UUID()
    let items: [Any]
}

// MARK: - Haptics

enum Haptics {
    static func tap() { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
    static func thump() { UIImpactFeedbackGenerator(style: .medium).impactOccurred() }
    static func success() { UINotificationFeedbackGenerator().notificationOccurred(.success) }
}

// MARK: - Date formatting

extension Date {
    var nmShort: String { formatted(.dateTime.month(.abbreviated).day()) }
    var nmMedium: String { formatted(.dateTime.month(.abbreviated).day().year()) }
    var nmLong: String { formatted(.dateTime.weekday(.wide).month(.wide).day()) }
}
