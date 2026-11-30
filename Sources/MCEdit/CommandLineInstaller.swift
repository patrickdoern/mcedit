import AppKit
import MCEditCore

final class CommandLineInstaller: NSObject {
    static let shared = CommandLineInstaller()

    @objc func install() {
        let title = localized("Befehl mcedit")
        guard let resources = Bundle.main.resourcePath, FileManager.default.fileExists(atPath: resources + "/bin/mcedit") else {
            Dialogs.info(title: title, message: localized("Der Befehl ist nur in der gebündelten App enthalten (Entwicklungsbuild)."))
            return
        }
        let tools = CommandLineTools(scripts: resources + "/bin", appPath: Bundle.main.bundlePath)
        guard Dialogs.confirm(title: title, message: localized("mcedit nach ~/.local/bin installieren? Ein mcedit von Moonlight Commander wird ersetzt und öffnet danach Moonlight Edit."), confirm: localized("Installieren")) else { return }
        let outcome: CommandLineTools.Outcome
        do {
            outcome = try tools.install()
        } catch {
            Dialogs.show(error: error)
            return
        }
        guard outcome.skipped.isEmpty else {
            Dialogs.info(title: title, message: localized("~/.local/bin/mcedit gehört zu einem anderen Editor und bleibt unverändert."))
            return
        }
        let message = localized("Installiert: %@", outcome.installed.joined(separator: ", ") as NSString)
        guard !tools.isOnPath else {
            Dialogs.info(title: title, message: message)
            return
        }
        guard (ProcessInfo.processInfo.environment["SHELL"] ?? "/bin/zsh").hasSuffix("/zsh") else {
            Dialogs.info(title: title, message: message + "\n\n" + localized("~/.local/bin steht noch nicht im PATH. Bitte in der Konfiguration der Shell ergänzen:") + "\n" + #"export PATH="$HOME/.local/bin:$PATH""#)
            return
        }
        guard Dialogs.confirm(title: title, message: message + "\n\n" + localized("~/.local/bin steht noch nicht im PATH. Eintrag in ~/.zshrc ergänzen?"), confirm: localized("Ergänzen"), cancel: localized("Nein")) else { return }
        do {
            try tools.addToPath()
            Dialogs.info(title: title, message: localized("~/.zshrc ergänzt. Der Befehl steht in neuen Terminalfenstern bereit."))
        } catch {
            Dialogs.show(error: error)
        }
    }
}
