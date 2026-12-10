import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.nmTheme) private var theme
    @Environment(\.dismiss) private var dismiss

    @State private var confirmReset = false
    @State private var share: ShareTarget?

    var body: some View {
        NavigationStack {
            if let profile = store.profile {
                Form {
                    teamSection(profile)
                    dateSection(profile)
                    lookSection(profile)
                    remindersSection
                    widgetSection
                    aboutSection
                    Section {
                        Button("Reset all data", role: .destructive) { confirmReset = true }
                    } footer: {
                        Text("Deletes your due date, letters, photos, notes, and checklists from this phone.")
                    }
                }
                .scrollContentBackground(.hidden)
                .nmScreen()
                .navigationTitle("Settings")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) { Button("Done") { dismiss() }.fontWeight(.semibold) }
                }
                .confirmationDialog("Reset everything?", isPresented: $confirmReset, titleVisibility: .visible) {
                    Button("Delete all data", role: .destructive) {
                        dismiss()
                        Task { @MainActor in
                            try? await Task.sleep(nanoseconds: 350_000_000)
                            store.resetEverything()
                        }
                    }
                } message: {
                    Text("Letters and photos can't be recovered. Export the book first if you want to keep them.")
                }
                .sheet(item: $share) { ActivityView(items: $0.items) }
            }
        }
        .environment(\.nmTheme, store.theme)
        .tint(store.theme.color)
    }

    // MARK: Bindings

    private func binding<T>(_ kp: WritableKeyPath<PregnancyProfile, T>, fallback: PregnancyProfile) -> Binding<T> {
        Binding(
            get: { (store.profile ?? fallback)[keyPath: kp] },
            set: { newValue in store.profile?[keyPath: kp] = newValue }
        )
    }

    // MARK: Sections

    private func teamSection(_ p: PregnancyProfile) -> some View {
        Section("Team") {
            LabeledContent("You") {
                TextField("Your name", text: binding(\.dadName, fallback: p)).multilineTextAlignment(.trailing)
            }
            LabeledContent("Partner") {
                TextField("Partner's name", text: binding(\.partnerName, fallback: p)).multilineTextAlignment(.trailing)
            }
            LabeledContent("Baby nickname") {
                TextField("e.g. Bean", text: binding(\.babyNickname, fallback: p)).multilineTextAlignment(.trailing)
            }
        }
        .listRowBackground(Color.nmSurface)
    }

    private func dateSection(_ p: PregnancyProfile) -> some View {
        Section {
            DatePicker("Due date", selection: binding(\.dueDate, fallback: p), displayedComponents: .date)
            LabeledContent("Today", value: store.ga.longLabel)
            LabeledContent("Last period (calculated)", value: Pregnancy.lmp(for: p.dueDate).nmMedium)
        } header: {
            Text("Dates")
        } footer: {
            Text("If an ultrasound changes your due date, update it here. Everything else follows.")
        }
        .listRowBackground(Color.nmSurface)
    }

    private func lookSection(_ p: PregnancyProfile) -> some View {
        Section("Look and feel") {
            VStack(alignment: .leading, spacing: 10) {
                Text("Team color")
                HStack(spacing: 14) {
                    ForEach(AccentTheme.allCases) { t in
                        Button {
                            Haptics.tap()
                            store.profile?.theme = t
                        } label: {
                            Circle()
                                .fill(t.gradient)
                                .frame(width: 38, height: 38)
                                .overlay(Circle().strokeBorder(.white, lineWidth: p.theme == t ? 3 : 0).padding(-4))
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(t.name)
                    }
                }
                .padding(.vertical, 4)
            }
            Picker("Size comparisons", selection: binding(\.comparison, fallback: p)) {
                ForEach(ComparisonStyle.allCases) { Text($0.label).tag($0) }
            }
            Toggle("Metric units", isOn: binding(\.useMetric, fallback: p))
        }
        .listRowBackground(Color.nmSurface)
    }

    private var remindersSection: some View {
        Section {
            Toggle("Weekly and visit reminders", isOn: Binding(
                get: { store.data.notificationsEnabled },
                set: { on in
                    if on {
                        Task {
                            let granted = await NotificationService.requestPermission()
                            await MainActor.run {
                                store.data.notificationsEnabled = granted
                                store.rescheduleNotifications()
                            }
                        }
                    } else {
                        store.data.notificationsEnabled = false
                        NotificationService.cancelAll()
                    }
                }
            ))
        } header: {
            Text("Reminders")
        } footer: {
            Text("New week at 9 a.m. on the day it starts. Visit reminders at 7 p.m. the evening before a booked appointment.")
        }
        .listRowBackground(Color.nmSurface)
    }

    private var widgetSection: some View {
        Section("Home Screen widget") {
            HowToAddWidget()
                .padding(.vertical, 6)
            Text("Lock Screen widgets work too: touch and hold the Lock Screen, tap Customize, then add 9months.")
                .font(.system(size: 14))
                .foregroundStyle(Color.nmTextSecondary)
        }
        .listRowBackground(Color.nmSurface)
    }

    private var aboutSection: some View {
        Section {
            LabeledContent("Version", value: Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")
            Text("Timing and guidance follow ACOG, CDC, and AAP recommendations. Baby sizes are population averages, and every pregnancy differs. 9months shares general information and does not replace your care team.")
                .font(.system(size: 14))
                .foregroundStyle(Color.nmTextSecondary)
        } header: {
            Text("About")
        }
        .listRowBackground(Color.nmSurface)
    }
}
