/// 釣りを始めるときに狙う魚を決める。
protocol DrawFishingTargetUseCase {
    /// - Parameter bait: 今回使う餌。
    /// - Returns: 釣りの対象になる魚。
    func execute(bait: BaitMaster) -> FishMaster
}

/// 現在の釣り開始・再挑戦で使う抽選処理。
struct DrawFishingTargetUseCaseImpl: DrawFishingTargetUseCase {
    /// ラウンドを開始する釣り場。再挑戦でも同じ場所を使う。
    let spot: FishingSpot

    /// - Parameter spot: 選択した釣り場。省略時は従来の釣り場。
    init(spot: FishingSpot = .original) {
        self.spot = spot
    }

    /// - Parameter bait: 今回使う餌。
    /// - Returns: 選んだ釣り場で抽選した魚。候補がなければ同じ釣り場の予備の魚。
    func execute(bait: BaitMaster) -> FishMaster {
        spot.drawFish(using: bait) ?? spot.availableFish[0]
    }
}
