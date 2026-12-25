import Flutter
import UserNotifications

/// One local reminder per pull, about two hours later. Not repeated.
final class ExpectationNudge: NSObject, UNUserNotificationCenterDelegate {
  static let shared = ExpectationNudge()
  static let channelName = "com.ripcord.rip_cord/nudge"
  static let notificationId = "expectation_check"

  private override init() {
    super.init()
  }

  func register(messenger: FlutterBinaryMessenger) {
    UNUserNotificationCenter.current().delegate = self
    let channel = FlutterMethodChannel(name: Self.channelName, binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      switch call.method {
      case "requestPermission":
        self.requestPermission(result: result)
      case "schedule":
        guard
          let args = call.arguments as? [String: Any],
          let checkId = args["checkId"] as? String,
          let title = args["title"] as? String,
          let body = args["body"] as? String,
          let triggerAt = Self.millis(args["triggerAtMillis"])
        else {
          result(false)
          return
        }
        self.schedule(
          checkId: checkId,
          title: title,
          body: body,
          triggerAtMillis: triggerAt,
          result: result
        )
      case "cancel":
        let checkId = (call.arguments as? [String: Any])?["checkId"] as? String
        self.cancel(checkId: checkId)
        result(nil)
      case "cancelAll":
        self.cancelAll()
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    willPresent notification: UNNotification,
    withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
  ) {
    completionHandler([.banner, .sound, .list])
  }

  func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    didReceive response: UNNotificationResponse,
    withCompletionHandler completionHandler: @escaping () -> Void
  ) {
    ActivationBridge.shared.capture(URL(string: "ripcord://rate"))
    completionHandler()
  }

  private func requestPermission(result: @escaping FlutterResult) {
    UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { granted, _ in
      DispatchQueue.main.async {
        result(granted)
      }
    }
  }

  private func schedule(
    checkId: String,
    title: String,
    body: String,
    triggerAtMillis: Int64,
    result: @escaping FlutterResult
  ) {
    if checkId.isEmpty || body.isEmpty {
      result(false)
      return
    }
    let triggerAt = Date(timeIntervalSince1970: TimeInterval(triggerAtMillis) / 1000)
    let interval = triggerAt.timeIntervalSinceNow
    if interval <= 0 {
      result(false)
      return
    }

    UNUserNotificationCenter.current().getNotificationSettings { settings in
      let allowed =
        settings.authorizationStatus == .authorized
        || settings.authorizationStatus == .provisional
        || settings.authorizationStatus == .ephemeral
      guard allowed else {
        DispatchQueue.main.async { result(false) }
        return
      }

      self.cancelAll()
      let content = UNMutableNotificationContent()
      content.title = title
      content.body = body
      content.sound = .default
      content.userInfo = ["checkId": checkId, "link": "ripcord://rate"]

      let trigger = UNTimeIntervalNotificationTrigger(timeInterval: interval, repeats: false)
      let request = UNNotificationRequest(
        identifier: Self.notificationId,
        content: content,
        trigger: trigger
      )
      UNUserNotificationCenter.current().add(request) { error in
        DispatchQueue.main.async {
          result(error == nil)
        }
      }
    }
  }

  private func cancel(checkId: String?) {
    if checkId == nil || checkId?.isEmpty == true {
      cancelAll()
      return
    }
    UNUserNotificationCenter.current().getPendingNotificationRequests { requests in
      let match = requests.first { $0.identifier == Self.notificationId }
      let stored = match?.content.userInfo["checkId"] as? String
      if stored == nil || stored == checkId {
        self.cancelAll()
      }
    }
  }

  private func cancelAll() {
    let center = UNUserNotificationCenter.current()
    center.removePendingNotificationRequests(withIdentifiers: [Self.notificationId])
    center.removeDeliveredNotifications(withIdentifiers: [Self.notificationId])
  }

  private static func millis(_ raw: Any?) -> Int64? {
    if let value = raw as? Int64 { return value }
    if let value = raw as? Int { return Int64(value) }
    if let value = raw as? NSNumber { return value.int64Value }
    return nil
  }
}
