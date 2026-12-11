import XCTest

final class Probe: XCTestCase {
    @MainActor func testSceneTap() {
        let app = XCUIApplication(bundleIdentifier: "local.fum.spatial-xcui-fixture")
        app.launchEnvironment["FUMA_SCENE_EXTERNAL_CLICK"] = "1"
        app.launch()
        let button = app.buttons["Сигнал"]
        XCTAssertTrue(button.waitForExistence(timeout: 10), app.debugDescription)
        button.tap()
    }
}
