import SwiftUI
import WidgetKit

@MainActor final class SyncModel: ObservableObject {
    @Published var status = "Codex 사용량을 동기화합니다."
    @Published var busy = false
    private var timer: Timer?
    init() {
        timer = Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.refresh() }
        }
        Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            Task { @MainActor in
                if SharedUsage.consumeSyncRequest() { self?.refresh() }
            }
        }
        Task { @MainActor in refresh() }
    }
    func refresh() {
        guard !busy else { return }
        busy = true
        Task {
            do {
                let limits = try await Task.detached(priority: .utility) { try fetchLimits() }.value
                try SharedUsage.write(limits)
                WidgetCenter.shared.reloadTimelines(ofKind: "CodexUsageNative")
                status = "마지막 동기화: \(Date().formatted(date: .omitted, time: .shortened))"
            } catch { status = error.localizedDescription }
            busy = false
        }
    }
}

@main struct CodexUsageCompanion: App {
    @StateObject private var model = SyncModel()
    private var content: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Codex 사용량").font(.title2.bold())
            Text("이 앱이 Codex 사용량을 동기화하면 macOS 위젯에 반영됩니다.")
            Text(model.status).font(.caption).textSelection(.enabled)
            Button("동기화") { model.refresh() }.disabled(model.busy)
        }.padding(24).frame(width: 380)
    }
    var body: some Scene {
        #if DIRECT_DOWNLOAD
        WindowGroup("Codex 사용량") { content }
                .windowResizability(.contentSize)
        #else
        Settings { content }
        #endif
    }
}
