import XCTest

/// End-to-end smoke tests for the MVP flows against the real bundled content.
final class CataARFlowsUITests: XCTestCase {
  private var app: XCUIApplication!

  @MainActor
  override func setUp() async throws {
    continueAfterFailure = false
    app = XCUIApplication()
    app.launch()
  }

  @MainActor
  func testGrapeDetailCrossLinksToRegion() {
    app.buttons["Malbec, Tinto"].tap()
    XCTAssertTrue(app.navigationBars["Malbec"].waitForExistence(timeout: 5))

    let lujan = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Luján de Cuyo,'"))
      .firstMatch
    scrollUntilHittable(lujan)
    lujan.tap()

    XCTAssertTrue(app.navigationBars["Luján de Cuyo"].waitForExistence(timeout: 5))
    XCTAssertTrue(app.tabBars.buttons["Zonas"].isSelected)
  }

  @MainActor
  func testRegionDetailCrossLinksToGrape() {
    app.tabBars.buttons["Zonas"].tap()
    app.buttons["Luján de Cuyo, Departamento"].tap()
    XCTAssertTrue(app.navigationBars["Luján de Cuyo"].waitForExistence(timeout: 5))
    XCTAssertTrue(app.buttons["Pertenece a Mendoza"].exists)

    let malbec = app.buttons["Malbec"]
    scrollUntilHittable(malbec)
    malbec.tap()

    XCTAssertTrue(app.navigationBars["Malbec"].waitForExistence(timeout: 5))
    XCTAssertTrue(app.tabBars.buttons["Cepas"].isSelected)
  }

  @MainActor
  func testSearchFindsGrapeByAliasIgnoringDiacritics() {
    app.tabBars.buttons["Buscar"].tap()
    let field = app.searchFields.firstMatch
    XCTAssertTrue(field.waitForExistence(timeout: 5))
    field.tap()
    field.typeText("cot")

    let result = app.buttons["Malbec, También conocida como Côt"]
    XCTAssertTrue(result.waitForExistence(timeout: 5))
    result.tap()

    XCTAssertTrue(app.navigationBars["Malbec"].waitForExistence(timeout: 5))
  }

  @MainActor
  func testSearchFindsGrapesByAroma() {
    app.tabBars.buttons["Buscar"].tap()
    let field = app.searchFields.firstMatch
    XCTAssertTrue(field.waitForExistence(timeout: 5))
    field.tap()
    field.typeText("violeta")

    let malbec = app.buttons["Malbec, Aroma primario: Violeta"]
    XCTAssertTrue(malbec.waitForExistence(timeout: 5))
    malbec.tap()
    XCTAssertTrue(app.navigationBars["Malbec"].waitForExistence(timeout: 5))
  }

  @MainActor
  func testRegionsListIsHierarchical() {
    app.tabBars.buttons["Zonas"].tap()
    let argentina = app.buttons["Argentina, País"]
    let mendoza = app.buttons["Mendoza, Provincia"]
    let lujan = app.buttons["Luján de Cuyo, Departamento"]
    XCTAssertTrue(argentina.waitForExistence(timeout: 5))
    XCTAssertLessThan(argentina.frame.minY, mendoza.frame.minY)
    XCTAssertLessThan(mendoza.frame.minY, lujan.frame.minY)
  }

  @MainActor
  func testAboutShowsVersionsAndResponsibleDrinkingNotice() {
    app.navigationBars.buttons["Acerca de"].tap()
    XCTAssertTrue(app.navigationBars["Acerca de"].waitForExistence(timeout: 5))
    XCTAssertTrue(app.staticTexts["Beber con moderación."].exists)
    XCTAssertTrue(app.staticTexts["Prohibida su venta a menores de 18 años."].exists)
    let contentVersion = app.descendants(matching: .any)
      .matching(NSPredicate(format: "label CONTAINS '2026.10.1' OR value CONTAINS '2026.10.1'"))
    XCTAssertGreaterThan(contentVersion.count, 0)

    app.buttons["Listo"].tap()
    XCTAssertTrue(app.navigationBars["Cepas"].waitForExistence(timeout: 5))
  }

  @MainActor
  private func scrollUntilHittable(_ element: XCUIElement, maxSwipes: Int = 12) {
    var swipes = 0
    while !element.isHittable && swipes < maxSwipes {
      app.swipeUp()
      swipes += 1
    }
    XCTAssertTrue(element.isHittable, "\(element) not reachable after \(maxSwipes) swipes")
  }
}
