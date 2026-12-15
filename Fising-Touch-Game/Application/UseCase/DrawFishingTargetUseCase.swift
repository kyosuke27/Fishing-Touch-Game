/// 釣りを始めるときに狙う魚を決める。
protocol DrawFishingTargetUseCase {
    /// - Parameter bait: 今回使う餌。
    /// - Returns: 釣りの対象になる魚。
    func execute(bait: BaitMaster) -> FishMaster
}

/// 現在の釣り開始・再挑戦で使う抽選処理。
struct DrawFishingTargetUseCaseImpl: DrawFishingTargetUseCase {
    /// - Parameter bait: 今回使う餌。
    /// - Returns: 従来の釣り場で抽選した魚。候補がなければ従来の予備の魚。
    func execute(bait: BaitMaster) -> FishMaster {
        FishingSpot.original.drawFish(using: bait) ?? GameMaster.fishes[0]
    }
}
