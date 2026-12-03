import SwiftUI
import WidgetKit

/// Home-screen and Lock Screen widget: today's steps against the pacing
/// envelope. The app (and the pacing-alert background check) write the
/// snapshot to the App Group (TodayWidgetStore in AppDelegate.swift); every
/// rule and label comes from Dart, this only draws it.
struct TodaySnapshot {
  let date: String
  let steps: Int
  let goal: Int
  let caution: Int
  let status: String
  let updatedAt: Date?
  let labels: [String: String]

  static let appGroup = "group.com.paulina.zebras"
  static let key = "today_widget_json"

  static func load() -> TodaySnapshot? {
    guard let json = UserDefaults(suiteName: appGroup)?.string(forKey: key),
      let data = json.data(using: .utf8),
      let o = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
    else { return nil }
    let iso = ISO8601DateFormatter()
    iso.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
    return TodaySnapshot(
      date: o["date"] as? String ?? "",
      steps: o["steps"] as? Int ?? 0,
      goal: o["goalSteps"] as? Int ?? 0,
      caution: o["cautionSteps"] as? Int ?? 0,
      status: o["status"] as? String ?? "",
      updatedAt: (o["updatedAt"] as? String).flatMap { iso.date(from: $0) },
      labels: o["labels"] as? [String: String] ?? [:])
  }

  var isToday: Bool {
    let f = DateFormatter()
    f.calendar = Calendar(identifier: .gregorian)
    f.dateFormat = "yyyy-MM-dd"
    return date == f.string(from: Date())
  }

  var hasEnvelope: Bool { status != "noEnvelope" && goal > 0 }
  func label(_ k: String) -> String { labels[k] ?? "" }
}

struct TodayEntry: TimelineEntry {
  let date: Date
  let snapshot: TodaySnapshot?
}

struct TodayProvider: TimelineProvider {
  func placeholder(in context: Context) -> TodayEntry { TodayEntry(date: Date(), snapshot: nil) }

  func getSnapshot(in context: Context, completion: @escaping (TodayEntry) -> Void) {
    completion(TodayEntry(date: Date(), snapshot: TodaySnapshot.load()))
  }

  func getTimeline(in context: Context, completion: @escaping (Timeline<TodayEntry>) -> Void) {
    // The app reloads timelines when steps change; this is just a fallback
    // so a new day stops showing yesterday.
    let entry = TodayEntry(date: Date(), snapshot: TodaySnapshot.load())
    completion(Timeline(entries: [entry], policy: .after(Date().addingTimeInterval(30 * 60))))
  }
}

private let teal = Color(red: 0x4A / 255, green: 0x9B / 255, blue: 0x8E / 255)

struct TodayView: View {
  @Environment(\.widgetFamily) var family
  let entry: TodayEntry

  var body: some View {
    let s = entry.snapshot.flatMap { $0.isToday ? $0 : nil }
    switch family {
    case .accessoryInline:
      Text(s.map { "\($0.steps.formatted()) \($0.label("stepsUnit"))" } ?? "ZebraPace")
    case .accessoryCircular:
      if let s, s.hasEnvelope {
        Gauge(value: Double(min(s.steps, max(s.caution, s.goal))), in: 0...Double(max(s.caution, s.goal, 1))) {
          Text(s.label("stepsUnit"))
        } currentValueLabel: {
          Text(s.steps >= 1000 ? "\(s.steps / 1000)k" : "\(s.steps)")
        }
        .gaugeStyle(.accessoryCircularCapacity)
      } else {
        Text(s.map { "\($0.steps)" } ?? "—")
      }
    case .accessoryRectangular:
      VStack(alignment: .leading, spacing: 1) {
        Text(s.map { "\($0.steps.formatted()) \($0.label("stepsUnit"))" } ?? "ZebraPace").font(.headline)
        if let s { Text(s.label(s.status)).font(.caption).lineLimit(2) }
      }
    default:
      home(s)
    }
  }

  @ViewBuilder
  func home(_ s: TodaySnapshot?) -> some View {
    VStack(alignment: .leading, spacing: 4) {
      Text(s?.label("title") ?? "ZebraPace").font(.caption).foregroundStyle(.secondary)
      HStack(alignment: .firstTextBaseline, spacing: 4) {
        Text(s.map { $0.steps.formatted() } ?? "—").font(.system(size: 28, weight: .bold))
          .minimumScaleFactor(0.6).lineLimit(1)
        Text(s?.label("stepsUnit") ?? "").font(.caption).foregroundStyle(.secondary)
      }
      if let s, s.hasEnvelope {
        let top = Double(max(s.caution, s.goal)) * 1.1
        ProgressView(value: min(Double(s.steps), top), total: top).tint(teal)
        Text("\(s.label("goal")) \(s.goal.formatted()) · \(s.label("caution")) \(s.caution.formatted())")
          .font(.caption2).foregroundStyle(.secondary).lineLimit(1).minimumScaleFactor(0.7)
      }
      Spacer(minLength: 0)
      if let s {
        Text(s.label(s.status)).font(.caption).lineLimit(family == .systemSmall ? 2 : 3)
        if let at = s.updatedAt {
          Text("\(s.label("updated")) \(at.formatted(date: .omitted, time: .shortened))")
            .font(.system(size: 9)).foregroundStyle(.secondary)
        }
      }
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
  }
}

extension View {
  /// containerBackground is required from iOS 17; older systems pad it.
  @ViewBuilder
  func widgetBackground() -> some View {
    if #available(iOSApplicationExtension 17.0, *) {
      containerBackground(.fill.tertiary, for: .widget)
    } else {
      padding().background(Color(.systemBackground))
    }
  }
}

struct TodayWidget: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: "TodayWidget", provider: TodayProvider()) { entry in
      TodayView(entry: entry).widgetBackground()
    }
    .configurationDisplayName(NSLocalizedString("widget.name", value: "Today's pacing", comment: ""))
    .description(NSLocalizedString("widget.description", value: "Steps against your goal and caution line.", comment: ""))
    .supportedFamilies([
      .systemSmall, .systemMedium, .accessoryInline, .accessoryCircular, .accessoryRectangular,
    ])
  }
}

@main
struct TodayWidgetBundle: WidgetBundle {
  var body: some Widget { TodayWidget() }
}
