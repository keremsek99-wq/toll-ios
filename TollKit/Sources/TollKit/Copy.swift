import Foundation

public enum Copy {
    public static let appName = "Toll"

    public static func shieldTitle(name: String) -> String {
        "\(name) is behind the booth."
    }

    public static func shieldSubtitle(pages: Int) -> String {
        let pagesText = pages == 1 ? "1 page" : "\(pages) pages"
        return "It costs \(pagesText), or one sentence out loud."
    }

    public static let payInToll = "Pay the toll"
    public static let turnBack = "Turn back"
    public static let close = "Close"
    public static let bannerTitle = "Check the banner above."
    public static let bannerSubtitle = "Tap it to open Toll. If no banner came, open Toll from your Home Screen."
    public static let sendItAgain = "Send it again"
    public static let notificationsOffSubtitle = "Open Toll from your Home Screen to pay. Notifications are off, so this button can only close."
    public static let notificationTitle = "Toll"
    public static let notificationTap = "Tap to pay in Toll."

    public static func notificationSubtitle(name: String, pages: Int) -> String {
        let pagesText = pages == 1 ? "1 page" : "\(pages) pages"
        return "\(name): \(pagesText), or one sentence"
    }

    public static let welcomeTitle = "Toll"
    public static let welcomeBody = "Pay to scroll."
    public static let welcomeStepPick = "Pick the apps that eat your day."
    public static let welcomeStepPay = "To open one, read a page or say why."
    public static let welcomeStepRise = "Keep opening it and the toll goes up."
    public static func hoursValue(_ hours: Int) -> String {
        if hours >= 8 { return "8+ hours" }
        return hours == 1 ? "1 hour" : "\(hours) hours"
    }
    public static let hoursDayCaption = "of a 24-hour day"
    public static let hoursSliderLabel = "Hours a day"
    public static let welcomeFoot = "About three minutes. No account."
    public static let continueTitle = "Continue"

    public static let honestyTitle = "One permission to start."
    public static let honestyLead = "Two more, only if you ask for them."
    public static let screenTimeTitle = "Screen Time"
    public static let screenTimeBody = "Needed. Puts a shield on the apps you choose. Toll cannot read messages or see what you watch."
    public static let notificationsTitle = "Notifications"
    public static let notificationsBody = "Optional, asked later. Opens Toll from the gate and sends one trial reminder."
    public static let microphoneTitle = "Microphone"
    public static let microphoneBody = "Only for the spoken toll. Transcribed on this iPhone. Audio is not stored."
    public static let staysTitle = "What stays here"
    public static let staysBody = "Your ledger and your words stay on this iPhone. No account."
    public static let screenTimeOffNote = "Turning Screen Time off lowers the gate. The ledger notes it."
    public static let askNow = "Ask me now"
    public static let notNow = "Not now"

    public static let pickTitle = "Choose what sits behind the toll."
    public static let pickBody = "Apps, categories, and sites. You can change this later."
    public static let useThisGate = "Use this gate"
    public static let pickEmpty = "Choose at least one app or site."

