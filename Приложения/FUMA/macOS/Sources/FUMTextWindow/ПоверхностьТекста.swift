import AppKit
import UniformTypeIdentifiers
import Carbon.HIToolbox
import FUMStructuringOperatorMemory
import Combine
import MetalKit
import ИсторияВерсий
import КонтейнерНаблюдений
import ПутиИсполнения

@MainActor
final class ПоверхностьТекста: NSObject, NSApplicationDelegate, NSWindowDelegate {
    private let сеанс: СеансОкнаТекста
    private let клавиатура = ФизическаяКлавиатураMac()
    private let окно: NSWindow
    private let координация: ПолотноКадраMetal.Координатор
    private let полотно: ПолотноКадраMetal.ВидКадра
    private let сообщениеДоступа = NSTextField(labelWithString: "История недоступна для чтения")
    private var поверхностьСодержимого: NSView?
    private var наблюдениеДоступа: Task<Void, Never>?
    private var подписка: AnyCancellable?
    private var обновлениеЗапрошено = false
    private var ожидаетсяПолныйЭкранПриЗапуске = false
    private var повторныхОткрытий = 0
    private let читатьДоску: Bool
    private var выполняетсяСнимок = false
    private var окноОбластейВнимания: NSWindow?
    private var локальноеЧтение: ЛокальноеЧтениеДоски?

