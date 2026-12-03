#if SWIFT_PACKAGE
import Foundation
import ИсполнениеОператора

enum ДействиеMCP {
    static var инструмент: JSONObject {
        [
            "name": "fuma_action",
            "description": "Bind, inspect or remove a FUMA program for AppKit control actions or pointer clicks in this scene. Use an NSControl reference for control (default) or an NSView reference for pointer. The program uses allowed synchronous operations of this connection.",
            "inputSchema": [
                "type": "object",
                "additionalProperties": false,
                "required": ["command", "control"],
                "properties": [
                    "command": ["type": "string", "enum": ["bind", "status", "unbind"]],
                    "control": ["type": "string"],
                    "source": ["type": "string", "enum": ["control", "pointer"]],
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
              let элемент = вход["control"] as? String
        else { return ("неверные-аргументы", true) }
        if команда == .bind {
            let строкаИсточника = вход["source"] == nil ? "control" : вход["source"] as? String
            guard let строкаИсточника, let источник = СеансFUMA.ИсточникДействия(rawValue: строкаИсточника),
                  вход.count == (вход["source"] == nil ? 3 : 4),
                  let шаги = вход["program"] as? [JSONObject], (1...16).contains(шаги.count)
            else { return ("неверные-аргументы", true) }
            var программа: [ШагСобытияFUMA] = []
            for шаг in шаги {
                guard шаг.count == 2, let операция = шаг["операция"] as? String,
                      let аргументы = шаг["аргументы"] as? [String: String]
                else { return ("неверные-аргументы", true) }
                программа.append(ШагСобытияFUMA(операция: операция, аргументы: аргументы))
            }
            return сеанс.действие(команда, элемент: элемент, источник: источник, программа: программа)
        }
        guard вход.count == 2 else { return ("неверные-аргументы", true) }
        return сеанс.действие(команда, элемент: элемент)
    }
}
#endif
