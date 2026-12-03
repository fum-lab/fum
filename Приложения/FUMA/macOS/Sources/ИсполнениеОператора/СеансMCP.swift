import Foundation
#if FUMA_MACOS
import AppKit
#endif

/// Один экземпляр на соединение. Пополнение общего каталога не расширяет разрешения MCP.
@MainActor public final class СеансFUMA {
    public static let операции = ["каталог-функций", "освободить-значение",
        "FUMA.Codex.window()", "FUMA.Codex.frame(Window)", "FUMA.Codex.resize(Window,Int,Int)",
        "FUMA.Metal.coverage(Paths,Int,Int)",
        "FUMA.Web.create()", "FUMA.Web.open(Browser,String)", "FUMA.Web.page(Browser)",
        "FUMA.Web.follow(Browser,String)", "FUMA.Web.back(Browser)", "FUMA.Web.close(Browser)",
        "Virtualization.VZVirtualMachine.isSupported()"] + ГостьLinux.операции
    private var память = ПамятьAPI()
    private var занят = false
    #if FUMA_MACOS
    private var журналСцены: ЖурналСобытийСцены?
    private var действия: [String: ДействиеAppKit] = [:]
    private var очередьДействий: [String] = []
    private var назначеноДействие = false
    private var исполняетсяДействие = false
    #endif
    // nil сохраняет прежний протокол. Пустое множество даёт только поиск и освобождение.
    private let разрешения: Set<String>?
    public var общийКаталог: Bool { разрешения != nil }

    public init() { разрешения = nil }

    public init(разрешить ключи: [String]) throws {
        разрешения = try КаталогAPI.общий.разрешенияСеанса(ключи)
    }

    public func вызвать(_ запрос: String, аргументы поля: [String: String]) async -> (текст: String, ошибка: Bool) {
        guard !занят else { return ("сеанс-занят", true) }
        занят = true
        var состояние = память
        defer {
            память = состояние
            занят = false
            #if FUMA_MACOS
            назначитьДействие()
            #endif
        }
        do {
            let имя: String
            if let разрешения {
                let каталог = КаталогAPI.общий
                if запрос == "каталог-функций" {
                    return (try каталог.страница(поля, разрешения: разрешения), false)
                }
                if запрос == "освободить-значение" {
                    имя = запрос
                } else {
                    guard let ключ = try? каталог.ключВызова(запрос), разрешения.contains(ключ)
                    else { return ("операция-недоступна", true) }
                    имя = ключ
                }
            } else {
                guard Self.операции.contains(запрос) else { return ("операция-недоступна", true) }
                if запрос == "каталог-функций" {
                    guard поля.isEmpty else { return ("неверные-аргументы", true) }
                    return (try ПамятьAPI.строка(Self.операции), false)
                }
                if ГостьLinux.операции.contains(запрос) {
                    guard поля.isEmpty else { return ("неверные-аргументы", true) }
                    return (try await ГостьLinux.выполнить(запрос), false)
                }
                имя = запрос
            }
            let результат = try await КаталогAPI.общий.вызвать(имя, аргументы: поля, память: &состояние)
            #if FUMA_MACOS
            if имя == "освободить-значение", let ссылка = поля["имя"] {
                do { try снятьОбработчик(ссылка) }
                catch {
                    состояние = память
                    return ("редакция-не-подтверждена", true)
                }
            }
            #endif
            return (результат, false)
        } catch let сбой as ПамятьAPI.Сбой {
            return (сбой.домен + "/" + String(сбой.код), true)
        } catch let отказ as ПамятьAPI.Отказ {
            return (отказ.rawValue, true)
        } catch {
            return ("ошибка-вызова", true)
        }
    }
}

#if FUMA_MACOS
extension СеансFUMA {
    public convenience init(разрешить ключи: [String], записыватьВСцену каталог: URL) throws {
        try self.init(разрешить: ключи)
        журналСцены = try ЖурналСобытийСцены(каталог: каталог)
    }

    public enum КомандаДействия: String {
        case bind, status, unbind, restore
    }

    public enum ИсточникДействия: String, Codable {
        case control, pointer

        var поля: Set<String> {
            switch self {
            case .control: ["значение"]
            case .pointer: УказательСцены.именаПолей
            }
        }
    }

