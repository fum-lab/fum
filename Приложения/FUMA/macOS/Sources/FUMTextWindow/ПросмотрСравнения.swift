import AppKit
import UniformTypeIdentifiers

@MainActor
final class ПросмотрСравнения: NSObject {
    typealias Ответ = @MainActor (URL?) -> Void
    private let выбрать: (@escaping Ответ) -> Void
    private let показать: (NSAlert) -> Void

    init(выбрать: @escaping (@escaping Ответ) -> Void, показать: @escaping (NSAlert) -> Void) {
        self.выбрать = выбрать
        self.показать = показать
    }

    convenience init(окно: NSWindow) {
        self.init(выбрать: { [weak окно] ответ in
            guard let окно else { return }
            let выбор = NSOpenPanel()
            выбор.title = "Выберите пример.json из каталога проверки FUMA"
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
        let пункт = NSMenuItem(title: "Открыть сравнение журнала…",
                               action: #selector(открыть), keyEquivalent: "")
        пункт.target = self
        return пункт
    }

    @objc private func открыть() {
        выбрать { [weak self] путь in
            guard let self, let путь else { return }
            let показ = NSAlert()
            do {
                let отчёт = try СравнениеЖурнала.прочитать(путь)
                показ.messageText = "Сравнение программ журнала"
                показ.informativeText = отчёт.текст
                показ.alertStyle = .informational
            } catch {
                показ.messageText = "Не удалось открыть сравнение"
                показ.informativeText = "Выберите файл пример.json размером до 64 КиБ из каталога проверки FUMA."
                показ.alertStyle = .warning
            }
            показ.addButton(withTitle: "Закрыть")
            self.показать(показ)
        }
    }
}
