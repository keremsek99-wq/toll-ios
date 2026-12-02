import XCTest

final class PaywallSnapshotTests: XCTestCase {
    func testPaywallSnapshots() {
        capture("paywall-try")
        capture("paywall-usd")
    }

    private func capture(_ name: String) {
        let app = XCUIApplication()
        app.launchArguments = ["-snapshot", name]
        app.launch()
        let paywall = app.descendants(matching: .any)["paywall-screen"]
        XCTAssertTrue(paywall.waitForExistence(timeout: 25), "The paywall did not appear for \(name).")
        attach(app, "\(name)-top")
        app.swipeUp()
        attach(app, "\(name)-scrolled")
    }

    private func attach(_ app: XCUIApplication, _ name: String) {
        let shot = XCUIScreen.main.screenshot()
        let attachment = XCTAttachment(screenshot: shot)
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