    /// Повторный bind того же элемента заменяет программу целиком.
    public func действие(_ команда: КомандаДействия, элемент ссылка: String,
                          источник: ИсточникДействия = .control, программа: [ШагСобытияFUMA]? = nil,
                          версия: UUID? = nil) -> (текст: String, ошибка: Bool) {
        guard let разрешения else { return ("операция-недоступна", true) }
        guard ссылка.hasPrefix("@"), ссылка.utf8.count <= 129, ссылка.count > 1,
              (команда == .bind) == (программа != nil), (команда == .restore) == (версия != nil)
        else { return ("неверные-аргументы", true) }

        let имя = String(ссылка.dropFirst())
        if команда == .status {
            guard let действие = действия[имя] else { return ("неизвестная-привязка", true) }
            return ((try? ПамятьAPI.строка(действие.состояние)) ?? "null", false)
        }
        guard !занят else { return ("сеанс-занят", true) }
        if команда == .unbind {
            guard действия[имя] != nil else { return ("неизвестная-привязка", true) }
            do { try снятьОбработчик(имя) }
            catch { return ("редакция-не-подтверждена", true) }
            return ("true", false)
        }

        do {
            let привязка: ЖурналСобытийСцены.ПривязкаОбработчика
            if let версия {
                guard let журналСцены else { return ("история-сцены-не-включена", true) }
                guard let сохранённая = try журналСцены.найтиОбработчик(элемент: имя, версия: версия)
                else { return ("нет-программы-редакции", true) }
                привязка = сохранённая
            } else {
                guard let программа else { return ("неверные-аргументы", true) }
                привязка = .init(источник: источник, программа: программа)
            }
            let источник = привязка.источник
            let вид: NSView
            switch источник {
            case .control: вид = try память.прочитать(NSControl.self, имя)
            case .pointer: вид = try память.прочитать(NSView.self, имя)
            }
            guard let окно = вид.window else { return ("нет-окна", true) }
            let план = try ПрограммаСобытияFUMA(привязка.программа, каталог: .общий,
                разрешены: разрешения, поля: источник.поля)
            let прежнее = действия[имя]
            let действие: ДействиеAppKit
            if let прежнее, прежнее.представление === вид, прежнее.подключено, прежнее.источник == источник {
                действие = прежнее
            } else {
                if источник == .control, let элемент = вид as? NSControl,
                   элемент.target != nil || элемент.action != nil { return ("действие-занято", true) }
                guard действия[имя] != nil || действия.count < 32 else { return ("предел-привязок", true) }
                let новое = ДействиеAppKit(вид: вид, окно: окно, источник: источник, программа: план) { [weak self] действие, значение in
                    self?.принятьДействие(имя, действие: действие, значение: значение)
                }
                guard новое.подключить() else {
                    новое.отключить()
                    return ("источник-недоступен", true)
                }
                действие = новое
            }
            do {
                действие.редакция = try журналСцены?.сохранитьРедакциюОбработчика(элемент: имя,
                    привязка: .init(источник: источник, программа: план.описание), восстановленаИз: версия)
            } catch {
                if действие !== прежнее { действие.отключить() }
                return ("редакция-не-подтверждена", true)
            }
            if действие === прежнее {
                действие.программа = план
                очередьДействий.removeAll { $0 == имя }
                действие.ожидает = nil
            } else {
                отключитьДействие(имя)
                действия[имя] = действие
            }
            return ("true", false)
        } catch let отказ as ПамятьAPI.Отказ {
            return (отказ.rawValue, true)
        } catch {
            return ("операция-недоступна", true)
        }
    }

    private func снятьОбработчик(_ имя: String) throws {
        guard действия[имя] != nil else { return }
        _ = try журналСцены?.сохранитьРедакциюОбработчика(элемент: имя, привязка: nil)
        отключитьДействие(имя)
    }

    public func отключитьДействия() {
        for действие in действия.values { действие.отключить() }
        действия.removeAll()
        очередьДействий.removeAll()
    }

    private func отключитьДействие(_ имя: String) {
        guard let прежнее = действия.removeValue(forKey: имя) else { return }
        очередьДействий.removeAll { $0 == имя }
        прежнее.отключить()
    }

    private func принятьДействие(_ имя: String, действие: ДействиеAppKit, значение: ВходСцены) {
        guard действия[имя] === действие, !исполняетсяДействие else { return }
        if действие.ожидает == nil { очередьДействий.append(имя) }
        действие.ожидает = значение
        назначитьДействие()
    }

    private func назначитьДействие() {
        guard !занят, !назначеноДействие, !очередьДействий.isEmpty else { return }
        назначеноДействие = true
        Task { @MainActor [weak self] in await self?.исполнитьДействие() }
    }

