import AppKit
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
    private var состояниеОкна: СостояниеОкна?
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
        сеанс.наблюдениеУказателя.подключить { [weak полотно, weak сеанс] запись in
            guard let сеанс else { return }
            полотно?.указать = запись ? сеанс.указатьСЗаписью : сеанс.указатьБезЗаписи
        }
        let высотаОкна: CGFloat = сеанс.проверкаБустрофедона ? 560 : (сеанс.высотаПроверкиКлавиши == nil ? 360 : 250)
        окно = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 820, height: высотаОкна),
                        styleMask: [.titled, .closable, .miniaturizable, .resizable], backing: .buffered, defer: false)
        super.init()
        настроитьОкно()
    }

    private static func вход(_ сеанс: СеансОкнаТекста) -> ПолотноКадраMetal {
        .init(кадр: сеанс.кадр, номерКадра: сеанс.номерКадра, показ: сеанс.показ, слойСцены: сеанс.слойСцены, разделение: сеанс.разделение, предъявлено: сеанс.предъявлено,
              снятьТекстуру: сеанс.изолированнаяПроверкаMCP || сеанс.проверкаБустрофедона, прокрутить: сеанс.прокрутить,
              определениеВидимыхСтрок: сеанс.определениеВидимыхСтрок, определениеРазбиения: сеанс.определениеРазбиения,
              подключитьПроверочнуюПоверхность: сеанс.подключитьПроверочнуюПоверхность,
              подтвердитьРазмер: сеанс.подтвердитьРазмер, подготовитьПоказ: сеанс.подготовитьПоказ,
              удерживаетПоказ: { сеанс.удерживаетПроверочныйПоказ },
              записатьПоказ: сеанс.записатьПоказ, отказ: сеанс.отказПоказа, наблюдение: сеанс.наблюдениеПоказа)
    }

    private func настроитьОкно() {
        окно.title = "FUMA"
        if сеанс.обычноеОкно { окно.subtitle = ЗапускОкнаТекста.предупреждение }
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
        if сеанс.обычноеОкно { подключитьКлавиши(к: полотно, сеанс: сеанс) }
        поверхностьСодержимого = окно.contentView
        сообщениеДоступа.alignment = .center
        полотно.setAccessibilityElement(true)
        полотно.setAccessibilityRole(.staticText)
        полотно.setAccessibilityLabel("Текст FUMA")
        if let кнопка = сеанс.кнопкаСцены {
            полотно.опубликоватьКнопкуСцены(разделение: сеанс.разделение, подпись: кнопка.подпись) { [weak self] in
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

    private var панели: ПанелиРедактора { просмотрСравнения.панели }
    private lazy var просмотрСравнения = ПросмотрСравнения(окно: окно, продолжить: ПримерЖурнала.продолжить, пример: ПримерЖурнала.встроенный)

    func applicationDidFinishLaunching(_ уведомление: Notification) {
        let команды = сеанс.обычноеОкно ? КомандыРедактора(
            история: #selector(выбратьПродолжениеИстории(_:)),
            снимок: #selector(снятьДисплей),
            архив: #selector(выбратьАрхивОбластейВнимания),
            геометрия: #selector(сохранитьГеометриюСцены),
            чтение: #selector(переключитьЧтениеДоски(_:)), наблюдение: сеанс.наблюдениеУказателя) : nil
        let главное = просмотрСравнения.меню(окно: окно, цель: self, команды: команды)
        if читатьДоску, let чтение = главное.чтение { переключитьЧтениеДоски(чтение) }
        if сеанс.изолированнаяПроверкаMCP, читатьДоску {
            локальноеЧтение = try? ЛокальноеЧтениеДоски(сеанс: сеанс)
        }
        NSApp.mainMenu = главное.меню
        if сеанс.обычноеОкно {
            let состояние = СостояниеОкна()
            ожидаетсяПолныйЭкранПриЗапуске = состояние.восстановить(окно)
            состояниеОкна = состояние
        } else {
            окно.center()
        }
        if сеанс.изолированнаяПроверкаMCP {
            окно.orderFrontRegardless()
        }
        if сеанс.безАктивации {
            окно.orderFrontRegardless()
        } else {
            окно.makeKeyAndOrderFront(nil)
            начатьНаблюдениеДоступа()
            фокусРедактора()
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
                let выбор = панели.каталог(.снимок)
                guard await выбор.beginSheetModal(for: окно) == .OK, let путь = выбор.url else { return }
                let корень = try ПутиПриложения.внешнийФизическийКаталог(путь.path)
                let каталог = корень.appending(path: запрос.событие.uuidString, directoryHint: .isDirectory)
                try FileManager.default.createDirectory(at: каталог, withIntermediateDirectories: false,
                                                         attributes: [.posixPermissions: 0o700])
                try снимок.сохранить(в: Сегмент(кореньДанных: каталог, запись: true))
                try открытьАрхивОбластейВнимания(каталог)
            } catch {
                _ = await self.панели.отказ(.снимок, error).beginSheetModal(for: окно)
            }
        }
    }

    @objc private func выбратьАрхивОбластейВнимания() {
        let выбор = панели.каталог(.архив)
        выбор.beginSheetModal(for: окно) { [weak self] ответ in
            guard ответ == .OK, let self, let путь = выбор.url else { return }
            do {
                try открытьАрхивОбластейВнимания(путь)
            } catch {
                self.панели.отказ(.архив, error).beginSheetModal(for: окно)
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
            let панель = панели.геометрия()
            guard панель.runModal() == .OK, let путь = панель.url else { return }
            try данные.write(to: путь, options: .atomic)
        } catch {
            let сообщение = панели.отказ(.геометрия, error)
            сообщение.beginSheetModal(for: окно)
        }
    }

    @objc private func выбратьПродолжениеИстории(_ пункт: NSMenuItem) {
        guard сеанс.отказЗаписиИстории != nil else { return }
        let выбор = панели.история()
        выбор.beginSheetModal(for: окно) { [weak self] ответ in
            guard ответ == .OK, let self, let каталог = выбор.url else { return }
            do {
                try self.сеанс.продолжитьИсторию(в: каталог)
            } catch {
                self.панели.отказ(.история, error).beginSheetModal(for: self.окно)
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
        состояниеОкна?.сохранить(окно)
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

    func windowDidResize(_ уведомление: Notification) {
        guard уведомление.object as? NSWindow === окно, !ожидаетсяПолныйЭкранПриЗапуске else { return }
        состояниеОкна?.сохранить(окно)
    }

    func windowDidMove(_ уведомление: Notification) {
        guard уведомление.object as? NSWindow === окно, !ожидаетсяПолныйЭкранПриЗапуске else { return }
        состояниеОкна?.сохранить(окно)
    }

    func windowWillExitFullScreen(_ уведомление: Notification) {
        guard уведомление.object as? NSWindow === окно else { return }
        состояниеОкна?.переход = true
    }

    func windowDidFailToEnterFullScreen(_ окно: NSWindow) {
        guard окно === self.окно else { return }
        состояниеОкна?.полныйЭкран(false)
        окно.level = .floating
    }

    func windowDidFailToExitFullScreen(_ окно: NSWindow) {
        guard окно === self.окно else { return }
        состояниеОкна?.полныйЭкран(true)
    }

    func windowWillEnterFullScreen(_ уведомление: Notification) {
        guard уведомление.object as? NSWindow === окно else { return }
        состояниеОкна?.переход = true
        окно.level = .normal
    }

    func windowDidEnterFullScreen(_ уведомление: Notification) {
        guard уведомление.object as? NSWindow === окно else { return }
        состояниеОкна?.полныйЭкран(true)
        обновитьПоверхностьПослеПерехода()
    }

    func windowDidExitFullScreen(_ уведомление: Notification) {
        guard уведомление.object as? NSWindow === окно else { return }
        состояниеОкна?.полныйЭкран(false)
        состояниеОкна?.сохранить(окно)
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
