import SwiftUI

struct StatsView: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackdrop()

                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        summary
                        grid
                    }
                    .padding()
                }
            }
            .navigationTitle("统计")
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }

    private var summary: some View {
        SurfaceCard {
            VStack(alignment: .leading, spacing: 10) {
                Text("整理反馈")
                    .font(.headline)
                    .foregroundStyle(.white.opacity(0.9))

                Text("每次把一点点照片清掉，都会让相册慢慢变轻。")
                    .font(.callout)
                    .foregroundStyle(.white.opacity(0.7))
            }
        }
    }

    private var grid: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                AccentPill(title: "本周处理", value: "\(appState.weeklyProcessedCount) 张")
                AccentPill(title: "本周收藏", value: "\(appState.weeklyFavoritedCount) 张")
            }

            HStack(spacing: 12) {
                AccentPill(title: "本周删除", value: "\(appState.weeklyDeletedCount) 张")
                AccentPill(title: "释放空间", value: String(format: "%.1f MB", appState.storageFreedMB))
            }
        }
    }
}

