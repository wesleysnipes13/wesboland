import SwiftUI

struct AppointmentDetailView: View {
    let templateID: String
    @EnvironmentObject private var store: AppStore
    @Environment(\.nmTheme) private var theme

    @State private var newQuestion = ""
    @State private var notes = ""
    @State private var loadedNotes = false
    @FocusState private var focused: Field?

    private enum Field { case question, notes }

    var body: some View {
        if let t = AppointmentCatalog.template(id: templateID), let profile = store.profile {
            let rec = store.record(for: t.id)
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    header(t, profile: profile)
                    scheduleCard(t, rec: rec)
                    questionsCard(t, rec: rec)
                    whatHappensCard(t)
                    roleCard(t)
                    notesCard(t)
                    completeButton(t, rec: rec)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
            }
            .scrollDismissesKeyboard(.interactively)
            .nmScreen()
            .navigationTitle(t.shortTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    ShareLink(item: shareText(t, rec: rec)) {
                        Image(systemName: "square.and.arrow.up")
                    }
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") { focused = nil }
                }
            }
            .onAppear {
                if !loadedNotes {
                    notes = rec.notes
                    loadedNotes = true
                }
            }
            .onChange(of: notes) { _, value in
                store.updateRecord(t.id, reschedule: false) { $0.notes = value }
            }
        }
    }

    // MARK: Sections

    private func header(_ t: AppointmentTemplate, profile: PregnancyProfile) -> some View {
        let start = Pregnancy.weekStart(t.startWeek, dueDate: profile.dueDate)
        let end = Pregnancy.weekEnd(t.endWeek - 1, dueDate: profile.dueDate)
        return VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 14) {
                IconBadge(systemName: t.symbol, color: theme.ink, size: 52, filled: false)
                    .background(Circle().fill(theme.ink.opacity(0.08)))
                VStack(alignment: .leading, spacing: 4) {
                    if t.isKeyVisit {
                        Label("Key visit", systemImage: "star.fill")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(theme.ink.opacity(0.75))
                    }
                    Text(t.title)
                        .font(.system(size: 24, weight: .bold))
                        .foregroundStyle(theme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Text("\(t.windowLabel) · \(start.nmShort) – \(end.nmMedium)")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(theme.ink.opacity(0.8))
            Text(t.summary)
                .font(.system(size: 16))
                .foregroundStyle(theme.ink.opacity(0.85))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(22)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(theme.gradient)
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
    }

    private func scheduleCard(_ t: AppointmentTemplate, rec: AppointmentRecord) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("Appointment", systemImage: "calendar.badge.clock")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(.white)
                Spacer()
                if rec.scheduledDate != nil {
                    Button("Clear") {
                        store.updateRecord(t.id) { $0.scheduledDate = nil }
                    }
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Color.nmTextSecondary)
                }
            }
            if let date = rec.scheduledDate {
                DatePicker("Date and time", selection: Binding(
                    get: { date },
                    set: { new in store.updateRecord(t.id) { $0.scheduledDate = new } }
                ))
                .foregroundStyle(.white)
                if store.data.notificationsEnabled {
                    Text("We'll remind you at 7 p.m. the evening before.")
                        .font(.system(size: 13))
                        .foregroundStyle(Color.nmTextTertiary)
                }
            } else {
                Button {
                    Haptics.tap()
                    let due = store.profile?.dueDate ?? Date()
                    let base = max(Pregnancy.weekStart(t.startWeek, dueDate: due), store.today)
                    let at9 = Calendar.current.date(bySettingHour: 9, minute: 0, second: 0, of: base) ?? base
                    store.updateRecord(t.id) { $0.scheduledDate = at9 }
                } label: {
                    Label("Add date and time", systemImage: "plus")
                }
                .buttonStyle(SoftButtonStyle())
            }
        }
        .nmCard()
    }

    private func questionsCard(_ t: AppointmentTemplate, rec: AppointmentRecord) -> some View {
        let all = t.questions + rec.customQuestions
        return VStack(alignment: .leading, spacing: 14) {
            HStack {
                Label("Questions to ask", systemImage: "questionmark.bubble.fill")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(.white)
                Spacer()
                Text("\(rec.asked.intersection(all).count)/\(all.count)")
                    .font(.nmNumber(15, weight: .semibold))
                    .foregroundStyle(Color.nmTextSecondary)
            }
            Text("Tap a question once the doctor answers it.")
                .font(.system(size: 13))
                .foregroundStyle(Color.nmTextTertiary)

            ForEach(all, id: \.self) { q in
                let asked = rec.asked.contains(q)
                let isCustom = rec.customQuestions.contains(q)
                HStack(alignment: .top, spacing: 12) {
                    Button {
                        Haptics.tap()
                        store.updateRecord(t.id, reschedule: false) { r in
                            if r.asked.contains(q) { r.asked.remove(q) } else { r.asked.insert(q) }
                        }
                    } label: {
                        HStack(alignment: .top, spacing: 12) {
                            CheckCircle(isOn: asked, size: 24)
                            Text(q)
                                .font(.system(size: 16))
                                .foregroundStyle(asked ? Color.nmTextTertiary : .white)
                                .strikethrough(asked, color: Color.nmTextTertiary)
                                .multilineTextAlignment(.leading)
                                .fixedSize(horizontal: false, vertical: true)
                            Spacer(minLength: 0)
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)

                    if isCustom {
                        Button {
                            store.updateRecord(t.id, reschedule: false) { r in
                                r.customQuestions.removeAll { $0 == q }
                                r.asked.remove(q)
                            }
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundStyle(Color.nmTextTertiary)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Delete question")
                    }
                }
            }

            HStack(spacing: 10) {
                TextField("", text: $newQuestion,
                          prompt: Text("Add your own question").foregroundStyle(Color.nmTextTertiary))
                    .font(.system(size: 16))
                    .foregroundStyle(.white)
                    .focused($focused, equals: .question)
                    .submitLabel(.done)
                    .onSubmit { addQuestion(t) }
                    .padding(12)
                    .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Color.nmSurfaceHigh))
                Button { addQuestion(t) } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(theme.ink)
                        .frame(width: 44, height: 44)
                        .background(Circle().fill(theme.color))
                }
                .buttonStyle(.plain)
                .disabled(newQuestion.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
        .nmCard()
    }

    private func whatHappensCard(_ t: AppointmentTemplate) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("What happens", systemImage: "list.bullet.clipboard.fill")
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(.white)
            ForEach(t.whatHappens, id: \.self) { line in
                HStack(alignment: .top, spacing: 10) {
                    Circle().fill(theme.color).frame(width: 6, height: 6).padding(.top, 8)
                    Text(line)
                        .font(.system(size: 16))
                        .foregroundStyle(Color.nmTextSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .nmCard()
    }

    private func roleCard(_ t: AppointmentTemplate) -> some View {
        HStack(alignment: .top, spacing: 14) {
            IconBadge(systemName: "person.fill.checkmark", color: theme.color, size: 40, filled: true)
            VStack(alignment: .leading, spacing: 4) {
                Text("Your role")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(theme.color)
                Text(store.personalize(t.yourRole))
                    .font(.system(size: 16))
                    .foregroundStyle(Color.nmTextSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .nmCard()
    }

    private func notesCard(_ t: AppointmentTemplate) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Notes from the visit", systemImage: "note.text")
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(.white)
            TextField("", text: $notes,
                      prompt: Text("Measurements, answers, next steps…").foregroundStyle(Color.nmTextTertiary),
                      axis: .vertical)
                .lineLimit(4...12)
                .font(.system(size: 16))
                .foregroundStyle(.white)
                .focused($focused, equals: .notes)
                .padding(12)
                .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Color.nmSurfaceHigh))
        }
        .nmCard()
    }

    private func completeButton(_ t: AppointmentTemplate, rec: AppointmentRecord) -> some View {
        Button {
            Haptics.success()
            store.updateRecord(t.id) { $0.completed.toggle() }
        } label: {
            Label(rec.completed ? "Marked as done" : "Mark visit as done",
                  systemImage: rec.completed ? "checkmark.circle.fill" : "checkmark.circle")
        }
        .buttonStyle(PrimaryButtonStyle())
        .padding(.top, 4)
    }

    // MARK: Helpers

    private func addQuestion(_ t: AppointmentTemplate) {
        let q = newQuestion.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return }
        Haptics.tap()
        store.updateRecord(t.id, reschedule: false) { r in
            if !r.customQuestions.contains(q) && !t.questions.contains(q) {
                r.customQuestions.append(q)
            }
        }
        newQuestion = ""
    }

    private func shareText(_ t: AppointmentTemplate, rec: AppointmentRecord) -> String {
        let all = t.questions + rec.customQuestions
        let lines = all.map { (rec.asked.contains($0) ? "☑︎ " : "☐ ") + $0 }
        return "\(t.title): questions to ask\n\n" + lines.joined(separator: "\n")
    }
}
