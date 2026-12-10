import Foundation

// MARK: - Profile

enum ComparisonStyle: String, Codable, CaseIterable, Identifiable {
    case produce, dad
    var id: String { rawValue }
    var label: String { self == .produce ? "Produce aisle" : "Dad mode" }
}

struct PregnancyProfile: Codable, Equatable {
    var dueDate: Date
    var dadName: String = ""
    var partnerName: String = ""
    var babyNickname: String = ""
    var theme: AccentTheme = .sky
    var comparison: ComparisonStyle = .produce
    var useMetric: Bool = Locale.current.measurementSystem == .metric

    init(dueDate: Date) {
        self.dueDate = dueDate
    }

    // Tolerant decoding: new fields added later fall back to defaults.
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        dueDate = try c.decode(Date.self, forKey: .dueDate)
        dadName = try c.decodeIfPresent(String.self, forKey: .dadName) ?? ""
        partnerName = try c.decodeIfPresent(String.self, forKey: .partnerName) ?? ""
        babyNickname = try c.decodeIfPresent(String.self, forKey: .babyNickname) ?? ""
        theme = try c.decodeIfPresent(AccentTheme.self, forKey: .theme) ?? .sky
        comparison = try c.decodeIfPresent(ComparisonStyle.self, forKey: .comparison) ?? .produce
        useMetric = try c.decodeIfPresent(Bool.self, forKey: .useMetric)
            ?? (Locale.current.measurementSystem == .metric)
    }

    /// "Sarah" or "your partner"
    var partnerDisplay: String {
        let name = partnerName.trimmingCharacters(in: .whitespacesAndNewlines)
        return name.isEmpty ? "your partner" : name
    }

    /// "Bean" or "the baby"
    var babyDisplay: String {
        let name = babyNickname.trimmingCharacters(in: .whitespacesAndNewlines)
        return name.isEmpty ? "the baby" : name
    }

    /// Replaces {partner}, {Partner}, {baby}, {Baby} tokens in guide text.
    func personalize(_ text: String) -> String {
        text
            .replacingOccurrences(of: "{Partner}", with: partnerDisplay.capitalizedFirst)
            .replacingOccurrences(of: "{partner}", with: partnerDisplay)
            .replacingOccurrences(of: "{Baby}", with: babyDisplay.capitalizedFirst)
            .replacingOccurrences(of: "{baby}", with: babyDisplay)
    }
}

extension String {
    var capitalizedFirst: String {
        guard let first = first else { return self }
        return first.uppercased() + dropFirst()
    }
}

// MARK: - Gestational age

/// Gestational age counted from the first day of the last menstrual period,
/// the same way clinicians count it. Due date = 280 days (40w 0d).
struct GestationalAge: Equatable, Hashable {
    static let fullTermDays = 280

    let totalDays: Int

    init(totalDays: Int) {
        self.totalDays = max(0, totalDays)
    }

    var weeks: Int { totalDays / 7 }
    var days: Int { totalDays % 7 }

    /// ACOG: T1 through 13w6d, T2 14w0d to 27w6d, T3 from 28w0d.
    var trimester: Int {
        if totalDays < 98 { return 1 }
        if totalDays < 196 { return 2 }
        return 3
    }

    var progress: Double {
        min(max(Double(totalDays) / Double(Self.fullTermDays), 0), 1)
    }

    /// Positive before the due date, negative after it.
    var daysToGo: Int { Self.fullTermDays - totalDays }

    var isOverdue: Bool { totalDays > Self.fullTermDays }

    /// How full each trimester bar should be (0...1).
    func trimesterFill(_ t: Int) -> Double {
        let span: (start: Int, length: Int)
        switch t {
        case 1: span = (0, 98)
        case 2: span = (98, 98)
        default: span = (196, 84)
        }
        return min(max(Double(totalDays - span.start) / Double(span.length), 0), 1)
    }

    var shortLabel: String { "\(weeks)w \(days)d" }

    var longLabel: String {
        let w = weeks == 1 ? "week" : "weeks"
        return "\(weeks) \(w) · Day \(days)"
    }

    var termLabel: String {
        switch totalDays {
        case ..<259: return trimesterName
        case 259..<273: return "Early term"
        case 273..<287: return "Full term"
        case 287..<294: return "Late term"
        default: return "Post-term"
        }
    }

    var trimesterName: String {
        switch trimester {
        case 1: return "1st Trimester"
        case 2: return "2nd Trimester"
        default: return "3rd Trimester"
        }
    }
}

// MARK: - Date math

enum Pregnancy {
    static func daysBetween(_ from: Date, _ to: Date) -> Int {
        let cal = Calendar.current
        let a = cal.startOfDay(for: from)
        let b = cal.startOfDay(for: to)
        return cal.dateComponents([.day], from: a, to: b).day ?? 0
    }

    static func gestationalAge(on date: Date, dueDate: Date) -> GestationalAge {
        GestationalAge(totalDays: GestationalAge.fullTermDays - daysBetween(date, dueDate))
    }

    /// The calendar date on which gestational age equals `days`.
    static func date(forGestationalDays days: Int, dueDate: Date) -> Date {
        let cal = Calendar.current
        let due = cal.startOfDay(for: dueDate)
        return cal.date(byAdding: .day, value: days - GestationalAge.fullTermDays, to: due) ?? due
    }

