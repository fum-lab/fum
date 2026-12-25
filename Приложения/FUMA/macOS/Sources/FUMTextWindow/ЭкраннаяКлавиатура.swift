import AppKit
import SwiftUI
import FUMStructuringOperatorMemory

@MainActor
func подключитьКлавиши(к полотно: NSView, сеанс: СеансОкнаТекста) {
    let слой = СлойКлавиш(rootView: ЭкраннаяКлавиатура(сеанс: сеанс))
    слой.autoresizingMask = [.width, .height]
    слой.sizingOptions = []
    слой.сеанс = сеанс
    полотно.addSubview(слой)
    слой.resize(withOldSuperviewSize: .zero)
}

private struct ЖестЛистов {
    private var x = 0.0, y = 0.0
    private var завершён = true
    private(set) var горизонтальный = false

    mutating func шаг(_ dx: Double, _ dy: Double, _ фаза: NSEvent.Phase, _ инерция: NSEvent.Phase) -> Int {
        guard инерция.isEmpty else { return 0 }
        if фаза.contains(.began) {
            self = Self()
            завершён = false
        }
        if фаза.contains(.cancelled) || фаза.contains(.ended) { завершён = true }
        guard !завершён, dx.isFinite, dy.isFinite else { return 0 }
        x += dx
        y += dy
        if !горизонтальный {
            guard max(abs(x), abs(y)) >= 8 else { return 0 }
            guard abs(x) > abs(y) * 1.4 else { завершён = true; return 0 }
            горизонтальный = true
        }
        guard abs(x) >= 60 else { return 0 }
        завершён = true
        return x < 0 ? 1 : -1
    }
}

private final class СлойКлавиш: NSHostingView<ЭкраннаяКлавиатура> {
    private var монитор: Any?
    private var жест = ЖестЛистов()

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        if let монитор { NSEvent.removeMonitor(монитор); self.монитор = nil }
        guard window != nil else { return }
        rootView.режим.сверить(rootView.сеанс.текстДляДоступности)
        монитор = NSEvent.addLocalMonitorForEvents(matching: .scrollWheel) { [weak self] событие in
            guard let self, let окно = self.window, событие.window === окно, событие.hasPreciseScrollingDeltas,
                  let сеанс = self.сеанс, сеанс.разделение != .нет else { return событие }
            let шаг = self.жест.шаг(событие.scrollingDeltaX, событие.scrollingDeltaY, событие.phase, событие.momentumPhase)
            if шаг != 0 { self.rootView.режим.листать(шаг, в: сеанс) }
            return self.жест.горизонтальный ? nil : событие
        }
    }

    weak var сеанс: СеансОкнаТекста?
    override func resize(withOldSuperviewSize oldSize: NSSize) {
        guard let вид = superview else { return }
        let поле = вид.convertToBacking(вид.bounds)
        let начало = РазделениеПоверхностиFUMA.штатное.началоХолста(
            .init(Int(поле.width.rounded()), Int(поле.height.rounded())))
        let x = CGFloat(начало.x), y = CGFloat(начало.y)
        frame = вид.convertFromBacking(NSRect(x: поле.minX + x, y: поле.minY + (вид.isFlipped ? y : 0),
            width: max(0, поле.width - x), height: max(0, поле.height - y)))
    }

    override func hitTest(_ point: NSPoint) -> NSView? {
        guard let сеанс, сеанс.разделение != .нет else { return nil }
        let точка = convert(point, from: superview)
        let высота = rootView.режим.видна ? min(bounds.height, 302) : 48
        guard (isFlipped ? bounds.maxY - точка.y : точка.y) <= высота else { return nil }
        if !rootView.режим.видна && точка.x < bounds.maxX - 56 { return nil }
        return super.hitTest(point)
    }
}

