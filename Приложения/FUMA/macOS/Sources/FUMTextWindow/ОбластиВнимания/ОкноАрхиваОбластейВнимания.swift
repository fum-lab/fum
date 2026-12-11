import AppKit
import SwiftUI
import КонтейнерНаблюдений
import ПутиИсполнения

@MainActor
final class ОкноАрхиваОбластейВнимания: NSObject, NSApplicationDelegate {
    static func открыть(_ путь: String) throws {
        let приложение = NSApplication.shared
        let окно = try создать(путь)
        let делегат = Self()
        приложение.delegate = делегат
        приложение.setActivationPolicy(.regular)
        окно.center()
        окно.makeKeyAndOrderFront(nil)
        приложение.activate()
        withExtendedLifetime((делегат, окно)) { приложение.run() }
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }

    static func создать(_ путь: String) throws -> NSWindow {
        let каталог = try ПутиПриложения.внешнийФизическийКаталог(путь)
        guard let событие = UUID(uuidString: каталог.lastPathComponent) else {
            throw СнимокОбластейВнимания.Ошибка.неверныйАдрес
        }
        let сегмент = try Сегмент(кореньДанных: каталог, запись: false, создать: false)
        let снимок = try СнимокОбластейВнимания.повторить(событие, из: сегмент)
        let состояние = try ВыборОбластиВнимания(снимок: снимок, сегмент: сегмент)
        let окно = NSWindow(contentRect: CGRect(x: 0, y: 0, width: 900, height: 610),
                            styleMask: [.titled, .closable, .resizable], backing: .buffered, defer: false)
        окно.title = "Области внимания FUMA"
        окно.isReleasedWhenClosed = false
        окно.contentView = NSHostingView(rootView: ПросмотрОбластейВнимания(состояние: состояние))
        return окно
    }
}
