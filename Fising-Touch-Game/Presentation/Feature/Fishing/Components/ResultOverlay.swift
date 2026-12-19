import SwiftUI

/// 釣果と、次の釣りへ進むための操作を表示する。
struct ResultOverlay: View {
    /// アニメーションを抑える端末設定。
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// 魚を表示する段階。
    @State private var showFish = false
    /// 重さとコインを表示する段階。
    @State private var showStats = false
    /// 初釣果のバッジを表示する段階。
    @State private var showDiscovery = false

    /// 表示対象の結果。
    let result: FishingResult
    /// 再挑戦アクション。
    let onRetry: () -> Void
    /// 釣り場を出るアクション。
    let onClose: () -> Void

    var body: some View {
        GeometryReader { geometry in
            ScrollView {
                VStack(spacing: 14) {
                    switch result {
                    case let .success(catchRecord, isNewRecord, isNewFish):
                        successContent(catchRecord, isNewRecord: isNewRecord, isNewFish: isNewFish)
                    case .failure:
                        Text("fishing.result.failure")
                            .font(.system(.largeTitle, design: .rounded, weight: .heavy))
                            .foregroundStyle(GameTheme.warning)
                            .multilineTextAlignment(.center)
                            .padding(.vertical, 14)
                    }

                    actionButtons
                }
                .padding(18)
                .frame(maxWidth: 380)
                .background {
                    RoundedRectangle(cornerRadius: 28)
                        .fill(LinearGradient(
                            colors: [Color(red: 1, green: 0.99, blue: 0.94), Color(red: 0.76, green: 0.96, blue: 0.98)],
                            startPoint: .top, endPoint: .bottom
                        ))
                        .overlay(RoundedRectangle(cornerRadius: 28).strokeBorder(.white, lineWidth: 2))
                        .shadow(color: .black.opacity(0.25), radius: 14, y: 8)
                }
                .padding(16)
                .frame(maxWidth: .infinity, minHeight: geometry.size.height)
            }
        }
        .background { Color.black.opacity(0.40).ignoresSafeArea() }
        .task(id: result) {
            await revealResult()
        }
    }

    /// - Parameters:
    ///   - record: 今回釣れた魚と報酬。
    ///   - isNewRecord: 重さの自己記録を更新したか。
    ///   - isNewFish: 図鑑に初めて登録されたか。
    /// - Returns: 成功時のカード内容。
    private func successContent(_ record: CaughtFish, isNewRecord: Bool, isNewFish: Bool) -> some View {
        VStack(spacing: 10) {
            Text("fishing.result.success")
                .font(.system(.largeTitle, design: .rounded, weight: .black))
                .foregroundStyle(Color(red: 0.02, green: 0.30, blue: 0.69))
                .accessibilityAddTraits(.isHeader)

            Image(GameMaster.fish(id: record.fishId)?.displayImageName ?? "Fish")
                .resizable()
                .scaledToFit()
                .frame(height: 116)
                .frame(maxWidth: 280)
                .shadow(color: .black.opacity(0.20), radius: 4, y: 4)
                .overlay(alignment: .topTrailing) {
                    if isNewFish {
                        Image(systemName: "sparkles")
                            .font(.title2.bold())
                            .foregroundStyle(Color.orange)
                    }
                }
                .scaleEffect(showFish || reduceMotion ? 1 : 0.86)
                .opacity(showFish || reduceMotion ? 1 : 0)
                .accessibilityHidden(true)

            Text(LocalizedStringKey(record.fishName))
                .font(.system(.title, design: .rounded, weight: .black))
                .foregroundStyle(GameTheme.textPrimary)
                .multilineTextAlignment(.center)
            RarityStars(rarity: record.rarity)

            if isNewFish {
                Label("fishing.result.discovered", systemImage: "book.fill")
                    .font(.headline.bold())
                    .foregroundStyle(Color(red: 0.32, green: 0.20, blue: 0.05))
                    .padding(.horizontal, 16)
                    .padding(.vertical, 7)
                    .background(Color.yellow.gradient, in: Capsule())
                    .shadow(color: .orange.opacity(0.30), radius: 6, y: 2)
                    .scaleEffect(showDiscovery || reduceMotion ? 1 : 0.90)
                    .opacity(showDiscovery || reduceMotion ? 1 : 0)
                    .accessibilityIdentifier("fishing.result.discovery")
            } else if isNewRecord {
                Label("fishing.result.best", systemImage: "medal.fill")
                    .font(.subheadline.bold())
                    .foregroundStyle(GameTheme.textPrimary)
            }

            stats(record)
                .opacity(showStats || reduceMotion ? 1 : 0)
        }
    }