    public static let paywallKicker = "Gate not up yet"
    public static let paywallTitle = "Scroll on purpose."
    public static let paywallSubtitle = "Put a toll in front of the apps you pick. Cross by reading a page or saying why."
    public static let paywallGets = "Every app you chose, both tolls, and the lines you keep. Nothing is charged today."
    public static let paywallToday = "Today"
    public static let paywallTodayBody = "The gate goes up. Both tolls are open."
    public static let paywallRemind = "In five days"
    public static let paywallRemindBody = "Toll can remind you that the trial ends in two days, if notifications are allowed. If they are off, the date is in Settings › Subscriptions."
    public static let paywallCharge = "In seven days"
    public static func paywallChargeBody(price: String) -> String {
        "\(price) a year is charged, unless you cancelled."
    }
    public static func yearlyPrice(price: String) -> String { "\(price) a year" }
    public static let startTrial = "Start 7 days free"
    public static func subscribe(price: String) -> String { "Subscribe for \(price) a year" }
    public static func trialTerms(price: String) -> String {
        "7 days free, then \(price) a year. Renews yearly until you cancel in Settings."
    }
    public static let yearlyWord = "Yearly"
    public static func perMonth(_ monthly: String) -> String { "\(monthly) a month" }
    public static let included = "Included"
    public static let featureTollsTitle = "Both tolls"
    public static let featureTollsBody = "Read a page or say why, whichever fits."
    public static let featureLedgerTitle = "The ledger"
    public static let featureLedgerBody = "Crossings and turn-backs stay on this iPhone."
    public static let featureAppsTitle = "Every app you chose"
    public static let featureAppsBody = "One gate across all of them."
    public static let howFreeWeek = "How your free week works"
    public static let gateBuilt = "Gate built"
    public static let gateBuiltBody = "You picked the apps and set the tolls."
    public static let todayNoCharge = "The gate goes up. Both tolls are open. No payment due today."
    public static let remindBody = "We remind you the trial ends in two days."
    public static func trialEndsNotice(on date: String) -> String {
        "Your trial ends on \(date). Cancel any time in Settings."
    }
    public static func chargeOn(price: String) -> String {
        "\(price) is charged for a year, unless you cancel before."
    }
    public static let noPaymentToday = "No payment due today"
    public static let annualCadence = "1 year · renews yearly"
    public static let monthlyCadence = "1 month · renews monthly"
    public static let weeklyCadence = "1 week · renews weekly"
    public static let perYearCaption = "a year"
    public static let perMonthCaption = "a month"
    public static let perWeekCaption = "a week"
    public static func trialThen(price: String) -> String { "7 days free, then \(price) a year" }
    public static let billedToday = "Billed today. No free trial."
    public static func saveBadge(_ percent: Int) -> String { "SAVE \(percent)%" }
    public static func subscribeMonth(price: String) -> String { "Subscribe for \(price) a month" }
    public static func subscribeWeek(price: String) -> String { "Subscribe for \(price) a week" }
    public static func legalTrial(price: String) -> String {
        "7 days free, then \(price) a year. Renews every year until you cancel. Cancel at least 24 hours before the trial ends to avoid the charge. Manage in Settings › your name › Subscriptions."
    }
    public static func legalMonth(price: String) -> String {
        "\(price) a month, charged today. Renews every month until you cancel. Cancel at least 24 hours before the renewal date. Manage in Settings › your name › Subscriptions."
    }
    public static func legalWeek(price: String) -> String {
        "\(price) a week, charged today. Renews every week until you cancel. Cancel at least 24 hours before the renewal date. Manage in Settings › your name › Subscriptions."
    }
    public static func legalYear(price: String) -> String {
        "\(price) a year, charged today. Renews every year until you cancel. Cancel at least 24 hours before the renewal date. Manage in Settings › your name › Subscriptions."
    }
    public static let couldntLoadPrices = "Couldn't load prices. Try again."
    public static let tryAgain = "Try again"
    public static let restored = "Restored."
    public static let nothingToRestore = "Nothing to restore."
    public static let askNext = "iOS asks next. Choose Continue, then confirm."
    public static let earlier = "Earlier"
    public static let statTurnedBack = "Turned back"
    public static let statCrossings = "Crossings"
    public static let statMinutes = "Minutes"
    public static let statMinutesBought = "Min bought"
    public static let keptToday = "Kept today"
    public static let receiptNextToll = "Next reading toll"
    public static let homeNextToll = "Next toll"

    public static func dayStripLabel(paid: Int, turnedBack: Int) -> String {
        "Today: \(paid) paid, \(turnedBack) turned back."
    }
    public static let restore = "Restore"
    public static let terms = "Terms"
    public static let privacy = "Privacy"
    public static let productMissing = "The yearly subscription is not on the App Store yet, so the gate cannot go up from this build."

