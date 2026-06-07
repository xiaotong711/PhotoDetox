import Foundation
import SwiftUI

enum ReviewMode: String, CaseIterable, Identifiable, Equatable {
    case weekly
    case archive

    var id: String { rawValue }

    var title: String {
        switch self {
        case .weekly:
            return "本周整理"
        case .archive:
            return "旧照清理"
        }
    }
}

@MainActor
final class AppState: ObservableObject {
    @Published var weeklyReminderEnabled: Bool = true
    @Published var archiveReminderEnabled: Bool = true
    @Published var weeklyReminderHour: Int = 21
    @Published var weeklyReminderMinute: Int = 0
    @Published var archiveDaysBack: Int = 30
    @Published var batchSize: Int = 30

    @Published var weeklyProcessedCount: Int = 0
    @Published var weeklyDeletedCount: Int = 0
    @Published var weeklyFavoritedCount: Int = 0
    @Published var storageFreedMB: Double = 0

    @Published var sampleItems: [PhotoItem] = []
    @Published var isLoadingItems: Bool = false
    @Published var permissionDenied: Bool = false

    private let photoLibraryService = PhotoLibraryService()
    private let notificationScheduler = NotificationScheduler()

    var nextReminderText: String {
        String(format: "周日 %02d:%02d", weeklyReminderHour, weeklyReminderMinute)
    }

    func loadWeeklyItems() {
        Task { await loadItems(for: .weekly) }
    }

    func loadArchiveItems() {
        Task { await loadItems(for: .archive) }
    }

    func loadItems(for mode: ReviewMode) async {
        isLoadingItems = true
        permissionDenied = false

        let authorized = await photoLibraryService.requestAuthorization()
        guard authorized else {
            sampleItems = mode == .weekly ? PhotoItem.mockWeekly : PhotoItem.mockArchive
            permissionDenied = true
            isLoadingItems = false
            return
        }

        let fetchedItems: [PhotoItem]
        switch mode {
        case .weekly:
            fetchedItems = await photoLibraryService.fetchRecentPhotos(daysBack: 7, limit: batchSize)
        case .archive:
            fetchedItems = await photoLibraryService.fetchArchivePhotos(daysBack: archiveDaysBack, limit: batchSize)
        }

        sampleItems = fetchedItems.isEmpty ? (mode == .weekly ? PhotoItem.mockWeekly : PhotoItem.mockArchive) : fetchedItems
        isLoadingItems = false
    }

    func handleFavorite(_ item: PhotoItem) {
        Task {
            let success: Bool
            if item.assetIdentifier != nil {
                success = await photoLibraryService.favorite(item, isFavorite: true)
            } else {
                success = true
            }

            guard success else { return }

            await MainActor.run {
                weeklyProcessedCount += 1
                weeklyFavoritedCount += 1
                removeItem(item)
            }
        }
    }

    func handleDelete(_ item: PhotoItem) {
        Task {
            let success: Bool
            if item.assetIdentifier != nil {
                success = await photoLibraryService.delete(item)
            } else {
                success = true
            }

            guard success else { return }

            await MainActor.run {
                weeklyProcessedCount += 1
                weeklyDeletedCount += 1
                storageFreedMB += item.estimatedSizeMB
                removeItem(item)
            }
        }
    }

    func handleSkip(_ item: PhotoItem) {
        removeItem(item)
    }

    func refreshNotifications() async {
        guard await notificationScheduler.requestAuthorization() else { return }
        if weeklyReminderEnabled {
            await notificationScheduler.scheduleWeeklyReminder(
                weekday: 1,
                hour: weeklyReminderHour,
                minute: weeklyReminderMinute
            )
        }

        if archiveReminderEnabled {
            await notificationScheduler.scheduleArchiveReminder(
                dayOfMonth: 1,
                hour: 21,
                minute: 0
            )
        }
    }

    private func removeItem(_ item: PhotoItem) {
        sampleItems.removeAll { $0.id == item.id }
    }
}
