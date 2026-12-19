#if DEBUG
import SwiftUI

/// 画面テストで実際のリザルトを開くための独立した画面。
struct FishingResultUITestScreen: View {
    /// テストで表示する結果。
    @State private var result: FishingResult? = Self.makeResult()

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Image("StreamBackground")
                    .resizable()
                    .scaledToFill()
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .clipped()
                    .ignoresSafeArea()
                    .accessibilityHidden(true)
                if let result {
                    // 再挑戦を押したら、次の操作も確認できるよう失敗の結果へ切り替える。
                    ResultOverlay(result: result, onRetry: {
                        self.result = .failure(target: GameMaster.streamFish[0])
                    }, onClose: {
                        self.result = nil
                    })
                }
            }
        }
    }

    /// - Returns: ニジマスの釣果を使った画面テスト用の結果。
    private static func makeResult() -> FishingResult {
        let fish = GameMaster.streamFish.first { $0.id == "nijimasu" } ?? GameMaster.streamFish[0]
        let isNew = !ProcessInfo.processInfo.arguments.contains("--ui-test-fishing-result-known")
        let record = CaughtFish(id: "ui-test-nijimasu", fishId: fish.id, fishName: fish.name,
                                rarity: fish.rarity, weight: 0.84, rewardCoin: fish.rewardCoin, caughtAt: Date())
        return .success(catch: record, isNewRecord: true, isNewFish: isNew)
    }
}
#endif