    public static let homeGateUp = "The gate is up."
    public static let homeGateBuilt = "Gate built, not up."
    public static let homeGateBuiltBody = "The apps you chose are not behind a toll yet."
    public static let homeNeedScreenTime = "Toll needs Screen Time before the gate can go up."
    public static let homeNeedPick = "Choose the apps that sit behind the toll."
    public static func nextReading(pages: Int) -> String {
        pages == 1 ? "Next reading toll: 1 page." : "Next reading toll: \(pages) pages."
    }
    public static let spokenBlurb = "A spoken reason opens the gate for 5 minutes."
    public static let ledger = "Ledger"
    public static let rules = "Rules"
    public static let openUntilPrefix = "Open until"

    public static let waitingKicker = "Waiting at the gate"
    public static let cameTheLongWay = "You came the long way."
    public static func tollIs(pages: Int) -> String {
        let pagesText = pages == 1 ? "1 page" : "\(pages) pages"
        return "\(pagesText) or one sentence."
    }
    public static func readPages(pages: Int) -> String {
        pages == 1 ? "Read 1 page" : "Read \(pages) pages"
    }
    public static func readDetail(words: Int) -> String {
        "about \(words) words · buys 15 min"
    }
    public static let sayWhy = "Say why, out loud"
    public static let sayDetail = "at least 20 seconds · buys 5 min, no more"
    public static let earlyExitRule = "Use 8 minutes or less of your 15 and the next toll drops back to 3 pages."

    public static func pageHeading(index: Int, total: Int, words: Int) -> String {
        "PAGE \(index) OF \(total) · \(words) WORDS"
    }
    public static let linesClosed = "Lines open when you reach the end."
    public static let noClock = "Read at your pace; there is no clock to beat."
    public static let barCaption = "The bar fills while Toll is open and in front of you."
    public static let linesOpen = "Tap a line worth keeping, from the second half."
    public static let oneLine = "One kept line per page. No quiz."
    public static let priceIsAttention = "The price is attention."
    public static let keepLine = "Keep this line"
    public static let payTheToll = "Pay the toll"

    public static let spokenTitle = "Say why, out loud"
    public static let spokenAsk = "What for, and for how long?"
    public static let spokenLead = "Say what you are opening it for, and how long you mean to stay. The gate opens for 5 minutes either way."
    public static let spokenEnglish = "English is what Toll can read back: a reason, and a time."
    public static let startSpeaking = "Start speaking"
    public static let stopSpeaking = "Stop"
    public static let silenceNote = "Silence does not fill the bar."
    public static let sayItAgain = "Say it again."
    public static let aLittleLonger = "A little longer. Silence does not count."
    public static let heardHere = "Heard on this iPhone"
    public static let openFive = "Open for 5 minutes"
    public static let modelSaving = "Saving the speech model on this iPhone. This needs a network once. After that it works without one."
    public static let modelMissing = "The speech model is not on this iPhone yet. Connect once so it can be saved here. Reading still works."
    public static let micDenied = "Toll needs the microphone for a spoken reason. You can allow it in Settings. Reading still works."
    public static let speechUnavailable = "Spoken reasons are not available on this iPhone. Reading still works."

    public static func gateOpen(minutes: Int) -> String {
        minutes == 1 ? "The gate is open for 1 minute." : "The gate is open for \(minutes) minutes."
    }
    public static let gateCloses = "It closes again on its own."
    public static let tollPaid = "Toll paid."
    public static let receiptOpenFor = "Open for"
    public static let receiptPaid = "Paid"
    public static let receiptCloses = "Closes at"
    public static let receiptKept = "Line kept"
    public static let receiptSaid = "You said"
    public static let oneSentence = "one sentence"

    public static func minutesShort(_ minutes: Int) -> String {
        "\(minutes) min"
    }

    public static func pagesShort(_ pages: Int) -> String {
        pages == 1 ? "1 page" : "\(pages) pages"
    }

