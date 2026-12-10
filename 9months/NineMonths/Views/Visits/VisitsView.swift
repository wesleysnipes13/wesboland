import SwiftUI

struct VisitsView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.nmTheme) private var theme

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    intro

                    ForEach(AppointmentCatalog.all) { t in
                        NavigationLink(value: VisitRoute(id: t.id)) {
                            VisitRow(template: t)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 32)
            }
            .nmScreen()
            .navigationTitle("Co-Pilot")
            .navigationDestination(for: VisitRoute.self) { AppointmentDetailView(templateID: $0.id) }
        }
    }

    private var intro: some View {
        let totalQ = AppointmentCatalog.all.reduce(0) { $0 + $1.questions.count + store.record(for: $1.id).customQuestions.count }
        let asked = AppointmentCatalog.all.reduce(0) { $0 + store.record(for: $1.id).asked.count }
        return HStack(spacing: 16) {
            ZStack {
                Ring(progress: totalQ == 0 ? 0 : Double(asked) / Double(totalQ), lineWidth: 7, color: theme.color)
                Image(systemName: "stethoscope")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(theme.color)
            }
            .frame(width: 60, height: 60)
            VStack(alignment: .leading, spacing: 4) {
                Text("Appointment Co-Pilot")
                    .font(.system(size: 19, weight: .bold))
                    .foregroundStyle(.white)
                Text("Walk in with the right questions. Tick them off as the doctor answers. \(asked) of \(totalQ) covered.")
                    .font(.system(size: 14))
                    .foregroundStyle(Color.nmTextSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .nmCard()
    }
}

enum VisitStatus {
    case done, open, upcoming, missed

    var label: String {
        switch self {
        case .done: return "Done"
        case .open: return "Window open"
        case .upcoming: return "Upcoming"
        case .missed: return "Window passed"
        }
    }
}

extension AppStore {
    func status(of t: AppointmentTemplate) -> VisitStatus {
        if record(for: t.id).completed { return .done }
        if currentWeek >= t.endWeek { return .missed }
        if currentWeek >= t.startWeek { return .open }
        return .upcoming
    }
}

struct VisitRow: View {
    let template: AppointmentTemplate
    @EnvironmentObject private var store: AppStore
    @Environment(\.nmTheme) private var theme

    var body: some View {
        let rec = store.record(for: template.id)
        let status = store.status(of: template)
        let total = template.questions.count + rec.customQuestions.count
        let due = store.profile?.dueDate ?? Date()
        let start = Pregnancy.weekStart(template.startWeek, dueDate: due)
        let end = Pregnancy.weekEnd(template.endWeek - 1, dueDate: due)

        HStack(alignment: .top, spacing: 14) {
            IconBadge(systemName: status == .done ? "checkmark" : template.symbol,
                      color: status == .missed ? Color.nmTextTertiary : theme.color,
                      size: 46,
                      filled: status == .open || status == .done)
            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: 8) {
                    Text(template.title)
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(status == .missed ? Color.nmTextSecondary : .white)
                        .multilineTextAlignment(.leading)
                    if template.isKeyVisit {
                        Image(systemName: "star.fill")
                            .font(.system(size: 11))
                            .foregroundStyle(Color.nmWarning)
                    }
                }
                Text("\(template.windowLabel) · \(start.nmShort) – \(end.nmShort)")
                    .font(.system(size: 14))
                    .foregroundStyle(Color.nmTextSecondary)
                HStack(spacing: 8) {
                    Pill(text: status.label, color: statusColor(status))
                    if let d = rec.scheduledDate, status != .done {
                        Pill(text: "Booked \(d.nmShort)", color: Color.nmWarning)
                    }
                    Text("\(rec.asked.count)/\(total) Qs")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(Color.nmTextTertiary)
                }
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .foregroundStyle(Color.nmTextTertiary)
                .padding(.top, 4)
        }
        .nmCard(padding: 18)
    }

    private func statusColor(_ s: VisitStatus) -> Color {
        switch s {
        case .done: return .nmSuccess
        case .open: return theme.color
        case .upcoming: return .nmTextSecondary
        case .missed: return .nmTextTertiary
        }
    }
}
