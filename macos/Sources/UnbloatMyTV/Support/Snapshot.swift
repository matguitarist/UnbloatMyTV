import AppKit
import AppTestKit
import SwiftUI

/// Pictures of the pages with a made-up device (tools/snap.sh). Nothing real is read or changed.
@MainActor
enum Snapshot {
    /// True when this run is only for pictures.
    static func run(_ model: AppModel) -> Bool {
        guard let run = SnapshotRun.requested() else { return false }
        Task {
            await run.start(mainFrame: NSRect(x: 80, y: 80, width: 1060, height: 900))
            await run.shootPages(["welcome", "connect", "choose"]) { page in
                switch page {
                case "connect":
                    model.device = nil
                    model.goConnect()
                case "choose":
                    model.device = device
                    model.choose = ChooseModel(app: model, device: device)
                    model.page = .choose
                default:
                    model.device = nil
                    model.page = .welcome
                }
            }
            await run.shootSettings(tabs: ["general"], open: {
                // The Settings… item of the app menu, by its shortcut.
                guard let menu = NSApp.mainMenu?.items.first?.submenu,
                      let i = menu.items.firstIndex(where: { $0.keyEquivalent == "," }) else { return }
                menu.performActionForItem(at: i)
            }, select: { _ in })
            run.finish()
        }
        return true
    }

    static let device: TvDevice = {
        var d = TvDevice(serial: "192.168.1.42:5555")
        d.manufacturer = "TCL"; d.brand = "TCL"; d.model = "Smart TV Pro"; d.serialNo = "DEMO"
        d.androidVersion = "12"; d.sdk = 31; d.ramMb = 2875; d.network = .ethernet
        d.homePackage = "com.example.launcher"; d.setupComplete = true
        d.storageTotalMb = 24000; d.storageFreeMb = 9800
        d.enabled = [
            "com.google.android.feedback", "com.google.android.tvrecommendations", "tv.samba.ssm", "com.tcl.channelplus",
            "com.google.android.play.games", "com.google.android.backdrop", "com.android.printspooler",
            "com.google.android.marvin.talkback", "com.google.android.katniss", "com.google.android.apps.mediashell",
            "com.tcl.audioplayer", "com.tcl.airplay2", "com.mediatek.testpq", "com.netflix.ninja",
            "com.google.android.youtube.tv", "com.amazon.amazonvideo.livingroom", "com.example.launcher",
        ]
        d.thirdParty = ["com.netflix.ninja"]
        return d
    }()
}
