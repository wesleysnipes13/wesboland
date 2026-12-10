import SwiftUI
import WidgetKit

// MARK: - Records

struct JournalEntry: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var week: Int
    var prompt: String
    var text: String
    var photoFilename: String?
    var createdAt: Date = Date()
    var updatedAt: Date = Date()
}

struct AppointmentRecord: Codable, Hashable {
    var scheduledDate: Date?
    var asked: Set<String> = []
    var customQuestions: [String] = []
    var notes: String = ""
    var completed: Bool = false
}

struct KickSession: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var start: Date
    var end: Date
    var count: Int

    var duration: TimeInterval { end.timeIntervalSince(start) }
}

struct Contraction: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var start: Date
    var end: Date?

    var duration: TimeInterval? { end.map { $0.timeIntervalSince(start) } }
}

enum AppTab: String, Hashable {
    case today, weeks, visits, prep, journal
}

// MARK: - App data (everything except the profile)

struct AppData: Codable {
    var journal: [JournalEntry] = []
    var completedPrep: Set<String> = []
    var customPrep: [PrepItem] = []
    var appointments: [String: AppointmentRecord] = [:]
    var kickSessions: [KickSession] = []
    var contractions: [Contraction] = []
    var journalStartWeek: Int?
    var notificationsEnabled: Bool = false

    init() {}

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        journal = try c.decodeIfPresent([JournalEntry].self, forKey: .journal) ?? []
        completedPrep = try c.decodeIfPresent(Set<String>.self, forKey: .completedPrep) ?? []
        customPrep = try c.decodeIfPresent([PrepItem].self, forKey: .customPrep) ?? []
        appointments = try c.decodeIfPresent([String: AppointmentRecord].self, forKey: .appointments) ?? [:]
        kickSessions = try c.decodeIfPresent([KickSession].self, forKey: .kickSessions) ?? []
        contractions = try c.decodeIfPresent([Contraction].self, forKey: .contractions) ?? []
        journalStartWeek = try c.decodeIfPresent(Int.self, forKey: .journalStartWeek)
        notificationsEnabled = try c.decodeIfPresent(Bool.self, forKey: .notificationsEnabled) ?? false
    }
}

// MARK: - Store

@MainActor
final class AppStore: ObservableObject {
    @Published var profile: PregnancyProfile? = nil {
        didSet {
            guard profile != oldValue else { return }
            SharedStore.saveProfile(profile)
            WidgetCenter.shared.reloadAllTimelines()
            if profile?.dueDate != oldValue?.dueDate { rescheduleNotifications() }
        }
    }

    @Published var data: AppData {
        didSet { persistData() }
    }

    @Published var today: Date = Date()
    @Published var selectedTab: AppTab = .today

    init() {
        self.data = AppStore.loadData()
        self.profile = SharedStore.loadProfile()
    }

    // MARK: Derived values

    var theme: AccentTheme { profile?.theme ?? .sky }

    var ga: GestationalAge {
        guard let profile else { return GestationalAge(totalDays: 0) }
        return Pregnancy.gestationalAge(on: today, dueDate: profile.dueDate)
    }

    var currentWeek: Int { ga.weeks }

    func personalize(_ text: String) -> String {
        profile?.personalize(text) ?? text
    }

    func refreshToday() {
        let now = Date()
        if !Calendar.current.isDate(now, inSameDayAs: today) {
            today = now
            WidgetCenter.shared.reloadAllTimelines()
        }
    }

    // MARK: Onboarding

    func completeOnboarding(with profile: PregnancyProfile) {
        var d = data
        d.journalStartWeek = Pregnancy.gestationalAge(on: Date(), dueDate: profile.dueDate).weeks
        data = d
        self.profile = profile
    }

    func resetEverything() {
        PhotoStore.deleteAll()
        NotificationService.cancelAll()
        data = AppData()
        profile = nil
        selectedTab = .today
    }

    // MARK: Prep

    var allPrepItems: [PrepItem] {
        (PrepCatalog.items + data.customPrep).sorted {
            $0.targetWeek == $1.targetWeek ? $0.title < $1.title : $0.targetWeek < $1.targetWeek
        }
    }

    func isDone(_ item: PrepItem) -> Bool { data.completedPrep.contains(item.id) }

    func toggle(_ item: PrepItem) {
        if data.completedPrep.contains(item.id) {
            data.completedPrep.remove(item.id)
        } else {
            data.completedPrep.insert(item.id)
        }
    }

    func urgency(_ item: PrepItem) -> PrepUrgency {
        PrepUrgency.of(targetWeek: item.targetWeek, currentWeek: currentWeek, isDone: isDone(item))
    }

