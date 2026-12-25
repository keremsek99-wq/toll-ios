import ActivityKit
import SwiftUI
import WidgetKit

@main
struct TollWidgets: WidgetBundle {
    var body: some Widget {
        TollPassLiveActivity()
        TollGateWidget()
    }
}

private enum Palette {
    static let ground = Color(red: 18 / 255, green: 15 / 255, blue: 28 / 255)
    static let amber = Color(red: 1, green: 163 / 255, blue: 71 / 255)
    static let red = Color(red: 1, green: 75 / 255, blue: 58 / 255)
    static let green = Color(red: 59 / 255, green: 227 / 255, blue: 139 / 255)
    static let mute = Color(red: 166 / 255, green: 160 / 255, blue: 188 / 255)
    static let cream = Color(red: 243 / 255, green: 237 / 255, blue: 226 / 255)
}

/// The clerk in a small lit window, for the lock screen and the Dynamic Island.
private struct BoothBadge: View {
    var size: CGFloat

    var body: some View {
        ZStack(alignment: .bottom) {
            RoundedRectangle(cornerRadius: size * 0.26, style: .continuous).fill(Palette.cream)
            RoundedRectangle(cornerRadius: size * 0.18, style: .continuous)
                .fill(RadialGradient(colors: [Palette.amber, Color(red: 0.48, green: 0.29, blue: 0.33), Color(red: 0.17, green: 0.15, blue: 0.26)], center: .top, startRadius: 0, endRadius: size))
                .overlay(alignment: .bottom) {
                    Image("clerk-calm")
                        .resizable()
                        .scaledToFit()
                        .frame(width: size * 0.82)
                        .offset(y: size * 0.08)
                }
                .clipShape(RoundedRectangle(cornerRadius: size * 0.18, style: .continuous))
                .padding(size * 0.08)
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

struct TollPassLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: TollPassAttributes.self) { context in
            HStack(spacing: 14) {
                BoothBadge(size: 54)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Toll paid \u{00B7} \(context.attributes.appName)")
                        .font(.footnote)
                        .foregroundStyle(Palette.mute)
                    Text("Barrier down at \(context.state.endsAt.formatted(date: .omitted, time: .shortened))")
                        .font(.headline)
                        .foregroundStyle(.white)
                    ProgressView(timerInterval: context.state.startedAt...context.state.endsAt, countsDown: true) {
                        EmptyView()
                    } currentValueLabel: {
                        EmptyView()
                    }
                    .tint(Palette.amber)
                }
                Spacer(minLength: 4)
                Text(timerInterval: context.state.startedAt...context.state.endsAt, countsDown: true)
                    .font(.system(size: 30, weight: .bold, design: .monospaced))
                    .foregroundStyle(Palette.amber)
                    .monospacedDigit()
                    .frame(width: 96, alignment: .trailing)
            }
            .padding(16)
            .activityBackgroundTint(Palette.ground)
            .activitySystemActionForegroundColor(.white)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    BoothBadge(size: 44)
                }
                DynamicIslandExpandedRegion(.center) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(context.attributes.appName) is open")
                            .font(.subheadline)
                            .foregroundStyle(Palette.mute)
                        Text("Barrier down at \(context.state.endsAt.formatted(date: .omitted, time: .shortened))")
                            .font(.subheadline.weight(.semibold))
                    }
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text(timerInterval: context.state.startedAt...context.state.endsAt, countsDown: true)
                        .font(.system(.title2, design: .monospaced).weight(.bold))
                        .foregroundStyle(Palette.amber)
                        .monospacedDigit()
                        .frame(width: 84, alignment: .trailing)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    ProgressView(timerInterval: context.state.startedAt...context.state.endsAt, countsDown: true) {
                        EmptyView()
                    } currentValueLabel: {
                        EmptyView()
                    }
                    .tint(Palette.amber)
                }
            } compactLeading: {
                BoothBadge(size: 24)
            } compactTrailing: {
                Text(timerInterval: context.state.startedAt...context.state.endsAt, countsDown: true)
                    .font(.system(.footnote, design: .monospaced).weight(.bold))
                    .foregroundStyle(Palette.amber)
                    .monospacedDigit()
                    .frame(width: 44)
            } minimal: {
                Image(systemName: "timer")
                    .foregroundStyle(Palette.amber)
            }
            .keylineTint(Palette.amber)
        }
    }
}

// MARK: - Gate widget: U-turns today and the next toll

struct GateEntry: TimelineEntry {
    let date: Date
    let uTurns: Int
    let nextPages: Int
}

struct GateProvider: TimelineProvider {
    func placeholder(in context: Context) -> GateEntry {
        GateEntry(date: Date(), uTurns: 2, nextPages: 3)
    }

    func getSnapshot(in context: Context, completion: @escaping (GateEntry) -> Void) {
        completion(entry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<GateEntry>) -> Void) {
        let now = Date()
        // Redraw at the 04:00 reset, when the day's count starts again.
        let reset = Calendar.current.nextDate(after: now, matching: DateComponents(hour: 4), matchingPolicy: .nextTime) ?? now.addingTimeInterval(3600)
        completion(Timeline(entries: [entry(at: now)], policy: .after(reset)))
    }

    private func entry(at date: Date = Date()) -> GateEntry {
        let snapshot = SnapshotStore.load()
        let today = snapshot.events.filter { $0.kind == "turnedBack" && Calendar.current.isDate($0.at, inSameDayAs: date) }.count
        return GateEntry(date: date, uTurns: today, nextPages: max(1, snapshot.pagesRequired))
    }
}

struct TollGateWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "TollGate", provider: GateProvider()) { entry in
            GateWidgetView(entry: entry)
                .containerBackground(Palette.ground, for: .widget)
        }
        .configurationDisplayName("The booth")
        .description("U-turns today and the next toll.")
        .supportedFamilies([.accessoryCircular, .accessoryRectangular, .systemSmall])
    }
}

struct GateWidgetView: View {
    let entry: GateEntry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        switch family {
        case .accessoryCircular:
            VStack(spacing: 0) {
                Image(systemName: "arrow.uturn.backward")
                    .font(.caption.weight(.bold))
                Text("\(entry.uTurns)")
                    .font(.title2.weight(.bold))
            }
            .accessibilityLabel("\(entry.uTurns) U-turns today")
        case .accessoryRectangular:
            VStack(alignment: .leading, spacing: 1) {
                Text("Next toll")
                    .font(.caption)
                Text(entry.nextPages == 1 ? "1 page" : "\(entry.nextPages) pages")
                    .font(.headline)
                Text("\(entry.uTurns) U-turns today")
                    .font(.caption)
            }
        default:
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    BoothBadge(size: 40)
                    Spacer()
                }
                Spacer(minLength: 0)
                Text("\(entry.uTurns)")
                    .font(.system(size: 44, weight: .bold, design: .rounded))
                    .foregroundStyle(Palette.green)
                Text("U-turns today")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.white)
                Text(entry.nextPages == 1 ? "Next toll: 1 page" : "Next toll: \(entry.nextPages) pages")
                    .font(.caption2)
                    .foregroundStyle(Palette.mute)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        }
    }
}
