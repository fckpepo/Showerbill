import AppIntents
import ShowerbillKit
import SwiftUI
import WidgetKit

struct CycleEntry: TimelineEntry {
    var date: Date
    var snapshot: WidgetSnapshot
}

struct CycleProvider: TimelineProvider {
    func placeholder(in context: Context) -> CycleEntry {
        CycleEntry(date: .now, snapshot: WidgetSnapshot(
            activeStartedAt: Date().addingTimeInterval(-360),
            activePresetRaw: ElectricPreset.morno.rawValue,
            cycleSeconds: 48 * 60,
            cycleCost: 6.4,
            cycleCount: 8,
            updatedAt: .now,
            currency: AppCurrency.preferred()
        ))
    }

    func getSnapshot(in context: Context, completion: @escaping (CycleEntry) -> Void) {
        let snapshot = context.isPreview ? placeholder(in: context).snapshot : WidgetSnapshot.load()
        completion(CycleEntry(date: .now, snapshot: snapshot))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<CycleEntry>) -> Void) {
        let snapshot = WidgetSnapshot.load()
        let entry = CycleEntry(date: .now, snapshot: snapshot)
        let minutes = snapshot.activeStartedAt == nil ? 30 : 1
        let next = Calendar.current.date(byAdding: .minute, value: minutes, to: .now) ?? .now.addingTimeInterval(60)
        completion(Timeline(entries: [entry], policy: .after(next)))
    }
}

struct CycleWidgetView: View {
    @Environment(\.widgetFamily) private var family
    var entry: CycleEntry

    var body: some View {
        content
            .containerBackground(.fill.tertiary, for: .widget)
    }

    @ViewBuilder
    private var content: some View {
        switch family {
        case .accessoryCircular:
            VStack(spacing: 0) {
                Image(systemName: "drop.fill")
                Text(clock)
                    .font(.system(.caption2, design: .monospaced))
                    .monospacedDigit()
                    .minimumScaleFactor(0.6)
            }
        case .accessoryInline:
            Text("\(L10n.appName) \(clock)")
        case .accessoryRectangular:
            VStack(alignment: .leading, spacing: 2) {
                Label(status, systemImage: "drop.fill")
                    .font(.headline)
                Text(clock)
                    .font(.system(.title3, design: .monospaced))
                    .monospacedDigit()
                Text(L10n.estimate)
                    .font(.caption2)
            }
        default:
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "drop.fill")
                        .foregroundStyle(Color.accentColor)
                    Text(L10n.appName)
                        .font(.headline)
                    Spacer()
                }
                Text(status)
                    .font(.subheadline)
                Text(clock)
                    .font(.system(size: family == .systemMedium ? 40 : 32, weight: .medium, design: .monospaced))
                    .monospacedDigit()
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
                Text("\(L10n.showerCount(entry.snapshot.cycleCount)) · \(ShowerbillFormat.currency(entry.snapshot.cycleCost, currency: entry.snapshot.currency))")
                    .font(.caption)
                    .monospacedDigit()
                Text(L10n.estimate)
                    .font(.caption2)
                if family == .systemMedium {
                    if entry.snapshot.activeStartedAt == nil {
                        Button(intent: StartShowerIntent()) {
                            Text(L10n.startShower)
                        }
                        .buttonStyle(.bordered)
                    } else {
                        Button(intent: StopShowerIntent()) {
                            Text(L10n.stopShower)
                        }
                        .buttonStyle(.bordered)
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        }
    }

    private var status: String {
        entry.snapshot.activeStartedAt == nil ? L10n.thisCycle : L10n.inProgress
    }

    private var clock: String {
        if let start = entry.snapshot.activeStartedAt {
            return ShowerbillFormat.clock(max(0, entry.date.timeIntervalSince(start)))
        }
        return ShowerbillFormat.clock(entry.snapshot.cycleSeconds)
    }
}

struct CycleWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "io.mietto.showerbill.cycle", provider: CycleProvider()) { entry in
            CycleWidgetView(entry: entry)
        }
        .configurationDisplayName(LocalizedStringResource("widget.name", defaultValue: "Showerbill"))
        .description(LocalizedStringResource("widget.description", defaultValue: "Tempo do ciclo e o banho em andamento."))
        .supportedFamilies([
            .systemSmall,
            .systemMedium,
            .accessoryCircular,
            .accessoryRectangular,
            .accessoryInline
        ])
    }
}
