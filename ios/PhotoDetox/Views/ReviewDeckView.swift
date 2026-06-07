import SwiftUI

struct ReviewDeckView: View {
    @EnvironmentObject private var appState: AppState
    let mode: ReviewMode

    var body: some View {
        ZStack {
            AppBackdrop()

            VStack(spacing: 16) {
                header

                if appState.permissionDenied {
                    permissionBanner
                }

                if appState.isLoadingItems {
                    loadingState
                } else if let item = appState.sampleItems.first {
                    PhotoCardView(item: item, mode: mode)
                        .transition(.scale.combined(with: .opacity))

                    actionBar(for: item)
                } else {
                    emptyState
                }

                Spacer(minLength: 0)
            }
            .padding()
        }
        .navigationTitle(mode.title)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .task {
            await appState.loadItems(for: mode)
        }
    }

    private var header: some View {
        SurfaceCard {
            HStack(alignment: .top, spacing: 14) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(mode.title)
                        .font(.title2.bold())
                        .foregroundStyle(.white)
                    Text("每次只处理一张，目标是让决定更轻。")
                        .font(.callout)
                        .foregroundStyle(.white.opacity(0.72))
                }

                Spacer()

                Text("\(appState.sampleItems.count)")
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Color.white.opacity(0.08), in: Capsule())
            }
        }
    }

    private var loadingState: some View {
        SurfaceCard {
            VStack(spacing: 14) {
                ProgressView()
                    .tint(.white)
                Text("正在从相册加载照片")
                    .foregroundStyle(.white)
                Text("第一次打开会请求照片权限。")
                    .font(.footnote)
                    .foregroundStyle(.white.opacity(0.65))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 40)
        }
    }

    private var permissionBanner: some View {
        SurfaceCard {
            HStack(spacing: 12) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(.yellow)
                VStack(alignment: .leading, spacing: 4) {
                    Text("照片权限未完全开启")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white)
                    Text("目前会先用示例数据展示界面。")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.7))
                }
                Spacer()
            }
        }
    }

    private var emptyState: some View {
        SurfaceCard {
            VStack(spacing: 14) {
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 48))
                    .foregroundStyle(.green)
                Text("这一批已经处理完了")
                    .font(.headline)
                    .foregroundStyle(.white)
                Text("你今天已经把相册往前推进了一点。")
                    .font(.callout)
                    .foregroundStyle(.white.opacity(0.7))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 32)
        }
    }

    private func actionBar(for item: PhotoItem) -> some View {
        HStack(spacing: 12) {
            RoundActionButton(title: "收藏", systemImage: "heart.fill", tint: .pink) {
                appState.handleFavorite(item)
            }

            RoundActionButton(title: "删除", systemImage: "trash.fill", tint: .red) {
                appState.handleDelete(item)
            }

            RoundActionButton(title: "跳过", systemImage: "forward.end.fill", tint: .gray) {
                appState.handleSkip(item)
            }
        }
    }
}

struct RoundActionButton: View {
    let title: String
    let systemImage: String
    let tint: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: systemImage)
                    .font(.headline.weight(.semibold))
                Text(title)
                    .font(.footnote.weight(.semibold))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .foregroundStyle(.white)
            .background(tint.opacity(0.18), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(tint.opacity(0.35), lineWidth: 1)
            )
        }
    }
}
