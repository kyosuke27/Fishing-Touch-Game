import Combine
import Foundation

/// ホーム画面の状態生成を担当するViewModel。
@MainActor
final class HomeScreenViewModel: ObservableObject {
    /// ホーム画面の表示状態。
    @Published private(set) var state: HomeState

    /// 共通ストア。
    private let store: GameSessionStore
    /// ストア監視用の購読保持。
    private var cancellables: Set<AnyCancellable> = []

    /// ViewModelを生成する。
    /// - Parameter store: 共通ストア。
    init(store: GameSessionStore) {
        self.store = store
        self.state = Self.makeState(from: store.userData)
        bindStore()
    }

    /// ストア変更を購読して状態を同期する。
    private func bindStore() {
        store.$userData
            .sink { [weak self] userData in
                // 通知は代入前に届くため、通知に含まれる最新の値で表示を更新する。
                self?.state = Self.makeState(from: userData)
            }
            .store(in: &cancellables)
    }

    /// 一つの保存データから画面状態を生成する。
    /// - Parameter userData: 初期表示または更新通知の保存データ。
    /// - Returns: 画面状態。
    private static func makeState(from userData: UserGameData) -> HomeState {
        let selectedBait = GameMaster.bait(id: userData.selectedBaitId) ?? GameMaster.baits[0]
        let selectedBaitCount = userData.baitQuantities[selectedBait.id, default: 0]

        return HomeState(
            coin: userData.coin,
            selectedBaitId: selectedBait.id,
            selectedBaitName: selectedBait.name,
            selectedBaitCount: selectedBaitCount,
            canStartFishing: selectedBaitCount > 0,
            unlockedFishCount: userData.encyclopedia.filter(\.isUnlocked).count
        )
    }
}
