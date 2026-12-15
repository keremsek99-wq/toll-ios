import XCTest

final class PaywallSnapshotTests: XCTestCase {
    func testPaywallSnapshots() {
        capture("paywall-usd-yearly")
        capture("paywall-usd-monthly")
        capture("paywall-try-yearly")
        capture("paywall-try-monthly")
    }

    func testOnboardingSnapshots() {
        for name in ["onboarding-source", "onboarding-hours", "onboarding-number"] {
            let app = XCUIApplication()
            app.launchArguments = ["-snapshot", name]
            app.launch()
            let screen = app.descendants(matching: .any)[name]
            XCTAssertTrue(screen.waitForExistence(timeout: 25), "\(name) did not appear.")
            attach(name)
        }
    }

    private func capture(_ name: String) {
        let app = XCUIApplication()
        app.launchArguments = ["-snapshot", name]
        app.launch()
        let paywall = app.descendants(matching: .any)["paywall-screen"]
        XCTAssertTrue(paywall.waitForExistence(timeout: 25), "The paywall did not appear for \(name).")
        let annual = app.descendants(matching: .any)["paywall-plan-annual"]
        let monthly = app.descendants(matching: .any)["paywall-plan-monthly"]
        let cta = app.buttons["paywall-cta"]
        XCTAssertTrue(annual.waitForExistence(timeout: 5), "Yearly plan missing for \(name).")
        XCTAssertTrue(monthly.waitForExistence(timeout: 5), "Monthly plan missing for \(name).")
        XCTAssertTrue(annual.isHittable, "Yearly plan is covered for \(name).")
        XCTAssertTrue(monthly.isHittable, "Monthly plan is covered for \(name).")
        XCTAssertTrue(cta.waitForExistence(timeout: 5), "Call to action missing for \(name).")
        XCTAssertTrue(cta.isHittable, "Call to action is covered for \(name).")
        attach(name)

        let timeline = app.descendants(matching: .any)["paywall-timeline"]
        if name.hasSuffix("yearly") {
            let start = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.55))
            let end = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.18))
            start.press(forDuration: 0.05, thenDragTo: end)
            XCTAssertTrue(timeline.waitForExistence(timeout: 5), "Yearly trial timeline missing for \(name).")
            attach(name + "-timeline")
        } else {
            XCTAssertFalse(timeline.exists, "Monthly should not show the trial timeline for \(name).")
            XCTAssertFalse(app.staticTexts["Today"].exists, "Monthly should not leave a Today row for \(name).")
        }
    }

    private func attach(_ name: String) {
        let shot = XCUIScreen.main.screenshot()
        let attachment = XCTAttachment(screenshot: shot)
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