    private func исполнитьДействие() async {
        defer { назначеноДействие = false; назначитьДействие() }
        guard !занят, !очередьДействий.isEmpty else { return }
        let имя = очередьДействий.removeFirst()
        guard let действие = действия[имя], let значение = действие.ожидает else { return }
        действие.ожидает = nil
        guard действие.подключено else { return }
        занят = true
        исполняетсяДействие = true
        defer { занят = false; исполняетсяДействие = false }
        let поля = значение.поля
        действие.значение = значение
        действие.событие = nil
        let вход: ЖурналСобытийСцены.Вход?
        do {
            let место = действие.источник == .pointer ? действие.кадры.место() : nil
            вход = try журналСцены?.начать(элемент: имя, источник: действие.источник.rawValue,
                окно: действие.представление?.window?.windowNumber, поля: поля,
                программа: действие.программа.описание, кадр: место, редакцияОбработчика: действие.редакция)
            действие.событие = вход?.событие
        } catch {
            действие.ошибка = "история-не-сохранена"
            return
        }

        var ответы: [ОтветШагаСцены] = []
        do {
            try await действие.программа.выполнить(поля, каталог: .общий, память: память) { ответ in
                if действие.событие != nil { ответы.append(ОтветШагаСцены(ответ)) }
            }
            действие.ошибка = nil
        } catch {
            действие.ошибка = ПрограммаСобытияFUMA.кодОшибки(error)
        }
        действие.исполнено += 1
        if let журналСцены, let вход {
            do {
                let запись = try журналСцены.завершить(вход, ответы: ответы, ошибка: действие.ошибка)
                принятьВерсиюКадра(запись, действие: действие)
            } catch {
                действие.ошибка = "исход-не-сохранён"
            }
        }
    }

    private func принятьВерсиюКадра(_ запись: ЖурналСобытийСцены.Наблюдение, действие: ДействиеAppKit) {
        guard запись.вход.кадр != nil else { return }
        do { try действие.кадры.применить(запись) }
        catch { действие.ошибка = "история-кадров-несогласована" }
    }
}

extension СеансFUMA {
    public enum КомандаКадра: String {
        case статус = "frame-status"
        case undo
        case redo
    }

    public func версияКадра(_ команда: КомандаКадра, элемент ссылка: String, версия: UUID? = nil)
        async -> (текст: String, ошибка: Bool) {
        guard let журналСцены else { return ("история-сцены-не-включена", true) }
        guard ссылка.hasPrefix("@"), let действие = действия[String(ссылка.dropFirst())],
              действие.источник == .pointer, действие.подключено
        else { return ("неизвестная-привязка", true) }
        guard версия == nil || команда == .redo else { return ("неверные-аргументы", true) }
        if команда == .статус { return ((try? ПамятьAPI.строка(действие.кадры.статус())) ?? "null", false) }

        let операция = СнимокКадраСцены.операцияЗаливки
        guard разрешения?.contains(операция) == true else { return ("операция-недоступна", true) }
        guard !занят else { return ("сеанс-занят", true) }
        let цель = команда == .undo ? действие.кадры.отмена :
            действие.кадры.возврат(версия?.uuidString.lowercased())
        guard let цель else { return ("нет-перехода", true) }
        занят = true
        исполняетсяДействие = true
        defer { занят = false; исполняетсяДействие = false; назначитьДействие() }

        let вход: ЖурналСобытийСцены.Вход
        do {
            вход = try журналСцены.начать(элемент: String(ссылка.dropFirst()), источник: команда.rawValue,
                окно: действие.представление?.window?.windowNumber, поля: [:],
                программа: [ШагСобытияFUMA(операция: операция, аргументы: цель.заливка)],
                кадр: действие.кадры.место(выбрать: цель.событие))
        } catch {
            return ("история-не-сохранена", true)
        }

        var памятьВызова = память
        let ответы: [ОтветШагаСцены]
        let отказ: String?
        do {
            let ответ = try await КаталогAPI.общий.вызвать(операция, аргументы: цель.заливка, память: &памятьВызова)
            ответы = [ОтветШагаСцены(ответ)]
            отказ = nil
        } catch {
            ответы = []
            отказ = ПрограммаСобытияFUMA.кодОшибки(error)
        }

        let запись: ЖурналСобытийСцены.Наблюдение
        do { запись = try журналСцены.завершить(вход, ответы: ответы, ошибка: отказ) }
        catch { return ("исход-не-сохранён", true) }
        if let отказ { return (отказ, true) }
        do {
            try действие.кадры.применить(запись)
            return (try ПамятьAPI.строка(действие.кадры.статус()), false)
        } catch {
            return ("история-кадров-несогласована", true)
        }
    }
}
#endif