@MainActor private final class РежимПоказа: ObservableObject {
    static let листы = [
        ("Холст", "Вода качнула облака,\nи на мгновение река\nстала глубокой вышиной.\nИ птица пролетела подо мной."),
        ("Маяк", "Маяк погас. Рассвет настал.\nИ чайка над водой\nнесёт на кончике крыла\nпоследний луч домой."),
        ("Лиса", "Лиса у тёмного крыльца\nснежинку ловит носом.\nА след её через поля\nбежит за ней вопросом.")
    ]
    private var тексты = листы.map { $0.1 }
    private static let рисунки = листы.map { лист in
        NSImage(contentsOf: URL.applicationSupportDirectory.appending(path: "FUMA/\(лист.0).png"))
    }
    private static let внешний = ProcessInfo.processInfo.environment["FUMA_CANVAS_PNG"].flatMap {
        $0.hasPrefix("/") ? NSImage(contentsOfFile: $0) : nil
    }
    @Published private var номер = 0
    var фон: NSImage? { номер == 0 ? Self.внешний ?? Self.рисунки[0] : Self.рисунки[номер] }
    func сверить(_ текст: String) {
        if let индекс = тексты.firstIndex(of: текст), индекс != номер { номер = индекс }
    }
    func листать(_ шаг: Int, в сеанс: СеансОкнаТекста) {
        let текст = сеанс.текстДляДоступности
        сверить(текст)
        let следующий = (номер + шаг + тексты.count) % тексты.count
        guard Self.рисунки[следующий] != nil, сеанс.заменитьЛист(тексты[следующий]) else { return }
        тексты[номер] = текст
        номер = следующий
    }
    @Published var видна = true
}

