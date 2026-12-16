import UIKit
import XCTest
@testable import Fising_Touch_Game

/// 釣り場、餌、抽選値から出現する魚を検証する。
final class FishingSpotTests: XCTestCase {
    /// 従来の釣り場で、各餌の魚ごとの出現範囲が変わらないことを確認する。
    func testOriginalSpotKeepsExistingWeightsForAllBaits() {
        for bait in GameMaster.baits {
            let ids = ["medaka", "funa", "dojo", "kisu", "aji", "isaki", "suzuki", "tai", "kanpachi", "maguro", "same"]
            let expected = ids.flatMap { id in
                Array(repeating: id, count: bait.rarityWeights[id, default: 0])
            }
            let actual = expected.indices.map { value in
                FishingSpot.original.drawFish(using: bait) { range in
                    XCTAssertEqual(range, expected.indices)
                    return value
                }?.id
            }
            XCTAssertEqual(actual, expected.map(Optional.some), bait.id)
        }
    }

    /// 渓流の範囲では淡水魚だけが出現し、餌に応じて重みが変わる。
    func testStreamUsesOnlyItsFishAndTheirBaitWeights() {
        for bait in GameMaster.baits {
            let expected = ["medaka", "funa", "dojo", "yamame", "iwana", "nijimasu", "kajika"].flatMap { id in
                Array(repeating: id, count: bait.rarityWeights[id, default: 0])
            }
            XCTAssertFalse(expected.isEmpty)
            let actual = expected.indices.map { value in
                FishingSpot.stream.drawFish(using: bait) { range in
                    XCTAssertEqual(range, expected.indices)
                    return value
                }?.id
            }
            XCTAssertEqual(actual, expected.map(Optional.some), bait.id)
        }
    }

    /// 選択した釣り場を使い、餌が重く設定した範囲外の魚を除く。
    func testDrawTargetUsesSelectedSpot() throws {
        let bait = BaitMaster(id: "test", name: "", description: "", price: 0, rarity: 1,
                              rarityWeights: ["funa": 5, "tai": 1_000], imageName: "")
        let target = DrawFishingTargetUseCaseImpl(spot: .stream).execute(bait: bait)
        XCTAssertEqual(target.id, "funa")
    }

    /// いつもの釣り場と渓流がそれぞれアプリに同梱された背景を使う。
    @MainActor
    func testFishingSpotsUseDistinctBundledBackgrounds() async {
        let original = FishingSpot.original.backgroundImageName
        let stream = FishingSpot.stream.backgroundImageName
        XCTAssertEqual(original, "HomeBackground")
        XCTAssertEqual(stream, "StreamBackground")
        XCTAssertNotNil(UIImage(named: original))
        XCTAssertNotNil(UIImage(named: stream))
    }

    /// 基本餌と高級餌では、渓流の新魚種に割り当てられる枠数が異なる。
    func testStreamFishVaryByBait() throws {
        let normal = try XCTUnwrap(GameMaster.bait(id: "normal_bait"))
        let shrimp = try XCTUnwrap(GameMaster.bait(id: "premium_bait"))
        for (bait, expectedCounts) in [(normal, [22, 7, 0, 15]), (shrimp, [14, 26, 22, 8])] {
            var bounds = 0..<0
            _ = FishingSpot.stream.drawFish(using: bait) {
                bounds = $0
                return $0.lowerBound
            }
            for (fish, expected) in zip(GameMaster.streamFish, expectedCounts) {
                let count = bounds.filter { value in
                    FishingSpot.stream.drawFish(using: bait) { _ in value }?.id == fish.id
                }.count
                XCTAssertEqual(count, expected, fish.id)
            }
        }
    }

    /// 渓流の4種の名前に対応する画像がアプリに同梱される。
    @MainActor
    func testStreamFishUseDistinctBundledIllustrations() async {
        let images = GameMaster.streamFish.map(\.displayImageName)
        XCTAssertEqual(images, ["Yamame", "Iwana", "Nijimasu", "Kajika"])
        for name in images {
            XCTAssertNotNil(UIImage(named: name), name)
        }
    }

    /// 重みゼロの魚と釣り場の範囲外の魚は抽選対象にならない。
    func testStreamDoesNotRollWithoutEligibleFish() {
        let bait = BaitMaster(id: "test", name: "", description: "", price: 0, rarity: 1,
                              rarityWeights: ["medaka": 0, "tai": 10], imageName: "")
        XCTAssertNil(FishingSpot.stream.drawFish(using: bait) { _ in
            XCTFail("候補がなければ抽選を行わない")
            return 0
        })
    }
}
