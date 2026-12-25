import XCTest

final class ScreenSnapshotTests: XCTestCase {
    func testScreens() {
        capture("screen-welcome", text: "About three minutes. No account.")
        capture("screen-honesty", text: "Screen Time")
        capture("screen-home-empty", text: "The gate is up.")
        capture("screen-home-events", text: "The room is the same.")
        capture("screen-toll", text: "Waiting at the gate")
        capture("screen-receipt", text: "Toll paid.")
        capture("screen-ledger", text: "15 min · 3 pg")
        capture("screen-rules", text: "Sounds")
        capture("screen-week", text: "Lines kept")
        capture("screen-screentime", text: "Screen Time")
        capture("screen-pick", text: "Choose what sits behind the toll.")
        capture("screen-home-pending", text: "Waiting at the gate")
        capture("screen-spoken", text: "Say why, out loud")
        capture("screen-reading", text: "A trial crossing. Nothing opens yet.")
        capture("store-reading", text: "Lines open when you reach the end.")
    }

    private func capture(_ name: String, text: String) {
        let app = XCUIApplication()
        app.launchArguments = ["-snapshot", name]
        app.launch()
        let screen = app.descendants(matching: .any)[name]
        XCTAssertTrue(screen.waitForExistence(timeout: 25), "\(name) did not appear.")
        let label = app.staticTexts[text]
        XCTAssertTrue(label.waitForExistence(timeout: 10), "\(name) did not show \(text).")
        let shot = XCUIScreen.main.screenshot()
        let attachment = XCTAttachment(screenshot: shot)
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
        app.terminate()
    }
}
