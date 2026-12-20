import AppKit

@main
struct ПроверитьМенюСравнения {
    @MainActor static func main() {
        let аргументы = CommandLine.arguments
        precondition(аргументы.count == 3)
        let приложение = NSApplication.shared
        _ = приложение.setActivationPolicy(.prohibited)
        precondition(приложение.activationPolicy() == .prohibited && !приложение.isActive)
        let окно = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 400, height: 300),
                            styleMask: [.titled], backing: .buffered, defer: true)
        let текст = NSTextView(frame: окно.contentView!.bounds)
        окно.contentView = текст
        текст.string = "Сохранить ввод"
        let выбор = NSRange(location: 1, length: 4)
        текст.setSelectedRange(выбор)
        precondition(ЯзыкСравнения(["fr", "ru-RU", "en"]) == .русский)
        precondition(ЯзыкСравнения(["en-GB", "ru"]) == .английский)
        precondition(ЯзыкСравнения(["ja-JP"]) == .английский)
        for язык in [ЯзыкСравнения.русский, .английский] {
            проверить(язык, аргументы, окно, текст, выбор, приложение)
        }
        print("FUMA: меню и отчёты проверены на двух языках без активации")
    }

    @MainActor static func проверить(_ язык: ЯзыкСравнения, _ аргументы: [String], _ окно: NSWindow,
                                     _ текст: NSTextView, _ выбор: NSRange, _ приложение: NSApplication) {
        let ru = язык == .русский
        let меню = NSMenu(title: "Вид")
        var файлы: [URL?] = [nil, URL(fileURLWithPath: аргументы[1]),
                             URL(fileURLWithPath: аргументы[2]), URL(fileURLWithPath: #filePath)]
        var отчёты: [NSAlert] = []
        let просмотр = ПросмотрСравнения(язык: язык, выбрать: { ответ in ответ(файлы.removeFirst()) },
                                        показать: { отчёты.append($0) })
        меню.addItem(просмотр.пункт())
        precondition(меню.item(at: 0)?.title == (ru ? "Открыть сравнение журнала…" : "Open Journal Comparison…"))
        for номер in 0...3 {
            меню.performActionForItem(at: 0)
            precondition(отчёты.count == номер)
            precondition(текст.string == "Сохранить ввод" && текст.selectedRange() == выбор)
            precondition(!окно.isVisible && !приложение.isActive)
        }
        precondition(отчёты[0].alertStyle == .informational && отчёты[0].informativeText.contains(ru ? "Ожидание: -2" : "Expected: -2"))
        precondition(отчёты[1].informativeText.contains(ru ? "До исправления: -17" : "Before repair: -17"))
        precondition(отчёты[2].alertStyle == .warning)
        precondition(отчёты.allSatisfy { $0.buttons.first?.title == (ru ? "Закрыть" : "Close") })
        precondition(отчёты[2].messageText == (ru ? "Не удалось открыть сравнение" : "Cannot Open Comparison"))
        precondition(отчёты[0].informativeText.contains(ru ? "Ввод: нет" : "Input: no"))
        precondition(язык.заголовокВыбора.contains(ru ? "Выберите" : "Choose"))
    }
}
