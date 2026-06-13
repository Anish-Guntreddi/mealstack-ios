import XCTest

final class SmokeUITests: XCTestCase {

    override func setUp() {
        continueAfterFailure = false
    }

    private func launchHandlingPermissionAlert() -> XCUIApplication {
        let app = XCUIApplication()
        app.launch()
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        let allow = springboard.alerts.buttons["Allow"]
        if allow.waitForExistence(timeout: 5) {
            allow.tap()
        }
        return app
    }

    func testTabsRenderWithSeededData() {
        let app = launchHandlingPermissionAlert()

        // Recipes tab with seeded recipes.
        XCTAssertTrue(app.navigationBars["Recipes"].waitForExistence(timeout: 10))
        XCTAssertTrue(app.staticTexts["Weeknight Tomato Pasta"].waitForExistence(timeout: 5))

        // Planner shows assigned meals (today's section may be below the fold in
        // the lazy list — scroll until it materializes).
        app.tabBars.buttons["Planner"].tap()
        XCTAssertTrue(app.navigationBars["Planner"].waitForExistence(timeout: 5))
        let oats = app.staticTexts["Overnight Oats"].firstMatch
        var swipes = 0
        while !oats.exists && swipes < 6 {
            app.swipeUp()
            swipes += 1
        }
        XCTAssertTrue(oats.waitForExistence(timeout: 5))

        // Groceries aggregates the planned week. Rows are check-off buttons with
        // combined labels ("Spaghetti, 250 g"), so query buttons by label prefix.
        app.tabBars.buttons["Groceries"].tap()
        XCTAssertTrue(app.navigationBars["Groceries"].waitForExistence(timeout: 5))
        let spaghetti = app.buttons.matching(
            NSPredicate(format: "label BEGINSWITH 'Spaghetti'")
        ).firstMatch
        var grocerySwipes = 0
        while !spaghetti.exists && grocerySwipes < 6 {
            app.swipeUp()
            grocerySwipes += 1
        }
        XCTAssertTrue(spaghetti.waitForExistence(timeout: 5))

        // Pantry lists stock.
        app.tabBars.buttons["Pantry"].tap()
        XCTAssertTrue(app.navigationBars["Pantry"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Olive oil"].firstMatch.waitForExistence(timeout: 5))
    }

    func testRecipeDetailAndCookingMode() {
        let app = launchHandlingPermissionAlert()

        XCTAssertTrue(app.staticTexts["Weeknight Tomato Pasta"].waitForExistence(timeout: 10))
        app.staticTexts["Weeknight Tomato Pasta"].tap()

        // Ingredients and the cooking-mode entry point.
        XCTAssertTrue(app.staticTexts["Spaghetti"].firstMatch.waitForExistence(timeout: 5))
        let start = app.buttons["Start Cooking"]
        XCTAssertTrue(start.waitForExistence(timeout: 5))
        start.tap()

        // Step 1 appears; advance once.
        XCTAssertTrue(app.staticTexts["Step 1 of 5"].waitForExistence(timeout: 5))
        app.buttons["Next Step"].tap()
        XCTAssertTrue(app.staticTexts["Step 2 of 5"].waitForExistence(timeout: 5))
    }
}
