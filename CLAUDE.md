# UnbloatMyTV

Turns off the preinstalled apps, tracking and extras people don't use on an Android or Google TV,
over ADB. One app for Windows and Linux (C#, Avalonia), a native Mac app (SwiftUI) and an Android
app (Kotlin). `README.md` says what it does and how to build each one.

Shared rules for how every project is laid out and named:
@~/.claude/project-layout.md

## Layout

- `src/UnbloatMyTV/` the Windows and Linux app; its text is in `Localization/Strings.cs`.
- `macos/` the Mac app (SwiftPM, Sparkle). `android/` the Android app (Gradle). Their strings come from `Strings.cs`: `python3 tools/gen-mac-strings.py`, `python3 tools/gen-android-strings.py`.
- `windows/` and `linux/` package the C# app for each system, into their `build/` folders.
- `shared/catalog.json` the list of apps, used by every app and fetched live from `main`: raise its `version` with each change.
- `helper/` the Java helper run on the TV; `umtv-helper.dex` is committed (building it needs the Android SDK).
- `tools/` screenshots, string generators, test programs. `tools/snap.sh` takes the Mac app's pages (light and dark, a made-up device) after `macos/build-app.sh`. `tools/tv-lists.py` finds packages the catalog lacks in the public TV lists and writes `docs/SUPPORTED-TVS.md`.
- The Mac app uses my kits: AppShellKit (updates, language), ProcessKit (adb), ArchiveKit, DownloadKit, AppTestKit.
- The app was called AndroidTVDebloater. Keep that name where installed copies rely on it: the Mac bundle ID, the data and backups folders, and the legacy release file names in CI.

## Build and check

- `dotnet build UnbloatMyTV.slnx`, `windows/publish.sh`, `macos/build-app.sh`, `cd android && ./gradlew assembleDebug` (needs a JDK); the AppImage only on Linux.
- Release: bump `<Version>` in the csproj and push an annotated tag `vX.Y.Z`; GitHub Actions builds, signs and publishes everything.
