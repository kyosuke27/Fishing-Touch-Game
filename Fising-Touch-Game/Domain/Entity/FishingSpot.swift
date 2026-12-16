/// 釣り場ごとに出現できる魚を定義する。
enum FishingSpot: String, CaseIterable, Identifiable {
    /// 従来の釣り場。
    case original
    /// 渓流。従来の淡水魚と、渓流でだけ釣れる魚が出現する。
    case stream

    /// 表示や遷移で同じ釣り場を識別するためのID。
    var id: String { rawValue }

    /// 解放に必要な図鑑の登録済み魚種数。
    var requiredDiscoveredFishCount: Int {
        switch self {
        case .original:
            return 0
        case .stream:
            return 3
        }
    }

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
        // 各魚に重みの数だけ抽選番号を割り当てる。
        // 例: メダカ34枠・フナ22枠なら、メダカは0〜33、フナは34〜55。
        // valueが40ならメダカの上限34を超え、フナの上限56より小さいのでフナが当たる。
        // 前の魚の範囲はすでに判定済みなので、今の魚の上限だけを比較する。
        var upperBound = 0
        for candidate in candidates {
            upperBound += candidate.weight
            if value < upperBound {
                return candidate.fish
            }
        }
        // 指定範囲内の番号であれば、ループ内で必ず魚が決まる。
        return nil
    }

    /// マスタ順に並べた釣り場の候補。
    var availableFish: [FishMaster] {
        switch self {
        case .original:
            return GameMaster.originalFish
        case .stream:
            let fishIDs: Set<String> = ["medaka", "funa", "dojo"]
            return GameMaster.originalFish.filter { fishIDs.contains($0.id) } + GameMaster.streamFish
        }
    }
}