    public static func ladderLabel(current: Int, maximum: Int) -> String {
        "The next reading toll is \(pagesShort(current)). The ladder goes up to \(maximum)."
    }
    public static let goTo = "Go to"
    public static let fromHome = "from your Home Screen."
    public static let goToIt = "Go to it from your Home Screen."

    public static let ledgerTitle = "Ledger"
    public static let thisWeek = "This week"
    public static let today = "Today"
    public static let notes = "Notes"
    public static let accessUnknown = "Access was off for an unknown time before it was noticed. iOS does not tell Toll when it happens."
    public static let emptyLedger = "Nothing written yet. Crossings and turn-backs land here."
    public static func weekCounts(turnedBack: Int, crossings: Int, minutes: Int) -> String {
        "\(turnedBack) turned back · \(crossings) crossings · \(minutes) min bought"
    }

    public static let settingsTitle = "Rules"
    public static let screenTimeRow = "Screen Time"
    public static let screenTimeOn = "Allowed"
    public static let screenTimeOff = "Off for Toll"
    public static let allowInSettings = "Allow in Settings"
    public static let changeGate = "Change the gate"
    public static let loosenExplain = "Removing an app waits 24 hours. Adding one is instant."
    public static let cancelRemoval = "Cancel removal"
    public static let emergencyTitle = "Open the gate for one hour"
    public static let emergencyBody = "Lowers every shield for one hour. Once every 7 days. The ledger records it."
    public static let emergencySeal = "The seal is your promise, not a cage."
    public static let emergencyButton = "Open for 1 hour"
    public static let emergencyCooling = "Used recently. Available again in 7 days."
    public static let soundsTitle = "Sounds"
    public static let soundsBody = "Silent mode mutes them."
    public static let countsTitle = "Anonymous counts"
    public static let countsBody = "Kept on this iPhone. Never sent."
    public static let diagnostics = "Diagnostics"
    public static let diagnosticsBody = "A log file in the shared store. The shield screen itself does not write it. The app and the gate's timers do."
    public static let manageSubscription = "Manage subscription"
    public static let erase = "Erase everything on this iPhone"
    public static let eraseBody = "This removes the ledger, the gate, and kept lines from this iPhone. Your subscription is managed by Apple."
    public static let eraseConfirm = "Erase"
    public static let done = "Done"

    public static let termsTitle = "Terms"
    public static func termsBody(price: String) -> String {
        """
        Toll Yearly is an auto-renewing subscription. It is \(price) a year after a 7-day free trial, unless you cancel.

        Cancel any time in Settings › your name › Subscriptions. Payment is charged to your Apple ID. The subscription continues until you cancel at least a day before the period ends.

        During a trial or an active year, the gate can stay up and both tolls work. When the subscription ends, the gate comes down the next time you open Toll. The ledger stays readable.

        There is no account. Erase everything on this iPhone removes what Toll stored on the device. It does not cancel the subscription.
        """
    }

    public static let privacyTitle = "Privacy"
    public static let privacyBody = """
    Screen Time is required to shield the apps you choose and to count minutes in them. Notifications are optional. The microphone is used only when you start a spoken toll.

    Toll cannot read your messages or see what you watch. iOS gives Toll sealed tokens. Names on the shield come from the system when it has them.

    The ledger, kept lines, and spoken reasons stay on this iPhone. Audio is not stored. There is no account and no server for that material.

    Purchases go through Apple. A few step counts can stay on this iPhone so the app can show them. They are never sent, and you can turn them off in Rules.

    Turning Screen Time off in Settings lowers the gate. Toll notices the next time you open it, and writes that in the ledger. Toll does not know the moment you switched it off.
    """

    public static let timerFailed = "The gate could not start its timer. Nothing was changed."
    public static let subscriptionWaiting = "The purchase is waiting for approval."
    public static let purchaseUnverified = "The purchase could not be verified."
    public static let restoreEmpty = "No active subscription was found for this Apple ID."
    public static let trialReminder = "The trial ends in two days. The yearly plan is charged unless you cancel in Settings."

