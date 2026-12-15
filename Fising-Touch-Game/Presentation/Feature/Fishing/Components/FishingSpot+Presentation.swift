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

    /// 釣り画面で使う背景の画像名。
    var backgroundImageName: String {
        switch self {
        case .original:
            return "HomeBackground"
        case .stream:
            return "StreamBackground"
        }
    }
}
