import XCTest

final class ScreenshotTour: XCTestCase {

    override func setUp() {
        continueAfterFailure = false
    }

    private func snap(_ name: String, _ app: XCUIApplication) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    func testTour() {
        let app = XCUIApplication()
        app.launch()

        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        let allow = springboard.alerts.buttons["Allow"]
        if allow.waitForExistence(timeout: 5) { allow.tap() }

        XCTAssertTrue(app.navigationBars["Recipes"].waitForExistence(timeout: 10))
        snap("01-recipes", app)

        app.staticTexts["Weeknight Tomato Pasta"].tap()
        XCTAssertTrue(app.buttons["Start Cooking"].waitForExistence(timeout: 5))
        snap("02-recipe-detail", app)

        app.buttons["Start Cooking"].tap()
        XCTAssertTrue(app.staticTexts["Step 1 of 5"].waitForExistence(timeout: 5))
        snap("03-cooking-mode", app)
        app.buttons["Close Cooking Mode"].tap()

        app.tabBars.buttons["Groceries"].tap()
        XCTAssertTrue(app.navigationBars["Groceries"].waitForExistence(timeout: 5))
        snap("04-groceries", app)
    }
}
