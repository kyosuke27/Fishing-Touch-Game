//
//  Fising_Touch_GameUITests.swift
//  Fising-Touch-GameUITests
//
//  Created by kyosuke on 2026/04/16.
//

import XCTest

final class Fising_Touch_GameUITests: XCTestCase {

    override func setUpWithError() throws {
        // Put setup code here. This method is called before the invocation of each test method in the class.

        // In UI tests it is usually best to stop immediately when a failure occurs.
        continueAfterFailure = false

        // In UI tests it’s important to set the initial state - such as interface orientation - required for your tests before they run. The setUp method is a good place to do this.
    }

    override func tearDownWithError() throws {
        // Put teardown code here. This method is called after the invocation of each test method in the class.
    }

    @MainActor
    func testExample() throws {
        // UI tests must launch the application that they test.
        let app = XCUIApplication()
        app.launch()

        // Use XCTAssert and related functions to verify your tests produce the correct results.
    }

    /// 購入から釣り開始、在庫ゼロ時のショップ誘導までを確認する。
    @MainActor
    func testBaitPurchaseAndFishingStart() throws {
        let app = XCUIApplication()
        app.launchArguments += ["--ui-test-initial-game", "-AppleLanguages", "(ja)"]
        app.launch()

        let openShop = app.descendants(matching: .any)["home.openShop"].firstMatch
        XCTAssertTrue(openShop.waitForExistence(timeout: 10), app.debugDescription)
        openShop.tap()
        let coins = app.staticTexts["shop.coin"]
        XCTAssertTrue(coins.waitForExistence(timeout: 5))
        XCTAssertEqual(coins.label, "500")

        let freeBaitStock = app.staticTexts["shop.stock.normal_bait"]
        XCTAssertTrue(freeBaitStock.label.hasSuffix(": 1"))
        app.buttons["shop.purchase.normal_bait"].tap()
        XCTAssertEqual(coins.label, "500")
        XCTAssertTrue(freeBaitStock.label.hasSuffix(": 2"))

        let paidBaitStock = app.staticTexts["shop.stock.okiami_bait"]
        let selectPaidBait = app.buttons["shop.select.okiami_bait"]
        XCTAssertTrue(paidBaitStock.label.hasSuffix(": 0"))
        XCTAssertFalse(selectPaidBait.exists)
        app.buttons["shop.purchase.okiami_bait"].tap()
        XCTAssertEqual(coins.label, "400")
        XCTAssertTrue(paidBaitStock.label.hasSuffix(": 1"))
        selectPaidBait.tap()
        XCTAssertFalse(selectPaidBait.isEnabled)
        attachScreen(app, name: "購入と選択")

        let back = app.navigationBars["ショップ"].buttons.firstMatch
        back.tap()
        let startFishing = app.buttons["home.startFishing"]
        XCTAssertTrue(startFishing.waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["オキアミ x1"].exists)

        startFishing.tap()
        let closeFishing = app.buttons["fishing.close"]
        XCTAssertTrue(closeFishing.waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["オキアミ"].exists)
        attachScreen(app, name: "オキアミで釣り開始")
        closeFishing.tap()

        XCTAssertTrue(startFishing.waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["餌を選択"].exists)
        startFishing.tap()
        let confirmation = app.alerts.buttons["OK"]
        XCTAssertTrue(confirmation.waitForExistence(timeout: 5))
        attachScreen(app, name: "在庫切れの案内")
        confirmation.tap()
        XCTAssertTrue(coins.waitForExistence(timeout: 5))
        XCTAssertEqual(coins.label, "400")
        XCTAssertTrue(paidBaitStock.label.hasSuffix(": 0"))
        XCTAssertFalse(selectPaidBait.exists)
    }

    /// - Parameters:
    ///   - app: 撮影するアプリ。
    ///   - name: テスト結果に付ける画像名。
    @MainActor
    private func attachScreen(_ app: XCUIApplication, name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    @MainActor
    func testLaunchPerformance() throws {
        // This measures how long it takes to launch your application.
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            XCUIApplication().launch()
        }
    }
}
