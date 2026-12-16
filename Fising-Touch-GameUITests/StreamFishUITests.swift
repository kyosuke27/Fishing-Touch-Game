import XCTest

/// 渓流の新魚種が釣果画面に表示されることを確認する。
final class StreamFishUITests: XCTestCase {
    /// 日本語の釣果画面で4種を確認し、レビュー用の実画面を撮影する。
    @MainActor
    func testStreamFishAppearInJapaneseCatchHistory() {
        checkCatchHistory(language: "ja", names: ["ヤマメ", "イワナ", "ニジマス", "カジカ"])
    }

    /// 同じ釣果データから英語名を表示できることを確認する。
    @MainActor
    func testStreamFishAppearInEnglishCatchHistory() {
        checkCatchHistory(language: "en", names: ["Yamame", "Japanese char", "Rainbow trout", "River sculpin"])
    }

    /// - Parameters:
    ///   - language: 画面に使う言語コード。
    ///   - names: 釣果に表示されるべき魚の名前。
    @MainActor
    private func checkCatchHistory(language: String, names: [String]) {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments += ["--ui-test-initial-game", "--ui-test-stream-catches", "-AppleLanguages", "(\(language))"]
        app.launch()

        let history = app.buttons["home.catchHistory"]
        XCTAssertTrue(history.waitForExistence(timeout: 15))
        history.tap()
        // 起動直後に遷移しなかった場合は、ホームにいることを確認してから押し直す。
        if !app.staticTexts[names[0]].waitForExistence(timeout: 3), history.isHittable {
            history.tap()
        }
        for name in names {
            XCTAssertTrue(app.staticTexts[name].waitForExistence(timeout: 6), name)
        }

        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "渓流の釣果_\(language)"
        screenshot.lifetime = .keepAlways
        add(screenshot)
    }
}
