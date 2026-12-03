#if SWIFT_PACKAGE
import Foundation
import ИсполнениеОператора

enum ДействиеMCP {
    static var инструмент: JSONObject {
        [
            "name": "fuma_action",
            "description": "Bind, inspect or remove a FUMA program handling numeric AppKit control actions in this scene. The control is an NSControl reference from fuma_call. The program uses only this connection's allowed synchronous operations.",
            "inputSchema": [
                "type": "object",
                "additionalProperties": false,
                "required": ["command", "control"],
                "properties": [
                    "command": ["type": "string", "enum": ["bind", "status", "unbind"]],
                    "control": ["type": "string"],
                    "program": ["type": "array", "minItems": 1, "maxItems": 16, "items": [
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

    @MainActor static func выполнить(_ вход: JSONObject, сеанс: СеансFUMA) -> (текст: String, ошибка: Bool) {
        guard let имя = вход["command"] as? String, let команда = СеансFUMA.КомандаДействия(rawValue: имя),
              let элемент = вход["control"] as? String, вход.count == (команда == .bind ? 3 : 2)
        else { return ("неверные-аргументы", true) }
        if команда == .bind {
            guard let шаги = вход["program"] as? [JSONObject], (1...16).contains(шаги.count)
            else { return ("неверные-аргументы", true) }
            var программа: [ШагСобытияFUMA] = []
            for шаг in шаги {
                guard шаг.count == 2, let операция = шаг["операция"] as? String,
                      let аргументы = шаг["аргументы"] as? [String: String]
                else { return ("неверные-аргументы", true) }
                программа.append(ШагСобытияFUMA(операция: операция, аргументы: аргументы))
            }
            return сеанс.действие(команда, элемент: элемент, программа: программа)
        }
        return сеанс.действие(команда, элемент: элемент)
    }
}
#endif