    static func weekStart(_ week: Int, dueDate: Date) -> Date {
        date(forGestationalDays: week * 7, dueDate: dueDate)
    }

    static func weekEnd(_ week: Int, dueDate: Date) -> Date {
        date(forGestationalDays: week * 7 + 6, dueDate: dueDate)
    }

    static func lmp(for dueDate: Date) -> Date {
        date(forGestationalDays: 0, dueDate: dueDate)
    }

    // Due date from each onboarding method.

    /// Naegele's rule: LMP + 280 days.
    static func dueDate(fromLMP lmp: Date) -> Date {
        let cal = Calendar.current
        return cal.date(byAdding: .day, value: 280, to: cal.startOfDay(for: lmp)) ?? lmp
    }

    static func dueDate(weeks: Int, days: Int, on today: Date = Date()) -> Date {
        let cal = Calendar.current
        let elapsed = weeks * 7 + days
        return cal.date(byAdding: .day, value: 280 - elapsed, to: cal.startOfDay(for: today)) ?? today
    }

    /// IVF: transfer date + 266 days minus embryo age (day 5 → +261, day 3 → +263).
    static func dueDate(fromTransfer transfer: Date, embryoDay: Int) -> Date {
        let cal = Calendar.current
        return cal.date(byAdding: .day, value: 266 - embryoDay, to: cal.startOfDay(for: transfer)) ?? transfer
    }
}

// MARK: - Milestones

struct Milestone: Identifiable, Hashable {
    let id: String
    let title: String
    let gaDays: Int
    let symbol: String
    let note: String

    var week: Int { gaDays / 7 }

    static let all: [Milestone] = [
        Milestone(id: "heartbeat", title: "First heartbeat on ultrasound", gaDays: 42, symbol: "heart.fill",
                  note: "Cardiac activity often shows on a transvaginal ultrasound around 6 weeks."),
        Milestone(id: "fetus", title: "Officially a fetus", gaDays: 70, symbol: "sparkles",
                  note: "The embryonic period ends at 10 weeks."),
        Milestone(id: "t2", title: "Second trimester", gaDays: 98, symbol: "sun.max.fill",
                  note: "For many women, the easiest stretch of pregnancy."),
        Milestone(id: "halfway", title: "Halfway point", gaDays: 140, symbol: "flag.checkered",
                  note: "20 weeks down, 20 to go. Anatomy scan time."),
        Milestone(id: "viability", title: "Viability milestone", gaDays: 168, symbol: "lungs.fill",
                  note: "Around 24 weeks, babies born with intensive care can survive."),
        Milestone(id: "t3", title: "Third trimester", gaDays: 196, symbol: "moon.stars.fill",
                  note: "The home stretch. Visits every two weeks."),
        Milestone(id: "earlyterm", title: "Early term", gaDays: 259, symbol: "checkmark.seal",
                  note: "37 weeks. Bags packed, car seat in."),
        Milestone(id: "fullterm", title: "Full term", gaDays: 273, symbol: "checkmark.seal.fill",
                  note: "39 weeks. Fully baked."),
        Milestone(id: "due", title: "Due date", gaDays: 280, symbol: "star.fill",
                  note: "40 weeks. Only a few percent of babies arrive today."),
    ]

    static func next(after ga: GestationalAge) -> Milestone? {
        all.first { $0.gaDays > ga.totalDays }
    }
}

// MARK: - Shared storage (App Group)

enum SharedStore {
    /// Must match the App Group in both entitlements files.
    static let appGroupID = "group.com.wesboland.ninemonths"
    private static let profileKey = "profile.v1"

    static var defaults: UserDefaults {
        UserDefaults(suiteName: appGroupID) ?? .standard
    }

    static func loadProfile() -> PregnancyProfile? {
        guard let data = defaults.data(forKey: profileKey) else { return nil }
        return try? JSONDecoder().decode(PregnancyProfile.self, from: data)
    }

    static func saveProfile(_ profile: PregnancyProfile?) {
        if let profile, let data = try? JSONEncoder().encode(profile) {
            defaults.set(data, forKey: profileKey)
        } else {
            defaults.removeObject(forKey: profileKey)
        }
    }
}

// MARK: - Units

enum Units {
    static func length(cm: Double, metric: Bool) -> String {
        if metric {
            return cm < 1 ? String(format: "%.0f mm", cm * 10) : String(format: "%.1f cm", cm)
        }
        let inches = cm / 2.54
        return inches < 0.5 ? String(format: "%.2f in", inches) : String(format: "%.1f in", inches)
    }

    static func weight(grams: Double?, metric: Bool) -> String {
        guard let g = grams, g >= 1 else { return metric ? "under 1 g" : "under 1 oz" }
        if metric {
            return g < 1000 ? String(format: "%.0f g", g) : String(format: "%.2f kg", g / 1000)
        }
        let totalOz = g / 28.3495
        if totalOz < 16 { return totalOz < 1 ? "under 1 oz" : String(format: "%.1f oz", totalOz) }
        let lb = Int(totalOz / 16)
        let oz = Int((totalOz - Double(lb) * 16).rounded())
        return oz == 16 ? "\(lb + 1) lb" : "\(lb) lb \(oz) oz"
    }
}
