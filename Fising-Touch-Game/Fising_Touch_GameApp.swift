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
        let unlockStream = ProcessInfo.processInfo.arguments.contains("--ui-test-stream-unlocked")
        return InitialGameUITestRepository(unlockStream: unlockStream)
        #else
        return nil
        #endif
    }

    var body: some Scene {
        WindowGroup {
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
}

#if DEBUG
/// 画面テストのデータをプロセス内に保持する保存先。
private final class InitialGameUITestRepository: UserGameDataRepository {
    /// 起動ごとに作る初期データ。
    private var data: UserGameData

    /// - Parameter unlockStream: 図鑑を渓流の解放条件まで進めた状態で開始するか。
    init(unlockStream: Bool) {
        data = GameMaster.initialData
        if unlockStream {
            for index in data.encyclopedia.indices.prefix(FishingSpot.stream.requiredDiscoveredFishCount) {
                data.encyclopedia[index].isUnlocked = true
                data.encyclopedia[index].caughtCount = 1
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
