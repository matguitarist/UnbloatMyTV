import AppTestKit
import ArchiveKit
import DownloadKit
import Foundation
import ProcessKit

struct AdbResult: Sendable {
    let exitCode: Int32
    let output: String
    let error: String
    var ok: Bool { exitCode == 0 }
    var all: String { (output + "\n" + error).trimmingCharacters(in: .whitespacesAndNewlines) }
}

/// Where the app keeps adb, backups and settings. Same folder the Windows/Linux app uses on a Mac.
enum AppPaths {
    static let dataDir: URL = TestRun.store()?.deletingLastPathComponent() ?? FileManager.default
        .urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        .appendingPathComponent("AndroidTVDebloater", isDirectory: true)
    static var backupDir: URL { dataDir.appendingPathComponent("backups", isDirectory: true) }

    static func ensureDataDir() {
        try? FileManager.default.createDirectory(at: dataDir, withIntermediateDirectories: true)
    }
}

/// Owns a private copy of Google's platform-tools (downloaded on first run) and runs adb.
final class Adb: @unchecked Sendable {
    static let shared = Adb()

    var toolsDir: URL { AppPaths.dataDir.appendingPathComponent("platform-tools", isDirectory: true) }
    var adbURL: URL { toolsDir.appendingPathComponent("adb") }
    var isInstalled: Bool { FileManager.default.isExecutableFile(atPath: adbURL.path) }

    private let lock = NSLock()
    private var serverStarted = false

    private static let downloadURL = URL(string: "https://dl.google.com/android/repository/platform-tools-latest-darwin.zip")!

    /// Download and unpack platform-tools from Google if they are not there yet.
    func ensureInstalled(progress: @escaping @Sendable (Double) -> Void) async throws {
        if isInstalled { progress(1); return }
        AppPaths.ensureDataDir()
        let zip = AppPaths.dataDir.appendingPathComponent("platform-tools.zip")
        let tmp = AppPaths.dataDir.appendingPathComponent("platform-tools.tmp", isDirectory: true)

        try await Downloader.download(Self.downloadURL, to: zip, progress: { progress(min(0.99, $0)) })

        let fm = FileManager.default
        try? fm.removeItem(at: tmp)
        try await AnyArchive.unpack(zip, into: tmp)
        try? fm.removeItem(at: toolsDir)
        try fm.moveItem(at: tmp.appendingPathComponent("platform-tools"), to: toolsDir)
        try? fm.removeItem(at: tmp)
        try? fm.removeItem(at: zip)
        progress(1)
    }

    /// Start the server with no pipes: it outlives the call and would hold them open forever.
    private func startServerIfNeeded() async {
        let needed: Bool = lock.withLock {
            if serverStarted { return false }
            serverStarted = true
            return true
        }
        guard needed else { return }
        _ = try? await Tool.run(adbURL.path, ["start-server"], timeout: 30, capture: false)
    }

    func run(_ args: [String], timeout: TimeInterval = 20) async -> AdbResult {
        await startServerIfNeeded()
        do { return try await Tool.run(adbURL.path, args, timeout: timeout) }
        catch { return AdbResult(exitCode: -1, output: "", error: error.localizedDescription) }
    }

    /// Raw bytes from stdout, e.g. "exec-out screencap -p". Nil on failure or timeout.
    func runBinary(_ args: [String], timeout: TimeInterval = 10) async -> Data? {
        await startServerIfNeeded()
        guard let o = try? await Shell.run(adbURL.path, args, timeout: .seconds(timeout)), o.succeeded, !o.stdout.isEmpty else { return nil }
        return o.stdout
    }

    func shell(_ serial: String, _ command: String, timeout: TimeInterval = 20) async -> AdbResult {
        await run(["-s", serial, "shell", command], timeout: timeout)
    }

    /// State of one device in "adb devices": device, unauthorized, offline, or nil if absent.
    func state(_ serial: String) async -> String? {
        let r = await run(["devices"], timeout: 10)
        for line in r.output.split(separator: "\n") {
            let parts = line.split(whereSeparator: { $0 == "\t" || $0 == " " })
            if parts.count >= 2, parts[0] == serial { return String(parts[1]) }
        }
        return nil
    }

    func killServer() {
        guard isInstalled, lock.withLock({ serverStarted }) else { return }
        _ = try? Shell.runSync(adbURL.path, ["kill-server"], timeout: .seconds(5))
    }
}

enum AppError: LocalizedError {
    case message(String)
    var errorDescription: String? { if case .message(let m) = self { return m }; return nil }
}

/// Runs a closure at most once, from any thread.
final class Once: @unchecked Sendable {
    private var done = false
    private let lock = NSLock()
    func run(_ body: () -> Void) {
        let first = lock.withLock { () -> Bool in
            if done { return false }
            done = true
            return true
        }
        if first { body() }
    }
}

/// File download with progress.
enum Downloader {
    static func download(_ url: URL, to destination: URL, progress: @escaping @Sendable (Double) -> Void) async throws {
        do {
            try await Download.file(url, to: destination) { p in
                progress(p.fraction ?? 0)
            }
        } catch let error as DownloadError {
            if let status = error.status { throw AppError.message("HTTP \(status)") }
            throw AppError.message(error.localizedDescription)
        }
    }
}
