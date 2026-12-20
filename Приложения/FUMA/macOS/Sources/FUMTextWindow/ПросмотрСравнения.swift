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
