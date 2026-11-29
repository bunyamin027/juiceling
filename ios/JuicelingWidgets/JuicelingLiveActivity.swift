import ActivityKit
import SwiftUI
import WidgetKit

// Must be named exactly like this for the live_activities plugin.
struct LiveActivitiesAppAttributes: ActivityAttributes, Identifiable {
  public typealias LiveDeliveryData = ContentState
  public struct ContentState: Codable, Hashable {}
  var id = UUID()
}

extension LiveActivitiesAppAttributes {
  func prefixedKey(_ key: String) -> String { "\(id)_\(key)" }
}

/// Values written by Flutter (lib/core/live_charge.dart).
struct ChargeSnapshot {
  let level: Int
  let name: String
  let accent: Color
  let accent2: Color
  /// Virtual start and estimated full time: progress over this interval matches the battery level,
  /// so the system can keep animating it while the app is suspended.
  let fillStart: Date
  let fullAt: Date

  init(_ attrs: LiveActivitiesAppAttributes) {
    let d = sharedDefault
    level = d.integer(forKey: attrs.prefixedKey("level"))
    name = d.string(forKey: attrs.prefixedKey("name")) ?? "Juiceling"
    accent = Color(hex: d.string(forKey: attrs.prefixedKey("accent")) ?? "39E6A0")
    accent2 = Color(hex: d.string(forKey: attrs.prefixedKey("accent2")) ?? "4FC3FF", fallback: .cyan)
    let now = Date()
    let s = d.double(forKey: attrs.prefixedKey("fillStart"))
    let f = d.double(forKey: attrs.prefixedKey("fullAt"))
    fillStart = s > 0 ? Date(timeIntervalSince1970: s / 1000) : now
    fullAt = f > 0 ? Date(timeIntervalSince1970: f / 1000) : now.addingTimeInterval(3600)
  }

  var range: ClosedRange<Date> { fillStart...max(fullAt, fillStart.addingTimeInterval(60)) }
  var isFull: Bool { level >= 100 || fullAt <= Date() }
}

struct ChargeRing: View {
  let snap: ChargeSnapshot
  var lineWidth: CGFloat = 5

  var body: some View {
    ProgressView(timerInterval: snap.range, countsDown: false, label: { EmptyView() }, currentValueLabel: { EmptyView() })
      .progressViewStyle(.circular)
      .tint(snap.accent)
  }
}

struct JuicelingLiveActivity: Widget {
  var body: some WidgetConfiguration {
    ActivityConfiguration(for: LiveActivitiesAppAttributes.self) { context in
      let snap = ChargeSnapshot(context.attributes)
      LockScreenView(snap: snap)
        .activityBackgroundTint(Color.black.opacity(0.85))
        .activitySystemActionForegroundColor(snap.accent)
    } dynamicIsland: { context in
      let snap = ChargeSnapshot(context.attributes)
      return DynamicIsland {
        DynamicIslandExpandedRegion(.leading) {
          NeonBattery(level: Double(snap.level) / 100, accent: snap.accent, accent2: snap.accent2)
            .frame(width: 34, height: 52)
            .padding(.leading, 6)
        }
        DynamicIslandExpandedRegion(.trailing) {
          Text("\(snap.level)%")
            .font(.system(size: 34, weight: .light, design: .rounded))
            .monospacedDigit()
            .foregroundStyle(.white)
            .shadow(color: snap.accent, radius: 8)
        }
        DynamicIslandExpandedRegion(.center) {
          Text(snap.name).font(.caption.weight(.semibold)).foregroundStyle(.white.opacity(0.7)).lineLimit(1)
        }
        DynamicIslandExpandedRegion(.bottom) {
          HStack(spacing: 8) {
            ProgressView(timerInterval: snap.range, countsDown: false, label: { EmptyView() }, currentValueLabel: { EmptyView() })
              .tint(snap.accent)
            if !snap.isFull {
              Image(systemName: "clock").font(.caption2).foregroundStyle(.white.opacity(0.6))
              Text(snap.fullAt, style: .time).font(.caption.monospacedDigit()).foregroundStyle(.white.opacity(0.8))
            }
          }
          .padding(.horizontal, 6)
        }
      } compactLeading: {
        Image(systemName: "bolt.fill").foregroundStyle(Color(red: 1, green: 0.85, blue: 0.3))
      } compactTrailing: {
        Text("\(snap.level)%").monospacedDigit().foregroundStyle(snap.accent)
      } minimal: {
        ChargeRing(snap: snap, lineWidth: 3)
      }
      .keylineTint(snap.accent)
    }
  }
}

struct LockScreenView: View {
  let snap: ChargeSnapshot

  var body: some View {
    HStack(spacing: 16) {
      NeonBattery(level: Double(snap.level) / 100, accent: snap.accent, accent2: snap.accent2)
        .frame(width: 44, height: 70)
      VStack(alignment: .leading, spacing: 4) {
        HStack(alignment: .firstTextBaseline, spacing: 4) {
          Image(systemName: "bolt.fill").foregroundStyle(Color(red: 1, green: 0.85, blue: 0.3))
          Text("\(snap.level)")
            .font(.system(size: 40, weight: .light, design: .rounded))
            .monospacedDigit()
            .foregroundStyle(.white)
            .shadow(color: snap.accent, radius: 10)
          Text("%").font(.title3).foregroundStyle(snap.accent)
        }
        Text(snap.name).font(.subheadline.weight(.semibold)).foregroundStyle(.white.opacity(0.75)).lineLimit(1)
        ProgressView(timerInterval: snap.range, countsDown: false, label: { EmptyView() }, currentValueLabel: { EmptyView() })
          .tint(snap.accent)
      }
      if !snap.isFull {
        VStack(spacing: 2) {
          Image(systemName: "clock").foregroundStyle(.white.opacity(0.6))
          Text(snap.fullAt, style: .time).font(.caption.monospacedDigit()).foregroundStyle(.white.opacity(0.85))
        }
      }
    }
    .padding(16)
  }
}
