import Foundation

enum PrepCategory: String, Codable, CaseIterable, Identifiable {
    case admin, her, health, travel, nursery, feeding, hospital, home

    var id: String { rawValue }

    var label: String {
        switch self {
        case .admin: return "Admin & money"
        case .her: return "For her"
        case .health: return "Health"
        case .travel: return "Car & stroller"
        case .nursery: return "Nursery"
        case .feeding: return "Feeding"
        case .hospital: return "Hospital"
        case .home: return "Home base"
        }
    }

    var symbol: String {
        switch self {
        case .admin: return "doc.text.fill"
        case .her: return "heart.fill"
        case .health: return "cross.case.fill"
        case .travel: return "car.fill"
        case .nursery: return "bed.double.fill"
        case .feeding: return "drop.fill"
        case .hospital: return "building.2.fill"
        case .home: return "house.fill"
        }
    }
}

struct PrepItem: Identifiable, Codable, Hashable {
    var id: String
    var title: String
    var targetWeek: Int
    var category: PrepCategory
    var detail: String
    var isCustom: Bool = false
}

enum PrepUrgency: Int, CaseIterable, Comparable {
    case overdue, now, soon, later, done

    static func < (lhs: PrepUrgency, rhs: PrepUrgency) -> Bool { lhs.rawValue < rhs.rawValue }

    static func of(targetWeek: Int, currentWeek: Int, isDone: Bool) -> PrepUrgency {
        if isDone { return .done }
        let gap = targetWeek - currentWeek
        if gap < 0 { return .overdue }
        if gap <= 2 { return .now }
        if gap <= 6 { return .soon }
        return .later
    }

    var title: String {
        switch self {
        case .overdue: return "Overdue"
        case .now: return "Do now"
        case .soon: return "Coming up"
        case .later: return "Later"
        case .done: return "Done"
        }
    }

    var symbol: String {
        switch self {
        case .overdue: return "exclamationmark.triangle.fill"
        case .now: return "bolt.fill"
        case .soon: return "clock.fill"
        case .later: return "calendar"
        case .done: return "checkmark.circle.fill"
        }
    }
}

