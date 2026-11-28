import AppKit
import MCEditCore

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var editors: [EditorWindowController] = []

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.mainMenu = MainMenu.make()
        if !Bundle.main.bundlePath.hasSuffix(".app") { NSApp.applicationIconImage = Bundle.module.url(forResource: "AppIcon", withExtension: "icns").flatMap(NSImage.init(contentsOf:)) }
        CommandLine.arguments.dropFirst().filter { !$0.hasPrefix("-") }.forEach { open(path: URL(fileURLWithPath: ($0 as NSString).expandingTildeInPath).path, readOnly: false) }
        NSApp.activate(ignoringOtherApps: true)
        DispatchQueue.main.async { [self] in
            UpdateNotifier.shared.checkOnLaunch()
            guard editors.isEmpty else { return }
            openFile(nil)
            if editors.isEmpty { NSApp.terminate(nil) }
        }
    }

    func application(_ application: NSApplication, open urls: [URL]) {
        for url in urls {
            if url.isFileURL {
                open(path: url.path, readOnly: false)
            } else if url.scheme == "moonlight-edit", url.host == "edit" || url.host == "view" {
                let paths = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems?.filter { $0.name == "path" }.compactMap(\.value).filter { $0.hasPrefix("/") } ?? []
                paths.forEach { open(path: $0, readOnly: url.host == "view") }
            }
        }
    }

    @objc func newFile(_ sender: Any?) {
        let directory = (NSApp.keyWindow?.windowController as? EditorWindowController)?.directory ?? NSHomeDirectory()
        guard let text = Dialogs.prompt(title: localized("Neue Datei"), message: localized("Pfad der Datei:"), value: directory + "/", confirm: localized("Anlegen")) else { return }
        open(path: PosixPath.resolve(text, relativeTo: directory, home: NSHomeDirectory()), readOnly: false)
    }

    @objc func openFile(_ sender: Any?) {
        choose(readOnly: false)
    }

    @objc func viewFile(_ sender: Any?) {
        choose(readOnly: true)
    }

    private func choose(readOnly: Bool) {
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = true
        panel.canChooseDirectories = false
        panel.showsHiddenFiles = true
        guard panel.runModal() == .OK else { return }
        panel.urls.forEach { open(path: $0.path, readOnly: readOnly) }
    }

    private func open(path: String, readOnly: Bool) {
        if let existing = editors.first(where: { $0.path == path && $0.readOnly == readOnly }) {
            return existing.showWindow(nil)
        }
        let file: (data: Data, permissions: UInt16)
        if FileManager.default.fileExists(atPath: path) || readOnly {
            do {
                file = try TextFile.read(path)
            } catch {
                return Dialogs.show(error: error)
            }
        } else {
            file = (Data(), TextFile.defaultPermissions)
        }
        let editor = EditorWindowController(path: path, data: file.data, permissions: file.permissions, readOnly: readOnly)
        editor.onClose = { [weak self] closed in self?.editors.removeAll { $0 === closed } }
        if let last = editors.last?.window, let window = editor.window {
            window.setFrameTopLeftPoint(window.cascadeTopLeft(from: NSPoint(x: last.frame.minX, y: last.frame.maxY)))
        }
        editors.append(editor)
        editor.showWindow(nil)
        NSDocumentController.shared.noteNewRecentDocumentURL(URL(fileURLWithPath: path))
    }

    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        guard editors.contains(where: \.hasUnsavedChanges) else { return .terminateNow }
        let proceed = Dialogs.confirm(title: localized("Ungespeicherte Änderungen"), message: localized("In geöffneten Editor-Fenstern gibt es ungespeicherte Änderungen. Trotzdem beenden?"), confirm: localized("Beenden"), destructive: true)
        return proceed ? .terminateNow : .terminateCancel
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        true
    }
}
