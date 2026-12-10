import SwiftUI

struct PrepView: View {
    enum Grouping: String, CaseIterable, Identifiable {
        case urgency = "By urgency"
        case timeline = "Timeline"
        case category = "By category"
        var id: String { rawValue }
    }

    @EnvironmentObject private var store: AppStore
    @Environment(\.nmTheme) private var theme
    @State private var grouping: Grouping = .urgency
    @State private var showAdd = false
    @State private var detail: PrepItem?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    summary
                    Picker("Group", selection: $grouping) {
                        ForEach(Grouping.allCases) { Text($0.rawValue).tag($0) }
                    }
                    .pickerStyle(.segmented)

                    switch grouping {
                    case .urgency: urgencyList
                    case .timeline: timelineList
                    case .category: categoryList
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 32)
            }
            .nmScreen()
            .navigationTitle("Prep")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showAdd = true } label: { Image(systemName: "plus.circle.fill") }
                        .accessibilityLabel("Add item")
                }
            }
            .sheet(isPresented: $showAdd) { AddPrepSheet() }
            .sheet(item: $detail) { PrepDetailSheet(item: $0) }
        }
    }

    // MARK: Summary

    private var summary: some View {
        let items = store.allPrepItems
        let done = items.filter(store.isDone).count
        let urgent = items.filter { [.overdue, .now].contains(store.urgency($0)) }.count
        return HStack(spacing: 16) {
            ZStack {
                Ring(progress: items.isEmpty ? 0 : Double(done) / Double(items.count), lineWidth: 8, color: theme.color)
                Text("\(done)")
                    .font(.nmNumber(20))
                    .foregroundStyle(.white)
            }
            .frame(width: 64, height: 64)
            VStack(alignment: .leading, spacing: 4) {
                Text("\(done) of \(items.count) done")
                    .font(.system(size: 19, weight: .bold))
                    .foregroundStyle(.white)
                Text(urgent == 0 ? "Nothing urgent. You're ahead of schedule." : "\(urgent) to handle in the next two weeks.")
                    .font(.system(size: 14))
                    .foregroundStyle(urgent == 0 ? Color.nmTextSecondary : Color.nmWarning)
            }
            Spacer(minLength: 0)
        }
        .nmCard()
    }

    // MARK: Lists

    private var urgencyList: some View {
        let groups = Dictionary(grouping: store.allPrepItems, by: store.urgency)
        return VStack(alignment: .leading, spacing: 16) {
            ForEach(PrepUrgency.allCases, id: \.self) { u in
                if let items = groups[u], !items.isEmpty {
                    section(title: u.title, symbol: u.symbol, color: color(for: u), items: items)
                }
            }
        }
    }

    private var timelineList: some View {
        let byWeek = Dictionary(grouping: store.allPrepItems, by: \.targetWeek)
        return VStack(alignment: .leading, spacing: 0) {
            ForEach(byWeek.keys.sorted(), id: \.self) { week in
                HStack(alignment: .top, spacing: 14) {
                    VStack(spacing: 0) {
                        Text("\(week)")
                            .font(.nmNumber(16))
                            .foregroundStyle(week <= store.currentWeek ? theme.ink : .white)
                            .frame(width: 40, height: 40)
                            .background(Circle().fill(week <= store.currentWeek ? theme.color : Color.nmSurfaceHigh))
                        Rectangle()
                            .fill(Color.nmStroke)
                            .frame(width: 2)
                            .frame(maxHeight: .infinity)
                    }
                    VStack(alignment: .leading, spacing: 10) {
                        Text(weekLabel(week))
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(Color.nmTextSecondary)
                            .padding(.top, 10)
                        ForEach(byWeek[week] ?? []) { item in
                            PrepRow(item: item, onInfo: { detail = item })
                                .nmCard(padding: 14, radius: 18)
                        }
                    }
                    .padding(.bottom, 16)
                }
                .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var categoryList: some View {
        let groups = Dictionary(grouping: store.allPrepItems, by: \.category)
        return VStack(alignment: .leading, spacing: 16) {
            ForEach(PrepCategory.allCases) { c in
                if let items = groups[c], !items.isEmpty {
                    section(title: c.label, symbol: c.symbol, color: theme.color, items: items)
                }
            }
        }
    }

    private func section(title: String, symbol: String, color: Color, items: [PrepItem]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(title, systemImage: symbol)
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(color)
            ForEach(items) { item in
                PrepRow(item: item, onInfo: { detail = item })
                if item.id != items.last?.id {
                    Divider().overlay(Color.nmStroke)
                }
            }
        }
        .nmCard()
    }

    private func color(for u: PrepUrgency) -> Color {
        switch u {
        case .overdue: return .nmDanger
        case .now: return .nmWarning
        case .soon: return theme.color
        case .later: return .nmTextSecondary
        case .done: return .nmSuccess
        }
    }

    private func weekLabel(_ week: Int) -> String {
        guard let due = store.profile?.dueDate else { return "Week \(week)" }
        return "By week \(week) · \(Pregnancy.weekStart(week, dueDate: due).nmMedium)"
    }
}

// MARK: - Row

struct PrepRow: View {
    let item: PrepItem
    var compact: Bool = false
    var onInfo: (() -> Void)? = nil
    @EnvironmentObject private var store: AppStore
    @Environment(\.nmTheme) private var theme

    var body: some View {
        let done = store.isDone(item)
        let urgency = store.urgency(item)
        HStack(alignment: .center, spacing: 14) {
            Button {
                if done { Haptics.tap() } else { Haptics.success() }
                withAnimation(.spring(response: 0.3, dampingFraction: 0.75)) { store.toggle(item) }
            } label: {
                CheckCircle(isOn: done)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(done ? "Mark not done" : "Mark done")

            VStack(alignment: .leading, spacing: 4) {
                Text(item.title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(done ? Color.nmTextTertiary : .white)
                    .strikethrough(done, color: Color.nmTextTertiary)
                    .multilineTextAlignment(.leading)
                HStack(spacing: 6) {
                    Image(systemName: item.category.symbol)
                    Text(subtitle(urgency))
                }
                .font(.system(size: 13))
                .foregroundStyle(urgency == .overdue ? Color.nmDanger : (urgency == .now ? Color.nmWarning : Color.nmTextSecondary))
            }
            Spacer(minLength: 0)
            if let onInfo {
                Button(action: onInfo) {
                    Image(systemName: "info.circle")
                        .font(.system(size: 18))
                        .foregroundStyle(Color.nmTextTertiary)
                }
                .buttonStyle(.plain)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture { onInfo?() }
    }

    private func subtitle(_ u: PrepUrgency) -> String {
        let gap = item.targetWeek - store.currentWeek
        switch u {
        case .done: return "Done"
        case .overdue: return "Target was week \(item.targetWeek)"
        case .now: return gap == 0 ? "This week" : "By week \(item.targetWeek) · \(gap) wk"
        case .soon, .later: return "By week \(item.targetWeek) · in \(gap) weeks"
        }
    }
}

// MARK: - Detail

struct PrepDetailSheet: View {
    let item: PrepItem
    @EnvironmentObject private var store: AppStore
    @Environment(\.nmTheme) private var theme
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        let done = store.isDone(item)
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    IconBadge(systemName: item.category.symbol, color: theme.color, size: 60, filled: true)
                    Text(item.title)
                        .font(.system(size: 28, weight: .bold))
                        .foregroundStyle(.white)
                    HStack(spacing: 8) {
                        Pill(text: item.category.label, color: theme.color)
                        Pill(text: "By week \(item.targetWeek)", color: .nmTextSecondary)
                        if let due = store.profile?.dueDate {
                            Pill(text: Pregnancy.weekStart(item.targetWeek, dueDate: due).nmMedium, color: .nmTextSecondary)
                        }
                    }
                    Text(item.detail)
                        .font(.system(size: 17))
                        .foregroundStyle(Color.nmTextSecondary)
                        .fixedSize(horizontal: false, vertical: true)

                    Button {
                        Haptics.success()
                        store.toggle(item)
                        dismiss()
                    } label: {
                        Label(done ? "Mark as not done" : "Mark as done", systemImage: done ? "arrow.uturn.backward" : "checkmark")
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .padding(.top, 8)

                    if item.isCustom {
                        Button(role: .destructive) {
                            store.deleteCustomPrep(item)
                            dismiss()
                        } label: {
                            Label("Delete item", systemImage: "trash")
                                .frame(maxWidth: .infinity)
                        }
                        .foregroundStyle(Color.nmDanger)
                        .padding(.top, 4)
                    }
                }
                .padding(24)
            }
            .nmScreen()
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationBackground(Color.nmBackground)
    }
}

// MARK: - Add custom item

struct AddPrepSheet: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var week = 30
    @State private var category: PrepCategory = .home
    @State private var detail = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Item") {
                    TextField("What needs doing?", text: $title)
                    TextField("Notes (optional)", text: $detail, axis: .vertical)
                }
                Section("When") {
                    Stepper("By week \(week)", value: $week, in: 4...42)
                }
                Section("Category") {
                    Picker("Category", selection: $category) {
                        ForEach(PrepCategory.allCases) { c in
                            Label(c.label, systemImage: c.symbol).tag(c)
                        }
                    }
                    .pickerStyle(.navigationLink)
                }
            }
            .scrollContentBackground(.hidden)
            .nmScreen()
            .navigationTitle("New prep item")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        store.addCustomPrep(title: title.trimmingCharacters(in: .whitespacesAndNewlines),
                                            week: week, category: category, detail: detail)
                        dismiss()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .onAppear { week = min(max(store.currentWeek + 2, 4), 42) }
        }
        .presentationDetents([.medium, .large])
    }
}
