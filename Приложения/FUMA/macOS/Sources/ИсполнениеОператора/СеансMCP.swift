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
                отключитьДействие(ссылка)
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
    public enum КомандаДействия: String {
        case bind, status, unbind
    }

    /// Повторный bind того же элемента заменяет программу целиком.
    public func действие(_ команда: КомандаДействия, элемент ссылка: String,
                          программа: [ШагСобытияFUMA]? = nil) -> (текст: String, ошибка: Bool) {
        guard let разрешения else { return ("операция-недоступна", true) }
        guard ссылка.hasPrefix("@"), ссылка.utf8.count <= 129, ссылка.count > 1,
              (команда == .bind) == (программа != nil)
        else { return ("неверные-аргументы", true) }

        let имя = String(ссылка.dropFirst())
        if команда == .status {
            guard let действие = действия[имя] else { return ("неизвестная-привязка", true) }
            return ((try? ПамятьAPI.строка(действие.состояние)) ?? "null", false)
        }
        guard !занят else { return ("сеанс-занят", true) }
        if команда == .unbind {
            return отключитьДействие(имя) ? ("true", false) : ("неизвестная-привязка", true)
        }

        do {
            let элемент = try память.прочитать(NSControl.self, имя)
            guard let окно = элемент.window, let программа else { return ("нет-окна", true) }
            let план = try ПрограммаСобытияFUMA(программа, каталог: .общий, разрешены: разрешения)
            if let прежнее = действия[имя], прежнее.элемент === элемент, прежнее.подключено {
                прежнее.программа = план
                очередьДействий.removeAll { $0 == имя }
                прежнее.ожидает = nil
            } else {
                guard элемент.target == nil, элемент.action == nil else { return ("действие-занято", true) }
                guard действия[имя] != nil || действия.count < 32 else { return ("предел-привязок", true) }
                отключитьДействие(имя)
                let новое = ДействиеAppKit(элемент: элемент, окно: окно, программа: план) { [weak self] действие, значение in
                    self?.принятьДействие(имя, действие: действие, значение: значение)
                }
                действия[имя] = новое
                новое.подключить()
            }
            return ("true", false)
        } catch let отказ as ПамятьAPI.Отказ {
            return (отказ.rawValue, true)
        } catch {
            return ("операция-недоступна", true)
        }
    }

    public func отключитьДействия() {
        for действие in действия.values { действие.отключить() }
        действия.removeAll()
        очередьДействий.removeAll()
    }

    @discardableResult private func отключитьДействие(_ имя: String) -> Bool {
        guard let прежнее = действия.removeValue(forKey: имя) else { return false }
        очередьДействий.removeAll { $0 == имя }
        прежнее.отключить()
        return true
    }

    private func принятьДействие(_ имя: String, действие: ДействиеAppKit, значение: Double) {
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
        do {
            try await действие.программа.выполнить(ПамятьAPI.строка(значение), каталог: .общий, память: память)
            действие.ошибка = nil
        } catch let отказ as ПамятьAPI.Отказ {
            действие.ошибка = отказ.rawValue
        } catch let сбой as ПамятьAPI.Сбой {
            действие.ошибка = сбой.домен + "/" + String(сбой.код)
        } catch {
            действие.ошибка = "ошибка-вызова"
        }
        действие.значение = значение
        действие.исполнено += 1
    }
}
#endif
