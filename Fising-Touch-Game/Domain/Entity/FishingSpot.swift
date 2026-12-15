/// 釣り場ごとに出現できる魚を定義する。
enum FishingSpot {
    /// 従来の釣り場。
    case original
    /// 渓流。現在の魚から淡水魚を候補に使う。
    case stream

    /// 釣り場と餌の両方で釣れる魚を抽選する。
    /// - Parameters:
    ///   - bait: 魚ごとの出現の重みを持つ餌。
    ///   - roll: 指定した範囲から抽選値を選ぶ処理。
    /// - Returns: 抽選結果。候補がなければnil。
    func drawFish(using bait: BaitMaster, roll: (Range<Int>) -> Int = { Int.random(in: $0) }) -> FishMaster? {
        let candidates = availableFish.compactMap { fish -> (fish: FishMaster, weight: Int)? in
            let weight = bait.rarityWeights[fish.id, default: 0]
            return weight > 0 ? (fish, weight) : nil
        }
        let totalWeight = candidates.reduce(0) { $0 + $1.weight }
        guard totalWeight > 0 else { return nil }

        let value = roll(0..<totalWeight)
        var upperBound = 0
        for candidate in candidates {
            upperBound += candidate.weight
            if value < upperBound {
                return candidate.fish
            }
        }
        return nil
    }

    /// マスタ順に並べた釣り場の候補。
    private var availableFish: [FishMaster] {
        switch self {
        case .original:
            return GameMaster.fishes
        case .stream:
            let fishIDs: Set<String> = ["medaka", "funa", "dojo"]
            return GameMaster.fishes.filter { fishIDs.contains($0.id) }
        }
    }
}
