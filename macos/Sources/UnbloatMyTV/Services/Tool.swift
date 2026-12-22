import Foundation
import ProcessKit

/// Runs a program through ProcessKit and hands back what the app needs: status and text.
enum Tool {
    /// `capture: false` for a program that leaves a server behind (adb start-server).
    static func run(_ path: String, _ args: [String], timeout: TimeInterval, capture: Bool = true) async throws -> AdbResult {
        var options = Shell.Options()
        options.timeout = .seconds(timeout)
        if !capture { options.stdout = .discard; options.stderr = .discard }
        do {
            let o = try await Shell.run(path, args, options: options)
            return AdbResult(exitCode: o.status, output: clean(o.text), error: clean(o.errorText))
        } catch ShellError.timedOut {
            return AdbResult(exitCode: -1, output: "", error: "timeout")
        }
    }

    private static func clean(_ s: String) -> String { s.replacingOccurrences(of: "\r", with: "") }
}