/// Built-in purchases and missions, sequenced by the week they should be done.
enum PrepCatalog {
    static let items: [PrepItem] = [
        PrepItem(id: "budget", title: "Set a baby budget", targetWeek: 12, category: .admin,
                 detail: "List one-time costs (gear, delivery) and monthly costs (diapers, childcare). Call your insurer to learn what delivery will cost you."),
        PrepItem(id: "leave", title: "Plan parental leave", targetWeek: 14, category: .admin,
                 detail: "Read both employers' policies and your state's paid leave rules. In the US, FMLA gives eligible workers up to 12 weeks of job-protected leave."),
        PrepItem(id: "pillow", title: "Get her a pregnancy pillow", targetWeek: 16, category: .her,
                 detail: "A full-length or wedge pillow supports side sleeping, her back, and her hips."),
        PrepItem(id: "classes", title: "Book childbirth and newborn classes", targetWeek: 18, category: .health,
                 detail: "Classes usually run between 28 and 34 weeks and fill up. Add infant CPR if the hospital offers it."),
        PrepItem(id: "registry", title: "Start the baby registry", targetWeek: 20, category: .admin,
                 detail: "Add the big-ticket items first: car seat, stroller, crib. Family starts asking at the halfway mark."),
        PrepItem(id: "daycare", title: "Get on daycare waitlists", targetWeek: 22, category: .admin,
                 detail: "Popular centers can have waitlists of a year or more. Tour now, decide later."),
        PrepItem(id: "carseat-buy", title: "Buy the infant car seat and stroller", targetWeek: 24, category: .travel,
                 detail: "Pick a seat that fits your car. Travel systems click the seat into the stroller. Buy new: seats expire and crashed seats must be replaced."),
        PrepItem(id: "crib-order", title: "Order the crib and mattress", targetWeek: 26, category: .nursery,
                 detail: "Choose a firm, flat mattress that fits the crib snugly. Furniture can take several weeks to ship."),
        PrepItem(id: "pump", title: "Order a breast pump through insurance", targetWeek: 28, category: .feeding,
                 detail: "Most US health plans must cover a breast pump under the ACA. Order through her insurer's approved supplier."),
        PrepItem(id: "pediatrician", title: "Choose a pediatrician", targetWeek: 28, category: .health,
                 detail: "Book a meet-and-greet. The hospital will ask for a name, and the first checkup is usually 3 to 5 days after birth."),
        PrepItem(id: "hospital-reg", title: "Tour the hospital and pre-register", targetWeek: 29, category: .hospital,
                 detail: "Find the right entrance, parking, and where to go after hours. Pre-registering saves paperwork in labor."),
        PrepItem(id: "crib-build", title: "Assemble the crib", targetWeek: 30, category: .nursery,
                 detail: "Follow the instructions exactly, tighten every bolt, and check the mattress fit: no more than two fingers of gap at the edges."),
        PrepItem(id: "nursery", title: "Set up the sleep and changing area", targetWeek: 30, category: .nursery,
                 detail: "Bassinet in your room, changing pad with supplies in reach, blackout curtains, and a white noise machine."),
        PrepItem(id: "monitor", title: "Set up a baby monitor", targetWeek: 31, category: .nursery,
                 detail: "Mount it out of reach and keep every cord at least 3 feet from the crib."),
        PrepItem(id: "laundry", title: "Wash baby clothes and bedding", targetWeek: 32, category: .nursery,
                 detail: "Use fragrance-free detergent. Start with newborn and 0–3 month sizes."),
        PrepItem(id: "diapers", title: "Stock diapers and wipes", targetWeek: 32, category: .home,
                 detail: "A box of newborn and a box of size 1. Big babies skip newborn size fast."),
        PrepItem(id: "feeding-gear", title: "Get feeding supplies", targetWeek: 33, category: .feeding,
                 detail: "Bottles, burp cloths, nipple cream, and a nursing pillow. Keep formula on hand as a backup if you plan to use it."),
        PrepItem(id: "carseat-install", title: "Install the car seat and get it inspected", targetWeek: 34, category: .travel,
                 detail: "Rear-facing in the back seat. Find a certified technician through NHTSA's inspection locator or Safe Kids."),
        PrepItem(id: "bags", title: "Pack the hospital bags", targetWeek: 35, category: .hospital,
                 detail: "Hers, yours, and the baby's. IDs, insurance card, birth plan, long phone chargers, snacks, and the going-home outfit."),
        PrepItem(id: "postpartum", title: "Stock her postpartum recovery kit", targetWeek: 35, category: .her,
                 detail: "Pads, peri bottle, mesh underwear, stool softener, nipple cream, and comfortable nursing bras."),
        PrepItem(id: "meals", title: "Fill the freezer", targetWeek: 36, category: .home,
                 detail: "Cook and freeze 10 to 14 easy meals. Set up a meal train with friends."),
        PrepItem(id: "route", title: "Plan the hospital route", targetWeek: 36, category: .hospital,
                 detail: "Drive it at rush hour and at 3 a.m. Know a backup route. Keep the tank half full."),
        PrepItem(id: "contacts", title: "Make the call list", targetWeek: 36, category: .admin,
                 detail: "Who to call when labor starts, who watches the pets, and who gets the first photo."),
        PrepItem(id: "insurance", title: "Prepare to add baby to insurance", targetWeek: 37, category: .admin,
                 detail: "Most plans give you 30 days after birth to add a newborn. Learn the steps now."),
        PrepItem(id: "birth-cert", title: "Learn the birth certificate process", targetWeek: 38, category: .admin,
                 detail: "Hospitals usually file the birth certificate and Social Security application before discharge. Have the name ready."),
    ]
}
