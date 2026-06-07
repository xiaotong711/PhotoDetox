import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackdrop()

                Form {
                    Section {
                        Toggle("每周提醒", isOn: $appState.weeklyReminderEnabled)
                        Stepper("小时：\(appState.weeklyReminderHour)", value: $appState.weeklyReminderHour, in: 0...23)
                        Stepper("分钟：\(String(format: "%02d", appState.weeklyReminderMinute))", value: $appState.weeklyReminderMinute, in: 0...55, step: 5)
                    } header: {
                        Text("周提醒")
                    } footer: {
                        Text("默认在周日晚上提醒你处理最近 7 天照片。")
                    }

                    Section {
                        Toggle("开启旧照提醒", isOn: $appState.archiveReminderEnabled)
                        Stepper("回看 \(appState.archiveDaysBack) 天以前", value: $appState.archiveDaysBack, in: 30...365, step: 30)
                        Stepper("每次处理 \(appState.batchSize) 张", value: $appState.batchSize, in: 10...100, step: 10)
                    } header: {
                        Text("旧照清理")
                    } footer: {
                        Text("建议分批处理，不要一次把所有旧照片都丢给你。")
                    }

                    Section {
                        Button("立即刷新提醒") {
                            Task { await appState.refreshNotifications() }
                        }
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("设置")
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }
}

