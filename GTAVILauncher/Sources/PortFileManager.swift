import Foundation
import UIKit

struct ScarlettFileItem: Identifiable {
    let id = UUID()
    let name: String
    let url: URL
    let sizeBytes: Int64
    let isDirectory: Bool

    var formattedSize: String {
        if isDirectory { return "Folder" }
        return ByteCountFormatter.string(fromByteCount: sizeBytes, countStyle: .file)
    }
}

final class PortFileManager: ObservableObject {
    @Published var mountedFolderURL: URL?
    @Published var files: [ScarlettFileItem] = []
    @Published var splashImage: UIImage?
    @Published var iconImage: UIImage?
    @Published var controlsIni: String = ""
    @Published var bindingsIni: String = ""
    @Published var statusLog: String = "Select your GTA VI Xbox Scarlett folder from Files or USB-C SSD."

    var hasDarnerExe: Bool { files.contains { $0.name.lowercased() == "darner.exe" } }
    var hasScarlettMaster: Bool { files.contains { $0.name.lowercased() == "game_scarlett_master.exe" } }
    var hasLevelsRpf: Bool { files.contains { $0.name.lowercased() == "levels.rpf" } }
    var hasGameOsXvd: Bool { files.contains { $0.name.lowercased() == "gameos.xvd" } }

    func mountFolder(_ url: URL) {
        let accessed = url.startAccessingSecurityScopedResource()
        defer { if accessed { url.stopAccessingSecurityScopedResource() } }

        mountedFolderURL = url
        do {
            let keys: [URLResourceKey] = [.fileSizeKey, .isDirectoryKey]
            let contents = try FileManager.default.contentsOfDirectory(
                at: url,
                includingPropertiesForKeys: keys,
                options: [.skipsHiddenFiles]
            )

            var items: [ScarlettFileItem] = []
            for fileURL in contents {
                let res = try? fileURL.resourceValues(forKeys: Set(keys))
                let isDir = res?.isDirectory ?? false
                let size = Int64(res?.fileSize ?? 0)
                items.append(ScarlettFileItem(name: fileURL.lastPathComponent, url: fileURL, sizeBytes: size, isDirectory: isDir))

                let lower = fileURL.lastPathComponent.lowercased()
                if lower == "xbs_splash.png", let data = try? Data(contentsOf: fileURL) {
                    splashImage = UIImage(data: data)
                } else if lower == "xbs_logo_480.png", let data = try? Data(contentsOf: fileURL) {
                    iconImage = UIImage(data: data)
                } else if lower == "controls.ini", let text = try? String(contentsOf: fileURL, encoding: .utf8) {
                    controlsIni = text
                } else if lower == "bindings.ini", let text = try? String(contentsOf: fileURL, encoding: .utf8) {
                    bindingsIni = text
                }
            }

            files = items.sorted { a, b in
                if a.isDirectory != b.isDirectory { return a.isDirectory }
                return a.name.localizedCaseInsensitiveCompare(b.name) == .orderedAscending
            }
            statusLog = "Mounted \(url.lastPathComponent) (\(files.count) items)."
        } catch {
            statusLog = "Mount error: \(error.localizedDescription)"
        }
    }

    func saveTextFile(name: String, content: String) {
        guard let folder = mountedFolderURL else { return }
        let accessed = folder.startAccessingSecurityScopedResource()
        defer { if accessed { folder.stopAccessingSecurityScopedResource() } }

        let targetURL = folder.appendingPathComponent(name)
        do {
            try content.write(to: targetURL, atomically: true, encoding: .utf8)
            statusLog = "Saved \(name) directly to \(folder.lastPathComponent)."
        } catch {
            statusLog = "Save failed: \(error.localizedDescription)"
        }
    }
}
