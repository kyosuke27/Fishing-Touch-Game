/// 現在の図鑑で各釣り場に入れるかを返す。
struct GetFishingSpotAccessUseCase {
    /// 図鑑の登録済み魚種数から釣り場の選択肢を作る。
    /// - Parameter discoveredFishCount: 図鑑に登録済みの魚の種類数。
    /// - Returns: 釣り場ごとの解放状態。
    func execute(discoveredFishCount: Int) -> [FishingSpotAccess] {
        FishingSpot.allCases.map { spot in
            FishingSpotAccess(
                spot: spot,
                discoveredFishCount: discoveredFishCount,
                requiredFishCount: spot.requiredDiscoveredFishCount
            )
        }
    }
}

/// 一つの釣り場を開くための条件と現在の進捗。
struct FishingSpotAccess: Identifiable, Equatable {
    /// 判定対象の釣り場。
    let spot: FishingSpot
    /// 図鑑に登録済みの魚の種類数。
    let discoveredFishCount: Int
    /// 解放条件に必要な種類数。
    let requiredFishCount: Int

    /// 釣り場の選択肢を識別するID。
    var id: String { spot.id }

    /// 図鑑が条件に達しているか。
    var isUnlocked: Bool { discoveredFishCount >= requiredFishCount }
}
