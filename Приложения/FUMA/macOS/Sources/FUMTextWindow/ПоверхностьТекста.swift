import AppKit
import Combine
import MetalKit
import ИсторияВерсий

@MainActor
final class ПоверхностьТекста: NSObject, NSApplicationDelegate, NSWindowDelegate {
    private let сеанс: СеансОкнаТекста
    private let клавиатура = ФизическаяКлавиатураMac()
    private let окно: NSWindow
    private let координация: ПолотноКадраMetal.Координатор
    private let полотно: ПолотноКадраMetal.ВидКадра
    private var подписка: AnyCancellable?
    private var обновлениеЗапрошено = false
    private var ожидаетсяПолныйЭкранПриЗапуске = false
    private let читатьДоску: Bool
    private var локальноеЧтение: ЛокальноеЧтениеДоски?

    init(сеанс: СеансОкнаТекста, читатьДоску: Bool = false) {
        self.сеанс = сеанс
        self.читатьДоску = читатьДоску
        let вход = Self.вход(сеанс)
        координация = ПолотноКадраMetal.Координатор(вход)
        полотно = вход.создать(координатор: координация)
        окно = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 820, height: сеанс.высотаПроверкиКлавиши == nil ? 360 : 250),
                        styleMask: [.titled, .closable, .miniaturizable, .resizable], backing: .buffered, defer: false)
        super.init()
        настроитьОкно()
    }

    private static func вход(_ сеанс: СеансОкнаТекста) -> ПолотноКадраMetal {
        .init(кадр: сеанс.кадр, номерКадра: сеанс.номерКадра, показ: сеанс.показ, слойСцены: сеанс.слойСцены, предъявлено: сеанс.предъявлено,
              снятьТекстуру: сеанс.изолированнаяПроверкаMCP || сеанс.снятьТекстуруПроверкиЛиста,
              указать: сеанс.указать, прокрутить: сеанс.прокрутить,
              определениеВидимыхСтрок: сеанс.определениеВидимыхСтрок, определениеРазбиения: сеанс.определениеРазбиения,
              подключитьПроверочнуюПоверхность: сеанс.подключитьПроверочнуюПоверхность,
              подтвердитьРазмер: сеанс.подтвердитьРазмер, подготовитьПоказ: сеанс.подготовитьПоказ,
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
        полотно.setAccessibilityElement(true)
        полотно.setAccessibilityRole(.staticText)
        полотно.setAccessibilityLabel("Текст FUMA")
        полотно.прочитатьТекст = { [weak сеанс] in сеанс?.текстДляДоступности }
        полотно.изолированнаяПроверка = сеанс.изолированнаяПроверкаMCP
        сеанс.запроситьКадр = { [weak self] in
            guard let self else { return }
            Self.вход(сеанс).обновить(полотно, координатор: координация)
        }
        подписка = сеанс.objectWillChange.sink { [weak self] _ in
            MainActor.assumeIsolated { self?.запроситьОбновление() }
        }
        обновить()
    }

    func applicationDidFinishLaunching(_ уведомление: Notification) {
        let меню = NSMenu()
        let приложение = NSMenuItem()
        меню.addItem(приложение)
        приложение.submenu = NSMenu()
        приложение.submenu?.addItem(withTitle: "Завершить FUMA", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        let вид = NSMenuItem(title: "Вид", action: nil, keyEquivalent: "")
        вид.submenu = NSMenu(title: вид.title)
        let полныйЭкран = NSMenuItem(title: "Полноэкранный режим", action: #selector(NSWindow.toggleFullScreen(_:)),
                                   keyEquivalent: "f")
        полныйЭкран.keyEquivalentModifierMask = [.control, .command]
        полныйЭкран.target = окно
        вид.submenu?.addItem(полныйЭкран)
        if сеанс.обычноеОкно {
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
        окно.makeKeyAndOrderFront(nil)
        фокусРедактора()
        ожидаетсяПолныйЭкранПриЗапуске = сеанс.открытьНаВесьЭкран
        NSApp.activate()
        открытьНаВесьЭкранПриАктивации()
        Task { сеанс.загрузитьШрифтДоски() }
        Task { await сеанс.служебныйРежим() }
        if сеанс.проверкаБыстрогоНабора {
            клавиатура.подключить(допуск: сеанс.событиеБыстрогоНабора) { [weak сеанс] код, фаза, маска, ожидание in
                сеанс?.принять(клавиша: код, фаза: фаза, модификаторы: маска, ожиданиеAppKitНс: ожидание) ?? false
            }
            Task { await сеанс.выполнитьБыстрыйНабор(номерОкна: окно.windowNumber) }
        }
        Task { await сеанс.обслужитьЛокальныйРезерв() }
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
        локальноеЧтение?.остановить()
    }

    func applicationDidBecomeActive(_ уведомление: Notification) {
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

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }

    func windowWillEnterFullScreen(_ уведомление: Notification) {
        окно.level = .normal
    }

    func windowDidEnterFullScreen(_ уведомление: Notification) {
        обновитьПоверхностьПослеПерехода()
        if let экран = окно.screen {
            let поля = экран.safeAreaInsets
            let безопаснаяОбласть = NSSize(width: экран.frame.width - поля.left - поля.right,
                height: экран.frame.height - поля.top - поля.bottom)
            сеанс.подтвердитьПолноэкранныйХолст(размер: полотно.drawableSize,
                экран: полотно.convertToBacking(NSRect(origin: .zero, size: безопаснаяОбласть)).size,
                масштаб: окно.backingScaleFactor)
        }
    }

    func windowDidExitFullScreen(_ уведомление: Notification) {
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
        окно.level = .floating
        сеанс.отказПолноэкранногоПерехода()
    }

    func windowDidBecomeKey(_ уведомление: Notification) {
        guard !сеанс.синтетическийВвод, !сеанс.проверкаБыстрогоНабора else { return }
        клавиатура.подключить { [weak self] код, фаза, модификаторы, ожидание in
            guard let self, окно.firstResponder === полотно else { return false }
            return сеанс.принять(клавиша: код, фаза: фаза, модификаторы: модификаторы,
                ожиданиеAppKitНс: ожидание)
        }
    }

    func windowDidResignKey(_ уведомление: Notification) {
        guard !сеанс.проверкаБыстрогоНабора else { return }
        клавиатура.отключить()
        сеанс.потерянФокус()
    }

    func windowWillClose(_ уведомление: Notification) {
        клавиатура.отключить()
        сеанс.запроситьКадр = nil
        координация.активен = false
        полотно.delegate = nil
    }

    private func запроситьОбновление() {
        guard !обновлениеЗапрошено else { return }
        обновлениеЗапрошено = true
        DispatchQueue.main.async { [weak self] in self?.обновить() }
    }

    private func обновить() {
        обновлениеЗапрошено = false
        Self.вход(сеанс).обновить(полотно, координатор: координация)
    }

    private func фокусРедактора() { окно.makeFirstResponder(полотно) }
}
