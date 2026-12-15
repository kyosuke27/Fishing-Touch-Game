import SwiftUI

/// 景色から釣り場を選び、未解放の釣り場は図鑑の進み具合を確認する。
struct FishingSpotPicker: View {
    /// 釣り場を選ばずにシートを閉じる操作。
    @Environment(\.dismiss) private var dismiss
    /// シートの背景色と操作色に使う外観設定。
    @Environment(\.colorScheme) private var colorScheme

    /// 釣り場ごとの解放状態。
    let accesses: [FishingSpotAccess]
    /// 解放済みのカードを選んだときに、選んだ釣り場を親画面へ渡す。
    let onSelect: (FishingSpot) -> Void

    /// モーダルの背景色。暗い外観ではシステムの背景色を使う。
    private var sheetColor: Color {
        colorScheme == .dark ? Color(uiColor: .systemGroupedBackground) : Color(red: 0.98, green: 0.95, blue: 0.90)
    }

    /// 選択できる操作と進捗バーに共通して使う色。
    private var actionColor: Color {
        colorScheme == .dark ? .mint : Color(red: 0.02, green: 0.38, blue: 0.34)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    ForEach(accesses) { access in
                        spotCard(access)
                    }
                }
                .frame(maxWidth: 480)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity)
            }
            .background(sheetColor)
            .navigationTitle("fishing.spot.choose")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(sheetColor, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Color.primary)
                            .frame(minWidth: 44, minHeight: 44)
                            .contentShape(Rectangle())
                    }
                    .accessibilityLabel(Text("common.close"))
                }
            }
        }
    }

    /// - Parameter access: 表示する釣り場と解放状態。
    /// - Returns: 景色と操作をまとめた釣り場カード。
    private func spotCard(_ access: FishingSpotAccess) -> some View {
        Button {
            onSelect(access.spot)
        } label: {
            VStack(alignment: .leading, spacing: 0) {
                GeometryReader { geometry in
                    // 縦長の背景から、奥の景色と水面が一緒に写る高さを切り出す。
                    Image(access.spot.backgroundImageName)
                        .resizable()
                        .scaledToFill()
                        .frame(width: geometry.size.width, height: geometry.size.height, alignment: .top)
                        .offset(y: -geometry.size.width * 0.44)
                }
                .frame(height: 110)
                .clipped()
                .overlay {
                    if !access.isUnlocked {
                        Color.black.opacity(0.28)
                        Image(systemName: "lock.fill")
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(.white)
                            .padding(12)
                            .background(.black.opacity(0.55), in: Circle())
                    }
                }
                .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 8) {
                    // 名前と操作が横に収まらないときは、操作を次の行へ送る。
                    ViewThatFits(in: .horizontal) {
                        HStack {
                            spotName(access)
                            Spacer(minLength: 8)
                            if access.isUnlocked {
                                fishHere
                            }
                        }
                        VStack(alignment: .leading, spacing: 6) {
                            spotName(access)
                            if access.isUnlocked {
                                fishHere
                            }
                        }
                    }
                    if !access.isUnlocked {
                        Text("fishing.spot.unlock.requirement \(access.requiredFishCount)")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        unlockProgress(access)
                    }
                }
                .padding(12)
            }
            .background(Color(uiColor: .secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .shadow(color: .black.opacity(0.14), radius: 3, y: 2)
            .contentShape(RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(FishingSpotCardButtonStyle())
        .disabled(!access.isUnlocked)
        .accessibilityIdentifier("fishing.spot.\(access.id)")
    }

    /// - Parameter access: 釣り場名の表示に使う選択肢。
    /// - Returns: 画面の言語で表示するカードの見出し。
    private func spotName(_ access: FishingSpotAccess) -> some View {
        Text(access.spot.displayName)
            .font(.headline)
            .foregroundStyle(Color.primary)
    }

    /// カードを選ぶと釣りが始まることを示すラベル。
    private var fishHere: some View {
        HStack(spacing: 4) {
            Text("fishing.spot.fishHere")
                .font(.subheadline.weight(.semibold))
            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .accessibilityHidden(true)
        }
        .foregroundStyle(actionColor)
    }

    /// - Parameter access: 現在の登録数と解放に必要な登録数。
    /// - Returns: 読み上げ可能な進捗の文字と、1種類につき1区切りのバー。
    private func unlockProgress(_ access: FishingSpotAccess) -> some View {
        HStack(spacing: 10) {
            Text("図鑑 \(access.discoveredFishCount)/\(access.requiredFishCount) 種")
                .font(.subheadline.weight(.semibold).monospacedDigit())
                .foregroundStyle(Color.primary)
                .fixedSize(horizontal: true, vertical: false)
            HStack(spacing: 4) {
                ForEach(0..<access.requiredFishCount, id: \.self) { index in
                    Capsule()
                        .fill(index < access.discoveredFishCount ? actionColor : Color.secondary.opacity(0.25))
                        .frame(height: 7)
                }
            }
            .accessibilityHidden(true)
        }
    }
}

/// 未解放時も写真と説明を読み取れるようにし、タップ中のカードだけを薄くする。
private struct FishingSpotCardButtonStyle: ButtonStyle {
    /// - Parameter configuration: カードの内容とタップ中かどうかを含む設定。
    /// - Returns: タップ中に反応するカード。
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.opacity(configuration.isPressed ? 0.86 : 1)
    }
}
