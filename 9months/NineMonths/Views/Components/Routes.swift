import Foundation

struct WeekRoute: Hashable { let week: Int }
struct VisitRoute: Hashable { let id: String }

struct LetterTarget: Identifiable, Hashable {
    let week: Int
    var id: Int { week }
}
