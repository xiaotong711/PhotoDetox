import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackdrop()

                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        hero
                        quickActions
                        metrics
                    }
                    .padding()
                }
            }
            .navigationTitle("KeepOne")
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }

    private var hero: some View {
        SurfaceCard {
            VStack(alignment: .leading, spacing: 14) {
                Text("把相册整理成周常")
                    .font(.largeTitle.bold())
                    .foregroundStyle(.white)

                Text("每周看一小批，旧照分批清，留下值得保留的回忆。")
                    .foregroundStyle(.white.opacity(0.78))
                    .font(.callout)

                HStack(spacing: 10) {
                    Label("周日提醒", systemImage: "bell.badge.fill")
                    Label("旧照分批", systemImage: "archivebox.fill")
                }
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.white.opacity(0.9))
                .padding(.top, 2)
            }
        }
    }

    private var quickActions: some View {
        VStack(spacing: 12) {
            NavigationLink {
                ReviewDeckView(mode: .weekly)
            } label: {
                actionTile(
                    title: "整理本周",
                    subtitle: "最近 7 天的新照片",
                    icon: "calendar.badge.clock",
                    tint: .orange
                )
            }

            NavigationLink {
                ReviewDeckView(mode: .archive)
            } label: {
                actionTile(
                    title: "整理旧照",
                    subtitle: "分批处理存量照片",
                    icon: "photo.stack",
                    tint: .cyan
                )
            }
        }
    }

    private var metrics: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                AccentPill(title: "下次提醒", value: appState.nextReminderText)
                AccentPill(title: "待处理", value: "\(appState.sampleItems.count) 张")
            }

            HStack(spacing: 12) {
                AccentPill(title: "本周删除", value: "\(appState.weeklyDeletedCount) 张")
                AccentPill(title: "释放空间", value: String(format: "%.1f MB", appState.storageFreedMB))
            }
        }
    }

    private func actionTile(title: String, subtitle: String, icon: String, tint: Color) -> some View {
        SurfaceCard {
            HStack(spacing: 16) {
                ZStack {
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .fill(tint.opacity(0.2))
                    Image(systemName: icon)
                        .font(.system(size: 26, weight: .semibold))
                        .foregroundStyle(tint)
                }
                .frame(width: 60, height: 60)

                VStack(alignment: .leading, spacing: 6) {
                    Text(title)
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(.white)
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.7))
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.bold))
                    .foregroundStyle(.white.opacity(0.5))
            }
        }
    }
}
