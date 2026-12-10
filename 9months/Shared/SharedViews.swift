import SwiftUI

/// Three segmented bars, one per trimester, filled to the current point.
struct TrimesterBars: View {
    let ga: GestationalAge
    var fill: Color
    var track: Color
    var height: CGFloat = 10
    var spacing: CGFloat = 8
    var showLabels: Bool = true
    var labelColor: Color = .nmTextSecondary
    var activeLabelColor: Color? = nil
    var labelFont: Font = .system(size: 15, weight: .semibold)

    var body: some View {
        HStack(alignment: .top, spacing: spacing) {
            ForEach(1...3, id: \.self) { t in
                VStack(spacing: height * 0.9) {
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(track)
                            Capsule()
                                .fill(fill)
                                .frame(width: max(fillWidth(t, geo.size.width), 0))
                        }
                    }
                    .frame(height: height)

                    if showLabels {
                        Text("T\(t)")
                            .font(labelFont)
                            .foregroundStyle(t == ga.trimester ? (activeLabelColor ?? fill) : labelColor)
                    }
                }
            }
        }
    }

    private func fillWidth(_ t: Int, _ width: CGFloat) -> CGFloat {
        let f = ga.trimesterFill(t)
        guard f > 0 else { return 0 }
        // Keep a visible nub once a trimester has started.
        return max(width * f, height * 1.6)
    }
}