    /// - Parameter record: 重さと獲得コインを表示する釣果。
    /// - Returns: 横並びの集計と、文字サイズが大きい場合の縦並び。
    private func stats(_ record: CaughtFish) -> some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 14) {
                weight(record)
                Divider().frame(height: 38)
                coins(record)
            }
            VStack(spacing: 8) {
                weight(record)
                Divider()
                coins(record)
            }
        }
        .padding(10)
        .background(.white.opacity(0.72), in: RoundedRectangle(cornerRadius: 16))
    }

    /// - Parameter record: 表示する重量を持つ釣果。
    /// - Returns: ラベルと重量。
    private func weight(_ record: CaughtFish) -> some View {
        VStack(spacing: 4) {
            Text("fishing.result.weight").font(.subheadline.bold())
            Text(record.weight.formattedWeight)
                .font(.title2.bold().monospacedDigit())
                .accessibilityIdentifier("fishing.result.catchWeight")
        }
        .foregroundStyle(GameTheme.textPrimary)
        .frame(maxWidth: .infinity)
    }

    /// - Parameter record: 獲得コイン数を持つ釣果。
    /// - Returns: ラベルと獲得コイン。
    private func coins(_ record: CaughtFish) -> some View {
        VStack(spacing: 4) {
            Text("fishing.result.reward").font(.subheadline.bold())
            HStack(spacing: 5) {
                Image("Coin")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 22, height: 22)
                    .accessibilityHidden(true)
                Text("+\(record.rewardCoin)")
                    .font(.title2.bold().monospacedDigit())
                    .accessibilityIdentifier("fishing.result.catchCoins")
            }
        }
        .foregroundStyle(GameTheme.textPrimary)
        .frame(maxWidth: .infinity)
    }

    /// 再挑戦を強調し、釣り場を出る操作をその下に置く。
    private var actionButtons: some View {
        VStack(spacing: 7) {
            Button(action: onRetry) {
                Text("fishing.result.retry")
                    .font(.system(.title3, design: .rounded, weight: .black))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, minHeight: 52)
                    .background {
                        Capsule()
                            .fill(LinearGradient(colors: [
                                Color(red: 0.04, green: 0.49, blue: 0.83),
                                Color(red: 0.01, green: 0.23, blue: 0.73)
                            ], startPoint: .top, endPoint: .bottom))
                            .overlay(Capsule().strokeBorder(.white.opacity(0.9), lineWidth: 2))
                    }
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("fishing.result.retry")

            Button(action: onClose) {
                Text("fishing.result.leave")
                    .font(.headline.bold())
                    .foregroundStyle(GameTheme.textPrimary)
                    .padding(.horizontal, 22)
                    .frame(minHeight: 44)
                    .background(.white.opacity(0.85), in: Capsule())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("fishing.result.leave")
        }
    }

    /// 魚、重さと報酬、初釣果の順に短く表示する。
    private func revealResult() async {
        guard case .success = result, !reduceMotion else { return }
        showFish = false
        showStats = false
        showDiscovery = false
        withAnimation(.easeOut(duration: 0.18)) { showFish = true }
        do {
            try await Task.sleep(for: .milliseconds(110))
            withAnimation(.easeOut(duration: 0.16)) { showStats = true }
            try await Task.sleep(for: .milliseconds(110))
            withAnimation(.easeOut(duration: 0.16)) { showDiscovery = true }
        } catch {
            // 結果画面を閉じたときは途中の演出を終了する。
        }
    }
}
