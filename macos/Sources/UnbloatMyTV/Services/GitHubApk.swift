import DownloadKit
import Foundation

/// Downloads the .apk of a project's latest GitHub release, checked against the SHA-256 that
/// GitHub publishes for the file. A file without a checksum is refused.
enum GitHubApk {
    /// The verified .apk, in a temporary folder the caller deletes.
    static func downloadLatest(_ repo: String) async throws -> URL {
        let parts = repo.split(separator: "/", maxSplits: 1)
        guard parts.count == 2 else { throw AppError.message("invalid repo") }
        let release = try await GitHubRelease.latest(owner: String(parts[0]), repo: String(parts[1]))
        guard let asset = release.assets.first(where: { $0.name.lowercased().hasSuffix(".apk") }) else {
            throw AppError.message("no .apk in the latest release")
        }
        guard let sha256 = asset.sha256 else { throw AppError.message("no checksum") }

        let folder = try Download.temporaryFolder(prefix: "unbloatmytv")
        let apk = folder.appendingPathComponent(asset.name)
        do {
            try await Download.file(asset.url, to: apk, sha256: sha256)
            return apk
        } catch DownloadError.checksumMismatch {
            try? FileManager.default.removeItem(at: folder)
            throw AppError.message("checksum")
        } catch {
            try? FileManager.default.removeItem(at: folder)
            throw error
        }
    }
}
