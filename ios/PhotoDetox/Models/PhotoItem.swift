import Foundation
import UIKit

struct PhotoItem: Identifiable, Hashable {
    let id: String
    let assetIdentifier: String?
    let createdAt: Date
    let title: String
    let subtitle: String
    let estimatedSizeMB: Double
    let thumbnailImage: UIImage?
    let isFavorite: Bool

    init(
        id: String = UUID().uuidString,
        assetIdentifier: String? = nil,
        createdAt: Date,
        title: String,
        subtitle: String,
        estimatedSizeMB: Double,
        thumbnailImage: UIImage? = nil,
        isFavorite: Bool = false
    ) {
        self.id = id
        self.assetIdentifier = assetIdentifier
        self.createdAt = createdAt
        self.title = title
        self.subtitle = subtitle
        self.estimatedSizeMB = estimatedSizeMB
        self.thumbnailImage = thumbnailImage
        self.isFavorite = isFavorite
    }

    static func == (lhs: PhotoItem, rhs: PhotoItem) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

extension PhotoItem {
    static let mockWeekly: [PhotoItem] = [
        PhotoItem(
            assetIdentifier: nil,
            createdAt: .now,
            title: "本周封面照",
            subtitle: "最近 7 天",
            estimatedSizeMB: 3.4,
            thumbnailImage: UIImage(systemName: "photo.fill"),
            isFavorite: false
        ),
        PhotoItem(
            assetIdentifier: nil,
            createdAt: .now,
            title: "会议截图",
            subtitle: "最近 7 天",
            estimatedSizeMB: 1.2,
            thumbnailImage: UIImage(systemName: "rectangle.on.rectangle"),
            isFavorite: false
        )
    ]

    static let mockArchive: [PhotoItem] = [
        PhotoItem(
            assetIdentifier: nil,
            createdAt: .now.addingTimeInterval(-60 * 60 * 24 * 90),
            title: "三个月前",
            subtitle: "旧照",
            estimatedSizeMB: 4.1,
            thumbnailImage: UIImage(systemName: "photo.fill"),
            isFavorite: false
        ),
        PhotoItem(
            assetIdentifier: nil,
            createdAt: .now.addingTimeInterval(-60 * 60 * 24 * 180),
            title: "半年前",
            subtitle: "旧照",
            estimatedSizeMB: 5.6,
            thumbnailImage: UIImage(systemName: "photo.fill"),
            isFavorite: false
        )
    ]
}

