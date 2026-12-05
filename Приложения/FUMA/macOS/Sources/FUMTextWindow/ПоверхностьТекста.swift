import AppKit
import Combine
import MetalKit
import ИсторияВерсий

@MainActor
final class ПоверхностьТекста: NSObject, NSApplicationDelegate, NSWindowDelegate, NSTextFieldDelegate {
    private let сеанс: СеансОкнаТекста
    private let клавиатура = ФизическаяКлавиатураMac()
    private let окно: NSWindow
    private let координация: ПолотноКадраMetal.Координатор
    private let полотно: ПолотноКадраMetal.ВидКадра
    private let верх = NSStackView()
    private var обычныеГраницы: [NSLayoutConstraint] = []
    private var полноэкранныеГраницы: [NSLayoutConstraint] = []
    private var подписка: AnyCancellable?
    private var обновлениеЗапрошено = false
    private let раскладка = NSSegmentedControl(labels: ["Дворак", "QWERTY", "Кириллица"], trackingMode: .selectOne, target: nil, action: nil)
    private let отмена = NSButton(title: "Отменить", target: nil, action: nil)
    private let повтор = NSButton(title: "Повторить", target: nil, action: nil)
    private let ветви = NSPopUpButton(frame: .zero, pullsDown: true)
    private let версия = NSTextField(labelWithString: "")
    private let состояние = NSTextField(wrappingLabelWithString: "")
    private let полеПоиска = NSTextField(string: "")
    private let результаты = NSPopUpButton(frame: .zero, pullsDown: true)
    private let сообщение = NSTextField(labelWithString: "")
    private let панельПоиска = NSStackView()
    private var совпадения: [АдресТекстовойВыборкиFUMA] = []
    private var ревизияПоиска: РевизияРедактораFUMA?

