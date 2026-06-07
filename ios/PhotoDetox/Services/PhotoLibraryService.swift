import Foundation
import Photos
import UIKit

final class PhotoLibraryService {
    func requestAuthorization() async -> Bool {
        let status = PHPhotoLibrary.authorizationStatus(for: .readWrite)
        switch status {
        case .authorized, .limited:
            return true
        case .notDetermined:
            let newStatus = await PHPhotoLibrary.requestAuthorization(for: .readWrite)
            return newStatus == .authorized || newStatus == .limited
        default:
            return false
        }
    }

    func fetchRecentPhotos(daysBack: Int, limit: Int) async -> [PhotoItem] {
        let startDate = Calendar.current.date(byAdding: .day, value: -daysBack, to: .now) ?? .now
        let assets = fetchAssets(from: startDate, to: .now, limit: limit)
        return await buildItems(from: assets)
    }

    func fetchArchivePhotos(daysBack: Int, limit: Int) async -> [PhotoItem] {
        let cutoff = Calendar.current.date(byAdding: .day, value: -daysBack, to: .now) ?? .now
        let assets = fetchAssets(from: .distantPast, to: cutoff, limit: limit)
        return await buildItems(from: assets)
    }

    func favorite(_ item: PhotoItem, isFavorite: Bool) async -> Bool {
        guard let asset = asset(for: item) else { return false }
        return await performChanges {
            let request = PHAssetChangeRequest(for: asset)
            request.isFavorite = isFavorite
        }
    }

    func delete(_ item: PhotoItem) async -> Bool {
        guard let asset = asset(for: item) else { return false }
        return await performChanges {
            PHAssetChangeRequest.deleteAssets([asset] as NSArray)
        }
    }

    private func fetchAssets(from startDate: Date, to endDate: Date, limit: Int) -> [PHAsset] {
        let options = PHFetchOptions()
        options.predicate = NSPredicate(format: "mediaType == %d AND creationDate >= %@ AND creationDate <= %@", PHAssetMediaType.image.rawValue, startDate as NSDate, endDate as NSDate)
        options.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: false)]
        options.fetchLimit = limit

        let result = PHAsset.fetchAssets(with: options)
        var items: [PHAsset] = []
        result.enumerateObjects { asset, _, _ in
            items.append(asset)
        }
        return items
    }

    private func buildItems(from assets: [PHAsset]) async -> [PhotoItem] {
        var items: [PhotoItem] = []
        items.reserveCapacity(assets.count)

        for asset in assets {
            let thumbnail = await requestThumbnail(for: asset, targetSize: CGSize(width: 900, height: 900))
            let createdAt = asset.creationDate ?? .now
            let subtitle = Self.formattedDate.string(from: createdAt)
            let title = asset.mediaSubtypes.contains(.photoScreenshot) ? "截图" : "照片"
            let estimatedSizeMB = estimateSizeMB(for: asset)

            items.append(
                PhotoItem(
                    assetIdentifier: asset.localIdentifier,
                    createdAt: createdAt,
                    title: title,
                    subtitle: subtitle,
                    estimatedSizeMB: estimatedSizeMB,
                    thumbnailImage: thumbnail,
                    isFavorite: asset.isFavorite
                )
            )
        }

        return items
    }

    private func requestThumbnail(for asset: PHAsset, targetSize: CGSize) async -> UIImage? {
        await withCheckedContinuation { continuation in
            let options = PHImageRequestOptions()
            options.deliveryMode = .highQualityFormat
            options.resizeMode = .fast
            options.isNetworkAccessAllowed = true

            var didResume = false
            PHImageManager.default().requestImage(
                for: asset,
                targetSize: targetSize,
                contentMode: .aspectFill,
                options: options
            ) { image, _ in
                guard !didResume else { return }
                didResume = true
                continuation.resume(returning: image)
            }
        }
    }

    private func estimateSizeMB(for asset: PHAsset) -> Double {
        let pixels = Double(asset.pixelWidth * asset.pixelHeight)
        return max(0.5, pixels / 1_000_000.0 * 0.35)
    }

    private func asset(for item: PhotoItem) -> PHAsset? {
        guard let identifier = item.assetIdentifier else { return nil }
        return PHAsset.fetchAssets(withLocalIdentifiers: [identifier], options: nil).firstObject
    }

    private func performChanges(_ changeBlock: @escaping () -> Void) async -> Bool {
        await withCheckedContinuation { continuation in
            PHPhotoLibrary.shared().performChanges(changeBlock) { success, _ in
                continuation.resume(returning: success)
            }
        }
    }

    private static let formattedDate: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter
    }()
}
