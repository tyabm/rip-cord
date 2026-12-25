import AppIntents
import Foundation

/// Shortcuts, Siri, and the Action Button use this to open a pull.
struct PullRipCordIntent: AppIntent {
  static var title: LocalizedStringResource = "Pull Rip-Cord"
  static var description = IntentDescription("Interrupt a phone-checking urge.")
  static var openAppWhenRun = true

  func perform() async throws -> some IntentResult {
    ActivationBridge.shared.capturePendingShortcut(source: "deepLink")
    return .result()
  }
}

struct RipCordShortcuts: AppShortcutsProvider {
  static var appShortcuts: [AppShortcut] {
    AppShortcut(
      intent: PullRipCordIntent(),
      phrases: [
        "Pull \(.applicationName)",
        "Rip cord with \(.applicationName)",
      ],
      shortTitle: "Pull Rip-Cord",
      systemImageName: "bolt.fill"
    )
  }
}
