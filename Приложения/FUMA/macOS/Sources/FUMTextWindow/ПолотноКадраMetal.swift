import CryptoKit
import MetalKit
import AppKit
import FUMStructuringOperatorMemory
import ИсторияВерсий

struct ПодготовкаПоказаMetal {
    let номер: Int
    let версия: СсылкаНаВерсиюFUMA?
    let кадр: РендерСтрокиMetal.КадрСтроки
    let размер: РазмерПоверхностиFUMA?
    let прокрутка: ПрокруткаКадраFUMA?
    let времяВвода: ВремяВводаFUMA?
}

@MainActor
private final class ЗаписьОтправкиMetal {
    var задача: Task<Int?, Never>?
}

struct КвитанцияПоказаMetal: Encodable, Sendable {
    let номерКадра, ширина, высота: Int
}

@MainActor
final class КопияПоказаMetal {
    let текстура: ПредъявлениеМаскиMetal.КопияТекстуры

    init(_ текстура: ПредъявлениеМаскиMetal.КопияТекстуры) {
        self.текстура = текстура
    }
}

@MainActor
struct ПолотноКадраMetal {
    let кадр: РастрMetal.Кадр
    let номерКадра: Int
    let показ: ПредъявлениеМаскиMetal
    let слойСцены: (any MTLTexture)?
    let разделение: РазделениеПоверхностиFUMA
    let предъявлено: (КвитанцияПоказаMetal, Int?, СсылкаНаВерсиюFUMA?, ПредъявлениеFUMA.СценаСтроки, ПредъявлениеМаскиMetal.КопияТекстуры?, РастрMetal.ИсточникКонтуров?) -> Void
    let снятьТекстуру: Bool
    let прокрутить: (СобытиеПрокруткиMacFUMA) -> Void
    let определениеВидимыхСтрок: Data
    let определениеРазбиения: Data
    let подключитьПроверочнуюПоверхность: (MTKView) -> Void
    let подтвердитьРазмер: (Int, Int, Double) throws -> РазмерПоверхностиFUMA?
    let подготовитьПоказ: (Int, Int, Double) throws -> ПодготовкаПоказаMetal
    let удерживаетПоказ: () -> Bool
    let записатьПоказ: @MainActor @Sendable (КвитанцияПоказаMetal, СсылкаНаВерсиюFUMA, Double, Double?, Int?,
        ПредъявлениеFUMA.СценаСтроки, Int?, ПредъявлениеFUMA.СвидетельствоСнимка?, UInt64?, Int?) async -> Int?
    let отказ: (String) -> Void
    let наблюдение: ((String) -> Void)?

    func создать(координатор: Координатор) -> ВидКадра {
        let вид = ВидКадра(frame: .zero, device: кадр.устройство)
        вид.colorPixelFormat = .bgra8Unorm
        вид.framebufferOnly = false
        вид.layer?.contentsGravity = .topLeft
        вид.enableSetNeedsDisplay = true
        вид.isPaused = true
        вид.delegate = координатор
        подключитьПроверочнуюПоверхность(вид)
        вид.прокрутить = { [weak координация = координатор] шаги in
            координация?.вход.прокрутить(шаги)
        }
        вид.needsDisplay = true
        return вид
    }

    func обновить(_ вид: MTKView, координатор: Координатор) {
        let прежнийНомер = координатор.вход.номерКадра
        координатор.вход = self
        if прежнийНомер != номерКадра {
            координатор.разрешитьПовтор()
            координатор.запроситьПоказ(вид)
        }
    }

    @MainActor
    final class ВидКадра: MTKView {
        override var acceptsFirstResponder: Bool { true }
        var прочитатьТекст: (() -> String?)?
        override func accessibilityValue() -> Any? { прочитатьТекст?() }

        var изолированнаяПроверка = false

        override func hitTest(_ точка: NSPoint) -> NSView? {
            изолированнаяПроверка ? nil : super.hitTest(точка)
        }
        var указать: ((СобытиеУказателяAppKitFUMA, ПоверхностьУказателяFUMA?) -> Void)?

        var прокрутить: ((СобытиеПрокруткиMacFUMA) -> Void)?
        private var остатокПрокрутки = 0.0

