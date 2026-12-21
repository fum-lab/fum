import AppKit
import UniformTypeIdentifiers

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
        let панели = ПанелиРедактора(язык: язык)
        let отчёт = панели.сравнение()
        precondition(отчёт.allowedContentTypes.map(\.identifier) == ["public.json"])
        precondition(отчёт.canChooseFiles && !отчёт.canChooseDirectories)
        precondition(отчёт.title == язык.заголовокВыбора)
        for назначение in [ПанелиРедактора.Каталог.архив, .снимок] {
            let выбор = панели.каталог(назначение)
            precondition(!выбор.canChooseFiles && выбор.canChooseDirectories && !выбор.isVisible)
            precondition(выбор.title?.contains(ru ? "архив" : "Archive") == true)
        }
        let история = панели.история()
        precondition(история.prompt == (ru ? "Продолжить" : "Continue"))
        precondition(история.title == (ru ? "Новый сегмент истории" : "New History Segment"))
        precondition(история.nameFieldStringValue == (ru ? "Продолжение FUMA" : "FUMA Continuation"))
        let сцена = панели.геометрия()
        precondition(сцена.nameFieldStringValue == (ru ? "Геометрия-сцены-FUMA.plist" : "FUMA-Scene-Geometry.plist"))
        precondition(!история.isVisible && !сцена.isVisible && !отчёт.isVisible)
        let ошибка = NSError(domain: "FUMA", code: 1, userInfo: [NSLocalizedDescriptionKey: "test-detail"])
        for операция in [ПанелиРедактора.Операция.архив, .снимок, .история, .геометрия] {
            let показ = панели.отказ(операция, ошибка)
            precondition(показ.informativeText.contains("test-detail"))
            precondition(показ.messageText != "test-detail")
        }
        let отказ = панели.отказ(.геометрия, CocoaError(.fileWriteUnknown))
        precondition(отказ.messageText == (ru ? "Геометрия предъявленного кадра недоступна" : "Frame Geometry Unavailable"))
        var файлы: [URL?] = [nil, URL(fileURLWithPath: аргументы[1]),
                             URL(fileURLWithPath: аргументы[2]), URL(fileURLWithPath: #filePath)]
        var отчёты: [NSAlert] = []
        var попытка = 0
        var подсказки = 0
        var сбой: ОтказЖурнала?
        let файл = URL(fileURLWithPath: аргументы[0]).deletingLastPathComponent().appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: файл) }
        var выборФайла: URL?
        let просмотр = ПросмотрСравнения(язык: язык, выбрать: { ответ in ответ(файлы.removeFirst()) },
                                        показать: { отчёты.append($0) }, запросить: { лист, ответ in
            if лист.accessoryView == nil {
                подсказки += 1
                precondition(лист.buttons.first?.title == (ru ? "Попробовать" : "Try It"))
                for слово in ["−3", "−2", "19", ru ? "Сохранить программу журнала" : "Save Journal Program",
                              ru ? "Продолжить журнал" : "Resume Journal"] {
                    precondition(лист.informativeText.contains(слово))
                }
                ответ(подсказки == 2)
                return
            }
            if сбой != nil { ответ(true); return }
            попытка += 1
            if попытка > 3 {
                let элементы = (лист.accessoryView as! NSStackView).arrangedSubviews
                let флаги = элементы.compactMap { $0 as? NSButton }
                precondition(флаги.count == 2 && флаги[0].state == .on && флаги[1].state == .off)
                ответ(попытка != 4)
                return
            }
            let поля = (лист.accessoryView as! NSStackView).arrangedSubviews.compactMap { $0 as? NSTextField }.filter { $0.isEditable }
            precondition(поля.map(\.stringValue) == ["-3", "19"])
            precondition(лист.buttons.last?.title == (ru ? "Отмена" : "Cancel"))
            поля[0].stringValue = попытка == 2 ? "-2" : "-17"
            поля[1].stringValue = "41"
            ответ(попытка != 1)
        }, файл: { _, ответ in ответ(выборФайла) }, продолжить: { данные, вход in
            precondition(вход == ["0", "19", "true", "false"])
            #if FUMA_MENU_GRAPHS
            return try ПримерЖурнала.продолжить(данные, вход)
            #else
            guard данные == Data([1]) else { throw CocoaError(.fileReadCorruptFile) }
            return "19"
            #endif
        }, пример: { параметры, принять in
            if let сбой { throw сбой }
            #if FUMA_MENU_GRAPHS
            return try ПримерЖурнала.выполнить(URL(fileURLWithPath: "fuma/packages/обратная-связь"), параметры, принять: принять)
            #else
            if параметры == ["-2", "41"] { throw ОшибкаВходаЖурнала() }
            precondition(параметры == ["-17", "41"])
            принять(Data([1]))
            return try СравнениеЖурнала.прочитать(URL(fileURLWithPath: аргументы[2]))
            #endif
        })
        let наблюдение = НаблюдениеУказателя()
        let команды = КомандыРедактора(история: #selector(NSWindow.orderOut(_:)),
                                       снимок: #selector(NSWindow.orderFront(_:)),
                                       архив: #selector(NSWindow.orderBack(_:)),
                                       геометрия: #selector(NSWindow.zoom(_:)),
                                       чтение: #selector(NSWindow.miniaturize(_:)), наблюдение: наблюдение)
        let обычное = просмотр.меню(окно: окно, цель: окно, команды: команды)
        let приложениеМеню = обычное.меню.item(at: 0)!.submenu!
        let меню = обычное.меню.item(at: 1)!.submenu!
        precondition(меню.title == (ru ? "Вид" : "View"))
        precondition(приложениеМеню.items.map(\.title) == (ru
            ? ["Завершить FUMA", "Продолжить историю в новом сегменте"]
            : ["Quit FUMA", "Continue History in a New Segment"]))
        precondition(приложениеМеню.items[0].keyEquivalent == "q")
        precondition(меню.items[0].keyEquivalent == "f" && меню.items[0].keyEquivalentModifierMask == [.control, .command])
        precondition(меню.items[0].action == #selector(NSWindow.toggleFullScreen(_:)))
        precondition(меню.items.map(\.title) == (ru
            ? ["Полноэкранный режим", "Открыть сравнение журнала…", "Запустить пример самоисправления", "Сохранить программу журнала…", "Продолжить журнал…", "Снять весь дисплей и области внимания",
               "Открыть архив областей внимания", "Сохранить геометрию сцены", "Записывать действия указателя", "Разрешить локальное чтение доски"]
            : ["Toggle Full Screen", "Open Journal Comparison…", "Run Self-Repair Example", "Save Journal Program…", "Resume Journal…", "Capture Display and Attention Areas",
               "Open Attention Archive", "Save Scene Geometry", "Record Pointer Actions", "Allow Local Board Reading"]))
        precondition(приложениеМеню.items[1].action == команды.история)
        precondition(меню.items.dropFirst(5).filter { $0.target === окно }.compactMap(\.action) ==
                     [команды.снимок, команды.архив, команды.геометрия, команды.чтение])
        let переключатель = меню.items[8]
        precondition(переключатель.target === наблюдение && переключатель.state == .on && наблюдение.включено)
        for включено in [false, true] {
            меню.performActionForItem(at: 8)
            precondition(наблюдение.включено == включено)
            precondition(наблюдение.действие(текущаяВерсия: true) == (включено ? .выборСЗаписью : .толькоВыбор))
            precondition(наблюдение.действие(текущаяВерсия: false) == (включено ? .обращениеКПрошлому : nil))
            precondition(переключатель.state == (включено ? .on : .off))
            precondition(!окно.isVisible && !приложение.isActive)
        }
        precondition(обычное.чтение === меню.items.last && обычное.чтение?.state == .off)
        let особое = просмотр.меню(окно: окно, цель: окно, команды: nil)
        precondition(особое.чтение == nil && особое.меню.items.allSatisfy { $0.submenu?.numberOfItems == 1 })
        for номер in 0...3 {
            меню.performActionForItem(at: 1)
            precondition(отчёты.count == номер)
            precondition(текст.string == "Сохранить ввод" && текст.selectedRange() == выбор)
            precondition(!окно.isVisible && !приложение.isActive)
        }
        меню.performActionForItem(at: 2)
        precondition(отчёты.count == 3)
        меню.performActionForItem(at: 2)
        precondition(отчёты.count == 4 && отчёты[3].alertStyle == .warning)
        precondition(обычное.меню.numberOfItems == 3 && особое.меню.numberOfItems == 2)
        let справка = обычное.меню.items[2].submenu!
        precondition(справка.title == (ru ? "Справка" : "Help"))
        precondition(справка.items[0].title == (ru ? "Первый пример FUMA" : "Your First FUMA Example"))
        справка.performActionForItem(at: 0)
        precondition(попытка == 2 && отчёты.count == 4)
        справка.performActionForItem(at: 0)
        precondition(попытка == 3 && подсказки == 2)
        precondition(отчёты.count == 5 && отчёты[4].informativeText.contains(ru ? "Интерпретатор" : "Interpreter"))
        precondition(отчёты[4].informativeText.contains("Swift"))
        precondition(отчёты[4].informativeText.contains("-17") && отчёты[4].informativeText.contains("41"))
        меню.performActionForItem(at: 3)
        precondition(!FileManager.default.fileExists(atPath: файл.path))
        выборФайла = файл
        меню.performActionForItem(at: 3)
        precondition(FileManager.default.fileExists(atPath: файл.path))
        меню.performActionForItem(at: 4)
        precondition(отчёты.count == 5)
        меню.performActionForItem(at: 4)
        precondition(отчёты.last?.informativeText == "19")
        #if FUMA_MENU_GRAPHS
        выборФайла = URL(fileURLWithPath: аргументы[1]).deletingLastPathComponent().appendingPathComponent("итог.json")
        let ранее = отчёты.count
        меню.performActionForItem(at: 4)
        precondition(отчёты.count == ранее + 1 && отчёты.last?.informativeText == "19")
        выборФайла = файл
        #endif
        try! Data([0]).write(to: файл)
        меню.performActionForItem(at: 4)
        precondition(отчёты.last?.alertStyle == .warning)
        let версии = try! Data(contentsOf: файл)
        precondition(версии == Data([0]))
        for причина in [ОтказЖурнала.проверка, .расхождение, .версия] {
            сбой = причина
            меню.performActionForItem(at: 2)
            let лист = отчёты.last!
            precondition(лист.alertStyle == .warning && лист.informativeText.contains(причина.rawValue))
            precondition(лист.informativeText.contains(ru ? "предыдущая" : "previous"))
        }
        сбой = nil
        меню.performActionForItem(at: 3)
        меню.performActionForItem(at: 4)
        precondition(отчёты.last?.informativeText == "19")
        precondition(текст.string == "Сохранить ввод" && текст.selectedRange() == выбор && !приложение.isActive)
        precondition(отчёты[0].alertStyle == .informational && отчёты[0].informativeText.contains(ru ? "Ожидание: -2" : "Expected: -2"))
        precondition(отчёты[1].informativeText.contains(ru ? "До исправления: -17" : "Before repair: -17"))
        precondition(отчёты[2].alertStyle == .warning)
        precondition(отчёты.allSatisfy { $0.buttons.first?.title == (ru ? "Закрыть" : "Close") })
        precondition(отчёты[2].messageText == (ru ? "Не удалось открыть сравнение" : "Cannot Open Comparison"))
        precondition(отчёты[0].informativeText.contains(ru ? "Ввод: нет" : "Input: no"))
        precondition(язык.заголовокВыбора.contains(ru ? "Выберите" : "Choose"))
    }
}
