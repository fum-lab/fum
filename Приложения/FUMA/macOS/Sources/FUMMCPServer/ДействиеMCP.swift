#if SWIFT_PACKAGE
import Foundation
import ИсполнениеОператора

enum ДействиеMCP {
    static var инструмент: JSONObject {
        [
            "name": "fuma_action",
            "description": "Bind a FUMA program to an AppKit control or pointer input. A recorded scene can restore a handler revision. For a recorded pointer scene, frame-status lists versions, undo selects the parent, and redo selects the chosen child or an explicit version.",
            "inputSchema": [
                "type": "object",
                "additionalProperties": false,
                "required": ["command", "control"],
                "properties": [
                    "command": ["type": "string", "enum": ["bind", "status", "unbind", "restore", "frame-status", "undo", "redo"]],
                    "version": ["type": "string", "format": "uuid"],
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

    static func прочитатьШаги(_ вход: Any?, предел: Int) -> [ШагСобытияFUMA]? {
        guard let шаги = вход as? [JSONObject], (1...предел).contains(шаги.count) else { return nil }
        var программа: [ШагСобытияFUMA] = []
        for шаг in шаги {
            guard шаг.count == 2, let операция = шаг["операция"] as? String,
                  let аргументы = шаг["аргументы"] as? [String: String] else { return nil }
            программа.append(ШагСобытияFUMA(операция: операция, аргументы: аргументы))
        }
        return программа
    }

    @MainActor static func выполнить(_ вход: JSONObject, сеанс: СеансFUMA) async -> (текст: String, ошибка: Bool) {
        guard let имя = вход["command"] as? String, let элемент = вход["control"] as? String
        else { return ("неверные-аргументы", true) }
        if let команда = СеансFUMA.КомандаКадра(rawValue: имя) {
            if вход.count == 2 { return await сеанс.версияКадра(команда, элемент: элемент) }
            guard вход.count == 3, let строка = вход["version"] as? String, let версия = UUID(uuidString: строка)
            else { return ("неверные-аргументы", true) }
            return await сеанс.версияКадра(команда, элемент: элемент, версия: версия)
        }
        guard let команда = СеансFUMA.КомандаДействия(rawValue: имя) else { return ("неверные-аргументы", true) }
        if команда == .restore {
            guard вход.count == 3, let строка = вход["version"] as? String, let версия = UUID(uuidString: строка)
            else { return ("неверные-аргументы", true) }
            return сеанс.действие(команда, элемент: элемент, версия: версия)
        }
        if команда == .bind {
            let строкаИсточника = вход["source"] == nil ? "control" : вход["source"] as? String
            guard let строкаИсточника, let источник = СеансFUMA.ИсточникДействия(rawValue: строкаИсточника),
                  вход.count == (вход["source"] == nil ? 3 : 4),
                  let программа = прочитатьШаги(вход["program"], предел: 16)
            else { return ("неверные-аргументы", true) }
            return сеанс.действие(команда, элемент: элемент, источник: источник, программа: программа)
        }
        guard вход.count == 2 else { return ("неверные-аргументы", true) }
        return сеанс.действие(команда, элемент: элемент)
    }
}
#endif
