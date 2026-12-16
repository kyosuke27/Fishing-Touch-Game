import SwiftUI

/// 釣果一覧画面。
struct CatchHistoryScreen: View {
    /// 共通ストア。
    @ObservedObject private var store: GameSessionStore

    /// Screenを生成する。
    /// - Parameter store: 共通ストア。
    init(store: GameSessionStore) {
        self.store = store
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                catchHistoryBackground(
                    size: geometry.size,
                    safeAreaInsets: geometry.safeAreaInsets
                )

                if store.userData.catchHistory.isEmpty {
                    ContentUnavailableView(
                        String(localized: "history.empty.title"),
                        systemImage: "fish",
                        description: Text(String(localized: "history.empty.description"))
                    )
                } else {
                    ScrollView {
                        VStack(spacing: 14) {
                            ForEach(store.userData.catchHistory) { record in
                                CatchHistoryCard(catchRecord: record, fish: store.fishMaster(for: record.fishId))
                            }
                        }
                        .padding(20)
                    }
                }
            }
        }
        .navigationTitle(String(localized: "history.title"))
        .navigationBarTitleDisplayMode(.inline)
    }

    /// 釣果一覧背景を返す。
    /// - Parameter size: 画面サイズ。
    /// - Parameter safeAreaInsets: セーフエリア余白。
    /// - Returns: 背景View。
    private func catchHistoryBackground(size: CGSize, safeAreaInsets: EdgeInsets) -> some View {
        Image("ListBackground")
            .resizable()
            .scaledToFill()
            .frame(
                width: size.width,
                height: size.height + safeAreaInsets.top + safeAreaInsets.bottom,
                alignment: .center
            )
            .clipped()
            .ignoresSafeArea()
            .overlay(
                LinearGradient(
                    colors: [
                        Color.white.opacity(0.10),
                        Color.white.opacity(0.18),
                        GameTheme.background.opacity(0.48)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
    }
}

/// 釣果カード。
private struct CatchHistoryCard: View {
    /// 表示対象の釣果。
    let catchRecord: CaughtFish
    /// 対応する魚マスタ。
    let fish: FishMaster?

    var body: some View {
        HStack(spacing: 14) {
            FishBadge(fish: fish ?? GameMaster.fishes[0], size: 64)
            VStack(alignment: .leading, spacing: 6) {
                Text(LocalizedStringKey(catchRecord.fishName))
                    .font(.title3.bold())
                    .foregroundStyle(GameTheme.textPrimary)

                HStack(spacing: 8) {
                    Text(catchRecord.weight.formattedWeight)
                        .foregroundStyle(GameTheme.textSecondary)

                    Spacer(minLength: 0)

                    Image("Coin")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 16, height: 16)

                    Text("\(catchRecord.rewardCoin)")
                        .foregroundStyle(GameTheme.textSecondary)
                }

                RarityStars(rarity: catchRecord.rarity)

                Text(catchRecord.caughtAt.formatted(date: .abbreviated, time: .shortened))
                    .font(.footnote)
                    .foregroundStyle(GameTheme.textSecondary)
            }
        }
        .glassCard()
        .overlay(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(Color.white.opacity(0.85), lineWidth: 1.5)
        )
        .shadow(color: .black.opacity(0.22), radius: 14, x: 0, y: 8)
    }
}
