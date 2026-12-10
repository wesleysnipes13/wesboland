import Foundation

/// A standard prenatal visit with timing, what happens, and questions to ask.
/// Week windows are gestational weeks (inclusive start, exclusive end).
struct AppointmentTemplate: Identifiable, Hashable {
    let id: String
    let title: String
    let shortTitle: String
    let symbol: String
    let startWeek: Int
    let endWeek: Int
    let isKeyVisit: Bool
    let summary: String
    let whatHappens: [String]
    let yourRole: String
    let questions: [String]

    var windowLabel: String {
        startWeek == endWeek - 1 ? "Week \(startWeek)" : "Weeks \(startWeek)–\(endWeek - 1)"
    }
}

enum AppointmentCatalog {
    static let all: [AppointmentTemplate] = [
        AppointmentTemplate(
            id: "first-visit",
            title: "First prenatal visit",
            shortTitle: "First visit",
            symbol: "stethoscope",
            startWeek: 8, endWeek: 11,
            isKeyVisit: false,
            summary: "The longest visit of the pregnancy. It confirms and dates the pregnancy and sets the plan.",
            whatHappens: [
                "Confirms the pregnancy and dates it, often with an early ultrasound",
                "Full medical, surgical, and family history for both sides",
                "Blood work: blood type and Rh, blood count, rubella immunity, and screening for HIV, hepatitis B, and syphilis",
                "Urine test, blood pressure, and weight",
                "Discussion of genetic screening options",
            ],
            yourRole: "Bring your own family medical history. The care team will ask about both sides.",
            questions: [
                "What is our official due date, and how did you calculate it?",
                "Which prenatal vitamin do you recommend? Is the folic acid dose enough?",
                "Which medications, supplements, and foods should she avoid?",
                "Which screening tests do you offer (cfDNA, NT scan, carrier screening), and which do you recommend for us?",
                "Should either of us get carrier screening for genetic conditions?",
                "Is her current exercise routine safe? Any limits?",
                "Which symptoms mean call right away, and which can wait for the next visit?",
                "How do we reach you after hours?",
                "Who delivers the baby: you, a group practice, or whoever is on call?",
                "Which hospital do you deliver at?",
            ]
        ),
        AppointmentTemplate(
            id: "cfdna",
            title: "Cell-free DNA blood test (NIPT)",
            shortTitle: "NIPT",
            symbol: "drop.fill",
            startWeek: 10, endWeek: 14,
            isKeyVisit: false,
            summary: "A blood draw from 10 weeks that screens for common chromosome conditions. It can also reveal sex.",
            whatHappens: [
                "A standard blood draw from her arm",
                "Screens for trisomy 21, 18, and 13, and sex chromosome differences",
                "Results usually take one to two weeks",
            ],
            yourRole: "Decide together, before results arrive, whether you want to learn the sex now or later.",
            questions: [
                "What does this test screen for, and what doesn't it cover?",
                "How accurate is it for us, and what is the false positive rate?",
                "Will insurance cover it?",
                "How long until results, and how will you contact us?",
                "Can you hold back the sex if we want a surprise?",
                "If a result comes back high-risk, what's the next step?",
            ]
        ),
        AppointmentTemplate(
            id: "nt-scan",
            title: "12-week NT scan",
            shortTitle: "NT scan",
            symbol: "waveform.path.ecg",
            startWeek: 11, endWeek: 14,
            isKeyVisit: true,
            summary: "Ultrasound between 11w0d and 13w6d that measures the nuchal translucency and checks early anatomy.",
            whatHappens: [
                "Ultrasound measures the fluid space at the back of the neck (nuchal translucency)",
                "Often paired with a blood test as the first-trimester screen",
                "Confirms dating and checks early anatomy",
                "You may get your first clear profile picture",
            ],
            yourRole: "Be in the room. Ask for images to take home. Hold her hand while the tech measures.",
            questions: [
                "What was the NT measurement, and is it in the normal range?",
                "How do you combine this with the blood work or cfDNA results?",
                "Does the dating still match our due date?",
                "Could you see the nasal bone, heart, and other early anatomy?",
                "Is there one heartbeat? (Yes, ask.)",
                "Can we get printed or digital images?",
                "If results are abnormal, what are our options for diagnostic testing?",
            ]
        ),
        AppointmentTemplate(
            id: "sixteen",
            title: "16-week check-in",
            shortTitle: "16-week",
            symbol: "heart.text.square",
            startWeek: 15, endWeek: 18,
            isKeyVisit: false,
            summary: "A routine visit. You'll hear the heartbeat on a Doppler, and she may get an AFP or quad screen.",
            whatHappens: [
                "Heartbeat check with a handheld Doppler",
                "Blood pressure, weight, and urine",
                "Optional AFP or quad screen (window 15 to 22 weeks)",
            ],
            yourRole: "Come prepared with the travel, class, and comfort questions. This visit is short, so lead with the important ones.",
            questions: [
                "Do we need the AFP or quad screen, given our earlier screening?",
                "Is her weight gain on track?",
                "What can she do for back pain, round ligament pain, or sleep?",
                "When should we expect to feel movement?",
                "Is it safe for us to travel? Any cutoff date?",
                "Which childbirth classes do you recommend, and when should we book?",
            ]
        ),
        AppointmentTemplate(
            id: "anatomy",
            title: "20-week anatomy scan",
            shortTitle: "Anatomy scan",
            symbol: "figure.child",
            startWeek: 18, endWeek: 23,
            isKeyVisit: true,
            summary: "A detailed ultrasound of every major organ. Often the visit where you learn the sex.",
            whatHappens: [
                "Detailed look at the brain, heart, spine, kidneys, stomach, limbs, and face",
                "Checks placenta location and amniotic fluid",
                "Measures growth against the dates",
                "Often shows the sex, if you want to know",
            ],
            yourRole: "Take the morning off. It can run 30 to 60 minutes. Agree beforehand on the sex question.",
            questions: [
                "Did you see all four chambers of the heart and the major vessels?",
                "Is the spine closed and the brain developing normally?",
                "Where is the placenta? Is it low-lying or near the cervix?",
                "Is growth tracking with the dates?",
                "Is the amniotic fluid level normal?",
                "Did you measure cervical length?",
                "Did you see any soft markers? What do they mean for us?",
                "Do we need any follow-up scans?",
                "Can you write the sex down and seal it in an envelope?",
                "Can we get images or a video clip?",
            ]
        ),
        AppointmentTemplate(
            id: "glucose",
            title: "28-week glucose screen",
            shortTitle: "Glucose test",
            symbol: "cube.fill",
            startWeek: 24, endWeek: 29,
            isKeyVisit: true,
            summary: "Screens for gestational diabetes between 24 and 28 weeks. Also the visit for anemia checks and the Rh shot if needed.",
            whatHappens: [
                "One-hour glucose challenge: she drinks a 50 g sugar drink, then a blood draw at one hour",
                "Blood count to check for anemia",
                "Rh immune globulin if she is Rh-negative",
                "Tdap vaccine window opens at 27 weeks",
            ],
            yourRole: "Drive. Bring water and a protein snack for after the blood draw. Keep her company for the hour.",
            questions: [
                "Does she need to fast before the test?",
                "What number counts as a pass, and what happens if it's high?",
                "Is she anemic? Should she take iron?",
                "Is she Rh-negative? When is the Rh shot?",
                "Can she get the Tdap shot today? What about flu and COVID vaccines?",
                "When should we start kick counts, and how?",
                "What are the signs of preterm labor?",
                "How often are visits from here on?",
            ]
        ),
        AppointmentTemplate(
            id: "thirty-two",
            title: "32-week visit",
            shortTitle: "32-week",
            symbol: "calendar.badge.clock",
            startWeek: 30, endWeek: 35,
            isKeyVisit: false,
            summary: "Growth and position checks, the RSV decision, and the first pass at a birth plan.",
            whatHappens: [
                "Fundal height and fetal heart rate",
                "Discussion of the RSV vaccine (32 to 36 weeks, in season) or an infant antibody shot after birth",
                "Preeclampsia warning signs review",
            ],
            yourRole: "Bring a draft birth plan. Learn the warning signs. You're often the one who notices first.",
            questions: [
                "Should she get the RSV vaccine, or should the baby get the antibody shot after birth instead?",
                "Is the baby head-down yet? What if not?",
                "Which preeclampsia warning signs should we watch for?",
                "When should we call about contractions? What's your rule?",
                "Do we need to pre-register at the hospital?",
                "Can we review a birth plan draft at the next visit?",
                "Do you practice delayed cord clamping? Can I cut the cord?",
            ]
        ),
        AppointmentTemplate(
            id: "gbs",
            title: "36-week GBS + birth plan review",
            shortTitle: "GBS + plan",
            symbol: "list.clipboard.fill",
            startWeek: 36, endWeek: 38,
            isKeyVisit: true,
            summary: "Group B strep swab between 36w0d and 37w6d, a position check, and a full review of the birth plan.",
            whatHappens: [
                "Group B strep swab",
                "Check of the baby's position (head-down or breech)",
                "Birth plan and pain relief review",
                "Weekly visits begin",
            ],
            yourRole: "This is your briefing. Know the plan well enough to speak up for it when she can't.",
            questions: [
                "Is the baby head-down? If breech, do you offer an external cephalic version?",
                "When will GBS results come back, and what changes if it's positive?",
                "Can we go through our birth plan together now?",
                "Which pain relief options are available, and when can she get an epidural?",
                "What's your cesarean rate, and when would you recommend one?",
                "When would you recommend induction? What's your view on 39-week induction?",
                "What happens right after birth: skin-to-skin, delayed cord clamping, vitamin K, eye ointment?",
                "Who can be in the room, and can I stay overnight?",
                "When exactly should we leave for the hospital, and who do we call first?",
            ]
        ),
        AppointmentTemplate(
            id: "term",
            title: "Term visits",
            shortTitle: "Term visits",
            symbol: "clock.badge.checkmark",
            startWeek: 37, endWeek: 41,
            isKeyVisit: false,
            summary: "Weekly visits until birth. Cervical checks are optional, and the conversation turns to timing.",
            whatHappens: [
                "Blood pressure, fetal heart rate, and position",
                "Optional cervical exam",
                "Discussion of membrane sweeping and induction timing",
            ],
            yourRole: "Keep the logistics tight: bags, car, phone, call list. Ask what you're unsure about now, not at 3 a.m.",
            questions: [
                "Is she dilated or effaced? What does that tell us?",
                "Do you offer membrane sweeping? What are the pros and cons?",
                "What's the plan if her water breaks before contractions start?",
                "How should we monitor movement in these final weeks?",
                "If we pass the due date, when do you schedule induction?",
                "What does the hospital stay look like for a vaginal birth versus a cesarean?",
            ]
        ),
        AppointmentTemplate(
            id: "overdue",
            title: "Past the due date",
            shortTitle: "40+ weeks",
            symbol: "hourglass",
            startWeek: 40, endWeek: 43,
            isKeyVisit: false,
            summary: "Extra monitoring and an induction plan.",
            whatHappens: [
                "Non-stress test (fetal heart rate monitoring)",
                "Amniotic fluid check or biophysical profile",
                "Induction scheduling",
            ],
            yourRole: "Stay calm and keep her fed, rested, and distracted. Pack for a long induction.",
            questions: [
                "Which monitoring do you recommend now?",
                "What's the induction plan: date, method, and expected timeline?",
                "What are the risks of waiting versus inducing now?",
                "Can she eat or walk around during induction?",
                "What should we bring for a long induction?",
            ]
        ),
    ]

    static func template(id: String) -> AppointmentTemplate? {
        all.first { $0.id == id }
    }
}
