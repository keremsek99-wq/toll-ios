import XCTest
@testable import TollKit

final class TollKitTests: XCTestCase {
    func testMinimumReadingTime() {
        let seconds = ReadingMath.minimumSeconds(wordCount: 200)
        XCTAssertEqual(seconds, 200.0 / 520.0 * 60.0, accuracy: 0.001)
        XCTAssertEqual(seconds, 23.076923, accuracy: 0.001)
    }

    func testSecondHalfIncludesMiddleLine() {
        XCTAssertEqual(Array(ReadingMath.secondHalf(lineCount: 10)), Array(5..<10))
        XCTAssertEqual(Array(ReadingMath.secondHalf(lineCount: 9)), Array(4..<9))
        XCTAssertEqual(Array(ReadingMath.secondHalf(lineCount: 1)), [0])
        XCTAssertTrue(ReadingMath.secondHalf(lineCount: 0).isEmpty)
    }

    func testReviewWaitsForAWeekAndFiveTurnBacks() {
        let start = Date(timeIntervalSince1970: 1_800_000_000)
        let day: TimeInterval = 24 * 60 * 60
        XCTAssertFalse(ReviewMath.shouldAsk(firstEventAt: nil, now: start, turnedBack: 9, alreadyAsked: false, hasPending: false))
        XCTAssertTrue(ReviewMath.shouldAskAtWeekReport(firstEventAt: start, now: start + 7 * day, weekTurnedBack: 3, askedVersion: "", version: "1.0.0", hasPending: false, emergencyActive: false))
        XCTAssertFalse(ReviewMath.shouldAskAtWeekReport(firstEventAt: start, now: start + 6 * day, weekTurnedBack: 9, askedVersion: "", version: "1.0.0", hasPending: false, emergencyActive: false))
        XCTAssertFalse(ReviewMath.shouldAskAtWeekReport(firstEventAt: start, now: start + 9 * day, weekTurnedBack: 2, askedVersion: "", version: "1.0.0", hasPending: false, emergencyActive: false))
        XCTAssertFalse(ReviewMath.shouldAskAtWeekReport(firstEventAt: start, now: start + 9 * day, weekTurnedBack: 5, askedVersion: "1.0.0", version: "1.0.0", hasPending: false, emergencyActive: false))
        XCTAssertTrue(ReviewMath.shouldAskAtWeekReport(firstEventAt: start, now: start + 9 * day, weekTurnedBack: 5, askedVersion: "1.0.0", version: "1.1.0", hasPending: false, emergencyActive: false))
        XCTAssertFalse(ReviewMath.shouldAskAtWeekReport(firstEventAt: start, now: start + 9 * day, weekTurnedBack: 5, askedVersion: "", version: "1.0.0", hasPending: true, emergencyActive: false))
        XCTAssertFalse(ReviewMath.shouldAskAtWeekReport(firstEventAt: start, now: start + 9 * day, weekTurnedBack: 5, askedVersion: "", version: "1.0.0", hasPending: false, emergencyActive: true))
        XCTAssertFalse(ReviewMath.shouldAsk(firstEventAt: start, now: start + 6 * day, turnedBack: 9, alreadyAsked: false, hasPending: false))
        XCTAssertFalse(ReviewMath.shouldAsk(firstEventAt: start, now: start + 7 * day, turnedBack: 4, alreadyAsked: false, hasPending: false))
        XCTAssertFalse(ReviewMath.shouldAsk(firstEventAt: start, now: start + 7 * day, turnedBack: 5, alreadyAsked: true, hasPending: false))
        XCTAssertFalse(ReviewMath.shouldAsk(firstEventAt: start, now: start + 7 * day, turnedBack: 5, alreadyAsked: false, hasPending: true))
        XCTAssertTrue(ReviewMath.shouldAsk(firstEventAt: start, now: start + 7 * day, turnedBack: 5, alreadyAsked: false, hasPending: false))
    }

