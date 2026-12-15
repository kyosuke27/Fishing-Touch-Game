import SwiftUI

/// 釣り場と、未解放の場合は必要な図鑑の進捗を表示する。
struct FishingSpotPicker: View {
    /// 選択画面を閉じる処理。
    @Environment(\.dismiss) private var dismiss
    /// 各釣り場の選択可否。
    let accesses: [FishingSpotAccess]
    /// 選べる釣り場をタップしたときの処理。
    let onSelect: (FishingSpot) -> Void

    var body: some View {
        NavigationStack {
            List(accesses) { access in
                Button {
                    guard access.isUnlocked else { return }
                    onSelect(access.spot)
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(access.spot.displayName)
                                .font(.headline)
                                .foregroundStyle(access.isUnlocked ? Color.accentColor : Color.primary)
                            if !access.isUnlocked {
                                Text("図鑑 \(access.discoveredFishCount)/\(access.requiredFishCount) 種")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        Spacer()
                        Image(systemName: access.isUnlocked ? "chevron.right" : "lock.fill")
                            .foregroundStyle(access.isUnlocked ? Color.accentColor : Color.secondary)
                            .accessibilityHidden(true)
                    }
                    .padding(.vertical, 6)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(!access.isUnlocked)
                .accessibilityIdentifier("fishing.spot.\(access.id)")
            }
            .navigationTitle("fishing.spot.choose")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("common.close") { dismiss() }
                }
            }
        }
    }
}
