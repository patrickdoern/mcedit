import AppKit
import MCEditCore

enum Dialogs {
    static func prompt(title: String, message: String, value: String = "", confirm: String = localized("OK")) -> String? {
        let dialog = ClassicDialog(title: title, message: message)
        let field = dialog.addText(value: value)
        dialog.addButton(confirm, isDefault: true)
        dialog.addButton(localized("Abbrechen"), isCancel: true)
        guard dialog.run() == 0 else { return nil }
        let result = field.stringValue.trimmingCharacters(in: .whitespaces)
        return result.isEmpty ? nil : result
    }

    struct FormResult {
        let choice: Int
        let checks: [Bool]
    }

    static func form(title: String, message: String = "", popup: (label: String, options: [String], selected: Int)? = nil, checks: [(title: String, value: Bool)] = [], confirm: String = localized("OK")) -> FormResult? {
        let dialog = ClassicDialog(title: title, message: message)
        let choiceItem = popup.map { dialog.addChoice(label: $0.label, options: $0.options, selected: $0.selected) }
        let checkItems = checks.map { dialog.addCheck($0.title, value: $0.value) }
        dialog.addButton(confirm, isDefault: true)
        dialog.addButton(localized("Abbrechen"), isCancel: true)
        guard dialog.run() == 0 else { return nil }
        return FormResult(choice: choiceItem.map(dialog.choice) ?? 0, checks: checkItems.map(dialog.isChecked))
    }

    static func searchForm(title: String, fields: [(label: String, value: String)], checks: [(title: String, value: Bool)], message: String = "", confirm: String) -> (values: [String], checks: [Bool])? {
        let dialog = ClassicDialog(title: title, message: message)
        let inputs = fields.map { dialog.addText(label: $0.label, value: $0.value) }
        let checkItems = checks.map { dialog.addCheck($0.title, value: $0.value) }
        dialog.addButton(confirm, isDefault: true)
        dialog.addButton(localized("Abbrechen"), isCancel: true)
        guard dialog.run() == 0 else { return nil }
        return (inputs.map(\.stringValue), checkItems.map(dialog.isChecked))
    }

    static func confirm(title: String, message: String, confirm: String, cancel: String = localized("Abbrechen"), destructive: Bool = false) -> Bool {
        let dialog = ClassicDialog(title: title, message: message, warning: destructive)
        dialog.addButton(confirm, isDefault: true)
        dialog.addButton(cancel, isCancel: true)
        return dialog.run() == 0
    }

    static func show(error: Error) {
        let dialog = ClassicDialog(title: localized("Fehler"), message: error.localizedDescription, warning: true)
        dialog.addButton(localized("OK"), isDefault: true, isCancel: true)
        _ = dialog.run()
    }

    static func info(title: String, message: String) {
        let dialog = ClassicDialog(title: title, message: message)
        dialog.addButton(localized("OK"), isDefault: true, isCancel: true)
        _ = dialog.run()
    }

    static func askToSave(name: String) -> NSApplication.ModalResponse {
        let dialog = ClassicDialog(title: localized("Ungespeicherte Änderungen"), message: localized("„%@“ wurde geändert. Änderungen speichern?", name as NSString))
        dialog.addButton(localized("Speichern"), isDefault: true)
        dialog.addButton(localized("Nicht speichern"))
        dialog.addButton(localized("Abbrechen"), isCancel: true)
        switch dialog.run() {
        case 0: return .alertFirstButtonReturn
        case 1: return .alertSecondButtonReturn
        default: return .alertThirdButtonReturn
        }
    }
}
