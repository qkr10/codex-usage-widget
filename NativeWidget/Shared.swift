import Foundation
import OSLog
import AppIntents
import WidgetKit

struct SyncUsageIntent: AppIntent {
    static let title: LocalizedStringResource = "Codex 사용량 즉시 동기화"
    static let openAppWhenRun = true

    func perform() async throws -> some IntentResult {
        SharedUsage.requestSync()
        WidgetCenter.shared.reloadTimelines(ofKind: "CodexUsageNative")
        return .result()
    }
}

struct UsageSnapshot: Codable {
    let updated: Date
    let limits: Limits
}

enum SharedUsage {
    static var requestURL: URL? { fileURL?.deletingLastPathComponent().appendingPathComponent("sync-request") }
    static var fileURL: URL? {
        if Bundle.main.object(forInfoDictionaryKey: "UsageStorageMode") as? String == "widgetContainer" {
            // Direct-download builds share only usage data through the widget's own container.
            // The extension is sandboxed; the companion may require macOS data-access consent.
            guard let identifier = Bundle.main.object(forInfoDictionaryKey: "UsageWidgetIdentifier") as? String,
                  !identifier.isEmpty else { return nil }
            if Bundle.main.bundleIdentifier == identifier {
                return FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("usage.json")
            }
            let container = FileManager.default.homeDirectoryForCurrentUser
                .appendingPathComponent("Library/Containers")
                .appendingPathComponent(identifier)
                .appendingPathComponent("Data", isDirectory: true)
            guard FileManager.default.fileExists(atPath: container.path) else { return nil }
            return container.appendingPathComponent("usage.json")
        }
        guard let group = Bundle.main.object(forInfoDictionaryKey: "UsageAppGroup") as? String,
              !group.isEmpty,
              let container = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: group)
        else { return nil }
        return container.appendingPathComponent("usage.json")
    }
    static func read() -> UsageSnapshot? {
        let logger = Logger(subsystem: "local.codexusage", category: "SharedUsage")
        guard let url = fileURL else { logger.error("App Group URL unavailable"); return nil }
        do {
            let snapshot = try JSONDecoder().decode(UsageSnapshot.self, from: Data(contentsOf: url))
            logger.notice("Snapshot loaded from \(url.path, privacy: .private)")
            return snapshot
        } catch {
            logger.error("Snapshot read failed at \(url.path, privacy: .private): \(error.localizedDescription, privacy: .private)")
            return nil
        }
    }
    static func write(_ limits: Limits) throws {
        guard let url = fileURL else { throw FetchError.message(Bundle.main.object(forInfoDictionaryKey: "UsageStorageMode") as? String == "widgetContainer" ? "먼저 바탕화면에 Codex 사용량 위젯을 추가한 뒤 다시 동기화하세요. macOS가 데이터 접근을 요청하면 허용하세요." : "App Group을 사용할 수 없습니다. Xcode에서 두 타깃의 서명과 App Groups를 확인하세요.") }
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try JSONEncoder().encode(UsageSnapshot(updated: Date(), limits: limits)).write(to: url, options: .atomic)
    }

    static func requestSync() {
        guard let url = requestURL else { return }
        try? Data(Date().description.utf8).write(to: url, options: .atomic)
    }

    static func consumeSyncRequest() -> Bool {
        guard let url = requestURL, FileManager.default.fileExists(atPath: url.path) else { return false }
        try? FileManager.default.removeItem(at: url)
        return true
    }
}