        override func scrollWheel(with событие: NSEvent) {
            let дельтаX = Double(событие.scrollingDeltaX)
            let дельтаY = Double(событие.scrollingDeltaY)
            guard дельтаX.isFinite, дельтаY.isFinite, дельтаY != 0, let прокрутить else { return }
            let точное = событие.hasPreciseScrollingDeltas
            if !точное || событие.phase == .began { остатокПрокрутки = 0 }
            let остатокДо = остатокПрокрутки
            let шаги: Int
            if точное {
                остатокПрокрутки += min(32, max(-32, -дельтаY / 40))
                шаги = Int(остатокПрокрутки)
                остатокПрокрутки -= Double(шаги)
            } else {
                let строки = Int(min(32, max(1, abs(дельтаY))))
                шаги = дельтаY < 0 ? строки : -строки
            }
            guard шаги != 0 else { return }
            прокрутить(.init(дельтаX: дельтаX, дельтаY: дельтаY, времяОтЗапуска: событие.timestamp,
                остатокДо: остатокДо, точное: точное, фаза: событие.phase.rawValue,
                инерция: событие.momentumPhase.rawValue, сдвигСтрок: шаги))
        }

        func проверочнаяПрокрутка(_ шаги: Int) throws {
            guard let исходник = CGEvent(scrollWheelEvent2Source: nil, units: .line, wheelCount: 1,
                wheel1: Int32(-шаги), wheel2: 0, wheel3: 0),
                let событие = NSEvent(cgEvent: исходник) else { throw ОтказИстории.неверныйВход }
            scrollWheel(with: событие)
        }

        override func mouseDown(with событие: NSEvent) {
            window?.makeFirstResponder(self)
            указать?(Self.исходноеСобытие(событие), поверхность())
            super.mouseDown(with: событие)
        }

        final class ДоступнаяКнопкаСцены: NSAccessibilityElement {
            private let рамка: @MainActor @Sendable () -> NSRect
            private let нажать: @MainActor @Sendable () -> Bool

            init(рамка: @escaping @MainActor @Sendable () -> NSRect,
                 нажать: @escaping @MainActor @Sendable () -> Bool) {
                self.рамка = рамка
                self.нажать = нажать
                super.init()
            }

            override func accessibilityFrame() -> NSRect {
                guard Thread.isMainThread else { return .zero }
                return MainActor.assumeIsolated(рамка)
            }

            override func accessibilityPerformPress() -> Bool {
                guard Thread.isMainThread else { return false }
                return MainActor.assumeIsolated(нажать)
            }
        }

        func опубликоватьКнопкуСцены(разделение: РазделениеПоверхностиFUMA, подпись: String, нажать: @escaping @MainActor @Sendable () -> Bool) {
            let кнопка = ДоступнаяКнопкаСцены(рамка: { [weak self] in
                guard let self, let окно = window else { return .zero }
                let границы = bounds
                let (x, y) = разделение.границыКнопки(.init(Int(drawableSize.width), Int(drawableSize.height)))
                let началоY = isFlipped ? y.lowerBound : 1 - y.upperBound
                let область = NSRect(x: границы.minX + границы.width * x.lowerBound,
                    y: границы.minY + границы.height * началоY,
                    width: границы.width * (x.upperBound - x.lowerBound),
                    height: границы.height * (y.upperBound - y.lowerBound))
                return окно.convertToScreen(convert(область, to: nil))
            }, нажать: нажать)
            кнопка.setAccessibilityParent(self)
            кнопка.setAccessibilityElement(true)
            кнопка.setAccessibilityRole(.button)
            кнопка.setAccessibilityLabel(подпись)
            setAccessibilityChildren([кнопка])
        }

        func проверочнаяТочка(x: Int, y: Int) throws -> NSPoint {
            guard let поверхность = поверхность(),
                  (0..<поверхность.ширина).contains(x), (0..<поверхность.высота).contains(y)
            else { throw ОтказИстории.неверныйВход }
            let доляX = (Double(x) + 0.5) / Double(поверхность.ширина)
            let доляY = (Double(y) + 0.5) / Double(поверхность.высота)
            let начало = SIMD2(поверхность.начало.x, поверхность.начало.y)
            let справа = SIMD2(поверхность.справа.x, поверхность.справа.y)
            let снизу = SIMD2(поверхность.снизу.x, поверхность.снизу.y)
            let точка = начало + (справа - начало) * доляX + (снизу - начало) * доляY
            return .init(x: точка.x, y: точка.y)
        }

