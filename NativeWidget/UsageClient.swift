import Foundation
// Only initialize and account/rateLimits/read are sent. No model turn is created.
func fetchLimits() throws -> Limits {
    let env = ProcessInfo.processInfo.environment
    let candidates = [env["CODEX_BINARY"], "/opt/homebrew/bin/codex", "/usr/local/bin/codex", "/Applications/Codex.app/Contents/Resources/codex"].compactMap { $0 }
    guard let binary = candidates.first(where: { FileManager.default.isExecutableFile(atPath: $0) }) else {
        throw FetchError.message("Codex CLI를 찾을 수 없습니다. Codex를 설치한 뒤 다시 실행해 주세요.")
    }
    let process = Process(), input = Pipe(), output = Pipe()
    process.executableURL = URL(fileURLWithPath: binary)
    process.arguments = ["app-server", "--listen", "stdio://"]
    process.standardInput = input; process.standardOutput = output
    process.standardError = FileHandle.nullDevice
    try process.run()
    let deadline = DispatchWorkItem { if process.isRunning { process.terminate() } }
    DispatchQueue.global().asyncAfter(deadline: .now() + 25, execute: deadline)
    defer {
        deadline.cancel()
        try? input.fileHandleForWriting.close()
        if process.isRunning { process.terminate() }
        try? output.fileHandleForReading.close()
    }
    func send(_ object: [String: Any]) throws {
        var data = try JSONSerialization.data(withJSONObject: object)
        data.append(10)
        try input.fileHandleForWriting.write(contentsOf: data)
    }
    try send(["id": 1, "method": "initialize", "params": ["clientInfo": ["name": "codex_usage_widget", "title": "Codex Usage", "version": "1.0.0"]]])
    var buffer = Data()
    while true {
        let chunk = output.fileHandleForReading.availableData
        if chunk.isEmpty { throw FetchError.message("조회가 끝나지 않았습니다. Codex 로그인과 인터넷 연결을 확인해 주세요.") }
        buffer.append(chunk)
        while let newline = buffer.firstIndex(of: 10) {
            let line = Data(buffer[..<newline]); buffer.removeSubrange(...newline)
            guard let object = try? JSONSerialization.jsonObject(with: line) as? [String: Any], let id = object["id"] as? Int else { continue }
            if object["error"] != nil {
                throw FetchError.message("사용량 조회에 실패했습니다. 터미널에서 codex login 후 새로고침해 주세요.")
            }
            if id == 1 {
                try send(["method": "initialized"])
                try send(["id": 2, "method": "account/rateLimits/read"])
            } else if id == 2, let result = object["result"] {
                return try JSONDecoder().decode(Limits.self, from: JSONSerialization.data(withJSONObject: result))
            }
        }
    }
}

