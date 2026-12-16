import Foundation
import XCTest
@testable import Fising_Touch_Game

/// 図鑑の登録状況を釣り場の解放に反映する。
@MainActor
final class FishingSpotAccessTests: XCTestCase {
    /// 新規データでは、従来の釣り場を選べて渓流は条件を示す。
    func testNewPlayerCanOnlyChooseOriginalSpot() async throws {
        let spots = GetFishingSpotAccessUseCase().execute(discoveredFishCount: 0)
        XCTAssertEqual(spots.filter(\.isUnlocked).map(\.spot), [.original])
        let stream = try XCTUnwrap(spots.first { $0.spot == .stream })
        XCTAssertEqual(stream.discoveredFishCount, 0)
        XCTAssertEqual(stream.requiredFishCount, 3)
    }

    /// 既存セーブの図鑑を読み、同種の釣果は数を増やさず、新種が増えた時点で渓流を開く。
    func testLoadedEncyclopediaUnlocksStreamWhenThirdSpeciesIsRegistered() async throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: false)
        defer { try? FileManager.default.removeItem(at: directory) }

        let repository = UserGameDataRepositoryImpl(directoryURL: directory)
        var saved = GameMaster.initialData
        for index in saved.encyclopedia.indices.prefix(2) {
            saved.encyclopedia[index].isUnlocked = true
            saved.encyclopedia[index].caughtCount = 1
        }
        try repository.save(saved)

        let store = GameSessionStore(repository: repository)
        let home = HomeScreenViewModel(store: store)
        XCTAssertNil(store.lastErrorMessage)
        XCTAssertEqual(home.state.unlockedFishCount, 2)
        XCTAssertEqual(home.state.fishingSpots.filter(\.isUnlocked).map(\.spot), [.original])

        let known = try XCTUnwrap(saved.encyclopedia.first?.fishId)
        _ = store.registerCatch(makeCatch(fishID: known))
        XCTAssertEqual(home.state.unlockedFishCount, 2)

        let newFish = try XCTUnwrap(saved.encyclopedia.dropFirst(2).first?.fishId)
        _ = store.registerCatch(makeCatch(fishID: newFish))
        XCTAssertEqual(home.state.unlockedFishCount, 3)
        XCTAssertEqual(home.state.fishingSpots.filter(\.isUnlocked).map(\.spot), [.original, .stream])

        let reopened = GameSessionStore(repository: UserGameDataRepositoryImpl(directoryURL: directory))
        let reopenedHome = HomeScreenViewModel(store: reopened)
        XCTAssertNil(reopened.lastErrorMessage)
        XCTAssertEqual(reopenedHome.state.fishingSpots, home.state.fishingSpots)
    }

    /// 新魚の図鑑行がない旧セーブでも、渓流限定魚の初釣果と再釣果を保存できる。
    func testLegacySaveRegistersAndRestoresNewStreamFish() async throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: false)
        defer { try? FileManager.default.removeItem(at: directory) }

        let repository = UserGameDataRepositoryImpl(directoryURL: directory)
        var saved = GameMaster.initialData
        let newIDs = Set(GameMaster.streamFish.map(\.id))
        saved.encyclopedia.removeAll { newIDs.contains($0.fishId) }
        saved.encyclopedia[0].isUnlocked = true
        saved.encyclopedia[0].caughtCount = 2
        try repository.save(saved)

        let store = GameSessionStore(repository: repository)
        for fish in GameMaster.streamFish {
            let firstCatch = store.registerCatch(makeCatch(fishID: fish.id))
            XCTAssertTrue(firstCatch.isNewFish)
            XCTAssertTrue(firstCatch.isNewRecord)
            let repeatCatch = store.registerCatch(makeCatch(fishID: fish.id))
            XCTAssertFalse(repeatCatch.isNewFish)
            XCTAssertFalse(repeatCatch.isNewRecord)
        }

        let restored = try repository.load()
        XCTAssertEqual(Array(restored.encyclopedia.prefix(saved.encyclopedia.count)), saved.encyclopedia)
        for fish in GameMaster.streamFish {
            let entries = restored.encyclopedia.filter { $0.fishId == fish.id }
            XCTAssertEqual(entries.count, 1)
            let entry = try XCTUnwrap(entries.first)
            XCTAssertTrue(entry.isUnlocked)
            XCTAssertEqual(entry.caughtCount, 2)
            XCTAssertEqual(entry.maxWeight, 1)
            XCTAssertEqual(entry.firstCaughtAt, Date(timeIntervalSince1970: 1_000))
        }
        XCTAssertEqual(restored.catchHistory.count, newIDs.count * 2)
    }

    /// - Parameter fishID: 登録する魚のID。
    /// - Returns: テスト用の釣果。
    private func makeCatch(fishID: String) -> CaughtFish {
        CaughtFish(id: UUID().uuidString, fishId: fishID, fishName: fishID, rarity: 1, weight: 1,
                   rewardCoin: 0, caughtAt: Date(timeIntervalSince1970: 1_000))
    }
}
