import Foundation

/// One prompt per week for "Letters to {baby}". Written to the dad,
/// so the letters he writes speak straight to the kid.
enum JournalPrompts {
    static let fallback = "Write anything you want {baby} to read someday."

    static func prompt(for week: Int) -> String {
        prompts[week] ?? fallback
    }

    static let prompts: [Int: String] = [
        0: "Write down what life looks like right now, before anything changes.",
        1: "Write down what life looks like right now, before anything changes.",
        2: "Write down what life looks like right now, before anything changes.",
        3: "Write down what life looks like right now, before anything changes.",
        4: "Tell {baby} how you found out. Where were you standing, and what did you say first?",
        5: "Name one trait you hope you pass on to {baby}, and one you hope skips a generation.",
        6: "Describe a normal Tuesday right now, before {baby} arrives.",
        7: "What did your own dad teach you, on purpose or by accident?",
        8: "Tell {baby} about the first time you heard the heartbeat.",
        9: "What song is stuck in your head this week, and why?",
        10: "Tell {baby} how you met {partner}.",
        11: "What scares you about becoming a dad? Be honest.",
        12: "Who did you tell first, and how did they react?",
        13: "Which names are you two debating right now? Who's winning?",
        14: "Describe your home: the street, the rooms, the view from the window.",
        15: "Describe one adventure you want to take {baby} on.",
        16: "What's in the news this week? What will look strange in 20 years?",
        17: "Describe {partner} right now in three words, and explain each one.",
        18: "Name a family tradition you want to keep, and one you want to start.",
        19: "What does a coffee, a gallon of gas, and a house cost where you live?",
        20: "Halfway. What surprised you most about the first half?",
        21: "Write about the first kick you felt, or how close you're getting.",
        22: "What did you want to be when you grew up? What did you become?",
        23: "Tell {baby} about a mistake that taught you something worth passing on.",
        24: "List your favorite movies, books, and teams right now.",
        25: "Describe a perfect Saturday with {baby}, five years from now.",
        26: "What do you want {baby} to know about the grandparents?",
        27: "What's one thing you've already changed about yourself for {baby}?",
        28: "Write about a moment this week when it all felt real.",
        29: "Which rules will you be strict about? Where will you go easy?",
        30: "Describe the nursery as it looks right now.",
        31: "What's the best advice anyone has given you about being a dad?",
        32: "What do you want {baby} to know about money and work?",
        33: "Write a short letter for {baby}'s first day of school.",
        34: "Name something about {partner} you hope {baby} inherits.",
        35: "List the things you want to show {baby} in the first year.",
        36: "How do you feel about the birth? Excited, nervous, both?",
        37: "What do you want {baby} to know about the world right now?",
        38: "Write a letter for {baby}'s 18th birthday.",
        39: "Describe the house tonight, waiting for {baby}.",
        40: "Due date. What are you doing today, hour by hour?",
        41: "Still waiting. Write about the waiting.",
        42: "Last entry before you meet. What do you want to say first?",
    ]
}
