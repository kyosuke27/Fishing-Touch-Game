import XCTest

/// 新規登録、記録更新、釣りに失敗したときの表示を確認する。
final class FishingResultUITests: XCTestCase {
    /// 初釣果の情報とボタンが、小さい画面で表示されていることを確認する。
    @MainActor
    func testFirstCatchShowsRewardAndDiscovery() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments += ["--ui-test-fishing-result", "-AppleLanguages", "(ja)"]
        app.launch()

        let discovery = app.staticTexts["fishing.result.discovery"]
        XCTAssertTrue(discovery.waitForExistence(timeout: 8))
        XCTAssertTrue(app.staticTexts["ニジマス"].exists)
        XCTAssertTrue(app.staticTexts["fishing.result.catchWeight"].label.contains("0.84"))
        XCTAssertEqual(app.staticTexts["fishing.result.catchCoins"].label, "+210")
        let retry = app.buttons["fishing.result.retry"]
        let leave = app.buttons["fishing.result.leave"]
        XCTAssertTrue(retry.isHittable)
        XCTAssertTrue(leave.isHittable)

        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "ニジマスの初釣果"
        screenshot.lifetime = .keepAlways
        add(screenshot)

        retry.tap()
        XCTAssertTrue(app.staticTexts["逃げられた…"].waitForExistence(timeout: 4))
        XCTAssertFalse(discovery.exists)
        leave.tap()
        XCTAssertTrue(leave.waitForNonExistence(timeout: 4))
    }

    /// 登録済みの魚では図鑑バッジを省き、記録更新だけを知らせる。
    @MainActor
    func testKnownFishShowsRecordWithoutDiscovery() {
        let app = XCUIApplication()
        app.launchArguments += ["--ui-test-fishing-result", "--ui-test-fishing-result-known", "-AppleLanguages", "(ja)"]
        app.launch()
        XCTAssertTrue(app.staticTexts["ベスト更新"].waitForExistence(timeout: 8))
        XCTAssertFalse(app.staticTexts["fishing.result.discovery"].exists)
    }
}