    // Onboarding questions. Answers stay on this iPhone.
    public static let skip = "Skip"
    public static let sourceTitle = "Where did you hear about Toll?"
    public static let sourceBody = "One tap. The answer stays on this iPhone."
    public static let hoursTitle = "How much of your day goes to scrolling?"
    public static let hoursBody = "Your own guess is fine. It stays on this iPhone."
    public static func numberKicker(hours: Int) -> String { "At \(hours) hours a day" }
    public static func numberDays(_ days: Int) -> String { days == 1 ? "1 day" : "\(days) days" }
    public static let numberLine = "a year, awake, on a feed."
    public static let numberDaysLine = "days a year, awake, on a feed."
    public static let numberDotsNote = "One dot is one day of the year."
    public static func homePagesToCross(_ pages: Int) -> String { pages == 1 ? "page to cross." : "pages to cross." }
    public static let welcomeWords = ["Pay", "to", "scroll."]
    public static let stepOneOfTwo = "1 of 2"
    public static let stepTwoOfTwo = "2 of 2"
    public static func hoursUnit(_ hours: Int) -> String { hours == 1 ? "hour a day." : "hours a day." }
    public static func hoursDigits(_ hours: Int) -> String { hours >= 8 ? "8+" : "\(hours)" }
    public static let honestyBig = "permission\nto start."
    public static let honestyNeeded = "Needed"
    public static let honestyLater = "Later, only if you use them"
    public static let honestyStays = "Your ledger and your words stay on this iPhone. Audio is not stored. No account."
    public static func minutesWord(_ minutes: Int) -> String { minutes == 1 ? "minute." : "minutes." }
    public static let ledgerBig = "turned\nback."
    public static func crossingsCount(_ count: Int) -> String { count == 1 ? "1 crossing" : "\(count) crossings" }
    public static func minutesCount(_ minutes: Int) -> String { minutes == 1 ? "1 minute" : "\(minutes) minutes" }
    public static func readingOf(total: Int) -> String { total == 1 ? "of 1 page" : "of \(total) pages" }
    public static func wordsCount(_ words: Int) -> String { "\(words) words" }
    public static func spokenOf(seconds: Int) -> String { "of 0:\(seconds < 10 ? "0" : "")\(seconds)." }
    public static func clock(seconds: Int) -> String { "\(seconds / 60):\(seconds % 60 < 10 ? "0" : "")\(seconds % 60)" }
    public static let paywallDaysLine = "days a year.\nSpend them on purpose."
    public static let paywallFreeBig = "7"
    public static let paywallFreeLine = "days free.\nThen scroll on purpose."
    public static func orMonthly(price: String) -> String { "Or pay monthly, \(price)" }
    public static func monthlyChosen(price: String) -> String { "Monthly, \(price). No free week." }
    public static let backToYearly = "Back to the free week"
    public static let timelineToday = "Today"
    public static let timelineReminder = "Reminder"
    public static let timelineCharge = "First charge"
    public static let weekOpen = "Your week"
    public static let weekBig = "times you\nturned back."
    public static let weekDays = "Days with a turn-back"
    public static let weekCrossings = "Crossings"
    public static let weekMinutes = "Minutes bought"
    public static let weekKept = "Lines kept"
    public static let weekEmpty = "Nothing this week yet. The gate counts from Monday."
    public static func weekDaysOf(_ days: Int) -> String { "\(days) of 7" }
    public static let rateToll = "Rate Toll"
    public static let rateTollBody = "Opens the App Store review page."
    public static let rulesGateTile = "The gate"
    public static let rulesMore = "Account and data"
    public static let readingPickLine = "Pick a line to keep"
    // Booth Night
    public static let holdToLift = "Hold to lift the barrier."
    public static let holdHint = "Hold a card to lift the barrier"
    public static let gateTitle = "Pick how you pay."
    public static func gateCrossingLine(_ number: Int) -> String { "This is crossing \(number) today." }
    public static let ledToll = "TOLL"
    public static func ledPages(_ pages: Int) -> String { pages == 1 ? "1 PAGE" : "\(pages) PAGES" }
    public static let ledCrossing = "CROSSING"
    public static func ledNumber(_ number: Int) -> String { "NO. \(number)" }
    public static let laneRead = "Read"
    public static func laneReadDetail(_ pages: Int) -> String { pages == 1 ? "1 short page" : "\(pages) short pages" }
    public static let laneSay = "Say why"
    public static let laneSayDetail = "1 sentence, out loud"
    public static func laneMinutes(_ minutes: Int) -> String { "\(minutes) min" }
    public static let uTurn = "U-turn"
    public static let uTurnFree = "free"
    public static func clerkLabel(_ mood: ClerkMood) -> String {
        switch mood {
        case .dozing: return "The raccoon clerk is asleep in the booth."
        case .fresh: return "The raccoon clerk is at the booth window."
        case .bored: return "The raccoon clerk looks bored."
        case .sigh: return "The raccoon clerk sighs."
        case .frazzled: return "The raccoon clerk looks frazzled."
        case .gone: return "The booth is empty."
        case .calm: return "The raccoon clerk looks pleased."
        }
    }
    public static func clerkSays(_ mood: ClerkMood) -> String {
        switch mood {
        case .dozing, .calm: return "Evening."
        case .fresh: return "Booth's open."
        case .bored: return "This one again?"
        case .sigh: return "We keep meeting."
        case .frazzled: return "At this hour?"
        case .gone: return "Out to lunch."
        }
    }
    public static func ledPageOf(_ index: Int, _ total: Int) -> String { "PAGE \(index) OF \(total)" }
    public static func ledWords(_ words: Int) -> String { "\(words) WORDS" }
    public static let armRises = "The arm rises as you read."
    public static let nextPage = "Next page"
    public static let boothLog = "BOOTH LOG"
    public static func minutesSold(_ minutes: Int) -> String { "\(minutes) MIN SOLD" }
    public static let ledUTurns = "U-TURNS"
    public static let ledToday = "TODAY"
    public static let quietShift = "Quiet shift."
    public static let busyShift = "Busy shift."
    public static func lastCrossing(_ time: String) -> String { "Last crossing at \(time)." }
    public static let noCrossingsYet = "Nobody has crossed today."
    public static let thisWeekCaps = "THIS WEEK"
    public static func nightsWithUTurn(_ count: Int) -> String { "\(count) OF 7 DAYS" }
    public static let chipUTurn = "U-turn"
    public static func chipBought(_ minutes: Int, pages: Int?) -> String {
        if let pages { return "\(minutes) min \u{00B7} \(pages) pg" }
        return "\(minutes) min \u{00B7} said"
    }
    public static let receiptBooth = "BOOTH 04 \u{00B7} ROCCO"
    public static let receiptBought = "Bought"
    public static let stayHere = "Stay here"
    public static let anApp = "An app"
    public static let gateRead = "Read"
    public static let gateSay = "Say why"
    public static func gateReadLine(pages: Int) -> String { "\(pagesShort(pages)) \u{00B7} buys 15 min" }
    public static let gateSayLine = "one sentence \u{00B7} buys 5 min"
    public static let gateTapHalf = "Tap a half"
    public static let numberNote = "A day here is 24 hours."
    public static func numberBarLabel(days: Int) -> String { "\(days) of 365 days" }
    public static let numberCTA = "Try one crossing"
    public static let skipDemo = "Skip this"
    public static let demoKicker = "A trial crossing. Nothing opens yet."
    public static func paywallTitlePersonal(days: Int) -> String { "\(days) days a year. Spend them on purpose." }
}
