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
        guard let url = fileURL else { throw FetchError.message("App Group을 사용할 수 없습니다. Xcode에서 두 타깃의 서명과 App Groups를 확인하세요.") }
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
