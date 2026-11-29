import Foundation
import Capacitor
import UIKit
import UniformTypeIdentifiers

/// Lets the user pick a backup folder once (iCloud Drive, Google Drive, On My iPad…), remembers it with a
/// security-scoped bookmark, and writes/reads/lists TuneTwin backups there without asking again.
/// JS: Capacitor.registerPlugin('TTBackup').
@objc(TTBackupPlugin)
public class TTBackupPlugin: CAPPlugin, CAPBridgedPlugin, UIDocumentPickerDelegate {
    public let identifier = "TTBackupPlugin"
    public let jsName = "TTBackup"
    public let pluginMethods: [CAPPluginMethod] = [
        CAPPluginMethod(name: "pickFolder", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "folderInfo", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "clearFolder", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "writeFile", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "listFiles", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "readFile", returnType: CAPPluginReturnPromise)
    ]
    private let key = "tt.backupFolderBookmark"
    private let prefix = "TuneTwin-backup-"
    private var pickCall: CAPPluginCall?

    // MARK: choose a folder
    @objc func pickFolder(_ call: CAPPluginCall) {
        DispatchQueue.main.async {
            let picker = UIDocumentPickerViewController(forOpeningContentTypes: [UTType.folder])
            picker.delegate = self
            picker.allowsMultipleSelection = false
            self.pickCall = call
            self.bridge?.viewController?.present(picker, animated: true)
        }
    }

    public func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
        guard let call = pickCall, let url = urls.first else { return }
        pickCall = nil
        let ok = url.startAccessingSecurityScopedResource()
        defer { if ok { url.stopAccessingSecurityScopedResource() } }
        do {
            let data = try url.bookmarkData(options: [], includingResourceValuesForKeys: nil, relativeTo: nil)
            UserDefaults.standard.set(data, forKey: key)
            call.resolve(info(url))
        } catch {
            call.reject("Could not remember that folder: \(error.localizedDescription)")
        }
    }

    public func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
        pickCall?.reject("cancelled")
        pickCall = nil
    }

    // MARK: folder access
    private func folderURL() throws -> URL {
        guard let data = UserDefaults.standard.data(forKey: key) else {
            throw NSError(domain: "TTBackup", code: 1, userInfo: [NSLocalizedDescriptionKey: "No backup folder chosen"])
        }
        var stale = false
        let url = try URL(resolvingBookmarkData: data, options: [], relativeTo: nil, bookmarkDataIsStale: &stale)
        if stale, let fresh = try? url.bookmarkData(options: [], includingResourceValuesForKeys: nil, relativeTo: nil) {
            UserDefaults.standard.set(fresh, forKey: key)
        }
        return url
    }

    private func withFolder<T>(_ body: (URL) throws -> T) throws -> T {
        let url = try folderURL()
        let ok = url.startAccessingSecurityScopedResource()
        defer { if ok { url.stopAccessingSecurityScopedResource() } }
        return try body(url)
    }

    private func info(_ url: URL) -> [String: Any] {
        let p = url.path
        let place = p.contains("CloudDocs") || p.contains("Mobile Documents") ? "iCloud Drive"
            : p.lowercased().contains("google") ? "Google Drive"
            : p.contains("/File Provider Storage") || p.contains("/Containers/Shared") ? "On My iPad" : "Files"
        return ["name": url.lastPathComponent, "place": place]
    }

    @objc func folderInfo(_ call: CAPPluginCall) {
        do { call.resolve(info(try folderURL())) } catch { call.resolve([:]) }
    }

    @objc func clearFolder(_ call: CAPPluginCall) {
        UserDefaults.standard.removeObject(forKey: key)
        call.resolve()
    }

    // MARK: write / list / read backups
    @objc func writeFile(_ call: CAPPluginCall) {
        guard let name = call.getString("name"), let text = call.getString("data") else { call.reject("name and data are required"); return }
        let keep = max(1, call.getInt("keep") ?? 10)
        DispatchQueue.global(qos: .utility).async {
            do {
                try self.withFolder { dir in
                    let target = dir.appendingPathComponent(name)
                    var coordError: NSError?
                    var writeError: Error?
                    NSFileCoordinator().coordinate(writingItemAt: target, options: .forReplacing, error: &coordError) { url in
                        do { try Data(text.utf8).write(to: url, options: .atomic) } catch { writeError = error }
                    }
                    if let e = coordError { throw e }
                    if let e = writeError { throw e }
                    let files = (try? FileManager.default.contentsOfDirectory(at: dir, includingPropertiesForKeys: nil)) ?? []
                    let backups = files.filter { $0.lastPathComponent.hasPrefix(self.prefix) }.sorted { $0.lastPathComponent > $1.lastPathComponent }
                    for old in backups.dropFirst(keep) { try? FileManager.default.removeItem(at: old) }
                }
                call.resolve(["ok": true])
            } catch {
                call.reject("Could not write the backup: \(error.localizedDescription)")
            }
        }
    }

    @objc func listFiles(_ call: CAPPluginCall) {
        DispatchQueue.global(qos: .utility).async {
            do {
                let list: [[String: Any]] = try self.withFolder { dir in
                    let keys: [URLResourceKey] = [.fileSizeKey, .contentModificationDateKey]
                    let files = try FileManager.default.contentsOfDirectory(at: dir, includingPropertiesForKeys: keys)
                    return files.filter { $0.lastPathComponent.hasPrefix(self.prefix) }
                        .sorted { $0.lastPathComponent > $1.lastPathComponent }
                        .map { u in
                            let v = try? u.resourceValues(forKeys: Set(keys))
                            return ["name": u.lastPathComponent, "size": v?.fileSize ?? 0, "modified": (v?.contentModificationDate?.timeIntervalSince1970 ?? 0) * 1000]
                        }
                }
                call.resolve(["files": list])
            } catch {
                call.reject("Could not open the backup folder: \(error.localizedDescription)")
            }
        }
    }

    @objc func readFile(_ call: CAPPluginCall) {
        guard let name = call.getString("name") else { call.reject("name is required"); return }
        DispatchQueue.global(qos: .utility).async {
            do {
                let text: String = try self.withFolder { dir in
                    let target = dir.appendingPathComponent(name)
                    var coordError: NSError?
                    var result: Result<String, Error> = .failure(NSError(domain: "TTBackup", code: 2))
                    NSFileCoordinator().coordinate(readingItemAt: target, options: [], error: &coordError) { url in
                        result = Result { String(decoding: try Data(contentsOf: url), as: UTF8.self) }
                    }
                    if let e = coordError { throw e }
                    return try result.get()
                }
                call.resolve(["data": text])
            } catch {
                call.reject("Could not read the backup: \(error.localizedDescription)")
            }
        }
    }
}
