#if SWIFT_PACKAGE
import CoreFoundation
import Foundation
import ИсполнениеОператора

enum ПостроениеMCP {
    static var инструмент: JSONObject {
        [
            "name": "fuma_scene",
            "description": "Build one hidden scene in a fresh recording session. Checkpoint its construction, active handlers, and selected Metal frame. Use state=true to save AppKit properties. Reopen a saved checkpoint by UUID, then use fuma_call to show the window.",
            "inputSchema": [
                "type": "object",
                "additionalProperties": false,
                "required": ["command"],
                "properties": [
                    "command": ["type": "string", "enum": ["build", "checkpoint", "reopen", "status"]],
                    "version": ["type": "string", "format": "uuid"],
                    "state": ["type": "boolean"],
                    "program": ["type": "array", "minItems": 1, "maxItems": 64, "items": [
                        "type": "object",
                        "required": ["операция", "аргументы"],
                        "additionalProperties": false,
                        "properties": [
                            "операция": ["type": "string"],
                            "аргументы": ["type": "object", "additionalProperties": ["type": "string"]]
                        ]
                    ]]
                ]
            ]
        ]
    }

    @MainActor static func выполнить(_ вход: JSONObject, сеанс: СеансFUMA) async -> (текст: String, ошибка: Bool) {
        guard let строка = вход["command"] as? String, let команда = СеансFUMA.КомандаПостроения(rawValue: строка)
        else { return ("неверные-аргументы", true) }
        switch команда {
        case .build:
            guard вход.count == 2, let шаги = ДействиеMCP.прочитатьШаги(вход["program"], предел: 64)
            else { return ("неверные-аргументы", true) }
            return await сеанс.построение(команда, программа: шаги)
        case .reopen:
            guard вход.count == 2, let ключ = вход["version"] as? String, let версия = UUID(uuidString: ключ)
            else { return ("неверные-аргументы", true) }
            return await сеанс.построение(команда, версия: версия)
        case .checkpoint:
            if вход.count == 1 { return await сеанс.построение(команда) }
            guard вход.count == 2, let флаг = вход["state"] as? NSNumber, CFGetTypeID(флаг) == CFBooleanGetTypeID()
            else { return ("неверные-аргументы", true) }
            return await сеанс.построение(команда, соЗначениями: флаг.boolValue)
        case .status:
            guard вход.count == 1 else { return ("неверные-аргументы", true) }
            return await сеанс.построение(команда)
        }
    }
}
#endif