    func testPageCompleteNeedsEndAndTime() {
        XCTAssertFalse(ReadingMath.pageIsComplete(endHeld: 0.9, elapsed: 30, required: 23))
        XCTAssertFalse(ReadingMath.pageIsComplete(endHeld: 1, elapsed: 22, required: 23))
        XCTAssertTrue(ReadingMath.pageIsComplete(endHeld: 1, elapsed: 23, required: 23))
    }

    func testPassagesAreInRange() {
        XCTAssertEqual(Passage.library.count, 16)
        XCTAssertEqual(Set(Passage.library.map(\.title)).count, Passage.library.count)
        for passage in Passage.library {
            XCTAssertGreaterThanOrEqual(passage.wordCount, TollConfig.pageWordMinimum, passage.title)
            XCTAssertLessThanOrEqual(passage.wordCount, TollConfig.pageWordMaximum, passage.title)
            XCTAssertFalse(ReadingMath.secondHalf(lineCount: passage.lines.count).isEmpty, passage.title)
        }
    }

    func testPassageSelectionWraps() {
        let pages = Passage.selection(count: 3, dayKey: "2026-12-02")
        XCTAssertEqual(pages.count, 3)
        XCTAssertEqual(Set(pages.map(\.title)).count, 3)
    }

    func testDayKeyResetsAtFour() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        let before = date(2026, 12, 2, 3, 59, calendar: calendar)
        let after = date(2026, 12, 2, 4, 0, calendar: calendar)
        XCTAssertEqual(Ladder.dayKey(for: before, calendar: calendar), "2026-12-01")
        XCTAssertEqual(Ladder.dayKey(for: after, calendar: calendar), "2026-12-02")
    }

    func testLadderResolve() {
        XCTAssertEqual(Ladder.resolve(current: 1, charged: 1, leftEarly: false), 2)
        XCTAssertEqual(Ladder.resolve(current: 1, charged: 1, leftEarly: true), 1)
        XCTAssertEqual(Ladder.resolve(current: 5, charged: 5, leftEarly: true), 3)
        XCTAssertEqual(Ladder.resolve(current: 5, charged: 5, leftEarly: false), 6)
        XCTAssertEqual(Ladder.resolve(current: 6, charged: 5, leftEarly: false), 6)
        XCTAssertEqual(Ladder.resolve(current: 8, charged: 8, leftEarly: false), 8)
        XCTAssertEqual(Ladder.resolve(current: 8, charged: 8, leftEarly: true), 3)
    }

    func testShortPassIsBackdatedToMinimumSchedule() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        let now = date(2026, 12, 2, 23, 58, calendar: calendar)
        let window = ScheduleMath.window(now: now, openMinutes: 5, calendar: calendar)
        XCTAssertGreaterThanOrEqual(window.durationSeconds, TollConfig.minimumScheduleSeconds)
        XCTAssertEqual(window.durationSeconds, TollConfig.minimumScheduleSeconds + TollConfig.scheduleBufferSeconds)
        let expectedEnd = ScheduleMath.clock(from: now.addingTimeInterval(5 * 60), calendar: calendar)
        XCTAssertEqual(window.end, expectedEnd)
    }

    func testLongPassStartsNow() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        let now = date(2026, 12, 2, 10, 0, calendar: calendar)
        let window = ScheduleMath.window(now: now, openMinutes: 15, calendar: calendar)
        XCTAssertEqual(window.start, ScheduleMath.clock(from: now, calendar: calendar))
        XCTAssertGreaterThanOrEqual(window.durationSeconds, 15 * 60)
    }

    func testIntentionParsesReasonAndTime() {
        let reply = IntentionParser.parse("ten minutes to reply to a message")
        XCTAssertEqual(reply?.minutes, 10)
        XCTAssertEqual(reply?.purpose, "reply to a message")

        let train = IntentionParser.parse("check the train for five minutes")
        XCTAssertEqual(train?.minutes, 5)
        XCTAssertEqual(train?.purpose, "check the train")

        let digits = IntentionParser.parse("15 minutes to look up a recipe")
        XCTAssertEqual(digits?.minutes, 15)
        XCTAssertEqual(digits?.purpose, "look up a recipe")

        let half = IntentionParser.parse("half an hour to find the station")
        XCTAssertEqual(half?.minutes, 30)

        let seconds = IntentionParser.parse("ninety seconds to check the door")
        XCTAssertNotNil(seconds)
        XCTAssertEqual(seconds?.purpose, "check the door")
    }

    func testIntentionRejectsIncompleteSpeech() {
        XCTAssertNil(IntentionParser.parse("I want to check the map"))
        XCTAssertNil(IntentionParser.parse("five minutes"))
        XCTAssertNil(IntentionParser.parse("hello five minutes"))
        XCTAssertNil(IntentionParser.parse(""))
    }

    func testSaveBadgeHidesUnderTwentyPercent() {
        XCTAssertEqual(PaywallMath.savePercent(annual: Decimal(string: "39.99")!, monthly: Decimal(string: "6.99")!), 52)
        XCTAssertEqual(PaywallMath.savePercent(annual: Decimal(string: "1999.99")!, monthly: Decimal(string: "399.99")!), 58)
        XCTAssertNil(PaywallMath.savePercent(annual: Decimal(string: "30")!, monthly: Decimal(string: "2.99")!))
        XCTAssertNil(PaywallMath.savePercent(annual: 10, monthly: 0))
        XCTAssertEqual(PaywallMath.savePercent(annual: Decimal(string: "39.99")!, short: Decimal(string: "4.99")!, periodsPerYear: 52), 84)
        XCTAssertNil(PaywallMath.savePercent(annual: 230, short: Decimal(string: "4.99")!, periodsPerYear: 52))
        XCTAssertNil(PaywallMath.savePercent(annual: 10, short: 1, periodsPerYear: 0))
        XCTAssertEqual(TollConfig.subscriptionProductIDs.count, 3)
    }

    func testShieldCopy() {
        XCTAssertEqual(Copy.shieldTitle(name: "Maps"), "Maps is behind a toll.")
        XCTAssertEqual(Copy.shieldSubtitle(pages: 3), "3 pages or one spoken reason. Paid in Toll.")
        XCTAssertEqual(Copy.shieldSubtitle(pages: 1), "1 page or one spoken reason. Paid in Toll.")
        XCTAssertEqual(Copy.bannerSubtitle, "Tap it to open Toll. If no banner came, open Toll from your Home Screen.")
        XCTAssertEqual(TollConfig.handoffMode, .direct)
        XCTAssertEqual(TollConfig.annualProductID, "com.keremsekerci.toll.annual")
        XCTAssertEqual(TollConfig.appGroupIdentifier, "group.com.keremsekerci.toll")
        XCTAssertEqual(TollConfig.spokenPassMinutes, 5)
        XCTAssertEqual(TollConfig.readingPassMinutes, 15)
        XCTAssertEqual(TollConfig.spokenMinimumSeconds, 20)
    }

    func testUserFacingCopyAvoidsBannedWords() {
        let samples = [
            Copy.welcomeBody, Copy.honestyLead, Copy.screenTimeBody, Copy.staysBody,
            Copy.screenTimeOffNote, Copy.paywallGets, Copy.earlyExitRule, Copy.spokenLead,
            Copy.emergencyBody, Copy.emergencySeal, Copy.privacyBody, Copy.termsBody(price: "$39.99"),
            Copy.notificationsOffSubtitle, Copy.priceIsAttention, Copy.sayItAgain
        ]
        for sample in samples {
            assertClean(sample)
        }
    }

    private func assertClean(_ text: String, file: StaticString = #filePath, line: UInt = #line) {
        let lowered = text.lowercased()
        let banned = ["unbypassable", "can't be turned off", "no way out", "parental", "bulletproof"]
        for word in banned {
            XCTAssertFalse(lowered.contains(word), "Found \(word)", file: file, line: line)
        }
        XCTAssertNil(lowered.range(of: #"\bchild\b"#, options: .regularExpression), file: file, line: line)
    }

    private func date(_ year: Int, _ month: Int, _ day: Int, _ hour: Int, _ minute: Int, calendar: Calendar) -> Date {
        var parts = DateComponents()
        parts.calendar = calendar
        parts.timeZone = calendar.timeZone
        parts.year = year
        parts.month = month
        parts.day = day
        parts.hour = hour
        parts.minute = minute
        parts.second = 0
        return parts.date!
    }

    func testDaysPerYearUsesFullDays() {
        XCTAssertEqual(OnboardingMath.daysPerYear(hoursPerDay: 1), 15)
        XCTAssertEqual(OnboardingMath.daysPerYear(hoursPerDay: 3), 46)
        XCTAssertEqual(OnboardingMath.daysPerYear(hoursPerDay: 5), 76)
        XCTAssertEqual(OnboardingMath.daysPerYear(hoursPerDay: 7), 106)
        XCTAssertEqual(OnboardingMath.daysPerYear(hoursPerDay: 0), 0)
    }

    func testScrollBandsUseLowEnd() {
        XCTAssertEqual(ScrollBand.allCases.map(\.hoursPerDay), [1, 3, 5, 7])
        XCTAssertEqual(OnboardingMath.yearFraction(hoursPerDay: 6), 0.25, accuracy: 0.0001)
        XCTAssertEqual(OnboardingMath.yearFraction(hoursPerDay: 30), 1)
    }

    func testHoursMapToBands() {
        XCTAssertEqual((1...8).map { ScrollBand.containing(hours: $0) },
                       [.oneToTwo, .oneToTwo, .threeToFour, .threeToFour, .fiveToSix, .fiveToSix, .sevenPlus, .sevenPlus])
        XCTAssertEqual(Copy.hoursValue(1), "1 hour")
        XCTAssertEqual(Copy.hoursValue(8), "8+ hours")
        XCTAssertEqual(OnboardingMath.daysPerYear(hoursPerDay: 6), 91)
    }

    func testMeasuredFigure() {
        // 5 h 40 min a day over 7 days
        let total = Double(7 * (5 * 3600 + 40 * 60))
        XCTAssertEqual(OnboardingMath.minutesPerDay(totalSeconds: total, daysWithUse: 7), 340)
        XCTAssertEqual(OnboardingMath.daysPerYear(totalSeconds: total, daysWithUse: 7), 86)
        XCTAssertEqual(OnboardingMath.daysPerYear(totalSeconds: 0, daysWithUse: 0), 0)
        XCTAssertEqual(Copy.realPerDay(minutes: 340), "5 h 40 min a day")
        XCTAssertEqual(Copy.realPerDay(minutes: 120), "2 h a day")
        XCTAssertEqual(Copy.realPerDay(minutes: 45), "45 min a day")
    }

    func testOnboardingAnswersHaveLabels() {
        XCTAssertEqual(HeardFrom.allCases.count, 6)
        XCTAssertFalse(HeardFrom.allCases.contains { $0.label.isEmpty })
        XCTAssertEqual(Copy.numberDays(1), "1 day")
        XCTAssertEqual(Copy.paywallTitlePersonal(days: 76), "76 days a year. Spend them on purpose.")
    }

    func testClerkMoodFollowsTheToll() {
        XCTAssertEqual((1...8).map { ClerkMood.atGate(pages: $0) }, [.fresh, .fresh, .bored, .bored, .sigh, .sigh, .frazzled, .gone])
        XCTAssertEqual(ClerkMood.atHome(pages: 1), .dozing)
        XCTAssertEqual(ClerkMood.atHome(pages: 5), .sigh)
        XCTAssertEqual(ClerkMood.fresh.assetName, "clerk-fresh")
    }
}
