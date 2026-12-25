import AppIntents
import SwiftUI
import WidgetKit

struct RipCordEntry: TimelineEntry {
  let date: Date
}

struct RipCordProvider: TimelineProvider {
  func placeholder(in context: Context) -> RipCordEntry {
    RipCordEntry(date: Date())
  }

  func getSnapshot(in context: Context, completion: @escaping (RipCordEntry) -> Void) {
    completion(RipCordEntry(date: Date()))
  }

  func getTimeline(in context: Context, completion: @escaping (Timeline<RipCordEntry>) -> Void) {
    completion(Timeline(entries: [RipCordEntry(date: Date())], policy: .never))
  }
}

struct RipCordWidgetView: View {
  var entry: RipCordEntry
  @Environment(\.widgetFamily) private var family

  var body: some View {
    switch family {
    case .accessoryCircular:
      ZStack {
        AccessoryWidgetBackground()
        Image(systemName: "bolt.fill")
          .font(.title2)
      }
      .widgetURL(activateURL)
    case .accessoryRectangular:
      HStack {
        Image(systemName: "bolt.fill")
        Text("Pull Rip-Cord")
          .font(.headline)
      }
      .widgetURL(activateURL)
    case .accessoryInline:
      Label("Pull Rip-Cord", systemImage: "bolt.fill")
        .widgetURL(activateURL)
    default:
      VStack(spacing: 8) {
        Image(systemName: "bolt.fill")
          .font(.largeTitle)
        Text("Pull Rip-Cord")
          .font(.headline)
          .multilineTextAlignment(.center)
      }
      .foregroundStyle(.white)
      .frame(maxWidth: .infinity, maxHeight: .infinity)
      .widgetURL(activateURL)
    }
  }

  private var activateURL: URL {
    URL(string: "ripcord://activate?source=widget")!
  }
}

struct RipCordWidget: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: "RipCordWidget", provider: RipCordProvider()) { entry in
      if #available(iOS 17.0, *) {
        RipCordWidgetView(entry: entry)
          .containerBackground(for: .widget) {
            Color(red: 0.106, green: 0.420, blue: 0.290)
          }
      } else {
        RipCordWidgetView(entry: entry)
          .padding()
          .background(Color(red: 0.106, green: 0.420, blue: 0.290))
      }
    }
    .configurationDisplayName("Rip-Cord")
    .description("One tap to interrupt a phone-checking urge.")
    .supportedFamilies(supportedFamilies)
  }

  private var supportedFamilies: [WidgetFamily] {
    if #available(iOS 16.0, *) {
      return [
        .systemSmall,
        .accessoryCircular,
        .accessoryRectangular,
        .accessoryInline,
      ]
    }
    return [.systemSmall]
  }
}

@available(iOS 18.0, *)
struct PullRipCordControlIntent: AppIntent {
  static var title: LocalizedStringResource = "Pull Rip-Cord"
  static var openAppWhenRun = true

  func perform() async throws -> some IntentResult & OpensIntent {
    .result(opensIntent: OpenURLIntent(URL(string: "ripcord://activate?source=tile")!))
  }
}

@available(iOS 18.0, *)
struct RipCordControl: ControlWidget {
  var body: some ControlWidgetConfiguration {
    StaticControlConfiguration(kind: "RipCordControl") {
      ControlWidgetButton(action: PullRipCordControlIntent()) {
        Label("Rip-Cord", systemImage: "bolt.fill")
      }
    }
    .displayName("Rip-Cord")
    .description("Pull Rip-Cord from Control Center.")
  }
}

@main
struct RipCordWidgetBundle: WidgetBundle {
  var body: some Widget {
    RipCordWidget()
    if #available(iOS 18.0, *) {
      RipCordControl()
    }
  }
}
