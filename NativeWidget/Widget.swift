import SwiftUI
import WidgetKit

struct UsageEntry: TimelineEntry {
    let date: Date
    let snapshot: UsageSnapshot?
    var isStale: Bool { snapshot.map { date.timeIntervalSince($0.updated) > 900 } ?? true }
}
struct UsageProvider: TimelineProvider {
    func placeholder(in context: Context) -> UsageEntry { UsageEntry(date: Date(), snapshot: nil) }
    func getSnapshot(in context: Context, completion: @escaping (UsageEntry) -> Void) {
        completion(UsageEntry(date: Date(), snapshot: SharedUsage.read()))
    }
    func getTimeline(in context: Context, completion: @escaping (Timeline<UsageEntry>) -> Void) {
        let now = Date()
        let snapshot = SharedUsage.read()
        // Explicit future entry labels cached data stale even when the host stops syncing.
        let staleAt = max(now.addingTimeInterval(60), (snapshot?.updated ?? now).addingTimeInterval(901))
        completion(Timeline(entries: [UsageEntry(date: now, snapshot: snapshot), UsageEntry(date: staleAt, snapshot: snapshot)], policy: .after(now.addingTimeInterval(900))))
    }
}
struct UsageWidgetView: View {
    let entry: UsageEntry
    @Environment(\.widgetFamily) private var family
    private var quotas: [Quota] {
        guard let limits = entry.snapshot?.limits else { return [] }
        let bucket = limits.rateLimitsByLimitId?["codex"] ?? limits.buckets.first?.1
        return [bucket?.primary, bucket?.secondary].compactMap { $0 }
    }
    private func resetTime(_ timestamp: Double) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ko_KR")
        formatter.timeZone = .autoupdatingCurrent
        formatter.dateFormat = "M/d HH:mm"
        return formatter.string(from: Date(timeIntervalSince1970: timestamp))
    }
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Label("Codex", systemImage: "terminal").font(.headline)
                Spacer()
                if entry.isStale && entry.snapshot != nil { Image(systemName: "clock.badge.exclamationmark").foregroundStyle(.orange) }
                Button(intent: SyncUsageIntent()) {
                    Image(systemName: "arrow.clockwise.circle.fill")
                        .font(.system(size: 16, weight: .semibold))
                        .symbolRenderingMode(.hierarchical)
                        .foregroundStyle(.mint)
                        .shadow(color: .mint.opacity(0.45), radius: 4)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("즉시 동기화")
            }
            if quotas.isEmpty {
                Text("사용량을 동기화해 주세요").font(.subheadline)
                Text("Codex Usage Native 앱을 실행하세요.").font(.caption).foregroundStyle(.secondary)
            } else {
                ForEach(Array(quotas.enumerated()), id: \.offset) { _, quota in
                    VStack(alignment: .leading, spacing: 3) {
                        HStack {
                            Text(quota.title).font(family == .systemSmall ? .caption2 : .caption)
                            Spacer()
                            Text("\(quota.remaining)% 남음").font(.system(family == .systemSmall ? .caption : .subheadline, design: .rounded).bold()).lineLimit(1)
                        }
                        ProgressView(value: Double(quota.remaining), total: 100).tint(quota.remaining <= 10 ? .red : .mint)
                        if let reset = quota.resetsAt {
                            Text("초기화 \(resetTime(reset))")
                                .font(.system(size: family == .systemSmall ? 9 : 10))
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)
                        } else {
                            Text("초기화 시간 미제공").font(.system(size: 9)).foregroundStyle(.secondary)
                        }
                    }
                }
                if family == .systemMedium, let snapshot = entry.snapshot {
                    Text(entry.isStale ? "이전 조회 결과 · 보조 앱에서 동기화하세요" : "\(snapshot.updated.formatted(date: .omitted, time: .shortened)) 기준")
                        .font(.caption2).foregroundStyle(entry.isStale ? .orange : .secondary)
                }
            }
        }
        .containerBackground(for: .widget) {
            LinearGradient(colors: [Color(red: 0.09, green: 0.15, blue: 0.17), Color(red: 0.05, green: 0.08, blue: 0.10)], startPoint: .topLeading, endPoint: .bottomTrailing)
        }
    }
}
@main struct CodexUsageWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "CodexUsageNative", provider: UsageProvider()) { UsageWidgetView(entry: $0) }
            .configurationDisplayName("Codex 사용량")
            .description("5시간·주간 한도의 남은 비율을 확인하세요.")
            .supportedFamilies([.systemSmall, .systemMedium])
    }
}
