import Foundation
import SwiftUI

/// アプリ全体の画面遷移と共通状態を束ねるルートビュー。
struct ContentView: View {
    /// 永続化済みのゲーム状態を共有するストア。
    @StateObject private var store: GameSessionStore
    /// 開く釣り画面に渡す釣り場。
    @State private var selectedFishingSpot: FishingSpot?
    /// ショップ画面の表示状態。
    @State private var isShopPresented = false
    /// エラー表示状態。
    @State private var isErrorPresented = false

    /// 画面全体で使うデータの保存先を設定する。
    /// - Parameter repository: テストで差し替える保存先。省略時は端末の保存先。
    init(repository: UserGameDataRepository? = nil) {
        _store = StateObject(wrappedValue: GameSessionStore(repository: repository))
    }

    var body: some View {
        NavigationStack {
            HomeScreen(
                store: store,
                selectedFishingSpot: $selectedFishingSpot,
                isShopPresented: $isShopPresented
            )
            .navigationDestination(isPresented: $isShopPresented) {
                ShopScreen(store: store)
            }
        }
        .tint(GameTheme.mainBlue)
        .fullScreenCover(item: $selectedFishingSpot) { spot in
            FishingScreen(store: store, spot: spot) {
                selectedFishingSpot = nil

                // 釣り画面を閉じた後にショップへ遷移する。
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                    isShopPresented = true
                }
            }
        }
        .onChange(of: store.lastErrorMessage) { _, newValue in
            isErrorPresented = newValue != nil
        }
        .alert(
            String(localized: "common.error.title"),
            isPresented: $isErrorPresented,
            actions: {
                Button(String(localized: "common.close"), role: .cancel) {
                    isErrorPresented = false
                }
            },
            message: {
                Text(store.lastErrorMessage ?? "")
            }
        )
    }
}
