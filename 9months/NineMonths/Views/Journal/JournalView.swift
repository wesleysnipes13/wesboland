import SwiftUI

struct JournalView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.nmTheme) private var theme
    @State private var letter: LetterTarget?
    @State private var share: ShareTarget?
    @State private var exporting = false

    private var written: [JournalEntry] { store.data.journal.filter { !$0.text.isEmpty || $0.photoFilename != nil } }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    hero
                    LetterPromptCard(week: store.currentWeek) { letter = LetterTarget(week: store.currentWeek) }
                    SectionHeader(title: "The book so far", subtitle: "\(written.count) letters")
                        .padding(.top, 6)
                    ForEach(weeksToShow, id: \.self) { w in
                        Button { letter = LetterTarget(week: w) } label: {
                            LetterRow(week: w, entry: store.entry(for: w))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 32)
            }
            .nmScreen()
            .navigationTitle("Letters")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { export() } label: {
                        if exporting { ProgressView() } else { Image(systemName: "book.closed.fill") }
                    }
                    .disabled(written.isEmpty || exporting)
                    .accessibilityLabel("Export letters as a book")
                }
            }
            .sheet(item: $letter) { LetterEditorView(week: $0.week) }
            .sheet(item: $share) { ActivityView(items: $0.items) }
        }
    }

    private var weeksToShow: [Int] {
        let entryWeeks = Set(store.data.journal.map(\.week))
        let start = min(store.data.journalStartWeek ?? store.currentWeek, entryWeeks.min() ?? Int.max)
        let first = max(0, min(start, store.currentWeek))
        return Array(first...max(first, store.currentWeek)).reversed()
    }

    private var hero: some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: "envelope.badge.fill")
                .font(.system(size: 30))
                .foregroundStyle(theme.ink)
            Text(store.personalize("Letters to {Baby}"))
                .font(.system(size: 28, weight: .bold, design: .serif))
                .foregroundStyle(theme.ink)
            Text(store.personalize("One prompt a week. Write a few lines, add a photo. When {baby} is old enough, export the whole thing as a book and hand it over."))
                .font(.system(size: 16))
                .foregroundStyle(theme.ink.opacity(0.8))
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 18) {
                stat("\(written.count)", "letters")
                stat("\(store.journalStreak)", "week streak")
                stat("\(written.reduce(0) { $0 + $1.text.split(whereSeparator: \.isWhitespace).count })", "words")
            }
            .padding(.top, 4)
        }
        .padding(22)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(theme.gradient)
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
    }

    private func stat(_ value: String, _ label: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(value).font(.nmNumber(22)).foregroundStyle(theme.ink)
            Text(label).font(.system(size: 12, weight: .medium)).foregroundStyle(theme.ink.opacity(0.7))
        }
    }

    private func export() {
        guard let profile = store.profile else { return }
        exporting = true
        let entries = written.sorted { $0.week < $1.week }
        Task {
            let url = await Task.detached(priority: .userInitiated) {
                LetterBookExporter.makePDF(entries: entries, profile: profile)
            }.value
            exporting = false
            if let url { share = ShareTarget(items: [url]) }
        }
    }
}

struct LetterRow: View {
    let week: Int
    let entry: JournalEntry?
    @Environment(\.nmTheme) private var theme

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            VStack(spacing: 0) {
                Text("WK").font(.system(size: 10, weight: .bold)).kerning(1)
                Text("\(week)").font(.nmNumber(22))
            }
            .foregroundStyle(entry == nil ? Color.nmTextTertiary : theme.ink)
            .frame(width: 54, height: 54)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(entry == nil ? Color.nmSurfaceHigh : theme.color)
            )

            VStack(alignment: .leading, spacing: 4) {
                if let entry {
                    Text(entry.text.isEmpty ? "Photo only" : entry.text)
                        .font(.system(size: 16, design: .serif))
                        .foregroundStyle(.white)
                        .lineLimit(3)
                        .multilineTextAlignment(.leading)
                    Text(entry.updatedAt.nmMedium)
                        .font(.system(size: 12))
                        .foregroundStyle(Color.nmTextTertiary)
                } else {
                    Text("No letter yet")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(Color.nmTextSecondary)
                    Text("It's not too late. Tap to write it.")
                        .font(.system(size: 13))
                        .foregroundStyle(Color.nmTextTertiary)
                }
            }
            Spacer(minLength: 0)
            if let file = entry?.photoFilename, let img = PhotoStore.load(file) {
                Image(uiImage: img)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 54, height: 54)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
        }
        .nmCard(padding: 14, radius: 20)
    }
}