        func проверочноеНажатие(x: Int, y: Int) throws {
            let точка = try проверочнаяТочка(x: x, y: y)
            guard let окно = window, let событие = NSEvent.mouseEvent(with: .leftMouseDown, location: точка,
                modifierFlags: [], timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: окно.windowNumber,
                context: nil, eventNumber: 1, clickCount: 1, pressure: 1)
            else { throw ОтказИстории.неверныйВход }
            mouseDown(with: событие)
        }

        private static func исходноеСобытие(_ событие: NSEvent) -> СобытиеУказателяAppKitFUMA {
            let исходник: СобытиеУказателяAppKitFUMA.ПредставлениеCoreGraphics
            if let данные = событие.cgEvent?.data {
                исходник = CFDataGetLength(данные) <= 16_384 ? .данные(данные as Data) : .превышенПредел
            } else {
                исходник = .недоступно
            }
            let точка = событие.locationInWindow
            return СобытиеУказателяAppKitFUMA(точкаВОкне: .init(x: точка.x, y: точка.y),
                тип: UInt64(событие.type.rawValue), подтип: Int(событие.subtype.rawValue), номер: событие.eventNumber,
                окно: событие.windowNumber, кнопка: событие.buttonNumber, щелчки: событие.clickCount,
                модификаторы: UInt64(событие.modifierFlags.rawValue), времяОтЗапуска: событие.timestamp,
                давление: Double(событие.pressure), coreGraphics: исходник)
        }

        private func поверхность() -> ПоверхностьУказателяFUMA? {
            guard let ширина = Int(exactly: drawableSize.width), let высота = Int(exactly: drawableSize.height)
            else { return nil }
            let верх = isFlipped ? bounds.minY : bounds.maxY
            let низ = isFlipped ? bounds.maxY : bounds.minY
            func точка(_ x: CGFloat, _ y: CGFloat) -> ТочкаУказателяFUMA {
                let место = convert(NSPoint(x: x, y: y), to: nil)
                return .init(x: место.x, y: место.y)
            }
            return ПоверхностьУказателяFUMA(начало: точка(bounds.minX, верх), справа: точка(bounds.maxX, верх),
                снизу: точка(bounds.minX, низ), ширина: ширина, высота: высота)
        }

        override func viewWillMove(toWindow новоеОкно: NSWindow?) {
            if let окно = window {
                NotificationCenter.default.removeObserver(self,
                    name: NSWindow.didChangeOcclusionStateNotification, object: окно)
            }
            super.viewWillMove(toWindow: новоеОкно)
        }

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            guard let окно = window else { return }
            NotificationCenter.default.addObserver(self, selector: #selector(видимостьОкнаИзменилась(_:)),
                name: NSWindow.didChangeOcclusionStateNotification, object: окно)
            // Первое изменение drawableSize может прийти до присоединения к окну.
            (delegate as? Координатор)?.подтвердитьНаблюдаемыйРазмер(self, размер: drawableSize)
            обновитьПриВидимомОкне()
        }

        @objc private func видимостьОкнаИзменилась(_ уведомление: Notification) {
            обновитьПриВидимомОкне()
        }