    func addCustomPrep(title: String, week: Int, category: PrepCategory, detail: String) {
        let item = PrepItem(id: "custom-\(UUID().uuidString)", title: title, targetWeek: week,
                            category: category, detail: detail, isCustom: true)
        data.customPrep.append(item)
    }

    func deleteCustomPrep(_ item: PrepItem) {
        data.customPrep.removeAll { $0.id == item.id }
        data.completedPrep.remove(item.id)
    }

    /// The most urgent open items, for the Today screen.
    var upNextPrep: [PrepItem] {
        allPrepItems
            .filter { !isDone($0) }
            .sorted { urgency($0) == urgency($1) ? $0.targetWeek < $1.targetWeek : urgency($0) < urgency($1) }
    }

    // MARK: Appointments

    func record(for id: String) -> AppointmentRecord {
        data.appointments[id] ?? AppointmentRecord()
    }

    func updateRecord(_ id: String, reschedule: Bool = true, _ change: (inout AppointmentRecord) -> Void) {
        var rec = record(for: id)
        change(&rec)
        data.appointments[id] = rec
        if reschedule { rescheduleNotifications() }
    }

    /// The visit to focus on now: the first one not marked complete whose window hasn't closed.
    var nextAppointment: AppointmentTemplate? {
        AppointmentCatalog.all.first { t in
            !record(for: t.id).completed && t.endWeek > currentWeek
        }
    }

    // MARK: Journal

    func entry(for week: Int) -> JournalEntry? {
        data.journal.first { $0.week == week }
    }

    func saveEntry(_ entry: JournalEntry) {
        var e = entry
        e.updatedAt = Date()
        if let i = data.journal.firstIndex(where: { $0.id == entry.id }) {
            data.journal[i] = e
        } else {
            data.journal.append(e)
        }
        data.journal.sort { $0.week < $1.week }
    }

    func deleteEntry(_ entry: JournalEntry) {
        if let file = entry.photoFilename { PhotoStore.delete(file) }
        data.journal.removeAll { $0.id == entry.id }
    }

    /// Consecutive weeks with a letter, counting back from this week (or last week if this one is still open).
    var journalStreak: Int {
        let weeks = Set(data.journal.filter { !$0.text.isEmpty }.map(\.week))
        var w = weeks.contains(currentWeek) ? currentWeek : currentWeek - 1
        var streak = 0
        while w >= 0, weeks.contains(w) {
            streak += 1
            w -= 1
        }
        return streak
    }

    // MARK: Dad score

    /// 70% prep items due so far that are done, 30% letters written since you started.
    var dadScore: Double {
        let due = allPrepItems.filter { $0.targetWeek <= currentWeek }
        let prep = due.isEmpty ? 1 : Double(due.filter(isDone).count) / Double(due.count)
        let start = data.journalStartWeek ?? currentWeek
        let span = max(1, currentWeek - start + 1)
        let written = Set(data.journal.filter { $0.week >= start && $0.week <= currentWeek && !$0.text.isEmpty }.map(\.week)).count
        let journal = min(1, Double(written) / Double(span))
        return prep * 0.7 + journal * 0.3
    }

    // MARK: Toolkit

    var activeContraction: Contraction? {
        data.contractions.last.flatMap { $0.end == nil ? $0 : nil }
    }

    func toggleContraction() {
        if let i = data.contractions.lastIndex(where: { $0.end == nil }) {
            data.contractions[i].end = Date()
        } else {
            data.contractions.append(Contraction(start: Date()))
        }
    }

    func clearContractions() { data.contractions.removeAll() }

    func saveKickSession(_ s: KickSession) {
        data.kickSessions.insert(s, at: 0)
    }

    // MARK: Notifications

    func rescheduleNotifications() {
        guard data.notificationsEnabled, let profile else { return }
        NotificationService.schedule(profile: profile, records: data.appointments)
    }

    // MARK: Persistence

    private static var dataURL: URL {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.appendingPathComponent("ninemonths-data.json")
    }

    private static func loadData() -> AppData {
        guard let raw = try? Data(contentsOf: dataURL),
              let decoded = try? JSONDecoder().decode(AppData.self, from: raw) else { return AppData() }
        return decoded
    }

    /// Serial queue keeps writes in order and off the main thread.
    private let ioQueue = DispatchQueue(label: "ninemonths.persistence", qos: .utility)

    private func persistData() {
        let snapshot = data
        let url = Self.dataURL
        ioQueue.async {
            if let raw = try? JSONEncoder().encode(snapshot) {
                try? raw.write(to: url, options: [.atomic])
            }
        }
    }
}
