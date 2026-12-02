// @generated FUMA | Правьте fuma/packages/привязки-tdlib/определение.json.
#if FUMA_TDLIB
import CTDJson
import Foundation

extension КаталогAPI {
    mutating func подключитьTD() {
        добавить("TDLib.getTextEntities(String)", "String", #"""
{ (текст: String) throws -> String in
    let запрос: [String: Any] = ["@type": "getTextEntities", "text": текст]
    let данные = try JSONSerialization.data(withJSONObject: запрос, options: [.sortedKeys])
    let строка = String(decoding: данные, as: UTF8.self)
    return try строка.withCString { вход in
        guard let выход = td_execute(вход), let копия = String(validatingCString: выход) else {
            throw NSError(domain: "FUMA.TDLib", code: 1)
        }
        return копия
    }
} as @Sendable (String) throws -> String
"""#, { (текст: String) throws -> String in
    let запрос: [String: Any] = ["@type": "getTextEntities", "text": текст]
    let данные = try JSONSerialization.data(withJSONObject: запрос, options: [.sortedKeys])
    let строка = String(decoding: данные, as: UTF8.self)
    return try строка.withCString { вход in
        guard let выход = td_execute(вход), let копия = String(validatingCString: выход) else {
            throw NSError(domain: "FUMA.TDLib", code: 1)
        }
        return копия
    }
} as @Sendable (String) throws -> String, импорт: "CTDJson")
        добавить("TDLib.parseHTML(String)", "String", #"""
{ (текст: String) throws -> String in
    let запрос: [String: Any] = ["@type": "parseTextEntities", "text": текст, "parse_mode": ["@type": "textParseModeHTML"]]
    let данные = try JSONSerialization.data(withJSONObject: запрос, options: [.sortedKeys])
    let строка = String(decoding: данные, as: UTF8.self)
    return try строка.withCString { вход in
        guard let выход = td_execute(вход), let копия = String(validatingCString: выход) else {
            throw NSError(domain: "FUMA.TDLib", code: 1)
        }
        return копия
    }
} as @Sendable (String) throws -> String
"""#, { (текст: String) throws -> String in
    let запрос: [String: Any] = ["@type": "parseTextEntities", "text": текст, "parse_mode": ["@type": "textParseModeHTML"]]
    let данные = try JSONSerialization.data(withJSONObject: запрос, options: [.sortedKeys])
    let строка = String(decoding: данные, as: UTF8.self)
    return try строка.withCString { вход in
        guard let выход = td_execute(вход), let копия = String(validatingCString: выход) else {
            throw NSError(domain: "FUMA.TDLib", code: 1)
        }
        return копия
    }
} as @Sendable (String) throws -> String, импорт: "CTDJson")
    }
}
#endif