        private func обновитьПриВидимомОкне() {
            if window?.occlusionState.contains(.visible) == true { needsDisplay = true }
        }
    }

    @MainActor
    final class Координатор: NSObject, MTKViewDelegate {
        var вход: ПолотноКадраMetal
        var активен = true
        private var поколениеОкна = 0
        private let очередь: (any MTLCommandQueue)?
        private var запрос = 0
        private var готовитОтправку = false
        private var нуженСледующийКадр = false

        func запроситьПоказ(_ вид: MTKView) {
            if готовитОтправку { нуженСледующийКадр = true }
            else { вид.needsDisplay = true }
        }
        private var повторы = ПредъявлениеFUMA.ПовторыПоказа()
        private var ожидаетКвитанцию: Int?
        private var времяПоследнегоПоказа: Double?
        private var мигание: Task<Void, Never>?
        private var кадрМигания: ПодготовкаПоказаMetal?
        private var размерМигания: CGSize = .zero
        private var сменитьФазу = false
        private var виднаВставка = true

        init(_ вход: ПолотноКадраMetal) {
            self.вход = вход
            очередь = вход.кадр.устройство.makeCommandQueue()
        }

        func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {
            остановитьМигание()
            запрос += 1
            разрешитьПовтор()
            подтвердитьНаблюдаемыйРазмер(view, размер: size)
        }

        fileprivate func подтвердитьНаблюдаемыйРазмер(_ view: MTKView, размер: CGSize) {
            guard активен, let окно = view.window,
                  let ширина = Int(exactly: размер.width), let высота = Int(exactly: размер.height),
                  ширина > 0, высота > 0 else { return }
            do {
                _ = try вход.подтвердитьРазмер(ширина, высота, окно.backingScaleFactor)
                view.needsDisplay = true
            } catch {
                сообщитьОтказ(String(describing: error), для: запрос)
            }
        }

        func приостановить() {
            остановитьМигание()
            активен = false
            поколениеОкна += 1
            ожидаетКвитанцию = nil
        }

        func разрешитьПовтор() {
            повторы = .init()
        }

        private func остановитьМигание() {
            мигание?.cancel()
            мигание = nil
            кадрМигания = nil
            сменитьФазу = false
            виднаВставка = true
        }

        private func начатьМигание(_ кадр: ПодготовкаПоказаMetal, в вид: MTKView) {
            остановитьМигание()
            guard кадр.кадр.растрБезМеткиВставки != nil else { return }
            кадрМигания = кадр
            размерМигания = вид.drawableSize
            мигание = Task { @MainActor [weak self, weak вид] in
                while !Task.isCancelled {
                    do { try await Task.sleep(for: .milliseconds(500)) }
                    catch { return }
                    guard let self, let вид, self.активен, self.вход.номерКадра == кадр.номер else { return }
                    guard let окно = вид.window, окно.occlusionState.contains(.visible),
                          окно.isKeyWindow || !self.виднаВставка else { continue }
                    self.сменитьФазу = true
                    вид.needsDisplay = true
                }
            }
        }

        private func повторитьПриОтсутствииКвитанции(_ вид: MTKView, запрос номер: Int, кадр: Int) {
            guard активен, вход.номерКадра == кадр,
                  вид.window?.occlusionState.contains(.visible) == true,
                  повторы.разрешить(запрос: номер, текущий: запрос) else { return }
            запроситьПоказ(вид)
        }

        func draw(in вид: MTKView) {
            if готовитОтправку { нуженСледующийКадр = true; return }
            let началоОтрисовки = DispatchTime.now().uptimeNanoseconds
            guard активен, !вход.удерживаетПоказ(), вид.drawableSize.width > 0, вид.drawableSize.height > 0 else { return }
            guard let окно = вид.window, окно.occlusionState.contains(.visible) else {
                вход.наблюдение?("Ожидается видимое окно")
                return
            }
            guard let полотно = вид.currentDrawable else {
                вход.наблюдение?("Нет текстуры предъявления для видимого окна")
                return
            }

            if сменитьФазу, let кадрМигания, кадрМигания.номер == вход.номерКадра,
               размерМигания == вид.drawableSize, let безВставки = кадрМигания.кадр.растрБезМеткиВставки {
                сменитьФазу = false
                let показать = !окно.isKeyWindow || !виднаВставка
                do {
                    guard let команда = очередь?.makeCommandBuffer() else { throw РастрMetal.Ошибка.команда }
                    _ = try вход.показ.записать(показать ? кадрМигания.кадр.растр : безВставки,
                        в: полотно.texture, команда: команда, размер: кадрМигания.размер, слойСцены: вход.слойСцены, разделение: вход.разделение,
                        геометрияЛиста: кадрМигания.кадр.геометрияЛиста(
                            дляТекстуры: вход.разделение.размерТекста(.init(полотно.texture.width, полотно.texture.height))))
                    команда.present(полотно)
                    команда.commit()
                    виднаВставка = показать
                } catch {
                    остановитьМигание()
                    вход.отказ(String(describing: error))
                }
                return
            }
            остановитьМигание()

            запрос += 1
            let текущийЗапрос = запрос
            guard let команда = очередь?.makeCommandBuffer() else {
                сообщитьОтказ("Недоступна очередь команд Metal", для: текущийЗапрос)
                return
            }
            let геометрия: ГеометрияПредъявленияFUMA
            let копия: КопияПоказаMetal?
            let подготовленный: ПодготовкаПоказаMetal
            let масштаб: Double
            let масштабХоста = Double(окно.backingScaleFactor)
            do {
                подготовленный = try вход.подготовитьПоказ(полотно.texture.width, полотно.texture.height, масштабХоста)
                if let размер = подготовленный.размер {
                    guard let подтверждённыйМасштаб = размер.масштаб else { throw РастрMetal.Ошибка.команда }
                    масштаб = подтверждённыйМасштаб
                } else {
                    масштаб = масштабХоста
                }
                геометрия = try вход.показ.записать(подготовленный.кадр.растр, в: полотно.texture, команда: команда,
                    размер: подготовленный.размер, слойСцены: вход.слойСцены, разделение: вход.разделение,
                    геометрияЛиста: подготовленный.кадр.геометрияЛиста(
                        дляТекстуры: вход.разделение.размерТекста(.init(полотно.texture.width, полотно.texture.height))))
                копия = вход.снятьТекстуру
                    ? try КопияПоказаMetal(ПредъявлениеМаскиMetal.снятьТекстуру(полотно.texture, команда: команда)) : nil
            } catch {
                сообщитьОтказ(String(describing: error), для: текущийЗапрос)
                return
            }

            let кадр = подготовленный.номер
            let квитанция = КвитанцияПоказаMetal(номерКадра: кадр,
                ширина: полотно.texture.width, высота: полотно.texture.height)
            let контуры = подготовленный.кадр.растр.источникКонтуров
            let версия = подготовленный.версия
            let поколениеРазмера = подготовленный.размер?.поколение
            let записатьПоказ = вход.записатьПоказ
            let сцена = ПредъявлениеFUMA.СценаСтроки(геометрия: геометрия, строка: подготовленный.кадр.расположение,
                прокрутка: подготовленный.прокрутка,
                определениеВидимыхСтрок: подготовленный.прокрутка?.запрос == nil ? nil : вход.определениеВидимыхСтрок,
                разбиениеСтрок: подготовленный.кадр.запросРазбиенияСтрок,
                определениеРазбиения: вход.определениеРазбиения, диапазоныРазбиения: подготовленный.кадр.диапазоныСтрок,
                времяВвода: подготовленный.времяВвода)
            готовитОтправку = true
            let поколение = поколениеОкна
            Task { @MainActor [self, weak вид] in
                defer {
                    готовитОтправку = false
                    if нуженСледующийКадр {
                        нуженСледующийКадр = false
                        if активен { вид?.needsDisplay = true }
                    }
                }
                let подготовка: Int?
                if let версия {
                    подготовка = await записатьПоказ(квитанция, версия, масштаб, nil, поколениеРазмера,
                        сцена, nil, nil, nil, nil)
                } else { подготовка = nil }
                guard активен, поколениеОкна == поколение, запрос == текущийЗапрос else { return }
                let записьОтправки = ЗаписьОтправкиMetal()
                let передОтправкой = DispatchTime.now().uptimeNanoseconds
                кадрМигания = подготовленный
                полотно.addPresentedHandler { [weak self, weak вид] показанное in
                    let время = показанное.presentedTime
                    let полученаКвитанция = DispatchTime.now().uptimeNanoseconds
                    Task { @MainActor in
                        guard let self, self.активен, self.поколениеОкна == поколение else { return }
                        if self.ожидаетКвитанцию == текущийЗапрос { self.ожидаетКвитанцию = nil }
                        var запись: Int?
                        if let версия, время.isFinite, время >= 0 {
                            var снимок: ПредъявлениеFUMA.СвидетельствоСнимка?
                            if время > 0, подготовка != nil, let копия, let данные = try? копия.текстура.прочитать() {
                                let sha256 = SHA256.hash(data: данные.bgra).map { String(format: "%02x", $0) }.joined()
                                снимок = .init(источник: .текстураMetal, sha256: sha256,
                                               первыйПиксельBGRA: Array(данные.bgra.prefix(4)),
                                               последнийПиксельBGRA: Array(данные.bgra.suffix(4)))
                            }
                            var сцена = сцена
                            if время > 0, сцена.времяВвода != nil {
                                сцена.началоОтрисовки = началоОтрисовки
                                сцена.передОтправкой = передОтправкой
                                сцена.полученаКвитанция = полученаКвитанция
                            }
                            let отправка = await записьОтправки.задача?.value
                            guard self.активен, self.поколениеОкна == поколение else { return }
                            запись = await записатьПоказ(квитанция, версия, масштаб, время, поколениеРазмера, сцена,
                                подготовка, снимок, nil, отправка)
                            guard self.активен, self.поколениеОкна == поколение else { return }
                        }
                        guard время.isFinite, время > 0 else {
                            guard self.запрос == текущийЗапрос, self.вход.номерКадра == кадр else { return }
                            self.вход.наблюдение?("Система пропустила кадр \(кадр)")
                            try? await Task.sleep(for: .milliseconds(150))
                            if let вид { self.повторитьПриОтсутствииКвитанции(вид, запрос: текущийЗапрос, кадр: кадр) }
                            return
                        }
                        guard ПредъявлениеFUMA.новееПоследнего(время: время, последнего: self.времяПоследнегоПоказа)
                        else { return }
                        self.времяПоследнегоПоказа = время
                        if self.запрос == текущийЗапрос {
                            self.разрешитьПовтор()
                            if let вид, let подготовленный = self.кадрМигания, self.вход.номерКадра == кадр {
                                self.начатьМигание(подготовленный, в: вид)
                            }
                        }
                        self.вход.предъявлено(квитанция, запись, версия, сцена, копия?.текстура, контуры)
                    }
                }
                команда.addCompletedHandler { [weak self] ответ in
                    guard ответ.status == .error else { return }
                    let сообщение = ответ.error.map { String(describing: $0) } ?? "Ошибка команды Metal"
                    Task { @MainActor in
                        guard let self, self.активен, self.запрос == текущийЗапрос else { return }
                        if self.ожидаетКвитанцию == текущийЗапрос { self.ожидаетКвитанцию = nil }
                        self.вход.отказ(сообщение)
                    }
                }
                ожидаетКвитанцию = текущийЗапрос
                команда.present(полотно)
                команда.commit()
                if let версия, let подготовка {
                    let отправлено = DispatchTime.now().uptimeNanoseconds
                    let задача = Task { @MainActor in
                        await записатьПоказ(квитанция, версия, масштаб, nil, поколениеРазмера,
                            сцена, подготовка, nil, отправлено, nil)
                    }
                    записьОтправки.задача = задача
                    _ = await задача.value
                }
                Task { @MainActor [weak self, weak вид] in
                    try? await Task.sleep(for: .milliseconds(350))
                    guard let self, let вид, self.ожидаетКвитанцию == текущийЗапрос else { return }
                    self.повторитьПриОтсутствииКвитанции(вид, запрос: текущийЗапрос, кадр: кадр)
                }
            }
        }

        private func сообщитьОтказ(_ сообщение: String, для номера: Int) {
            Task { @MainActor [weak self] in
                guard let self, self.активен, self.запрос == номера else { return }
                self.вход.отказ(сообщение)
            }
        }
    }
}

extension РазделениеПоверхностиFUMA {
    func границыКнопки(_ размер: SIMD2<Int>) -> (Range<Double>, Range<Double>) {
        let начало = началоХолста(размер)
        func доля(_ границы: Range<Double>, _ ось: Int) -> Range<Double> {
            let сдвиг = Double(начало[ось]) / Double(max(1, размер[ось]))
            return (сдвиг + (1 - сдвиг) * границы.lowerBound)..<(сдвиг + (1 - сдвиг) * границы.upperBound)
        }
        return (доля(ГеометрияКнопкиСцены.поШирине, 0),
                доля(self == .нет ? ГеометрияКнопкиСцены.поВысоте : ГеометрияКнопкиСцены.поВысотеСлоя, 1))
    }
}
