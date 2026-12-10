import Foundation

/// Approximate size by completed week. Lengths are crown-to-rump through
/// week 19 and crown-to-heel from week 20, which is why the number jumps.
/// Figures follow the widely used Hadlock-based averages; individual babies vary.
struct BabySize {
    let week: Int
    let produce: String
    let emoji: String
    let dadThing: String
    let lengthCm: Double
    let weightG: Double?

    var isCrownHeel: Bool { week >= 20 }

    func comparison(_ style: ComparisonStyle) -> String {
        style == .produce ? produce : dadThing
    }

    func headline(_ style: ComparisonStyle) -> String {
        switch style {
        case .produce: return "About the size of \(article(produce)) \(produce)"
        case .dad: return "About \(dadThing)"
        }
    }

    private func article(_ word: String) -> String {
        guard let first = word.lowercased().first else { return "a" }
        return "aeiou".contains(first) ? "an" : "a"
    }

    static func forWeek(_ week: Int) -> BabySize? {
        guard week >= 3 else { return nil }
        let clamped = min(week, 42)
        return table.first { $0.week == clamped }
    }

    // Dad-mode items mix length (early weeks) and weight (from week 21).
    static let table: [BabySize] = [
        BabySize(week: 3, produce: "pinpoint", emoji: "✨", dadThing: "the size of a grain of sand", lengthCm: 0.05, weightG: nil),
        BabySize(week: 4, produce: "poppy seed", emoji: "🌱", dadThing: "the size of a ballpoint pen tip", lengthCm: 0.1, weightG: nil),
        BabySize(week: 5, produce: "sesame seed", emoji: "🌱", dadThing: "the size of a pinhead", lengthCm: 0.2, weightG: nil),
        BabySize(week: 6, produce: "sweet pea", emoji: "🫛", dadThing: "the size of a BB pellet", lengthCm: 0.5, weightG: nil),
        BabySize(week: 7, produce: "blueberry", emoji: "🫐", dadThing: "the size of a pencil-top eraser", lengthCm: 1.3, weightG: nil),
        BabySize(week: 8, produce: "kidney bean", emoji: "🫘", dadThing: "the length of a 2x2 Lego brick", lengthCm: 1.6, weightG: 1),
        BabySize(week: 9, produce: "cherry", emoji: "🍒", dadThing: "the size of a US quarter", lengthCm: 2.3, weightG: 2),
        BabySize(week: 10, produce: "strawberry", emoji: "🍓", dadThing: "the size of a guitar pick", lengthCm: 3.1, weightG: 4),
        BabySize(week: 11, produce: "chestnut", emoji: "🌰", dadThing: "the size of a golf ball", lengthCm: 4.1, weightG: 7),
        BabySize(week: 12, produce: "kiwi", emoji: "🥝", dadThing: "the size of a pool ball", lengthCm: 5.4, weightG: 14),
        BabySize(week: 13, produce: "lemon", emoji: "🍋", dadThing: "the size of a tennis ball", lengthCm: 7.4, weightG: 23),
        BabySize(week: 14, produce: "peach", emoji: "🍑", dadThing: "the length of a deck of cards", lengthCm: 8.7, weightG: 43),
        BabySize(week: 15, produce: "navel orange", emoji: "🍊", dadThing: "the length of a computer mouse", lengthCm: 10.1, weightG: 70),
        BabySize(week: 16, produce: "avocado", emoji: "🥑", dadThing: "the height of a soda can", lengthCm: 11.6, weightG: 100),
        BabySize(week: 17, produce: "pear", emoji: "🍐", dadThing: "the length of a Sharpie", lengthCm: 13.0, weightG: 140),
        BabySize(week: 18, produce: "bell pepper", emoji: "🫑", dadThing: "the length of a smartphone", lengthCm: 14.2, weightG: 190),
        BabySize(week: 19, produce: "mango", emoji: "🥭", dadThing: "the length of a dollar bill", lengthCm: 15.3, weightG: 240),
        BabySize(week: 20, produce: "banana", emoji: "🍌", dadThing: "the length of a hardcover novel", lengthCm: 25.6, weightG: 300),
        BabySize(week: 21, produce: "carrot", emoji: "🥕", dadThing: "the weight of a can of beer", lengthCm: 26.7, weightG: 360),
        BabySize(week: 22, produce: "sweet potato", emoji: "🍠", dadThing: "the weight of an NFL football", lengthCm: 27.8, weightG: 430),
        BabySize(week: 23, produce: "English cucumber", emoji: "🥒", dadThing: "the weight of a pound of ground beef", lengthCm: 28.9, weightG: 501),
        BabySize(week: 24, produce: "ear of corn", emoji: "🌽", dadThing: "the weight of a basketball", lengthCm: 30.0, weightG: 600),
        BabySize(week: 25, produce: "head of broccoli", emoji: "🥦", dadThing: "the weight of a 25-foot tape measure", lengthCm: 34.6, weightG: 660),
        BabySize(week: 26, produce: "head of lettuce", emoji: "🥬", dadThing: "the weight of a baseball glove", lengthCm: 35.6, weightG: 760),
        BabySize(week: 27, produce: "coconut", emoji: "🥥", dadThing: "the weight of a framing hammer", lengthCm: 36.6, weightG: 875),
        BabySize(week: 28, produce: "eggplant", emoji: "🍆", dadThing: "the weight of a liter of water", lengthCm: 37.6, weightG: 1005),
        BabySize(week: 29, produce: "butternut squash", emoji: "🎃", dadThing: "the weight of a cordless drill", lengthCm: 38.6, weightG: 1153),
        BabySize(week: 30, produce: "cabbage", emoji: "🥬", dadThing: "the weight of a 13-inch laptop", lengthCm: 39.9, weightG: 1319),
        BabySize(week: 31, produce: "pineapple", emoji: "🍍", dadThing: "the weight of a bowling pin", lengthCm: 41.1, weightG: 1502),
        BabySize(week: 32, produce: "bunch of bananas", emoji: "🍌", dadThing: "the weight of a pair of work boots", lengthCm: 42.4, weightG: 1702),
        BabySize(week: 33, produce: "cantaloupe", emoji: "🍈", dadThing: "the weight of a half-gallon of milk", lengthCm: 43.7, weightG: 1918),
        BabySize(week: 34, produce: "honeydew melon", emoji: "🍈", dadThing: "the weight of a six-pack of cans", lengthCm: 45.0, weightG: 2146),
        BabySize(week: 35, produce: "head of romaine", emoji: "🥬", dadThing: "the weight of a 5-lb bag of flour", lengthCm: 46.2, weightG: 2383),
        BabySize(week: 36, produce: "large pineapple", emoji: "🍍", dadThing: "the weight of a Chihuahua", lengthCm: 47.4, weightG: 2622),
        BabySize(week: 37, produce: "winter melon", emoji: "🍈", dadThing: "the weight of a 6-lb dumbbell", lengthCm: 48.6, weightG: 2859),
        BabySize(week: 38, produce: "pumpkin", emoji: "🎃", dadThing: "the weight of a 12-inch cast-iron skillet", lengthCm: 49.8, weightG: 3083),
        BabySize(week: 39, produce: "mini watermelon", emoji: "🍉", dadThing: "the weight of a 7-lb bowling ball", lengthCm: 50.7, weightG: 3288),
        BabySize(week: 40, produce: "watermelon", emoji: "🍉", dadThing: "the weight of a gallon of milk, almost", lengthCm: 51.2, weightG: 3462),
        BabySize(week: 41, produce: "watermelon", emoji: "🍉", dadThing: "the weight of a small house cat", lengthCm: 51.5, weightG: 3600),
        BabySize(week: 42, produce: "watermelon", emoji: "🍉", dadThing: "the weight of a gallon of milk", lengthCm: 51.7, weightG: 3700),
    ]
}
