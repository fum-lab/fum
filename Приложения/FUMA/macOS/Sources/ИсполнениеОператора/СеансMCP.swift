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
    public init() {}

    public func вызвать(_ имя: String, аргументы: [String: String]) async -> (текст: String, ошибка: Bool) {
        guard Self.операции.contains(имя) else { return ("операция-недоступна", true) }
        guard !занят else { return ("сеанс-занят", true) }
        let поля = аргументы
        if имя == "каталог-функций" {
            guard поля.isEmpty else { return ("неверные-аргументы", true) }
            return (String(decoding: try! JSONEncoder().encode(Self.операции), as: UTF8.self), false)
        }
        занят = true
        var состояние = память
        defer { память = состояние; занят = false }
        do {
            if ГостьLinux.операции.contains(имя) {
                guard поля.isEmpty else { return ("неверные-аргументы", true) }
                return (try await ГостьLinux.выполнить(имя), false)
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
