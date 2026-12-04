import CoreFoundation
import Foundation

/// Локальный отладочный stdio-транспорт одного окна. Обработчик действует на главном акторе редактора.
@MainActor
struct ОтладочныйMCPРедактора {
    private typealias Объект = [String: Any]
    private enum Стадия { case ожидание, объявлен, готов }
    private enum Отказ: Error { case длинноеСообщение, незаконченноеСообщение }

    private let сеанс: СеансОкнаТекста
    private var стадия = Стадия.ожидание
    private let версия = "2025-06-18"
    private let инструмент = "editor_layout"

    init(сеанс: СеансОкнаТекста) {
        self.сеанс = сеанс
    }

    mutating func обслужить() async throws {
        var строка = Data()
        for try await байт in FileHandle.standardInput.bytes {
            if байт == 10 {
                if !строка.isEmpty, let ответ = обработать(строка) {
                    let данные = try JSONSerialization.data(withJSONObject: ответ, options: [.sortedKeys]) + Data([10])
                    try await Task.detached {
                        try FileHandle.standardOutput.write(contentsOf: данные)
                    }.value
                }
                строка.removeAll(keepingCapacity: true)
            } else {
                guard строка.count < 8192 else { throw Отказ.длинноеСообщение }
                строка.append(байт)
            }
        }
        guard строка.isEmpty else { throw Отказ.незаконченноеСообщение }
    }

    private mutating func обработать(_ данные: Data) -> Объект? {
        guard String(data: данные, encoding: .utf8) != nil,
              let json = try? JSONSerialization.jsonObject(with: данные)
        else { return ошибка(nil, -32700, "Ожидается UTF-8 JSON") }
        guard let запрос = json as? Объект, запрос["jsonrpc"] as? String == "2.0",
              let метод = запрос["method"] as? String
        else { return ошибка(nil, -32600, "Ожидается запрос JSON-RPC 2.0") }

        guard let id = запрос["id"] else {
            if метод == "notifications/initialized", стадия == .объявлен { стадия = .готов }
            return nil
        }
        let целыйID = (id as? NSNumber).map {
            CFGetTypeID($0) != CFBooleanGetTypeID() && $0 as? Int != nil
        } ?? false
        guard id is String || целыйID else {
            return ошибка(nil, -32600, "Неверный идентификатор запроса")
        }
        if метод == "ping" { return ответ(id, [:]) }
        if метод == "initialize", стадия == .ожидание {
            стадия = .объявлен
            return ответ(id, [
                "protocolVersion": версия,
                "capabilities": ["tools": ["listChanged": false]],
                "serverInfo": ["name": "fum-text-window", "version": "1"],
            ])
        }
        guard стадия == .готов else { return ошибка(id, -32002, "Сеанс ещё не инициализирован") }

        switch метод {
        case "tools/list":
            let имена = СеансОкнаТекста.Раскладка.allCases.map(\.rawValue)
            let схема: Объект = [
                "type": "object", "additionalProperties": false,
                "properties": ["layout": ["type": "string", "enum": имена]],
            ]
            return ответ(id, ["tools": [[
                "name": инструмент,
                "description": "Получить или изменить раскладку работающего редактора FUMA",
                "inputSchema": схема,
            ]]])
        case "tools/call":
            guard let параметры = запрос["params"] as? Объект, параметры["name"] as? String == инструмент
            else { return ошибка(id, -32602, "Неизвестный отладочный инструмент") }
            let аргументы = параметры["arguments"] as? Объект ?? [:]
            guard параметры["arguments"] == nil || параметры["arguments"] is Объект else {
                return отказИнструмента(id, "Аргументы должны быть объектом")
            }
            guard Set(аргументы.keys).isSubset(of: ["layout"]) else {
                return отказИнструмента(id, "Неизвестное поле аргументов")
            }
            let прежняя = сеанс.раскладка
            if let выбор = аргументы["layout"] {
                guard let имя = выбор as? String, let раскладка = СеансОкнаТекста.Раскладка(rawValue: имя)
                else { return отказИнструмента(id, "Нужна раскладка dvorak, qwerty или cyrillic") }
                сеанс.раскладка = раскладка
            }
            let состояние: Объект = ["layout": сеанс.раскладка.rawValue, "previous": прежняя.rawValue]
            return ответ(id, [
                "content": [["type": "text", "text": "Раскладка редактора: \(сеанс.раскладка.rawValue)"]],
                "structuredContent": состояние, "isError": false,
            ])
        default:
            return ошибка(id, -32601, "Метод не поддерживается")
        }
    }

    private func ответ(_ id: Any, _ результат: Объект) -> Объект {
        ["jsonrpc": "2.0", "id": id, "result": результат]
    }

    private func ошибка(_ id: Any?, _ код: Int, _ сообщение: String) -> Объект {
        ["jsonrpc": "2.0", "id": id ?? NSNull(), "error": ["code": код, "message": сообщение]]
    }

    private func отказИнструмента(_ id: Any, _ сообщение: String) -> Объект {
        ответ(id, ["content": [["type": "text", "text": сообщение]], "isError": true])
    }
}
