import AppKit
import Foundation

@main
struct FlotteApp {
    @MainActor
    static func main() {
        let args = CommandLine.arguments
        if let flagIndex = args.firstIndex(of: "--export-ui-previews"),
           flagIndex + 1 < args.count {
            let outputPath = args[flagIndex + 1]
            do {
                _ = NSApplication.shared
                try SnapshotPreviewExporter.exportSnapshots(to: outputPath)
                exit(0)
            } catch {
                FileHandle.standardError.write(Data("Snapshot export error: \(error)\n".utf8))
                exit(1)
            }
        }

        let app = NSApplication.shared
        app.setActivationPolicy(.regular)
        let coordinator = AppCoordinator()
        app.delegate = coordinator
        app.run()
    }
}
