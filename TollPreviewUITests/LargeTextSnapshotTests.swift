import XCTest

/// The same screens at a large accessibility text size, to catch clipped or overlapping text.
final class LargeTextSnapshotTests: XCTestCase {
    func testLargeText() {
        capture("screen-welcome", waitFor: "screen-welcome")
        capture("onboarding-hours", waitFor: "onboarding-hours")
        capture("onboarding-number", waitFor: "onboarding-number")
        capture("screen-toll", waitFor: "screen-toll")
        capture("screen-home-events", waitFor: "screen-home-events")
        capture("screen-reading", waitFor: "screen-reading")
        capture("screen-spoken", waitFor: "screen-spoken")
        capture("screen-week", waitFor: "screen-week")
        capture("screen-rules", waitFor: "screen-rules")
        capture("paywall-usd-yearly", waitFor: "paywall-screen")
    }

    private func capture(_ name: String, waitFor identifier: String) {
        let app = XCUIApplication()
        app.launchArguments = [
            "-snapshot", name,
            "-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityM"
        ]
        app.launch()
        let screen = app.descendants(matching: .any)[identifier]
        XCTAssertTrue(screen.waitForExistence(timeout: 25), "\(name) did not appear at large text.")
        sleep(1)
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = "large-" + name
        attachment.lifetime = .keepAlways
        add(attachment)
        app.terminate()
    }
}
