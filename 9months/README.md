# 9months

A pregnancy tracker for the partner. SwiftUI app plus a WidgetKit extension, iOS 17+, iPhone.

## Run it

1. Open `NineMonths.xcodeproj` in Xcode 16 or later.
2. Select the **NineMonths** target, open **Signing & Capabilities**, and pick your team. Do the same for **NineMonthsWidgetExtension**.
3. If Xcode says the bundle ID or App Group is taken, change all four of these to your own prefix:
   - App bundle ID: `com.wesboland.ninemonths`
   - Widget bundle ID: `com.wesboland.ninemonths.widget` (must start with the app's ID)
   - App Group in both files under `Config/`: `group.com.wesboland.ninemonths`
   - `SharedStore.appGroupID` in `Shared/Pregnancy.swift`
4. Pick your iPhone or a simulator and press Run.

The widget reads the due date through the App Group. If the widget shows "Open 9months to set your due date" after onboarding, the App Group is not set up on both targets.

## What's in it

- **Onboarding** (8 steps): team names and color, dating method (due date, weeks along, last period, or IVF transfer), live previews of the home screen, calendar, and widget, then reminders.
- **Today**: week and day hero card, days to go, trimester timeline, baby size (tap to flip between produce and "dad mode": golf ball, basketball, six-pack), this week's guide, next milestone, up-next prep, next visit, letter prompt, toolkit.
- **Weeks**: month calendar with milestone, visit, and prep markers, plus a week-by-week browser for weeks 4 to 42. Each week covers the baby, your partner, your move, and one fact.
- **Co-Pilot (Visits)**: 10 standard visits, from the first prenatal visit to post-dates monitoring. Key visits: 12-week NT scan, 20-week anatomy scan, 28-week glucose screen, 36-week GBS and birth plan review. Each one has what happens, your role, prefilled questions you tick off as they get answered, your own questions, booking date with an evening-before reminder, notes, and a share button.
- **Prep**: 25 purchases and missions sequenced by target week. Car seat purchase at 24, crib order at 26, crib assembly at 30, car seat install and inspection at 34, bags packed by 35. Group by urgency (overdue, do now, coming up, later), timeline, or category. Add your own.
- **Letters**: one prompt per week, text plus an optional photo. Export the whole set as a PDF book ("Letters to Bean") with a cover page.
- **Toolkit**: kick counter (count to 10, with history) and contraction timer (start-to-start intervals, last-hour averages, 5-1-1 check).
- **Widgets**: Home Screen small, medium, and large; a countdown ring; Lock Screen circular, rectangular, and inline. All follow the team color.
- **Reminders**: 9 a.m. on the first day of each new week, 7 p.m. the night before a booked visit.

## Project layout

```
NineMonths/            app target (views, data, services, assets)
NineMonthsWidget/      widget extension
Shared/                compiled into both targets: theme, pregnancy math, week guide, sizes, widget views
Config/                entitlements (App Group)
project.yml            XcodeGen fallback if the project file ever breaks
```

The project uses Xcode 16 synchronized folders. Drop a new `.swift` file into `NineMonths/` and it builds; no project file edits needed.

## Dating conventions

- Gestational age counts from the first day of the last period. Due date = LMP + 280 days.
- IVF: transfer date + 261 days (day-5 embryo) or + 263 days (day-3 embryo).
- Trimesters follow ACOG: T1 through 13w6d, T2 14w0d to 27w6d, T3 from 28w0d.
- Early term 37w0d, full term 39w0d, late term 41w0d, post-term 42w0d.
- "Week 16, Day 4" means 16w4d, the way clinicians write it.

## Content sources

Visit timing and recommendations follow ACOG, CDC, and AAP guidance: NT window 11w0d to 13w6d, glucose screen 24 to 28 weeks, Tdap 27 to 36 weeks, RSV vaccine 32 to 36 weeks in season, GBS swab 36w0d to 37w6d. Baby sizes are the common Hadlock-based averages: crown-to-rump through week 19, crown-to-heel from week 20. The in-app copy tells users to follow their own care team.
