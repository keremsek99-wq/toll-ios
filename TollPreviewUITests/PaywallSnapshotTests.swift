import XCTest

final class PaywallSnapshotTests: XCTestCase {
    func testPaywallSnapshots() {
        capture("paywall-usd-yearly")
        capture("paywall-usd-monthly")
        capture("paywall-try-yearly")
        capture("paywall-try-monthly")
    }

    private func capture(_ name: String) {
        let app = XCUIApplication()
        app.launchArguments = ["-snapshot", name]
        app.launch()
        let paywall = app.descendants(matching: .any)["paywall-screen"]
        XCTAssertTrue(paywall.waitForExistence(timeout: 25), "The paywall did not appear for \(name).")
        let shot = XCUIScreen.main.screenshot()
        let attachment = XCTAttachment(screenshot: shot)
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
