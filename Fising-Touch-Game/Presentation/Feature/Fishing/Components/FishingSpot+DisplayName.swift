import SwiftUI

extension FishingSpot {
    /// 釣り場の選択肢と釣り画面に表示する名前。
    var displayName: LocalizedStringKey {
        switch self {
        case .original:
            return "fishing.spot.original"
        case .stream:
            return "fishing.spot.stream"
        }
    }
}
