import BackgroundTasks
import Foundation
import UIKit

@MainActor
final class AppDelegate: NSObject, UIApplicationDelegate {
    weak var appViewModel: AppViewModel?

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        BGTaskScheduler.shared.register(forTaskWithIdentifier: AppConfig.backgroundRefreshTaskID, using: nil) { [weak self] task in
            guard let task = task as? BGAppRefreshTask else { return }
            self?.handleAppRefresh(task)
        }

        scheduleAppRefresh()
        return true
    }

    func applicationDidEnterBackground(_ application: UIApplication) {
        scheduleAppRefresh()
    }

    private func handleAppRefresh(_ task: BGAppRefreshTask) {
        scheduleAppRefresh()

        let workItem = Task {
            guard let appViewModel else {
                task.setTaskCompleted(success: false)
                return
            }

            let success = await appViewModel.performBackgroundRefresh()
            task.setTaskCompleted(success: success)
        }

        task.expirationHandler = {
            workItem.cancel()
        }
    }

    private func scheduleAppRefresh() {
        let request = BGAppRefreshTaskRequest(identifier: AppConfig.backgroundRefreshTaskID)
        request.earliestBeginDate = nextRunDateAt8AM()

        do {
            try BGTaskScheduler.shared.submit(request)
        } catch {
            // Intentionally ignored; the app can still refresh when foregrounded.
        }
    }

    private func nextRunDateAt8AM() -> Date {
        let calendar = Calendar.current
        let now = Date()

        var target = calendar.date(bySettingHour: 8, minute: 0, second: 0, of: now) ?? now
        if target <= now {
            target = calendar.date(byAdding: .day, value: 1, to: target) ?? now
        }
        return target
    }
}
