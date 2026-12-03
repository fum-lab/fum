import Foundation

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
        defer { память = состояние; занят = false }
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
            return (try await КаталогAPI.общий.вызвать(имя, аргументы: поля, память: &состояние), false)
        } catch let сбой as ПамятьAPI.Сбой {
            return (сбой.домен + "/" + String(сбой.код), true)
        } catch let отказ as ПамятьAPI.Отказ {
            return (отказ.rawValue, true)
        } catch {
            return ("ошибка-вызова", true)
        }
    }
}
