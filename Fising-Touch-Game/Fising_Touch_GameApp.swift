import SwiftUI
import GoogleMobileAds
import AppTrackingTransparency

@main
struct Fising_Touch_GameApp: App {
    init() {
        MobileAds.shared.start()
        print("✅initial MobileAds")
    }
    /// 画面テスト用の起動引数はデバッグビルドでだけ受け付ける。
    private var isInitialGameUITest: Bool {
        #if DEBUG
        ProcessInfo.processInfo.arguments.contains("--ui-test-initial-game")
        #else
        false
        #endif
    }

    /// 画面テストでは、通常のセーブデータと別の保存先を使う。
    private var uiTestRepository: UserGameDataRepository? {
        #if DEBUG
        guard isInitialGameUITest else { return nil }
        let arguments = ProcessInfo.processInfo.arguments
        return InitialGameUITestRepository(
            unlockStream: arguments.contains("--ui-test-stream-unlocked"),
            includeStreamCatches: arguments.contains("--ui-test-stream-catches")
        )
        #else
        return nil
        #endif
    }

    var body: some Scene {
        WindowGroup {
            #if DEBUG
            // リザルトの画面テストは、魚を釣る操作を経ずに同じ表示から始める。
            if ProcessInfo.processInfo.arguments.contains("--ui-test-fishing-result") {
                FishingResultUITestScreen()
            } else {
                gameContent
            }
            #else
            gameContent
            #endif
        }
    }

    /// 通常のゲーム画面と、起動時のトラッキング許可処理。
    private var gameContent: some View {
        ContentView(repository: uiTestRepository)
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
                // 画面テストはシステムの許可ダイアログと切り離す。
                guard !isInitialGameUITest else { return }
                ATTrackingManager.requestTrackingAuthorization { status in
                    switch status {
                    case .notDetermined:
                        print("トラッキング許可の有無が未設定です")

                    case .restricted:
                        print("トラッキングが制限されています")

                    case .denied:
                        print("トラッキングが拒否されました")

                    case .authorized:
                        print("トラッキングが許可されました")

                    @unknown default:
                        print("不明な状態です")
                    }
                }
            }
    }
}

#if DEBUG
/// 画面テストのデータをプロセス内に保持する保存先。
private final class InitialGameUITestRepository: UserGameDataRepository {
    /// 起動ごとに作る初期データ。
    private var data: UserGameData

    /// - Parameters:
    ///   - unlockStream: 図鑑を渓流の解放条件まで進めた状態で開始するか。
    ///   - includeStreamCatches: 画面確認用に渓流の新魚種の釣果を用意するか。
    init(unlockStream: Bool, includeStreamCatches: Bool) {
        data = GameMaster.initialData
        if unlockStream {
            for index in data.encyclopedia.indices.prefix(FishingSpot.stream.requiredDiscoveredFishCount) {
                data.encyclopedia[index].isUnlocked = true
                data.encyclopedia[index].caughtCount = 1
            }
        }
        if includeStreamCatches {
            let register = RegisterCatchUseCaseImpl()
            for fish in GameMaster.streamFish.reversed() {
                let record = CaughtFish(id: fish.id, fishId: fish.id, fishName: fish.name,
                                        rarity: fish.rarity, weight: fish.minWeight,
                                        rewardCoin: fish.rewardCoin, caughtAt: Date())
                data = register.execute(userData: data, caughtFish: record).userData
            }
        }
    }

    /// - Returns: この起動内のデータ。
    func load() throws -> UserGameData {
        data
    }

    /// - Parameter data: この起動内で更新したデータ。
    func save(_ data: UserGameData) throws {
        self.data = data
    }
}
#endif