    init(сеанс: СеансОкнаТекста, читатьДоску: Bool = false) {
        self.сеанс = сеанс
        self.читатьДоску = читатьДоску
        let вход = Self.вход(сеанс)
        координация = ПолотноКадраMetal.Координатор(вход)
        полотно = вход.создать(координатор: координация)
        let высотаОкна: CGFloat = сеанс.проверкаБустрофедона ? 560 : (сеанс.высотаПроверкиКлавиши == nil ? 360 : 250)
        окно = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 820, height: высотаОкна),
                        styleMask: [.titled, .closable, .miniaturizable, .resizable], backing: .buffered, defer: false)
        super.init()
        настроитьОкно()
    }

    private static func вход(_ сеанс: СеансОкнаТекста) -> ПолотноКадраMetal {
        .init(кадр: сеанс.кадр, номерКадра: сеанс.номерКадра, показ: сеанс.показ, слойСцены: сеанс.слойСцены, предъявлено: сеанс.предъявлено,
              снятьТекстуру: сеанс.изолированнаяПроверкаMCP || сеанс.проверкаБустрофедона, указать: сеанс.указать, прокрутить: сеанс.прокрутить,
              определениеВидимыхСтрок: сеанс.определениеВидимыхСтрок, определениеРазбиения: сеанс.определениеРазбиения,
              подключитьПроверочнуюПоверхность: сеанс.подключитьПроверочнуюПоверхность,
              подтвердитьРазмер: сеанс.подтвердитьРазмер, подготовитьПоказ: сеанс.подготовитьПоказ,
              удерживаетПоказ: { сеанс.удерживаетПроверочныйПоказ },
              записатьПоказ: сеанс.записатьПоказ, отказ: сеанс.отказПоказа, наблюдение: сеанс.наблюдениеПоказа)
    }

    private func настроитьОкно() {
        окно.title = "FUMA"
        окно.level = .floating
        окно.collectionBehavior.insert(.fullScreenPrimary)
        окно.hidesOnDeactivate = false
        окно.delegate = self
        окно.contentMinSize = NSSize(width: 680, height: 230)
        окно.isReleasedWhenClosed = false
        if сеанс.ширинаПроверкиПереноса == nil && сеанс.высотаПроверкиКлавиши == nil {
            окно.contentView = полотно
        } else {
            let корень = NSView()
            окно.contentView = корень
            полотно.translatesAutoresizingMaskIntoConstraints = false
            корень.addSubview(полотно)
            NSLayoutConstraint.activate([
                полотно.topAnchor.constraint(equalTo: корень.topAnchor),
                полотно.leadingAnchor.constraint(equalTo: корень.leadingAnchor),
                сеанс.ширинаПроверкиПереноса.map { полотно.widthAnchor.constraint(equalToConstant: $0) }
                    ?? полотно.trailingAnchor.constraint(equalTo: корень.trailingAnchor),
                сеанс.высотаПроверкиКлавиши.map { полотно.heightAnchor.constraint(equalToConstant: $0) }
                    ?? полотно.bottomAnchor.constraint(equalTo: корень.bottomAnchor),
            ])
        }
        поверхностьСодержимого = окно.contentView
        сообщениеДоступа.alignment = .center
        полотно.setAccessibilityElement(true)
        полотно.setAccessibilityRole(.staticText)
        полотно.setAccessibilityLabel("Текст FUMA")
        if let кнопка = сеанс.кнопкаСцены {
            полотно.опубликоватьКнопкуСцены(подпись: кнопка.подпись) { [weak self] in
                guard let self, проверитьДоступПоверхности() else { return false }
                return (try? сеанс.нажатьКнопкуПредъявленнойСцены(адрес: кнопка.адрес)) == true
            }
        }
        полотно.прочитатьТекст = { [weak сеанс] in
            guard let сеанс, (try? сеанс.проверитьЧтениеДоски()) != nil else { return nil }
            return сеанс.текстДляДоступности
        }
        полотно.изолированнаяПроверка = сеанс.изолированнаяПроверкаMCP
        подключитьПолотно()
        подписка = сеанс.objectWillChange.sink { [weak self] _ in
            MainActor.assumeIsolated { self?.запроситьОбновление() }
        }
        обновить()
    }

    private func подключитьПолотно() {
        координация.активен = !полотно.isHidden
        полотно.delegate = координация
        сеанс.открытьПолноэкранныйХолст = { [weak self] in
            guard let self, !сеанс.изолированнаяПроверкаMCP, !окно.styleMask.contains(.fullScreen) else { return }
            окно.level = .normal
            окно.toggleFullScreen(nil)
        }
        сеанс.запроситьКадр = { [weak self] in
            guard let self, проверитьДоступПоверхности() else { return }
            Self.вход(сеанс).обновить(полотно, координатор: координация)
            // При отложенной растеризации номер кадра изменится внутри draw.
            координация.запроситьПоказ(полотно)
        }
    }

    @objc private func выбратьСравнениеЖурнала() {
        let выбор = NSOpenPanel()
        выбор.title = "Выберите пример.json из каталога проверки FUMA"
        выбор.allowedContentTypes = [.json]
        выбор.beginSheetModal(for: окно) { [weak self] ответ in
            guard ответ == .OK, let self, let путь = выбор.url else { return }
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
            показ.beginSheetModal(for: self.окно)
        }
    }

    func applicationDidFinishLaunching(_ уведомление: Notification) {
        let меню = NSMenu()
        let приложение = NSMenuItem()
        меню.addItem(приложение)
        приложение.submenu = NSMenu()
        приложение.submenu?.addItem(withTitle: "Завершить FUMA", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        if сеанс.обычноеОкно {
            let продолжение = NSMenuItem(title: "Продолжить историю в новом сегменте",
                action: #selector(выбратьПродолжениеИстории(_:)), keyEquivalent: "")
            продолжение.target = self
            приложение.submenu?.addItem(продолжение)
        }
        let вид = NSMenuItem(title: "Вид", action: nil, keyEquivalent: "")
        вид.submenu = NSMenu(title: вид.title)
        let полныйЭкран = NSMenuItem(title: "Полноэкранный режим", action: #selector(NSWindow.toggleFullScreen(_:)),
                                   keyEquivalent: "f")
        полныйЭкран.keyEquivalentModifierMask = [.control, .command]
        полныйЭкран.target = окно
        вид.submenu?.addItem(полныйЭкран)
        if сеанс.обычноеОкно {
            let сравнение = NSMenuItem(title: "Открыть сравнение журнала…",
                                       action: #selector(выбратьСравнениеЖурнала), keyEquivalent: "")
            сравнение.target = self
            вид.submenu?.addItem(сравнение)
            let снимок = NSMenuItem(title: "Снять весь дисплей и области внимания",
                action: #selector(снятьДисплей), keyEquivalent: "")
            снимок.target = self
            вид.submenu?.addItem(снимок)
            let просмотр = NSMenuItem(title: "Открыть архив областей внимания",
                action: #selector(выбратьАрхивОбластейВнимания), keyEquivalent: "")
            просмотр.target = self
            вид.submenu?.addItem(просмотр)
            let геометрия = NSMenuItem(title: "Сохранить геометрию сцены",
                action: #selector(сохранитьГеометриюСцены), keyEquivalent: "")
            геометрия.target = self
            вид.submenu?.addItem(геометрия)
            let чтение = NSMenuItem(title: "Разрешить локальное чтение доски",
                action: #selector(переключитьЧтениеДоски(_:)), keyEquivalent: "")
            чтение.target = self
            вид.submenu?.addItem(чтение)
            if читатьДоску { переключитьЧтениеДоски(чтение) }
        }
        if сеанс.изолированнаяПроверкаMCP, читатьДоску {
            локальноеЧтение = try? ЛокальноеЧтениеДоски(сеанс: сеанс)
        }
        меню.addItem(вид)
        NSApp.mainMenu = меню
        окно.center()
        if сеанс.изолированнаяПроверкаMCP {
            окно.orderFrontRegardless()
        }
        if сеанс.безАктивации {
            окно.orderFrontRegardless()
        } else {
            окно.makeKeyAndOrderFront(nil)
            начатьНаблюдениеДоступа()
            фокусРедактора()
            ожидаетсяПолныйЭкранПриЗапуске = сеанс.открытьНаВесьЭкран
            NSApp.activate()
            открытьНаВесьЭкранПриАктивации()
        }
        Task { сеанс.загрузитьШрифтДоски() }
        Task { await сеанс.служебныйРежим() }
        Task { await сеанс.обслужитьЛокальныйРезерв() }
        if сеанс.проверкаФона { Task { await проверитьФоновыйРежим() } }
    }

    private func запросСнимка() throws -> СобытиеСнимкаДисплея {
        guard проверитьДоступПоверхности(), окно.isVisible, !окно.isMiniaturized,
              let дисплей = окно.screen?.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber
        else { throw ОтказИстории.неверныйВход }
        return .init(событие: UUID(), времяНс: DispatchTime.now().uptimeNanoseconds, дисплей: дисплей.uint32Value)
    }

    private func геометрияСцены(_ запрос: СобытиеСнимкаДисплея) -> ГеометрияПредъявленнойСцены? {
        guard let экран = окно.screen,
              (экран.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber)?.uint32Value == запрос.дисплей
        else { return nil }
        let границы = CGDisplayBounds(запрос.дисплей)
        let рамка = окно.convertToScreen(полотно.convert(полотно.bounds, to: nil))
        guard экран.frame.contains(рамка), экран.frame.size == границы.size else { return nil }
        return сеанс.геометрияПредъявленнойСцены(запрос: запрос,
            рамка: CGRect(x: границы.minX + рамка.minX - экран.frame.minX,
                          y: границы.minY + экран.frame.maxY - рамка.maxY,
                          width: рамка.width, height: рамка.height),
            ширина: Int(полотно.drawableSize.width), высота: Int(полотно.drawableSize.height))
    }

    @objc private func снятьДисплей() {
        guard !выполняетсяСнимок else { return }
        выполняетсяСнимок = true
        Task {
            defer { выполняетсяСнимок = false }
            do {
                let запрос = try запросСнимка()
                let до = геометрияСцены(запрос)
                let растр = try await СнимокДисплея.захватить(запрос)
                var снимок = try СнимокОбластейВнимания(растр: растр,
                    показанияAX: РамкиОконAX.прочитать(дисплей: запрос.дисплей), определение: сеанс.определениеОбластейВнимания)
                if let до, let после = геометрияСцены(запрос), до.кадр == после.кадр,
                   до.рамка == после.рамка, до.ширина == после.ширина, до.высота == после.высота {
                    снимок = try снимок.связатьДоступнуюГеометрию(до)
                }
                let выбор = NSOpenPanel()
                выбор.title = "Куда сохранить локальный архив снимка"
                выбор.canChooseDirectories = true
                выбор.canChooseFiles = false
                guard await выбор.beginSheetModal(for: окно) == .OK, let путь = выбор.url else { return }
                let корень = try ПутиПриложения.внешнийФизическийКаталог(путь.path)
                let каталог = корень.appending(path: запрос.событие.uuidString, directoryHint: .isDirectory)
                try FileManager.default.createDirectory(at: каталог, withIntermediateDirectories: false,
                                                         attributes: [.posixPermissions: 0o700])
                try снимок.сохранить(в: Сегмент(кореньДанных: каталог, запись: true))
                try открытьАрхивОбластейВнимания(каталог)
            } catch {
                _ = await NSAlert(error: error).beginSheetModal(for: окно)
            }
        }
    }

    @objc private func выбратьАрхивОбластейВнимания() {
        let выбор = NSOpenPanel()
        выбор.title = "Открыть локальный архив областей внимания"
        выбор.canChooseDirectories = true
        выбор.canChooseFiles = false
        выбор.beginSheetModal(for: окно) { [weak self] ответ in
            guard ответ == .OK, let self, let путь = выбор.url else { return }
            do {
                try открытьАрхивОбластейВнимания(путь)
            } catch {
                NSAlert(error: error).beginSheetModal(for: окно)
            }
        }
    }

    private func открытьАрхивОбластейВнимания(_ путь: URL) throws {
        let окноПросмотра = try ОкноАрхиваОбластейВнимания.создать(путь.path)
        окноПросмотра.delegate = self
        окноОбластейВнимания?.close()
        окноОбластейВнимания = окноПросмотра
        окноПросмотра.center()
        окноПросмотра.makeKeyAndOrderFront(nil)
    }

    @objc private func сохранитьГеометриюСцены() {
        do {
            let запрос = try запросСнимка()
            guard let геометрия = геометрияСцены(запрос) else { throw ОтказИстории.неверныйВход }
            let данные = try PropertyListEncoder().encode(геометрия)
            let панель = NSSavePanel()
            панель.nameFieldStringValue = "Геометрия-сцены-FUMA.plist"
            guard панель.runModal() == .OK, let путь = панель.url else { return }
            try данные.write(to: путь, options: .atomic)
        } catch {
            let сообщение = NSAlert(error: error)
            сообщение.messageText = "Геометрия предъявленного кадра недоступна"
            сообщение.beginSheetModal(for: окно)
        }
    }

    @objc private func выбратьПродолжениеИстории(_ пункт: NSMenuItem) {
        guard сеанс.отказЗаписиИстории != nil else { return }
        let выбор = NSSavePanel()
        выбор.title = "Новый сегмент истории"
        выбор.prompt = "Продолжить"
        выбор.nameFieldStringValue = "Продолжение FUMA"
        выбор.beginSheetModal(for: окно) { [weak self] ответ in
            guard ответ == .OK, let self, let каталог = выбор.url else { return }
            do {
                try self.сеанс.продолжитьИсторию(в: каталог)
            } catch {
                NSAlert(error: error).beginSheetModal(for: self.окно)
            }
        }
    }

    @objc private func переключитьЧтениеДоски(_ пункт: NSMenuItem) {
        if let локальноеЧтение {
            локальноеЧтение.остановить()
            self.локальноеЧтение = nil
            пункт.state = .off
            пункт.toolTip = nil
        } else {
            do {
                let чтение = try ЛокальноеЧтениеДоски(сеанс: сеанс)
                локальноеЧтение = чтение
                пункт.state = .on
                пункт.toolTip = чтение.путь
            } catch {
                NSLog("Локальное чтение доски FUMA: %@", String(describing: error))
            }
        }
    }

    func applicationWillTerminate(_ уведомление: Notification) {
        сеанс.дождатьсяЗаписейПоказа()
        локальноеЧтение?.остановить()
    }

    func applicationDidBecomeActive(_ уведомление: Notification) {
        if сеанс.безАктивации { сеанс.активаций += 1 }
        открытьНаВесьЭкранПриАктивации()
    }

    private func открытьНаВесьЭкранПриАктивации() {
        guard ожидаетсяПолныйЭкранПриЗапуске, NSApp.isActive else { return }
        DispatchQueue.main.async { [weak self] in
            guard let self, ожидаетсяПолныйЭкранПриЗапуске, NSApp.isActive, окно.isVisible else { return }
            ожидаетсяПолныйЭкранПриЗапуске = false
            guard !окно.styleMask.contains(.fullScreen) else { return }
            окно.level = .normal
            окно.toggleFullScreen(nil)
        }
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        !сеанс.сохраняетСеансБезОкна
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows: Bool) -> Bool {
        guard сеанс.сохраняетСеансБезОкна, !окно.isVisible else { return true }
        подключитьПолотно()
        обновить()
        if окно.isMiniaturized { окно.deminiaturize(nil) }
        окно.makeKeyAndOrderFront(nil)
        начатьНаблюдениеДоступа()
        фокусРедактора()
        обновитьПоверхностьПослеПерехода()
        if сеанс.проверкаФона { повторныхОткрытий += 1 }
        return false
    }

    func windowWillEnterFullScreen(_ уведомление: Notification) {
        guard уведомление.object as? NSWindow === окно else { return }
        окно.level = .normal
    }

    func windowDidEnterFullScreen(_ уведомление: Notification) {
        guard уведомление.object as? NSWindow === окно else { return }
        обновитьПоверхностьПослеПерехода()
    }

    func windowDidExitFullScreen(_ уведомление: Notification) {
        guard уведомление.object as? NSWindow === окно else { return }
        окно.level = .floating
        обновитьПоверхностьПослеПерехода()
    }

    private func обновитьПоверхностьПослеПерехода() {
        окно.contentView?.layoutSubtreeIfNeeded()
        let размер = полотно.convertToBacking(полотно.bounds).size
        if размер.width > 0, размер.height > 0, полотно.drawableSize != размер {
            полотно.drawableSize = размер
        }
        координация.разрешитьПовтор()
        полотно.needsDisplay = true
    }

    func windowDidFailToEnterFullScreen(_ окно: NSWindow) {
        guard окно === self.окно else { return }
        окно.level = .floating
    }

    func windowDidBecomeKey(_ уведомление: Notification) {
        if сеанс.безАктивации { сеанс.активаций += 1 }
        guard уведомление.object as? NSWindow === окно else { return }
        guard !сеанс.синтетическийВвод else { return }
        клавиатура.подключить { [weak self] код, фаза, модификаторы, ожидание, времяИсточника in
            guard let self, проверитьДоступПоверхности(), окно.isKeyWindow, окно.firstResponder === полотно else { return false }
            return сеанс.принять(клавиша: код, фаза: фаза, модификаторы: модификаторы,
                ожиданиеAppKitНс: ожидание, времяИсточника: времяИсточника)
        }
    }

    func windowDidResignKey(_ уведомление: Notification) {
        guard уведомление.object as? NSWindow === окно else { return }
        клавиатура.отключить()
        сеанс.потерянФокус()
    }

    func windowWillClose(_ уведомление: Notification) {
        guard уведомление.object as? NSWindow === окно else {
            if уведомление.object as? NSWindow === окноОбластейВнимания { окноОбластейВнимания = nil }
            return
        }
        клавиатура.отключить()
        наблюдениеДоступа?.cancel()
        наблюдениеДоступа = nil
        сеанс.запроситьКадр = nil
        сеанс.открытьПолноэкранныйХолст = nil
        координация.приостановить()
        полотно.delegate = nil
    }

    private func проверитьФоновыйРежим() async {
        let pid = ProcessInfo.processInfo.processIdentifier
        do {
            try await ждатьПроверкуФона { окно.isKeyWindow && клавиатура.подключена }
            try ПроверкаФизическойКлавиши.отправить("r", клавиша: kVK_ANSI_R, принять: сеанс.принять)
            guard let лист = сеанс.листПроверкиФона, сеанс.текстДляДоступности == "p"
            else { throw ОтказИстории.неверныйВход }
            let версия = сеанс.номерВерсии
            окно.performClose(nil)
            guard !окно.isVisible, !клавиатура.подключена else { throw ОтказИстории.неверныйВход }
            let закрыто = Data("окно закрыто \(pid)\n".utf8)
            try FileHandle.standardError.write(contentsOf: закрыто)

            try await ждатьПроверкуФона { повторныхОткрытий == 1 && окно.isKeyWindow && клавиатура.подключена }
            guard ProcessInfo.processInfo.processIdentifier == pid, сеанс.листПроверкиФона == лист,
                  сеанс.номерВерсии == версия, сеанс.текстДляДоступности == "p",
                  let завершение = NSEvent.keyEvent(with: .keyDown, location: .zero, modifierFlags: [.command],
                      timestamp: 0, windowNumber: окно.windowNumber, context: nil,
                      characters: "q", charactersIgnoringModifiers: "q", isARepeat: false, keyCode: UInt16(kVK_ANSI_Q))
            else { throw ОтказИстории.неверныйВход }
            struct Наблюдение: Encodable {
                let pid: Int32
                let версия: Int
                let лист: UUID
                let текст: String
            }
            let результат = try каноническиеДанные(Наблюдение(pid: pid, версия: версия, лист: лист, текст: "p"))
            try FileHandle.standardOutput.write(contentsOf: результат + Data([10]))
            guard NSApp.mainMenu?.performKeyEquivalent(with: завершение) == true
            else { throw ОтказИстории.неверныйВход }
        } catch {
            try? FileHandle.standardError.write(contentsOf: Data(("Проверка фонового режима: \(error)\n").utf8))
            exit(2)
        }
    }

    private func ждатьПроверкуФона(_ условие: () -> Bool) async throws {
        for _ in 0..<200 {
            if условие() { return }
            try await Task.sleep(for: .milliseconds(50))
        }
        throw ОтказИстории.неверныйВход
    }

    private func запроситьОбновление() {
        guard !обновлениеЗапрошено else { return }
        обновлениеЗапрошено = true
        DispatchQueue.main.async { [weak self] in self?.обновить() }
    }

    private func обновить() {
        обновлениеЗапрошено = false
        guard проверитьДоступПоверхности() else { return }
        Self.вход(сеанс).обновить(полотно, координатор: координация)
    }

    private func начатьНаблюдениеДоступа() {
        наблюдениеДоступа?.cancel()
        наблюдениеДоступа = Task { @MainActor [weak self] in
            while !Task.isCancelled {
                _ = self?.проверитьДоступПоверхности()
                do { try await Task.sleep(for: .milliseconds(250)) }
                catch { return }
            }
        }
    }

    private func проверитьДоступПоверхности() -> Bool {
        let доступно = (try? сеанс.проверитьЧтениеДоски()) != nil
        if полотно.isHidden == доступно {
            полотно.isHidden = !доступно
            окно.contentView = доступно ? поверхностьСодержимого : сообщениеДоступа
            if доступно {
                координация.активен = true
                координация.разрешитьПовтор()
                полотно.needsDisplay = true
                фокусРедактора()
            } else {
                координация.приостановить()
                окно.makeFirstResponder(nil)
            }
        }
        return доступно
    }

    private func фокусРедактора() {
        if !полотно.isHidden { окно.makeFirstResponder(полотно) }
    }
}
