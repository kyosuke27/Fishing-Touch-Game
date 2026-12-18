import XCTest

/// テスト専用の初期データで、釣り場の選択と餌の消費を確認する。
final class FishingSpotSelectionUITests: XCTestCase {
    /// 選択を取り消して釣り場を選び直し、選んだ釣り場で餌を1個だけ使う。
    @MainActor
    func testCancelThenStartAtStream() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments += ["--ui-test-initial-game", "--ui-test-stream-unlocked", "-AppleLanguages", "(ja)"]
        app.launch()

        let home = app.buttons["home.startFishing"]
        XCTAssertTrue(home.waitForExistence(timeout: 15))
        home.tap()

        let stream = app.buttons["fishing.spot.stream"]
        XCTAssertTrue(stream.waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["fishing.spot.original"].isHittable)
        XCTAssertTrue(stream.isHittable)
        XCTAssertTrue(stream.label.contains("ここで釣る"))
        capture(app, name: "釣り場の選択")
        let close = app.buttons["閉じる"].firstMatch
        XCTAssertTrue(close.isHittable)
        close.tap()
        XCTAssertTrue(stream.waitForNonExistence(timeout: 5))

        home.tap()
        XCTAssertTrue(stream.waitForExistence(timeout: 5))
        stream.tap()
        let name = app.staticTexts["fishing.spot.name"]
        XCTAssertTrue(name.waitForExistence(timeout: 8))
        XCTAssertEqual(name.label, "渓流")
        capture(app, name: "渓流で釣り開始")

        app.buttons["fishing.close"].tap()
        XCTAssertTrue(home.waitForExistence(timeout: 5))
        home.tap()
        XCTAssertTrue(app.alerts.buttons["OK"].waitForExistence(timeout: 5))
    }

    /// 渓流を選んだ直後の釣り画面を確認し、背景の実画面を記録する。
    @MainActor
    func testStreamBackgroundAppears() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments += ["--ui-test-initial-game", "--ui-test-stream-unlocked", "-AppleLanguages", "(ja)"]
        app.launch()

        let start = app.buttons["home.startFishing"]
        XCTAssertTrue(start.waitForExistence(timeout: 15))
        start.tap()
        let stream = app.buttons["fishing.spot.stream"]
        // 起動直後の描画中にタップが届かなかった場合は、画面が落ち着いてから開く。
        if !stream.waitForExistence(timeout: 3) {
            start.tap()
        }
        XCTAssertTrue(stream.waitForExistence(timeout: 5))
        stream.tap()
        let name = app.staticTexts["fishing.spot.name"]
        XCTAssertTrue(name.waitForExistence(timeout: 8))
        XCTAssertEqual(name.label, "渓流")
        let remaining = app.staticTexts["fishing.hits.remaining"]
        XCTAssertTrue(remaining.exists)
        XCTAssertTrue(remaining.label.contains("あと"))
        XCTAssertTrue(app.buttons["fishing.tap"].isHittable)
        capture(app, name: "渓流の浮きと残りヒット数")
    }

    /// 初期状態では渓流は選択できず、図鑑の解放条件が分かる。
    @MainActor
    func testNewPlayerSeesLockedStreamAndItsRequirement() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments += ["--ui-test-initial-game", "-AppleLanguages", "(ja)"]
        app.launch()

        let start = app.buttons["home.startFishing"]
        XCTAssertTrue(start.waitForExistence(timeout: 15))
        start.tap()
        let stream = app.buttons["fishing.spot.stream"]
        if !stream.waitForExistence(timeout: 3) {
            start.tap()
        }
        XCTAssertTrue(stream.waitForExistence(timeout: 5))
        XCTAssertFalse(stream.isEnabled)
        XCTAssertTrue(stream.label.contains("0/3"))
        XCTAssertTrue(stream.label.contains("魚を3種類、図鑑に登録すると解放"))
        XCTAssertTrue(app.buttons["fishing.spot.original"].isEnabled)
        capture(app, name: "渓流の解放条件")
    }

    /// - Parameters:
    ///   - app: 撮影するアプリ。
    ///   - name: テスト結果内で使う画像名。
    @MainActor
    private func capture(_ app: XCUIApplication, name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
