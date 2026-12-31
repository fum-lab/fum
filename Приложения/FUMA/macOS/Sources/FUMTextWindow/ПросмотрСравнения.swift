import FUMRehearsal
import AppKit
import UniformTypeIdentifiers

@MainActor
final class ПросмотрСравнения: NSObject {
    typealias Ответ = @MainActor (URL?) -> Void
    private let выбрать: (@escaping Ответ) -> Void
    private let показать: (NSAlert) -> Void

    typealias Запрос = (NSAlert, @escaping @MainActor (Bool) -> Void) -> Void
    private let запросить: Запрос
    typealias Пример = ([String], (Data) -> Void) throws -> СравнениеЖурнала
    typealias Файл = (Bool, @escaping Ответ) -> Void
    typealias Продолжение = (Data, [String]) throws -> String
    private let файл: Файл
    private let продолжить: Продолжение
    private var принято: Data?
    private let пример: Пример
    private let язык: ЯзыкСравнения
    var панели: ПанелиРедактора { ПанелиРедактора(язык: язык) }

    init(язык: ЯзыкСравнения, выбрать: @escaping (@escaping Ответ) -> Void, показать: @escaping (NSAlert) -> Void,
         запросить: @escaping Запрос, файл: @escaping Файл, продолжить: @escaping Продолжение,
         пример: @escaping Пример) {
        self.файл = файл
        self.продолжить = продолжить
        self.запросить = запросить
        self.пример = пример
        self.язык = язык
        self.выбрать = выбрать
        self.показать = показать
    }

    convenience init(окно: NSWindow, продолжить: @escaping Продолжение, пример: @escaping Пример) {
        let язык = ЯзыкСравнения(Locale.preferredLanguages)
        self.init(язык: язык, выбрать: { [weak окно] ответ in
            guard let окно else { return }
            let выбор = ПанелиРедактора(язык: язык).сравнение()
            выбор.beginSheetModal(for: окно) { результат in
                ответ(результат == .OK ? выбор.url : nil)
            }
        }, показать: { [weak окно] отчёт in
            guard let окно else { return }
            отчёт.beginSheetModal(for: окно)
        }, запросить: { [weak окно] лист, ответ in
            guard let окно else { return }
            лист.beginSheetModal(for: окно) { ответ($0 == .alertFirstButtonReturn) }
        }, файл: { [weak окно] запись, ответ in
            guard let окно else { return }
            let панель: NSSavePanel = запись ? NSSavePanel() : NSOpenPanel()
            панель.allowedContentTypes = [.json]
            панель.title = язык == .русский ? "Программа журнала" : "Journal Program"
            if запись { панель.nameFieldStringValue = язык == .русский ? "принято.json" : "accepted.json" }
            панель.beginSheetModal(for: окно) { ответ($0 == .OK ? панель.url : nil) }
        }, продолжить: продолжить, пример: пример)
    }

