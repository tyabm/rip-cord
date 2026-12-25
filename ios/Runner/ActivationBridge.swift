import Flutter
import UIKit

/// Shared launch-link bridge used by the activation MethodChannel.
/// Widget, Control Center, Shortcuts, and `ripcord://` URLs all land here.
final class ActivationBridge {
  static let shared = ActivationBridge()

  static let channelName = "com.ripcord.rip_cord/activation"
  static let pendingLinkKey = "ripcord.pendingLink"

  private var channel: FlutterMethodChannel?
  private var initialLink: String?

  private init() {}

  func register(messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: Self.channelName, binaryMessenger: messenger)
    self.channel = channel
    channel.setMethodCallHandler { [weak self] call, result in
      guard let self else {
        result(FlutterMethodNotImplemented)
        return
      }
      switch call.method {
      case "getInitialLink":
        result(self.consumeInitialLink())
      case "openSideKeySettings":
        result(false)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  func capture(_ url: URL?) {
    guard let link = normalizedLink(from: url) else { return }
    if channel == nil {
      initialLink = link
      return
    }
    if initialLink == nil {
      initialLink = link
    }
    channel?.invokeMethod("onNewLink", arguments: link)
  }

  func capturePendingShortcut(source: String) {
    let link = "ripcord://activate?source=\(source)"
    UserDefaults.standard.set(link, forKey: Self.pendingLinkKey)
    capture(URL(string: link))
  }

  func consumePendingShortcut() {
    guard let link = UserDefaults.standard.string(forKey: Self.pendingLinkKey),
          !link.isEmpty
    else { return }
    UserDefaults.standard.removeObject(forKey: Self.pendingLinkKey)
    capture(URL(string: link))
  }

  private func consumeInitialLink() -> String? {
    consumePendingShortcut()
    let link = initialLink
    initialLink = nil
    return link
  }

  private func normalizedLink(from url: URL?) -> String? {
    guard let url else { return nil }
    let scheme = url.scheme?.lowercased() ?? ""
    if scheme == "ripcord" {
      return url.absoluteString
    }
    if url.path.contains("activate") {
      return url.absoluteString
    }
    return nil
  }
}
