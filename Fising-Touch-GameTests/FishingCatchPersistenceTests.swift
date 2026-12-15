import Foundation
import XCTest
@testable import Fising_Touch_Game

/// 釣りの入力判定からJSONの保存と再読み込みまでを確認する。
@MainActor
final class FishingCatchPersistenceTests: XCTestCase {
    /// 成功時の釣果・報酬・図鑑が一度だけ更新され、別のストアで復元できる。
    func testSuccessfulCatchIsPersistedOnce() async throws {
        let directory = try makeSaveDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }

        let store = GameSessionStore(repository: UserGameDataRepositoryImpl(directoryURL: directory))
        XCTAssertTrue(store.consumeSelectedBait())
        let fishing = FishingScreenViewModel(store: store)
        let fish = fishing.state.targetFish

        for _ in 0..<fish.requiredHits {
            // 左端から判定範囲の中心へ動かす。実時間や抽選された位置に依存しない。
            fishing.update(deltaTime: 100)
            fishing.update(deltaTime: 100)
            fishing.update(deltaTime: fishing.state.hitZoneCenter / (fish.barSpeed * 0.35))
            fishing.tap()
        }

        guard case let .success(catch: caughtFish, isNewRecord: isNewRecord, isNewFish: isNewFish) = fishing.state.result else {
            return XCTFail("ヒット回数を満たすと釣果が表示される")
        }
        XCTAssertTrue(isNewFish)
        XCTAssertTrue(isNewRecord)
        XCTAssertFalse(fishing.state.isRunning)
        XCTAssertEqual(caughtFish.fishId, fish.id)
        XCTAssertEqual(caughtFish.weight, fishing.state.currentWeight)

        // 完了後にもう一度押しても、釣果や報酬を重複登録しない。
        fishing.tap()
        XCTAssertEqual(store.userData.catchHistory.map(\.id), [caughtFish.id])
        XCTAssertEqual(store.userData.coin, GameMaster.initialData.coin + fish.rewardCoin)
        XCTAssertNil(store.lastErrorMessage)

        let reopenedStore = GameSessionStore(repository: UserGameDataRepositoryImpl(directoryURL: directory))
        XCTAssertNil(reopenedStore.lastErrorMessage)
        XCTAssertEqual(reopenedStore.userData.coin, store.userData.coin)
        XCTAssertEqual(reopenedStore.baitCount(baitId: store.selectedBait.id), 0)
        XCTAssertEqual(reopenedStore.userData.catchHistory.map(\.id), [caughtFish.id])
        XCTAssertEqual(reopenedStore.userData.catchHistory.first?.fishId, fish.id)
        XCTAssertEqual(reopenedStore.userData.catchHistory.first?.weight, caughtFish.weight)
        XCTAssertEqual(reopenedStore.userData.catchHistory.first?.rewardCoin, fish.rewardCoin)
        let entry = try XCTUnwrap(reopenedStore.encyclopediaEntry(for: fish.id))
        XCTAssertTrue(entry.isUnlocked)
        XCTAssertEqual(entry.caughtCount, 1)
        XCTAssertEqual(entry.maxWeight, caughtFish.weight)
    }

    /// 判定範囲を外すと餌だけを消費し、報酬・履歴・図鑑は変化しない。
    func testFailedCatchDoesNotPersistARewardOrCatch() async throws {
        let directory = try makeSaveDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }

        let store = GameSessionStore(repository: UserGameDataRepositoryImpl(directoryURL: directory))
        XCTAssertTrue(store.consumeSelectedBait())
        let fishing = FishingScreenViewModel(store: store)

        // 判定範囲の中心から遠い側の端なら必ずミスになる。
        if fishing.state.hitZoneCenter < 0.5 {
            fishing.update(deltaTime: 100)
        }
        fishing.tap()
        XCTAssertEqual(fishing.state.result, .failure(target: fishing.state.targetFish))
        XCTAssertFalse(fishing.state.isRunning)

        let reopenedStore = GameSessionStore(repository: UserGameDataRepositoryImpl(directoryURL: directory))
        XCTAssertNil(reopenedStore.lastErrorMessage)
        XCTAssertEqual(reopenedStore.userData.coin, GameMaster.initialData.coin)
        XCTAssertEqual(reopenedStore.baitCount(baitId: store.selectedBait.id), 0)
        XCTAssertTrue(reopenedStore.userData.catchHistory.isEmpty)
        XCTAssertEqual(reopenedStore.userData.encyclopedia, GameMaster.initialData.encyclopedia)
    }

    /// - Returns: テストごとに分離された保存先。
    private func makeSaveDirectory() throws -> URL {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: false)
        return directory
    }
}
