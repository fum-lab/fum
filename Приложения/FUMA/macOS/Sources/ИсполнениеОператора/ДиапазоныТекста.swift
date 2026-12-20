// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation

struct ДиапазонТекстаAPI: Sendable {
    let source: String
    let lower: Int
    let upper: Int

    init(_ text: String, _ lower: Int, _ upper: Int) throws {
        guard lower >= 0, lower <= upper, upper <= text.count else { throw POSIXError(.ERANGE) }
        self.source = text
        self.lower = lower
        self.upper = upper
    }

    func indices(in text: String) throws -> Range<String.Index> {
        guard text.utf8.elementsEqual(source.utf8) else { throw POSIXError(.EINVAL) }
        let start = text.index(text.startIndex, offsetBy: lower)
        return start..<text.index(start, offsetBy: upper - lower)
    }

    static func leap(_ text: String, _ needle: String, _ anchor: Int, _ forward: Bool) throws -> Self {
        let n = text.count, width = needle.count
        guard width > 0 else { throw POSIXError(.EINVAL) }
        guard anchor >= -1, anchor <= n else { throw POSIXError(.ERANGE) }
        let last = n - width
        guard last >= 0, forward ? anchor < last : anchor > 0 else { throw POSIXError(.ENOENT) }
        var i = forward ? anchor + 1 : min(anchor - 1, last)
        var pos = text.index(text.startIndex, offsetBy: i)
        while true {
            if text[pos...].starts(with: needle) { return try Self(text, i, i + width) }
            if forward ? i == last : i == 0 { throw POSIXError(.ENOENT) }
            pos = forward ? text.index(after: pos) : text.index(before: pos)
            i += forward ? 1 : -1
        }
    }
}