private struct ЭкраннаяКлавиатура: View {
    @ObservedObject var сеанс: СеансОкнаТекста
    @ObservedObject var режим = РежимПоказа()
    @State private var маска = 0
    @State private var подписи = [Int: String]()
    @Environment(\.accessibilityReduceMotion) private var безАнимации
    private let ряды = позицииДворака


    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            if сеанс.разделение != .нет {
                if let фон = режим.фон {
                    GeometryReader { область in
                        Image(nsImage: фон).resizable().scaledToFill()
                            .frame(width: область.size.width, height: область.size.height)
                            .clipped()
                    }.allowsHitTesting(false).accessibilityHidden(true)
                }
                if режим.видна {
                    VStack(spacing: 5) {
                        ЛентаЗнаков(запрос: сеанс.запросЗнаков, выбрать: сеанс.выбратьЗнак)
                            .frame(height: 37)
                        ForEach(ряды.indices, id: \.self) { ряд in
                            HStack(spacing: 4) {
                                ForEach(ряды[ряд], id: \.self) { код in
                                    if let знак = подписи[код] {
                                        кнопка(знак) { нажать(код) }
                                    }
                                }
                            }.padding(.horizontal, CGFloat(ряд) * 9)
                        }
                        HStack(spacing: 4) {
                            кнопка("⇧", маска == 1) { маска = маска == 1 ? 0 : 1 }
                            кнопка("⌥", маска == 4) { маска = маска == 4 ? 0 : 4 }
                            кнопка("␣") { нажать(44) }.frame(minWidth: 64)
                            кнопка("⌫") { нажать(42) }
                            кнопка("↵") { нажать(40) }
                            кнопка("⌄") { режим.видна = false }
                        }
                    }
                    .padding(9).frame(maxHeight: 302)
                    .transition(.opacity)
                    .task(id: "\(сеанс.раскладка.rawValue)-\(маска)") {
                        подписи = (try? сеанс.подписи(ряды.flatMap { $0 }, маска: маска)) ?? [:]
                    }
                } else {
                    Button { режим.видна = true } label: {
                        Image(systemName: "keyboard").padding(9)
                    }.buttonStyle(.plain).padding(5).help("Показать клавиатуру")
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
        .onChange(of: сеанс.текстДляДоступности) { _, текст in режим.сверить(текст) }
        .animation(безАнимации ? nil : .easeInOut(duration: 0.18), value: режим.видна)
    }

    private func нажать(_ код: Int) {
        сеанс.экранноеНажатие(код, маска: код == 42 || код == 40 ? 0 : маска)
        маска = 0
    }

    private func кнопка(_ имя: String, _ выбрана: Bool = false, действие: @escaping () -> Void) -> some View {
        Button(action: действие) {
            ЗнакиКлавиш(текст: имя, размер: 17).font(.system(size: имя.count > 2 ? 11 : 17, weight: .medium))
                .lineLimit(1).minimumScaleFactor(0.65)
                .foregroundStyle(выбрана ? Color.white : Color.black)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(выбрана ? Color.indigo : Color.white.opacity(режим.фон == nil ? 0.76 : 0.85), in: RoundedRectangle(cornerRadius: 7))
                .overlay(RoundedRectangle(cornerRadius: 7).stroke(.black.opacity(0.13)))
                .contentShape(Rectangle())
        }.buttonStyle(.plain)
    }
}

@MainActor
func проверитьСлойКлавиш(_ сеанс: СеансОкнаТекста) throws -> [String: Int] {
    _ = NSApplication.shared
    let окно = NSWindow(contentRect: .init(x: 0, y: 0, width: 820, height: 360),
                        styleMask: .borderless, backing: .buffered, defer: false)
    guard let вид = окно.contentView else { throw NSError(domain: "Слой клавиш", code: #line) }
    подключитьКлавиши(к: вид, сеанс: сеанс)
    guard let слой = вид.subviews.last as? СлойКлавиш else { throw NSError(domain: "Слой клавиш", code: #line) }
    окно.setContentSize(.init(width: 680, height: 960))
    вид.layoutSubtreeIfNeeded()
    guard слой.frame == NSRect(x: 0, y: 0, width: 680, height: 480),
          слой.hitTest(.init(x: 30, y: 720)) == nil,
          слой.hitTest(.init(x: 30, y: 24)) != nil else { throw NSError(domain: "Высокое окно", code: #line) }
    for ширина in [820, 1024] {
        окно.setContentSize(.init(width: ширина, height: 360))
        вид.layoutSubtreeIfNeeded()
        guard слой.frame.minX == CGFloat(ширина / 2), слой.frame.maxX == CGFloat(ширина),
              слой.hitTest(.init(x: 12, y: 40)) == nil,
              слой.hitTest(.init(x: ширина - 24, y: 24)) != nil else { throw NSError(domain: "Слой клавиш", code: #line) }
    }
    слой.rootView.режим.видна = false
    guard слой.hitTest(.init(x: 600, y: 40)) == nil else { throw NSError(domain: "Слой клавиш", code: #line) }
    let подписи = try сеанс.подписи(позицииДворака.flatMap { $0 }, маска: 0)
    guard подписи.count == 30, позицииДворака.map({ ряд in ряд.compactMap { подписи[$0] }.joined() }) == рядыДворака
    else { throw NSError(domain: "Слой клавиш", code: #line) }
    for маска in [0, 1, 4] {
        сеанс.экранноеНажатие(20, маска: маска)
    }
    guard сеанс.текстДляДоступности == "'\"*" else { throw NSError(domain: "Слой клавиш", code: #line) }
    for код in [44, 4, 19, 21, 13, 4] { сеанс.экранноеНажатие(код, маска: 0) }
    guard let запрос = сеанс.запросЗнаков, запрос == "alpha",
          ПоискЗнаков.найти(запрос).contains("α") else { throw NSError(domain: "Слой клавиш", code: #line) }
    let до = сеанс.текстДляДоступности
    guard сеанс.выбратьЗнак("α", запрос: запрос) else { throw NSError(domain: "Выбор знака", code: #line) }
    guard сеанс.текстДляДоступности == "'\"* α" else { throw NSError(domain: "Слой клавиш", code: #line) }
    сеанс.перейти(.отменить)
    guard сеанс.текстДляДоступности == до else { throw NSError(domain: "Слой клавиш", code: #line) }
    guard сеанс.заменитьЛист("Тихо\nсветает"), сеанс.текстДляДоступности == "Тихо\nсветает"
    else { throw NSError(domain: "Замена листа", code: #line) }
    сеанс.перейти(.отменить)
    guard сеанс.текстДляДоступности == до else { throw NSError(domain: "Отмена замены", code: #line) }
    var жест = ЖестЛистов()
    guard жест.шаг(-20, 1, .began, []) == 0,
          жест.шаг(-50, 2, .changed, []) == 1,
          жест.шаг(-100, 1, .changed, []) == 0,
          жест.шаг(-100, 0, [], .changed) == 0,
          жест.шаг(0, 25, .began, []) == 0, жест.шаг(90, 1, .changed, []) == 0,
          жест.шаг(75, 0, .began, []) == -1 else { throw NSError(domain: "Жест листов", code: #line) }
    if РежимПоказа.листы.allSatisfy({ FileManager.default.fileExists(atPath: URL.applicationSupportDirectory.appending(path: "FUMA/\($0.0).png").path) }) {
        let показ = слой.rootView.режим
        показ.листать(1, в: сеанс)
        guard сеанс.текстДляДоступности.hasPrefix("Маяк") else { throw NSError(domain: "Маяк", code: #line) }
        показ.листать(1, в: сеанс)
        guard сеанс.текстДляДоступности.hasPrefix("Лиса") else { throw NSError(domain: "Лиса", code: #line) }
        показ.листать(-1, в: сеанс)
        показ.листать(-1, в: сеанс)
        guard сеанс.текстДляДоступности == до else { throw NSError(domain: "Возврат", code: #line) }
    }
    return ["размеры": 3, "слои": 3]
}

private enum ПоискЗнаков {
    static let каталог: [(String, String)] = (0...0x10ffff).compactMap { код in
        guard let скаляр = Unicode.Scalar(код), let имя = скаляр.properties.name,
              !скаляр.properties.isIdeographic else { return nil }
        return (String(скаляр), имя)
    }

    static func найти(_ текст: String) -> [String] {
        let слово = текст.precomposedStringWithCompatibilityMapping.uppercased()
        guard !слово.isEmpty else { return [] }
        var точные = [String](), начала = [String]()
        if слово.utf8.count == 2, Locale.Region.isoRegions.contains(Locale.Region(слово)) {
            точные.append(String(String.UnicodeScalarView(слово.utf8.compactMap { Unicode.Scalar(127397 + Int($0)) })))
            if let валюта = Locale(identifier: "en_" + слово).currencySymbol, валюта.count == 1 { точные.append(валюта) }
        }
        for (знак, имя) in каталог {
            if Task.isCancelled { return [] }
            guard имя.contains(слово) else { continue }
            let слова = имя.split { $0 == " " || $0 == "-" }
            if слова.contains(where: { $0 == слово }) {
                if !точные.contains(знак) { точные.append(знак) }
                if точные.count == 200 { break }
            } else if слово.count >= 3, начала.count < 200, слова.contains(where: { $0.hasPrefix(слово) }) {
                начала.append(знак)
            }
        }
        return Array((точные + начала).prefix(200))
    }
}

private struct ЛентаЗнаков: View {
    let запрос: String?
    let выбрать: (String, String) -> Bool
    @State private var ответ: (String, [String])?
    @State private var недавние = UserDefaults.standard.stringArray(forKey: "FUMA.recentSymbols") ?? []

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            LazyHStack(spacing: 4) {
                if let запрос {
                    let знаки = запрос.isEmpty ? недавние : (ответ?.0 == запрос ? ответ?.1 ?? [] : [])
                    ForEach(знаки, id: \.self) { знак in
                        Button {
                            guard выбрать(знак, запрос) else { return }
                            недавние.removeAll { $0 == знак }
                            недавние = Array(([знак] + недавние).prefix(100))
                            UserDefaults.standard.set(недавние, forKey: "FUMA.recentSymbols")
                        } label: {
                            Text(verbatim: знак).font(.system(size: 21)).foregroundStyle(.black)
                                .frame(width: 37, height: 35)
                                .background(.white.opacity(0.9), in: RoundedRectangle(cornerRadius: 7))
                                .overlay(RoundedRectangle(cornerRadius: 7).stroke(.black.opacity(0.13)))
                        }.buttonStyle(.plain)
                        .help(знак.unicodeScalars.compactMap { $0.properties.name }.joined(separator: " + "))
                    }
                }
            }
        }
        .id(запрос)
        .task(id: запрос) {
            guard let запрос, !запрос.isEmpty else { ответ = nil; return }
            let задача = Task.detached(priority: .userInitiated) { ПоискЗнаков.найти(запрос) }
            let итог = await withTaskCancellationHandler { await задача.value } onCancel: { задача.cancel() }
            if !Task.isCancelled { ответ = (запрос, итог) }
        }
    }
}
