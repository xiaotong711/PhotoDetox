import SwiftUI

struct PhotoCardView: View {
    let item: PhotoItem
    let mode: ReviewMode

    var body: some View {
        SurfaceCard {
            VStack(alignment: .leading, spacing: 14) {
                ZStack(alignment: .bottomLeading) {
                    photoSurface

                    LinearGradient(
                        colors: [.clear, .black.opacity(0.78)],
                        startPoint: .center,
                        endPoint: .bottom
                    )

                    VStack(alignment: .leading, spacing: 6) {
                        Text(item.title)
                            .font(.title2.bold())
                            .foregroundStyle(.white)
                        Text(item.subtitle)
                            .font(.callout)
                            .foregroundStyle(.white.opacity(0.8))
                    }
                    .padding(18)

                    if item.isFavorite {
                        Text("已收藏")
                            .font(.caption.weight(.semibold))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 7)
                            .background(.black.opacity(0.45), in: Capsule())
                            .foregroundStyle(.white)
                            .padding(16)
                            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                    }
                }
                .frame(height: 470)
                .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))

                HStack {
                    VStack(alignment: .leading, spacing: 5) {
                        Text(mode.title)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.secondary)
                        Text(item.createdAt.formatted(date: .abbreviated, time: .shortened))
                            .font(.headline.weight(.semibold))
                    }

                    Spacer()

                    VStack(alignment: .trailing, spacing: 5) {
                        Text("估算体积")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.secondary)
                        Text(String(format: "%.1f MB", item.estimatedSizeMB))
                            .font(.headline.weight(.semibold))
                    }
                }
            }
        }
    }

    private var photoSurface: some View {
        Group {
            if let thumbnail = item.thumbnailImage {
                Image(uiImage: thumbnail)
                    .resizable()
                    .scaledToFill()
            } else {
                LinearGradient(
                    colors: [Color.orange.opacity(0.7), Color.purple.opacity(0.5)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .overlay {
                    Image(systemName: "photo.fill")
                        .font(.system(size: 58, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.9))
                }
            }
        }
    }
}