extension КаталогAPI {
    mutating func подключитьДиапазоныТекста() {
        добавить("FUMA.Text.value(String)", "String", "{ $0 } as @MainActor @Sendable (String) throws -> String", { $0 } as @MainActor @Sendable (String) throws -> String, импорт: "Swift", главныйАктор: true)
        добавить("FUMA.Text.utf16Count(String)", "Int", "{ $0.utf16.count } as @MainActor @Sendable (String) throws -> Int", { $0.utf16.count } as @MainActor @Sendable (String) throws -> Int, импорт: "Swift", главныйАктор: true)
        добавить("FUMA.Text.string(Substring)", "String", "{ String($0) } as @MainActor @Sendable (Substring) throws -> String", { String($0) } as @MainActor @Sendable (Substring) throws -> String, импорт: "Swift", главныйАктор: true)
        добавить("FUMA.Text.range(String,Int,Int)", "ДиапазонТекстаAPI", "{ try ДиапазонТекстаAPI($0, $1, $2) } as @MainActor @Sendable (String, Int, Int) throws -> ДиапазонТекстаAPI", { try ДиапазонТекстаAPI($0, $1, $2) } as @MainActor @Sendable (String, Int, Int) throws -> ДиапазонТекстаAPI, импорт: "Swift", главныйАктор: true)
        добавить("FUMA.Text.lower(TextRange)", "Int", "{ $0.lower } as @MainActor @Sendable (ДиапазонТекстаAPI) throws -> Int", { $0.lower } as @MainActor @Sendable (ДиапазонТекстаAPI) throws -> Int, импорт: "Swift", главныйАктор: true)
        добавить("FUMA.Text.upper(TextRange)", "Int", "{ $0.upper } as @MainActor @Sendable (ДиапазонТекстаAPI) throws -> Int", { $0.upper } as @MainActor @Sendable (ДиапазонТекстаAPI) throws -> Int, импорт: "Swift", главныйАктор: true)
        добавить("FUMA.Text.leap(String,String,Int,Bool)", "ДиапазонТекстаAPI", "{ try ДиапазонТекстаAPI.leap($0, $1, $2, $3) } as @MainActor @Sendable (String, String, Int, Bool) throws -> ДиапазонТекстаAPI", { try ДиапазонТекстаAPI.leap($0, $1, $2, $3) } as @MainActor @Sendable (String, String, Int, Bool) throws -> ДиапазонТекстаAPI, импорт: "Swift", главныйАктор: true)
        добавить("Swift.String.subscript(String,Range<String.Index>)", "Substring", "{ let bounds = try $1.indices(in: $0); return $0[bounds] } as @MainActor @Sendable (String, ДиапазонТекстаAPI) throws -> Substring", { let bounds = try $1.indices(in: $0); return $0[bounds] } as @MainActor @Sendable (String, ДиапазонТекстаAPI) throws -> Substring, импорт: "Swift", главныйАктор: true)
        добавитьИзменение("Swift.String.removeSubrange(String,Range<String.Index>) mutating", "Void", "{ let bounds = try $1.indices(in: $0); return $0.removeSubrange(bounds) } as @MainActor @Sendable (inout String, ДиапазонТекстаAPI) throws -> Void", { let bounds = try $1.indices(in: $0); return $0.removeSubrange(bounds) } as @MainActor @Sendable (inout String, ДиапазонТекстаAPI) throws -> Void, импорт: "Swift", главныйАктор: true)
        добавитьИзменение("Swift.String.replaceSubrange(String,Range<String.Index>,String) mutating", "Void", "{ let bounds = try $1.indices(in: $0); return $0.replaceSubrange(bounds, with: $2) } as @MainActor @Sendable (inout String, ДиапазонТекстаAPI, String) throws -> Void", { let bounds = try $1.indices(in: $0); return $0.replaceSubrange(bounds, with: $2) } as @MainActor @Sendable (inout String, ДиапазонТекстаAPI, String) throws -> Void, импорт: "Swift", главныйАктор: true)
    }
}
let ключиДиапазонаТекстаAPI: Set<String> = ["FUMA.Text.value(String)", "FUMA.Text.utf16Count(String)", "FUMA.Text.string(Substring)", "FUMA.Text.range(String,Int,Int)", "FUMA.Text.lower(TextRange)", "FUMA.Text.upper(TextRange)", "FUMA.Text.leap(String,String,Int,Bool)", "Swift.String.subscript(String,Range<String.Index>)", "Swift.String.removeSubrange(String,Range<String.Index>) mutating", "Swift.String.replaceSubrange(String,Range<String.Index>,String) mutating"]
let текстДиапазонаТекстаAPI = "struct ДиапазонТекстаAPI: Sendable {\n    let source: String\n    let lower: Int\n    let upper: Int\n\n    init(_ text: String, _ lower: Int, _ upper: Int) throws {\n        guard lower >= 0, lower <= upper, upper <= text.count else { throw POSIXError(.ERANGE) }\n        self.source = text\n        self.lower = lower\n        self.upper = upper\n    }\n\n    func indices(in text: String) throws -> Range<String.Index> {\n        guard text.utf8.elementsEqual(source.utf8) else { throw POSIXError(.EINVAL) }\n        let start = text.index(text.startIndex, offsetBy: lower)\n        return start..<text.index(start, offsetBy: upper - lower)\n    }\n\n    static func leap(_ text: String, _ needle: String, _ anchor: Int, _ forward: Bool) throws -> Self {\n        let n = text.count, width = needle.count\n        guard width > 0 else { throw POSIXError(.EINVAL) }\n        guard anchor >= -1, anchor <= n else { throw POSIXError(.ERANGE) }\n        let last = n - width\n        guard last >= 0, forward ? anchor < last : anchor > 0 else { throw POSIXError(.ENOENT) }\n        var i = forward ? anchor + 1 : min(anchor - 1, last)\n        var pos = text.index(text.startIndex, offsetBy: i)\n        while true {\n            if text[pos...].starts(with: needle) { return try Self(text, i, i + width) }\n            if forward ? i == last : i == 0 { throw POSIXError(.ENOENT) }\n            pos = forward ? text.index(after: pos) : text.index(before: pos)\n            i += forward ? 1 : -1\n        }\n    }\n}"
