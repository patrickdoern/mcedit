import AppKit
import MCEditCore

enum MainMenu {
    static func make() -> NSMenu {
        let menu = NSMenu()
        for submenu in [appMenu(), fileMenu(), editMenu(), viewMenu(), windowMenu()] {
            let item = NSMenuItem()
            item.submenu = submenu
            menu.addItem(item)
        }
        return menu
    }

    private static func appMenu() -> NSMenu {
        let menu = NSMenu(title: "Moonlight Edit")
        menu.addItem(item(localized("Über Moonlight Edit"), #selector(NSApplication.orderFrontStandardAboutPanel(_:))))
        let updates = item(localized("Nach Updates suchen …"), #selector(UpdateNotifier.checkNow))
        updates.target = UpdateNotifier.shared
        menu.addItem(updates)
        let onLaunch = item(localized("Beim Start nach Updates suchen"), #selector(UpdateNotifier.toggleCheckOnLaunch(_:)))
        onLaunch.target = UpdateNotifier.shared
        menu.addItem(onLaunch)
        let command = item(localized("Befehl mcedit installieren …"), #selector(CommandLineInstaller.install))
        command.target = CommandLineInstaller.shared
        menu.addItem(command)
        menu.addItem(.separator())
        menu.addItem(item(localized("Moonlight Edit ausblenden"), #selector(NSApplication.hide(_:)), "h"))
        menu.addItem(item(localized("Andere ausblenden"), #selector(NSApplication.hideOtherApplications(_:)), "h", [.command, .option]))
        menu.addItem(.separator())
        menu.addItem(item(localized("Moonlight Edit beenden"), #selector(NSApplication.terminate(_:)), "q"))
        return menu
    }

    private static func fileMenu() -> NSMenu {
        let menu = NSMenu(title: localized("Datei"))
        menu.addItem(item(localized("Neue Datei …"), #selector(AppDelegate.newFile(_:)), "n"))
        menu.addItem(item(localized("Öffnen …"), #selector(AppDelegate.openFile(_:)), "o"))
        menu.addItem(item(localized("Anzeigen …"), #selector(AppDelegate.viewFile(_:)), "o", [.command, .shift]))
        menu.addItem(.separator())
        menu.addItem(item(localized("Sichern"), #selector(EditorWindowController.saveDocument(_:)), "s"))
        menu.addItem(item(localized("Fenster schließen"), #selector(NSWindow.performClose(_:)), "w"))
        return menu
    }

    private static func editMenu() -> NSMenu {
        let menu = NSMenu(title: localized("Bearbeiten"))
        menu.addItem(item(localized("Rückgängig"), Selector(("undo:")), "z"))
        menu.addItem(item(localized("Wiederholen"), Selector(("redo:")), "z", [.command, .shift]))
        menu.addItem(.separator())
        menu.addItem(item(localized("Ausschneiden"), #selector(NSText.cut(_:)), "x"))
        menu.addItem(item(localized("Kopieren"), #selector(NSText.copy(_:)), "c"))
        menu.addItem(item(localized("Einsetzen"), #selector(NSText.paste(_:)), "v"))
        menu.addItem(item(localized("Alles auswählen"), #selector(NSText.selectAll(_:)), "a"))
        menu.addItem(.separator())
        menu.addItem(item(localized("Suchen …"), #selector(EditorWindowController.findText(_:)), "f"))
        menu.addItem(item(localized("Weitersuchen"), #selector(EditorWindowController.findNext(_:)), "g"))
        menu.addItem(item(localized("Ersetzen …"), #selector(EditorWindowController.replaceText(_:)), "f", [.command, .option]))
        menu.addItem(item(localized("Gehe zu Zeile …"), #selector(EditorWindowController.goToLine(_:)), "l", [.command, .option]))
        menu.addItem(item(localized("Datei einfügen …"), #selector(EditorWindowController.insertFile(_:)), "i", [.command, .option]))
        menu.addItem(item(localized("Block sichern …"), #selector(EditorWindowController.saveBlock(_:)), "b", [.command, .option]))
        menu.addItem(item(localized("Codierung …"), #selector(EditorWindowController.chooseEncoding(_:)), "e", [.command, .option]))
        menu.addItem(item(localized("Zeile löschen"), #selector(EditorWindowController.deleteLine(_:)), "k", [.command, .shift]))
        return menu
    }

    private static func viewMenu() -> NSMenu {
        let menu = NSMenu(title: localized("Ansicht"))
        menu.addItem(item(localized("Hex-Ansicht"), #selector(EditorWindowController.toggleHex(_:)), "h", [.command, .option]))
        menu.addItem(item(localized("Vorschau/Quelltext"), #selector(EditorWindowController.togglePreview(_:)), "p", [.command, .option]))
        menu.addItem(item(localized("Zeilenumbruch"), #selector(EditorWindowController.toggleWrap(_:)), "w", [.command, .option]))
        menu.addItem(.separator())
        for (index, scheme) in Palette.all.enumerated() {
            let entry = item(scheme.name, #selector(SchemeMenuTarget.select(_:)))
            entry.tag = index
            entry.target = SchemeMenuTarget.shared
            menu.addItem(entry)
        }
        return menu
    }

    private static func windowMenu() -> NSMenu {
        let menu = NSMenu(title: localized("Fenster"))
        menu.addItem(item(localized("Im Dock ablegen"), #selector(NSWindow.performMiniaturize(_:)), "m"))
        menu.addItem(item(localized("Zoomen"), #selector(NSWindow.performZoom(_:))))
        NSApp.windowsMenu = menu
        return menu
    }

    private static func item(_ title: String, _ action: Selector, _ key: String = "", _ modifiers: NSEvent.ModifierFlags = .command) -> NSMenuItem {
        let item = NSMenuItem(title: title, action: action, keyEquivalent: key)
        item.keyEquivalentModifierMask = key.isEmpty ? [] : modifiers
        return item
    }
}

final class SchemeMenuTarget: NSObject, NSMenuItemValidation {
    static let shared = SchemeMenuTarget()

    @objc func select(_ sender: NSMenuItem) {
        Theme.select(sender.tag)
    }

    func validateMenuItem(_ menuItem: NSMenuItem) -> Bool {
        menuItem.state = menuItem.tag == Settings.scheme ? .on : .off
        return true
    }
}
