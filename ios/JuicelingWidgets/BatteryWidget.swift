import SwiftUI
import WidgetKit

/// Home screen / StandBy / lock screen battery widget. Data is written by the app (home_widget).
struct BatteryEntry: TimelineEntry {
  let date: Date
  let level: Int
  let charging: Bool
  let name: String
  let accent: Color
  let accent2: Color
}

struct BatteryProvider: TimelineProvider {
  func read() -> BatteryEntry {
    let d = sharedDefault
    return BatteryEntry(
      date: Date(),
      level: d.object(forKey: "level") as? Int ?? 80,
      charging: d.bool(forKey: "charging"),
      name: d.string(forKey: "name") ?? "Juiceling",
      accent: Color(hex: d.string(forKey: "accent") ?? "39E6A0"),
      accent2: Color(hex: d.string(forKey: "accent2") ?? "4FC3FF", fallback: .cyan)
    )
  }

  func placeholder(in context: Context) -> BatteryEntry { read() }
  func getSnapshot(in context: Context, completion: @escaping (BatteryEntry) -> Void) { completion(read()) }
  func getTimeline(in context: Context, completion: @escaping (Timeline<BatteryEntry>) -> Void) {
    completion(Timeline(entries: [read()], policy: .after(Date().addingTimeInterval(15 * 60))))
  }
}

struct BatteryWidgetView: View {
  @Environment(\.widgetFamily) var family
  let entry: BatteryEntry

  var body: some View {
    switch family {
    case .accessoryCircular:
      Gauge(value: Double(entry.level), in: 0...100) {
        Image(systemName: entry.charging ? "bolt.fill" : "battery.75")
      } currentValueLabel: {
        Text("\(entry.level)")
      }
      .gaugeStyle(.accessoryCircular)
    case .accessoryRectangular:
      HStack {
        Image(systemName: entry.charging ? "bolt.fill" : "battery.75")
        VStack(alignment: .leading) {
          Text("\(entry.level)%").font(.headline)
          Text(entry.name).font(.caption).lineLimit(1)
        }
      }
    default:
      HStack(spacing: 14) {
        NeonBattery(level: Double(entry.level) / 100, accent: entry.accent, accent2: entry.accent2)
          .frame(width: 40, height: 66)
        VStack(alignment: .leading, spacing: 2) {
          if entry.charging {
            Image(systemName: "bolt.fill").foregroundStyle(Color(red: 1, green: 0.85, blue: 0.3))
          }
          Text("\(entry.level)%")
            .font(.system(size: 34, weight: .light, design: .rounded))
            .monospacedDigit()
            .foregroundStyle(.white)
            .shadow(color: entry.accent, radius: 8)
          if family != .systemSmall {
            Text(entry.name).font(.caption.weight(.semibold)).foregroundStyle(.white.opacity(0.7)).lineLimit(1)
          }
        }
      }
    }
  }
}

struct BatteryWidget: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: "BatteryWidget", provider: BatteryProvider()) { entry in
      BatteryWidgetView(entry: entry)
        .containerBackground(for: .widget) {
          LinearGradient(colors: [.black, entry.accent.opacity(0.25)], startPoint: .top, endPoint: .bottom)
        }
    }
    .configurationDisplayName("Juiceling")
    .description("Battery level with your charging world colors.")
    .supportedFamilies([.systemSmall, .systemMedium, .accessoryCircular, .accessoryRectangular])
  }
}

@main
struct JuicelingWidgetsBundle: WidgetBundle {
  var body: some Widget {
    BatteryWidget()
    JuicelingLiveActivity()
  }
}