    init(сеанс: СеансОкнаТекста) {
        self.сеанс = сеанс
        let вход = Self.вход(сеанс)
        координация = ПолотноКадраMetal.Координатор(вход)
        полотно = вход.создать(координатор: координация)
        окно = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 820, height: сеанс.высотаПроверкиКлавиши == nil ? 360 : 250),
                        styleMask: [.titled, .closable, .miniaturizable, .resizable], backing: .buffered, defer: false)
        super.init()
        настроитьОкно()
    }

    private static func вход(_ сеанс: СеансОкнаТекста) -> ПолотноКадраMetal {
        .init(кадр: сеанс.кадр, номерКадра: сеанс.номерКадра, показ: сеанс.показ, предъявлено: сеанс.предъявлено,
              снятьТекстуру: сеанс.изолированнаяПроверкаMCP, указать: сеанс.указать, прокрутить: сеанс.прокрутить,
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
        let корень = NSView()
        окно.contentView = корень
        раскладка.target = self
        раскладка.action = #selector(сменитьРаскладку)
        отмена.target = self
        отмена.action = #selector(отменить)
        повтор.target = self
        повтор.action = #selector(повторить)
        ветви.target = self
        ветви.action = #selector(выбратьВетвь)
        полеПоиска.placeholderString = "Фрагмент из истории"
        полеПоиска.target = self
        полеПоиска.action = #selector(найти)
        полеПоиска.delegate = self
        результаты.target = self
        результаты.action = #selector(восстановить)
        панельПоиска.orientation = .vertical
        панельПоиска.alignment = .leading
        панельПоиска.spacing = 6
        панельПоиска.addArrangedSubview(NSStackView(views: [
            полеПоиска, NSButton(title: "Найти", target: self, action: #selector(найти)),
        ]))
        панельПоиска.addArrangedSubview(сообщение)
        панельПоиска.addArrangedSubview(результаты)
        панельПоиска.isHidden = true

        let панель = NSStackView(views: [отмена, повтор, ветви,
            NSButton(title: "Причины обращения", target: self, action: #selector(причины)),
            NSButton(title: "Поиск в истории", target: self, action: #selector(переключитьПоиск)), версия])
        for вид in [раскладка, панель, панельПоиска] as [NSView] { верх.addArrangedSubview(вид) }
        верх.orientation = .vertical
        верх.alignment = .leading
        верх.spacing = 10
        for вид in [верх, полотно, состояние] as [NSView] {
            вид.translatesAutoresizingMaskIntoConstraints = false
            корень.addSubview(вид)
        }
        let низ = полотно.bottomAnchor.constraint(equalTo: состояние.topAnchor, constant: -12)
        низ.priority = .defaultHigh
        NSLayoutConstraint.activate([
            верх.topAnchor.constraint(equalTo: корень.topAnchor, constant: 16),
            верх.leadingAnchor.constraint(equalTo: корень.leadingAnchor, constant: 20),
            верх.trailingAnchor.constraint(lessThanOrEqualTo: корень.trailingAnchor, constant: -20),
            состояние.leadingAnchor.constraint(equalTo: верх.leadingAnchor),
            состояние.trailingAnchor.constraint(equalTo: корень.trailingAnchor, constant: -20),
            состояние.bottomAnchor.constraint(equalTo: корень.bottomAnchor, constant: -16),
        ])
        обычныеГраницы = [
            полотно.topAnchor.constraint(equalTo: верх.bottomAnchor, constant: 12),
            полотно.leadingAnchor.constraint(equalTo: верх.leadingAnchor), низ,
        ]
        полноэкранныеГраницы = [
            полотно.topAnchor.constraint(equalTo: корень.topAnchor),
            полотно.leadingAnchor.constraint(equalTo: корень.leadingAnchor),
            полотно.trailingAnchor.constraint(equalTo: корень.trailingAnchor),
            полотно.bottomAnchor.constraint(equalTo: корень.bottomAnchor),
        ]
        if let ширина = сеанс.ширинаПроверкиПереноса {
            обычныеГраницы.append(полотно.widthAnchor.constraint(equalToConstant: ширина))
        } else {
            обычныеГраницы.append(полотно.trailingAnchor.constraint(equalTo: состояние.trailingAnchor))
        }
        if let высота = сеанс.высотаПроверкиКлавиши {
            обычныеГраницы.append(полотно.heightAnchor.constraint(equalToConstant: высота))
        } else {
            обычныеГраницы.append(полотно.heightAnchor.constraint(greaterThanOrEqualToConstant: 110))
        }
        NSLayoutConstraint.activate(обычныеГраницы)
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
        меню.addItem(вид)
        NSApp.mainMenu = меню
        окно.center()
        if сеанс.изолированнаяПроверкаMCP {
            окно.orderFrontRegardless()
        }
        окно.makeKeyAndOrderFront(nil)
        фокусРедактора()
        NSApp.activate()
        Task { await сеанс.служебныйРежим() }
        Task { await сеанс.обслужитьЛокальныйРезерв() }
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }

    func windowWillEnterFullScreen(_ уведомление: Notification) {
        окно.level = .normal
        расположитьПолотно(полныйЭкран: true)
    }

    func windowDidExitFullScreen(_ уведомление: Notification) {
        расположитьПолотно(полныйЭкран: false)
        окно.level = .floating
    }

    func windowDidFailToEnterFullScreen(_ окно: NSWindow) {
        расположитьПолотно(полныйЭкран: false)
        окно.level = .floating
    }

    private func расположитьПолотно(полныйЭкран: Bool) {
        NSLayoutConstraint.deactivate(полныйЭкран ? обычныеГраницы : полноэкранныеГраницы)
        верх.isHidden = полныйЭкран
        состояние.isHidden = полныйЭкран
        NSLayoutConstraint.activate(полныйЭкран ? полноэкранныеГраницы : обычныеГраницы)
    }

    func windowDidBecomeKey(_ уведомление: Notification) {
        guard !сеанс.синтетическийВвод else { return }
        клавиатура.подключить { [weak self] код, фаза, модификаторы in
            guard let self, окно.firstResponder === полотно else { return false }
            return сеанс.принять(клавиша: код, фаза: фаза, модификаторы: модификаторы)
        }
    }

    func windowDidResignKey(_ уведомление: Notification) {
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
        раскладка.selectedSegment = СеансОкнаТекста.Раскладка.allCases.firstIndex(of: сеанс.раскладка) ?? 0
        отмена.isEnabled = сеанс.можноОтменить
        повтор.isEnabled = сеанс.можноПовторить
        версия.stringValue = "Версия \(сеанс.номерВерсии)"
        ветви.removeAllItems()
        ветви.addItem(withTitle: "Продолжения")
        let продолжения = сеанс.продолжения
        for ветвь in продолжения {
            ветви.addItem(withTitle: "\(ветвь.номер) · \(ветвь.снимок.текст.prefix(24))")
            ветви.itemArray.last?.tag = ветвь.номер
        }
        ветви.isHidden = продолжения.count <= 1
        ветви.isEnabled = сеанс.поиск == nil
        var строки = [сеанс.состояние, сеанс.состояниеПоказа, сеанс.отказЗаписиИстории ?? ""]
        if сеанс.отказИсторииПоказа { строки.append("История показа неполна") }
        if let поиск = сеанс.поиск {
            let направление = поиск.направление == 1 ? "вперёд" : "назад"
            let итог = поиск.совпадение == nil ? "нет совпадения" : "есть совпадение"
            строки.append(поиск.шаблон.isEmpty ? "LEAP \(направление) · наберите шаблон" : "LEAP \(направление) · \(поиск.шаблон) · \(итог)")
        }
        состояние.stringValue = строки.filter { !$0.isEmpty }.joined(separator: "\n")
        результаты.isEnabled = ревизияПоиска == сеанс.ревизияРедактора && сеанс.поиск == nil
    }

    private func фокусРедактора() { окно.makeFirstResponder(полотно) }

    @objc private func сменитьРаскладку() {
        let раскладки = СеансОкнаТекста.Раскладка.allCases
        if раскладки.indices.contains(раскладка.selectedSegment) { сеанс.раскладка = раскладки[раскладка.selectedSegment] }
        фокусРедактора()
    }

    @objc private func отменить() { сеанс.перейти(.отменить); фокусРедактора() }
    @objc private func повторить() { сеанс.перейти(.повторить); фокусРедактора() }
    @objc private func причины() { сеанс.показатьПричины(); фокусРедактора() }

    @objc private func выбратьВетвь() {
        if let ветвь = ветви.selectedItem, ветви.indexOfSelectedItem > 0 { сеанс.перейти(.повторить, ветвь: ветвь.tag) }
        фокусРедактора()
    }

    @objc private func переключитьПоиск() {
        панельПоиска.isHidden.toggle()
        if панельПоиска.isHidden { фокусРедактора() }
        else { сеанс.потерянФокус(); окно.makeFirstResponder(полеПоиска) }
    }

    func controlTextDidChange(_ уведомление: Notification) {
        очиститьРезультатыПоиска()
    }

    private func очиститьРезультатыПоиска() {
        совпадения = []
        результаты.isHidden = true
        сообщение.stringValue = ""
    }

    @objc private func найти() {
        очиститьРезультатыПоиска()
        let шаблон = полеПоиска.stringValue
        guard !шаблон.isEmpty else { return }
        do {
            совпадения = try сеанс.найтиВИстории(шаблон, глубина: СеансОкнаТекста.пределГлубиныПоиска)
            ревизияПоиска = сеанс.ревизияРедактора
            результаты.removeAllItems()
            результаты.addItem(withTitle: "Совпадения")
            for адрес in совпадения {
                результаты.addItem(withTitle: "Версия \(адрес.версия.номер) · \(адрес.диапазон.lowerBound)…\(адрес.диапазон.upperBound)")
            }
            результаты.isHidden = совпадения.isEmpty
            if совпадения.isEmpty { сообщение.stringValue = "Нет совпадений в просмотренных версиях." }
            обновить()
        } catch { сообщение.stringValue = "Не удалось прочитать историю." }
    }

    @objc private func восстановить() {
        let индекс = результаты.indexOfSelectedItem - 1
        guard совпадения.indices.contains(индекс), let ревизияПоиска, ревизияПоиска == сеанс.ревизияРедактора,
              сеанс.поиск == nil else { return }
        do {
            try сеанс.восстановитьВТекущуюВыборку(совпадения[индекс], по: ревизияПоиска)
            панельПоиска.isHidden = true
            фокусРедактора()
        } catch { сообщение.stringValue = "Не удалось восстановить выборку." }
    }
}
