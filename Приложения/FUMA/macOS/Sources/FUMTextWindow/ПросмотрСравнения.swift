import AppKit
import UniformTypeIdentifiers

@MainActor
final class ПросмотрСравнения: NSObject {
    typealias Ответ = @MainActor (URL?) -> Void
    private let выбрать: (@escaping Ответ) -> Void
    private let показать: (NSAlert) -> Void

    private let язык: ЯзыкСравнения

    init(язык: ЯзыкСравнения, выбрать: @escaping (@escaping Ответ) -> Void, показать: @escaping (NSAlert) -> Void) {
        self.язык = язык
        self.выбрать = выбрать
        self.показать = показать
    }

    convenience init(окно: NSWindow) {
        let язык = ЯзыкСравнения(Locale.preferredLanguages)
        self.init(язык: язык, выбрать: { [weak окно] ответ in
            guard let окно else { return }
            let выбор = NSOpenPanel()
            выбор.title = язык.заголовокВыбора
            выбор.allowedContentTypes = [.json]
            выбор.beginSheetModal(for: окно) { результат in
                ответ(результат == .OK ? выбор.url : nil)
            }
        }, показать: { [weak окно] отчёт in
            guard let окно else { return }
            отчёт.beginSheetModal(for: окно)
        })
    }

    func пункт() -> NSMenuItem {
        let пункт = NSMenuItem(title: язык == .русский ? "Открыть сравнение журнала…" : "Open Journal Comparison…",
                               action: #selector(открыть), keyEquivalent: "")
        пункт.target = self
        return пункт
    }

    @objc private func открыть() {
        выбрать { [weak self] путь in
            guard let self, let путь else { return }
            let ru = self.язык == .русский
            let показ = NSAlert()
            do {
                let отчёт = try СравнениеЖурнала.прочитать(путь)
                показ.messageText = ru ? "Сравнение программ журнала" : "Journal Comparison"
                показ.informativeText = отчёт.текст(на: self.язык)
                показ.alertStyle = .informational
            } catch {
                показ.messageText = ru ? "Не удалось открыть сравнение" : "Cannot Open Comparison"
                показ.informativeText = ru
                    ? "Выберите файл пример.json размером до 64 КиБ из каталога проверки FUMA."
                    : "Choose a пример.json file up to 64 KiB from your FUMA run directory."
                показ.alertStyle = .warning
            }
            показ.addButton(withTitle: ru ? "Закрыть" : "Close")
            self.показать(показ)
        }
    }
}

struct КомандыРедактора {
    let история, снимок, архив, геометрия, чтение: Selector
}

extension ПросмотрСравнения {
    func меню(окно: NSWindow, цель: NSObject, команды: КомандыРедактора?) -> (меню: NSMenu, чтение: NSMenuItem?) {
        let ru = язык == .русский
        let главное = NSMenu()
        let приложение = NSMenu()
        let вид = NSMenu(title: ru ? "Вид" : "View")
        for раздел in [приложение, вид] {
            let пункт = NSMenuItem(title: раздел.title, action: nil, keyEquivalent: "")
            главное.addItem(пункт)
            пункт.submenu = раздел
        }
        приложение.addItem(withTitle: ru ? "Завершить FUMA" : "Quit FUMA",
                           action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        let экран = вид.addItem(withTitle: ru ? "Полноэкранный режим" : "Toggle Full Screen",
                                action: #selector(NSWindow.toggleFullScreen(_:)), keyEquivalent: "f")
        экран.keyEquivalentModifierMask = [.control, .command]
        экран.target = окно
        guard let команды else { return (главное, nil) }

        @discardableResult
        func добавить(_ раздел: NSMenu, _ русский: String, _ английский: String, _ действие: Selector) -> NSMenuItem {
            let пункт = раздел.addItem(withTitle: ru ? русский : английский, action: действие, keyEquivalent: "")
            пункт.target = цель
            return пункт
        }
        добавить(приложение, "Продолжить историю в новом сегменте", "Continue History in a New Segment", команды.история)
        вид.addItem(пункт())
        добавить(вид, "Снять весь дисплей и области внимания", "Capture Display and Attention Areas", команды.снимок)
        добавить(вид, "Открыть архив областей внимания", "Open Attention Archive", команды.архив)
        добавить(вид, "Сохранить геометрию сцены", "Save Scene Geometry", команды.геометрия)
        let чтение = добавить(вид, "Разрешить локальное чтение доски", "Allow Local Board Reading", команды.чтение)
        return (главное, чтение)
    }
}
