import SwiftUI
import UserNotifications

extension Notification.Name {
    static let tollOpenPay = Notification.Name("toll.open.pay")
}

@main
struct TollApp: App {
    @UIApplicationDelegateAdaptor(TollAppDelegate.self) private var delegate
    @StateObject private var model = AppModel()
    @StateObject private var subscriptions = SubscriptionStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(model)
                .environmentObject(subscriptions)
                .onOpenURL { url in
                    guard url.scheme == "toll" else { return }
                    Task {
                        await model.reloadFromDisk(subscriptions: subscriptions)
                        model.wantsPay = true
                    }
                }
        }
    }
}

final class TollAppDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        UNUserNotificationCenter.current().delegate = self
        return true
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse) async {
        NotificationCenter.default.post(name: .tollOpenPay, object: nil)
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification) async -> UNNotificationPresentationOptions {
        [.banner, .sound]
    }
}
