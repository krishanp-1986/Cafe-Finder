import XCTest

final class DashboardUITests: XCTestCase {
  override func setUpWithError() throws {
    continueAfterFailure = false
  }

  @MainActor
  func testDashboardShowsLoadedCafes() throws {
    let app = launchDashboard()

    XCTAssertTrue(app.navigationBars["Cafes near you"].waitForExistence(timeout: 5))
    XCTAssertTrue(app.staticTexts["Harbour Coffee"].waitForExistence(timeout: 5))
    XCTAssertTrue(app.staticTexts["Bean & Leaf"].exists)
    XCTAssertTrue(app.staticTexts["Cafes"].exists)
    XCTAssertTrue(app.staticTexts["Near your location"].exists)
  }

  @MainActor
  func testSearchFiltersCafeList() throws {
    let app = launchDashboard()

    let searchField = app.textFields["dashboard.searchField"]
    XCTAssertTrue(searchField.waitForExistence(timeout: 5))

    searchField.tap()
    searchField.typeText("Harbour")

    XCTAssertTrue(app.staticTexts["Harbour Coffee"].waitForExistence(timeout: 2))
    XCTAssertFalse(app.staticTexts["Bean & Leaf"].exists)
  }

  @MainActor
  func testEmptySearchShowsPlaceholder() throws {
    let app = launchDashboard()

    let searchField = app.textFields["dashboard.searchField"]
    XCTAssertTrue(searchField.waitForExistence(timeout: 5))

    searchField.tap()
    searchField.typeText("zzzz")

    XCTAssertTrue(
      app.staticTexts["No cafes match your search."].waitForExistence(timeout: 2)
    )
  }

  @MainActor
  private func launchDashboard() -> XCUIApplication {
    let app = XCUIApplication()
    app.launchArguments.append("-UITesting")
    app.launch()
    return app
  }
}
