import Foundation
struct Quota: Codable {
    let usedPercent: Double
    let windowDurationMins: Int?
    let resetsAt: Double?
    var remaining: Int { Int(max(0, min(100, 100-usedPercent)).rounded()) }
    var title: String {
        guard let m = windowDurationMins else { return "사용 한도" }
        if m >= 1440 { return "\(m / 1440)일 한도" }
        if m >= 60 { return "\(m / 60)시간 한도" }
        return "\(m)분 한도"
    }
}
struct Bucket: Codable {
    let limitName: String?
    let primary: Quota?
    let secondary: Quota?
}
struct Limits: Codable {
    let rateLimits: Bucket?
    let rateLimitsByLimitId: [String: Bucket]?
    var buckets: [(String, Bucket)] {
        if let all = rateLimitsByLimitId, !all.isEmpty { return all.sorted { $0.key < $1.key } }
        if let one = rateLimits { return [("codex", one)] }
        return []
    }
}

enum FetchError: LocalizedError {
    case message(String)
    var errorDescription: String? { if case .message(let text) = self { return text }; return nil }
}

