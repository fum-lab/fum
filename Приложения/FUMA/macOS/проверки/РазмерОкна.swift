import AppKit

@main struct ПроверкаРамки {
    @MainActor static func main() {
        _ = NSApplication.shared
        let домен = CommandLine.arguments[1]
        precondition(домен.hasPrefix("fum.test.window.") && UUID(uuidString: String(домен.dropFirst("fum.test.window.".count))) != nil)
        let настройки = UserDefaults(suiteName: домен)!
        let окно = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 820, height: 360),
                            styleMask: [.titled, .resizable], backing: .buffered, defer: false)
        let размер = NSSize(width: 742, height: 315)
        let память = СостояниеОкна(настройки: настройки)
        switch CommandLine.arguments[2] {
        case "запись":
            precondition(память.восстановить(окно))
            окно.setContentSize(размер)
            окно.center()
            настройки.set(NSStringFromRect(окно.frame), forKey: "эталон")
            память.сохранить(окно)
        case "чтение":
            precondition(!память.восстановить(окно))
            precondition(окно.contentView?.bounds.size == размер)
            precondition(NSStringFromRect(окно.frame) == настройки.string(forKey: "эталон"))
            память.переход = true
            окно.setContentSize(NSSize(width: 930, height: 490))
            память.сохранить(окно)
            память.полныйЭкран(true)
        case "возврат":
            precondition(память.восстановить(окно))
            precondition(окно.contentView?.bounds.size == размер)
            precondition(NSStringFromRect(окно.frame) == настройки.string(forKey: "эталон"))
            память.полныйЭкран(false)
            precondition(!СостояниеОкна(настройки: настройки).восстановить(окно))
            настройки.removePersistentDomain(forName: домен)
        default: fatalError()
        }
        precondition(настройки.synchronize())
    }
}
