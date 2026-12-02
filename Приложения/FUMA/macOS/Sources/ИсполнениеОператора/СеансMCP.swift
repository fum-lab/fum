import Foundation

/// Один экземпляр на соединение. Пополнение общего каталога не расширяет разрешения MCP.
@MainActor public final class СеансFUMA {
    public static let операции = ["каталог-функций", "освободить-значение",
        "FUMA.Codex.window()", "FUMA.Codex.frame(Window)", "FUMA.Codex.resize(Window,Int,Int)"]
    private var память = ПамятьAPI()
    private var занят = false
    public init() {}

    public func вызвать(_ имя: String, аргументы: [String: String]) async -> (текст: String, ошибка: Bool) {
        guard Self.операции.contains(имя) else { return ("операция-недоступна", true) }
        guard !занят else { return ("сеанс-занят", true) }
        var поля = аргументы
        if имя == "каталог-функций" {
            guard поля.isEmpty else { return ("неверные-аргументы", true) }
            поля = ["префикс":"FUMA.Codex."]
        }
        занят = true
        var состояние = память
        defer { память = состояние; занят = false }
        do {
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
