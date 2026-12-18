import SwiftUI

/// 水面の浮きと、押しどきやヒット成功を伝える表示。
struct FishingBiteCue: View {
    /// 目印が成功範囲内にあるか。
    let hasBite: Bool
    /// ヒット直後の短い表示を出すか。
    let showHit: Bool

    var body: some View {
        VStack(spacing: 2) {
            ZStack {
                Ellipse()
                    .stroke(.white.opacity(hasBite ? 0.85 : 0.4), lineWidth: 2)
                    .frame(width: hasBite ? 112 : 66, height: hasBite ? 26 : 14)
                    .offset(y: 15)
                Ellipse()
                    .stroke(.white.opacity(hasBite ? 0.65 : 0.27), lineWidth: 2)
                    .frame(width: hasBite ? 148 : 90, height: hasBite ? 36 : 22)
                    .offset(y: 15)
                bobber
                    .offset(y: hasBite ? 10 : 0)
                if showHit {
                    Image(systemName: "sparkles")
                        .font(.title2.bold())
                        .foregroundStyle(.yellow)
                        .shadow(color: .orange, radius: 3)
                        .offset(x: 43, y: -13)
                }
            }
            .frame(height: 58)
            .accessibilityHidden(true)

            if showHit || hasBite {
                Text(showHit ? "fishing.feedback.hit" : "fishing.feedback.bite")
                    .font(.title3.bold())
                    .foregroundStyle(GameTheme.textPrimary)
                    .padding(.horizontal, 13)
                    .background(.white.opacity(0.94), in: Capsule())
                    .frame(height: 30)
            } else {
                Color.clear.frame(height: 30).accessibilityHidden(true)
            }
        }
    }

    /// 水面に浮かぶ赤白の浮き。
    private var bobber: some View {
        VStack(spacing: 0) {
            Capsule()
                .fill(Color(red: 0.22, green: 0.30, blue: 0.36))
                .frame(width: 4, height: 12)
            ZStack(alignment: .topLeading) {
                VStack(spacing: 0) {
                    LinearGradient(colors: [.red, .red.opacity(0.76)], startPoint: .bottom, endPoint: .top)
                    Color.white
                }
                .frame(width: 34, height: 34)
                .clipShape(Circle())
                .overlay(Circle().strokeBorder(.black.opacity(0.22), lineWidth: 1))
                Capsule()
                    .fill(.white.opacity(0.8))
                    .frame(width: 8, height: 4)
                    .rotationEffect(.degrees(-35))
                    .offset(x: 7, y: 7)
            }
            .shadow(color: .black.opacity(0.25), radius: 3, y: 2)
        }
    }
}

/// 今の魚を釣り上げるまでのタップ成功数を表示する。
struct FishingHitProgress: View {
    /// 釣り上げに必要な成功数。
    let required: Int
    /// このラウンドで成功した回数。
    let completed: Int

    var body: some View {
        HStack(spacing: 8) {
            Text("fishing.feedback.remaining \(max(0, required - completed))")
                .font(.subheadline.bold().monospacedDigit())
                .foregroundStyle(GameTheme.textPrimary)
                .accessibilityIdentifier("fishing.hits.remaining")

            HStack(spacing: 4) {
                ForEach(0..<required, id: \.self) { index in
                    Circle()
                        .fill(index < completed ? GameTheme.mainBlue : Color.white)
                        .overlay(Circle().strokeBorder(GameTheme.mainBlue, lineWidth: 1.5))
                        .frame(width: 11, height: 11)
                }
            }
            .accessibilityHidden(true)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 5)
        .background(.white.opacity(0.9), in: Capsule())
    }
}