    func пункт() -> NSMenuItem {
        let пункт = NSMenuItem(title: язык == .русский ? "Открыть сравнение журнала…" : "Open Journal Comparison…",
                               action: #selector(открыть), keyEquivalent: "")
        пункт.target = self
        return пункт
    }

    private func сообщение(_ заголовок: String, _ текст: String, ошибка: Bool = false) {
        let лист = NSAlert()
        лист.messageText = заголовок
        лист.informativeText = текст
        лист.alertStyle = ошибка ? .warning : .informational
        лист.addButton(withTitle: язык == .русский ? "Закрыть" : "Close")
        показать(лист)
    }

    @objc private func сохранитьПрограмму() {
        let ru = язык == .русский
        guard let принято else {
            сообщение(ru ? "Сначала запустите пример самоисправления" : "Run the self-repair example first", "")
            return
        }
        файл(true) { [weak self] путь in
            guard let путь else { return }
            do { try принято.write(to: путь, options: .atomic) }
            catch { self?.сообщение(ru ? "Не удалось сохранить программу" : "Cannot Save Program", error.localizedDescription, ошибка: true) }
        }
    }

    @objc private func продолжитьЖурнал() {
        файл(false) { [weak self] путь in
            guard let self, let путь else { return }
            self.ввести(путь)
        }
    }

    @objc private func запуститьПример() { ввести(nil) }

    @objc private func первыйПример() {
        let ru = язык == .русский
        let лист = NSAlert()
        лист.messageText = ru ? "Как FUMA исправляет программу" : "How FUMA Repairs a Program"
        лист.informativeText = ru ? """
        1. Нажмите «Попробовать», затем «Запустить». Оставьте состояние −3 и адрес 19. Программа вернёт −3, а после исправления — ожидаемый код ошибки −2.

        2. Закройте отчёт. В меню «Вид» выберите «Сохранить программу журнала…».

        3. После перезапуска выберите «Вид» → «Продолжить журнал…» и откройте сохранённый файл. С исходными настройками программа вернёт адрес 19.

        Пример работает без сети и не меняет ваш текст.
        """ : """
        1. Choose Try It, then Run. Keep state −3 and address 19. The program returns −3 before repair and the expected error code −2 afterwards.

        2. Close the report. Choose View → Save Journal Program… to keep the repaired program.

        3. Restart FUMA, choose View → Resume Journal… and open the saved file. Run with the defaults to get address 19.

        The example runs offline and leaves your text unchanged.
        """
        лист.addButton(withTitle: ru ? "Попробовать" : "Try It")
        лист.addButton(withTitle: ru ? "Закрыть" : "Close").keyEquivalent = "\u{1b}"
        запросить(лист) { [weak self] запуск in
            if запуск { self?.запуститьПример() }
        }
    }

    private func ввести(_ путь: URL?) {
        let ru = язык == .русский
        let лист = NSAlert()
        лист.messageText = ru ? "Самоисправление журнала" : "Journal Self-Repair"
        лист.informativeText = ru ? "Введите целое состояние ниже −2 и неотрицательный целый адрес." : "Enter an integer state below −2 and a nonnegative integer address."
        let состояние = NSTextField(string: путь == nil ? "-3" : "0")
        let адрес = NSTextField(string: "19")
        let поля = NSStackView()
        поля.orientation = .vertical
        поля.alignment = .leading
        for (поле, имя) in [(состояние, ru ? "Состояние" : "State"), (адрес, ru ? "Адрес" : "Address")] {
            поля.addArrangedSubview(NSTextField(labelWithString: имя))
            поля.addArrangedSubview(поле)
            поле.widthAnchor.constraint(equalToConstant: 260).isActive = true
            поле.setAccessibilityLabel(имя)
        }
        let ввод = NSButton(checkboxWithTitle: ru ? "Ввод" : "Input", target: nil, action: nil)
        let готово = NSButton(checkboxWithTitle: ru ? "Результат готов" : "Result ready", target: nil, action: nil)
        if путь != nil {
            лист.messageText = ru ? "Продолжить журнал" : "Resume Journal"
            лист.informativeText = ru ? "Введите целые значения состояния и адреса." : "Enter integer state and address values."
            ввод.state = .on
            поля.addArrangedSubview(ввод)
            поля.addArrangedSubview(готово)
        }
        поля.setFrameSize(поля.fittingSize)
        лист.accessoryView = поля
        лист.addButton(withTitle: ru ? "Запустить" : "Run")
        лист.addButton(withTitle: ru ? "Отмена" : "Cancel").keyEquivalent = "\u{1b}"
        лист.window.initialFirstResponder = состояние
        состояние.nextKeyView = адрес
        запросить(лист) { [weak self] запуск in
            guard запуск else { return }
            guard let self else { return }
            var параметры = [состояние.stringValue, адрес.stringValue]
            guard let путь else { self.выполнитьПример(параметры); return }
            параметры += [String(ввод.state == .on), String(готово.state == .on)]
            do {
                let ответ = try self.продолжить(СравнениеЖурнала.данныеФайла(путь), параметры)
                self.сообщение(ru ? "Ответ программы журнала" : "Journal Program Result", ответ)
            } catch let отказ as ОтказЖурнала {
                self.сообщение(ru ? "Журнал не продолжен" : "Cannot Resume Journal", отказ.описание(self.язык), ошибка: true)
            } catch {
                self.сообщение(ru ? "Журнал не продолжен" : "Cannot Resume Journal",
                    ru ? "Проверьте программу и введённые числа." : "Check the program file and integer values.", ошибка: true)
            }
        }
    }

    private func выполнитьПример(_ параметры: [String]) {
        let ru = язык == .русский
        let показ = NSAlert()
        do {
            var программа: Data?
            let результат = try пример(параметры) { программа = $0 }
            принято = программа
            показ.messageText = ru ? "Самоисправление журнала" : "Journal Self-Repair"
            let пояснение = ru
                ? "Интерпретатор FUMA и Swift дали одинаковые ответы для обеих версий на вашем примере и 22 контрольных входах. Исправление для состояний ниже −2 прошло без регрессий."
                : "The FUMA Interpreter and Swift agreed on both versions for your example and 22 test inputs. The fix for states below −2 passed without regressions."
            показ.informativeText = результат.текст(на: язык) + "\n\n" + пояснение
            показ.alertStyle = .informational
        } catch is ОшибкаВходаЖурнала {
            показ.messageText = ru ? "Проверьте вход" : "Check Input"
            показ.informativeText = ru ? "Укажите целые числа, например -17 и 41. Состояние должно быть ниже −2, адрес от 0." : "Use integers such as -17 and 41. State must be below −2 and address at least 0."
            показ.alertStyle = .warning
        } catch {
            показ.messageText = ru ? "Не удалось выполнить пример" : "Cannot Run Example"
            показ.informativeText = ((error as? ОтказЖурнала) ?? .формат).описание(язык)
            показ.alertStyle = .warning
        }
        if показ.alertStyle == .warning && принято != nil {
            показ.informativeText += ru ? "\n\nДля сохранения доступна предыдущая принятая программа." : "\n\nThe previous accepted program is still available to save."
        }
        показ.addButton(withTitle: ru ? "Закрыть" : "Close")
        показать(показ)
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

@MainActor
final class НаблюдениеУказателя: NSObject {
    private var установить: ((Bool) -> Void)?
    private(set) var включено = true

    func подключить(_ установить: @escaping (Bool) -> Void) {
        self.установить = установить
        установить(включено)
    }

    @objc func переключить(_ пункт: NSMenuItem) {
        включено.toggle()
        установить?(включено)
        пункт.state = включено ? .on : .off
    }
}

struct КомандыРедактора {
    let история, снимок, архив, геометрия, чтение: Selector
    let наблюдение: НаблюдениеУказателя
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
        if #available(macOS 26, *) { ОкноРепетиции.добавить(в: вид, русский: ru) }
        guard let команды else { return (главное, nil) }
        let справка = NSMenu(title: ru ? "Справка" : "Help")
        главное.addItem(withTitle: справка.title, action: nil, keyEquivalent: "").submenu = справка
        справка.addItem(withTitle: ru ? "Первый пример FUMA" : "Your First FUMA Example",
                        action: #selector(первыйПример), keyEquivalent: "").target = self

        @discardableResult
        func добавить(_ раздел: NSMenu, _ русский: String, _ английский: String, _ действие: Selector) -> NSMenuItem {
            let пункт = раздел.addItem(withTitle: ru ? русский : английский, action: действие, keyEquivalent: "")
            пункт.target = цель
            return пункт
        }
        добавить(приложение, "Продолжить историю в новом сегменте", "Continue History in a New Segment", команды.история)
        вид.addItem(пункт())
        вид.addItem(withTitle: ru ? "Запустить пример самоисправления" : "Run Self-Repair Example",
                    action: #selector(запуститьПример), keyEquivalent: "").target = self
        вид.addItem(withTitle: ru ? "Сохранить программу журнала…" : "Save Journal Program…",
                    action: #selector(сохранитьПрограмму), keyEquivalent: "").target = self
        вид.addItem(withTitle: ru ? "Продолжить журнал…" : "Resume Journal…",
                    action: #selector(продолжитьЖурнал), keyEquivalent: "").target = self
        добавить(вид, "Снять весь дисплей и области внимания", "Capture Display and Attention Areas", команды.снимок)
        добавить(вид, "Открыть архив областей внимания", "Open Attention Archive", команды.архив)
        добавить(вид, "Сохранить геометрию сцены", "Save Scene Geometry", команды.геометрия)
        let указатель = добавить(вид, "Записывать действия указателя", "Record Pointer Actions",
                                  #selector(НаблюдениеУказателя.переключить(_:)))
        указатель.target = команды.наблюдение
        указатель.state = команды.наблюдение.включено ? .on : .off
        let чтение = добавить(вид, "Разрешить локальное чтение доски", "Allow Local Board Reading", команды.чтение)
        return (главное, чтение)
    }
}

@MainActor
struct ПанелиРедактора {
    enum Каталог { case снимок, архив }
    enum Операция { case снимок, архив, история, геометрия }

    let язык: ЯзыкСравнения
    private var ru: Bool { язык == .русский }

    func сравнение() -> NSOpenPanel {
        let выбор = NSOpenPanel()
        выбор.title = язык.заголовокВыбора
        выбор.allowedContentTypes = [.json]
        выбор.prompt = ru ? "Открыть" : "Open"
        return выбор
    }

    func каталог(_ назначение: Каталог) -> NSOpenPanel {
        let выбор = NSOpenPanel()
        выбор.canChooseDirectories = true
        выбор.canChooseFiles = false
        switch назначение {
        case .архив:
            выбор.title = ru ? "Открыть локальный архив областей внимания" : "Open Local Attention Archive"
            выбор.prompt = ru ? "Открыть" : "Open"
        case .снимок:
            выбор.title = ru ? "Куда сохранить локальный архив снимка" : "Choose a Folder for the Local Capture Archive"
            выбор.prompt = ru ? "Выбрать" : "Choose"
        }
        return выбор
    }

    func история() -> NSSavePanel {
        let выбор = NSSavePanel()
        выбор.title = ru ? "Новый сегмент истории" : "New History Segment"
        выбор.prompt = ru ? "Продолжить" : "Continue"
        выбор.nameFieldStringValue = ru ? "Продолжение FUMA" : "FUMA Continuation"
        return выбор
    }

    func геометрия() -> NSSavePanel {
        let выбор = NSSavePanel()
        выбор.title = ru ? "Сохранить геометрию сцены" : "Save Scene Geometry"
        выбор.prompt = ru ? "Сохранить" : "Save"
        выбор.nameFieldStringValue = ru ? "Геометрия-сцены-FUMA.plist" : "FUMA-Scene-Geometry.plist"
        return выбор
    }

    func отказ(_ операция: Операция, _ ошибка: Error) -> NSAlert {
        let сообщение = NSAlert(error: ошибка)
        let причина = сообщение.messageText
        сообщение.messageText = switch операция {
        case .снимок: ru ? "Не удалось создать или открыть снимок" : "Cannot Create or Open Capture"
        case .архив: ru ? "Не удалось открыть архив" : "Cannot Open Archive"
        case .история: ru ? "Не удалось продолжить историю" : "Cannot Continue History"
        case .геометрия: ru ? "Геометрия предъявленного кадра недоступна" : "Frame Geometry Unavailable"
        }
        if !причина.isEmpty && !сообщение.informativeText.contains(причина) {
            сообщение.informativeText = [причина, сообщение.informativeText]
                .filter { !$0.isEmpty }.joined(separator: "\n")
        }
        return сообщение
    }
}
