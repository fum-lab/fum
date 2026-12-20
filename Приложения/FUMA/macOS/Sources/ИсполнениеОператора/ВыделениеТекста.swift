// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
#if canImport(AppKit)
import AppKit
#endif
extension ДиапазонТекстаAPI {
    func nsRange(in text: String) throws -> NSRange {
        NSRange(try indices(in: text), in: text)
    }

    init(_ text: String, utf16 range: NSRange) throws {
        let size = text.utf16.count
        guard range.location != NSNotFound, range.location >= 0, range.location <= size,
              range.length >= 0, range.length <= size - range.location else { throw POSIXError(.ERANGE) }
        let end = range.location + range.length
        var offset = 0, position = 0
        var start: Int?
        var index = text.startIndex
        while true {
            if offset == range.location { start = position }
            if offset == end, let start {
                try self.init(text, start, position)
                return
            }
            guard offset < end, index != text.endIndex else { throw POSIXError(.EINVAL) }
            let next = text.index(after: index)
            offset += text[index..<next].utf16.count
            index = next
            position += 1
        }
    }
}
extension КаталогAPI {
    mutating func подключитьВыделение() {
        добавить("FUMA.Text.nsRange(String,TextRange)", "NSRange", "{ try $1.nsRange(in: $0) } as @MainActor @Sendable (String, ДиапазонТекстаAPI) throws -> NSRange", { try $1.nsRange(in: $0) } as @MainActor @Sendable (String, ДиапазонТекстаAPI) throws -> NSRange, импорт: "Foundation", главныйАктор: true)
        добавить("FUMA.Text.fromNSRange(String,NSRange)", "ДиапазонТекстаAPI", "{ try ДиапазонТекстаAPI($0, utf16: $1) } as @MainActor @Sendable (String, NSRange) throws -> ДиапазонТекстаAPI", { try ДиапазонТекстаAPI($0, utf16: $1) } as @MainActor @Sendable (String, NSRange) throws -> ДиапазонТекстаAPI, импорт: "Foundation", главныйАктор: true)
        добавить("FUMA.Text.fromUTF16(String,Int,Int)", "ДиапазонТекстаAPI", "{ try ДиапазонТекстаAPI($0, utf16: NSRange(location: $1, length: $2)) } as @MainActor @Sendable (String, Int, Int) throws -> ДиапазонТекстаAPI", { try ДиапазонТекстаAPI($0, utf16: NSRange(location: $1, length: $2)) } as @MainActor @Sendable (String, Int, Int) throws -> ДиапазонТекстаAPI, импорт: "Foundation", главныйАктор: true)
        добавить("FUMA.Text.utf16Location(NSRange)", "Int", "{ $0.location } as @MainActor @Sendable (NSRange) throws -> Int", { $0.location } as @MainActor @Sendable (NSRange) throws -> Int, импорт: "Foundation", главныйАктор: true)
        добавить("FUMA.Text.utf16Length(NSRange)", "Int", "{ $0.length } as @MainActor @Sendable (NSRange) throws -> Int", { $0.length } as @MainActor @Sendable (NSRange) throws -> Int, импорт: "Foundation", главныйАктор: true)
        #if canImport(AppKit)
        добавить("AppKit.NSTextView.string(NSTextView)", "String", "{ $0.string } as @MainActor @Sendable (NSTextView) throws -> String", { $0.string } as @MainActor @Sendable (NSTextView) throws -> String, импорт: "AppKit", главныйАктор: true)
        добавить("AppKit.NSTextView.string(NSTextView,String) set", "Void", "{ $0.string = $1 } as @MainActor @Sendable (NSTextView, String) throws -> Void", { $0.string = $1 } as @MainActor @Sendable (NSTextView, String) throws -> Void, импорт: "AppKit", главныйАктор: true)
        добавить("AppKit.NSTextView.selectedRange(NSTextView)", "NSRange", "{ $0.selectedRange() } as @MainActor @Sendable (NSTextView) throws -> NSRange", { $0.selectedRange() } as @MainActor @Sendable (NSTextView) throws -> NSRange, импорт: "AppKit", главныйАктор: true)
        добавить("AppKit.NSTextView.setSelectedRange(NSTextView,NSRange)", "Void", "{ _ = try ДиапазонТекстаAPI($0.string, utf16: $1); $0.setSelectedRange($1) } as @MainActor @Sendable (NSTextView, NSRange) throws -> Void", { _ = try ДиапазонТекстаAPI($0.string, utf16: $1); $0.setSelectedRange($1) } as @MainActor @Sendable (NSTextView, NSRange) throws -> Void, импорт: "AppKit", главныйАктор: true)
        добавить("FUMA.Text.select(NSTextView,TextRange)", "Void", "{ let bounds = try $1.nsRange(in: $0.string); $0.setSelectedRange(bounds) } as @MainActor @Sendable (NSTextView, ДиапазонТекстаAPI) throws -> Void", { let bounds = try $1.nsRange(in: $0.string); $0.setSelectedRange(bounds) } as @MainActor @Sendable (NSTextView, ДиапазонТекстаAPI) throws -> Void, импорт: "AppKit", главныйАктор: true)
        добавить("FUMA.Text.selection(NSTextView)", "ДиапазонТекстаAPI", "{ try ДиапазонТекстаAPI($0.string, utf16: $0.selectedRange()) } as @MainActor @Sendable (NSTextView) throws -> ДиапазонТекстаAPI", { try ДиапазонТекстаAPI($0.string, utf16: $0.selectedRange()) } as @MainActor @Sendable (NSTextView) throws -> ДиапазонТекстаAPI, импорт: "AppKit", главныйАктор: true)
        #if FUMA_MACOS || FUMA_EDITS
        добавить("FUMA.Editor.replaceSelection(NSTextView,String)", "ПравкаПредставленияAPI", "{ view, arg in guard view.selectedRanges.count == 1 else { throw POSIXError(.EINVAL) }; return try ПравкаПредставленияAPI.заменить(view, view.string, view.selectedRange(), arg) { view.string = $0; view.setSelectedRange($1) } } as @MainActor @Sendable (NSTextView, String) throws -> ПравкаПредставленияAPI", { view, arg in guard view.selectedRanges.count == 1 else { throw POSIXError(.EINVAL) }; return try ПравкаПредставленияAPI.заменить(view, view.string, view.selectedRange(), arg) { view.string = $0; view.setSelectedRange($1) } } as @MainActor @Sendable (NSTextView, String) throws -> ПравкаПредставленияAPI, импорт: "AppKit", главныйАктор: true)
        добавить("FUMA.Editor.undo(NSTextView,ViewEdit)", "Void", "{ view, arg in guard view.selectedRanges.count == 1 else { throw POSIXError(.EINVAL) }; try arg.применить(view, view.string, отмена: true) { view.string = $0; view.setSelectedRange($1) } } as @MainActor @Sendable (NSTextView, ПравкаПредставленияAPI) throws -> Void", { view, arg in guard view.selectedRanges.count == 1 else { throw POSIXError(.EINVAL) }; try arg.применить(view, view.string, отмена: true) { view.string = $0; view.setSelectedRange($1) } } as @MainActor @Sendable (NSTextView, ПравкаПредставленияAPI) throws -> Void, импорт: "AppKit", главныйАктор: true)
        добавить("FUMA.Editor.redo(NSTextView,ViewEdit)", "Void", "{ view, arg in guard view.selectedRanges.count == 1 else { throw POSIXError(.EINVAL) }; try arg.применить(view, view.string, отмена: false) { view.string = $0; view.setSelectedRange($1) } } as @MainActor @Sendable (NSTextView, ПравкаПредставленияAPI) throws -> Void", { view, arg in guard view.selectedRanges.count == 1 else { throw POSIXError(.EINVAL) }; try arg.применить(view, view.string, отмена: false) { view.string = $0; view.setSelectedRange($1) } } as @MainActor @Sendable (NSTextView, ПравкаПредставленияAPI) throws -> Void, импорт: "AppKit", главныйАктор: true)
        #endif
        #endif
    }
}
let ключиВыделенияAPI: Set<String> = ["FUMA.Text.nsRange(String,TextRange)", "FUMA.Text.fromNSRange(String,NSRange)", "FUMA.Text.fromUTF16(String,Int,Int)", "FUMA.Text.utf16Location(NSRange)", "FUMA.Text.utf16Length(NSRange)", "AppKit.NSTextView.string(NSTextView)", "AppKit.NSTextView.string(NSTextView,String) set", "AppKit.NSTextView.selectedRange(NSTextView)", "AppKit.NSTextView.setSelectedRange(NSTextView,NSRange)", "FUMA.Text.select(NSTextView,TextRange)", "FUMA.Text.selection(NSTextView)", "FUMA.Editor.replaceSelection(NSTextView,String)", "FUMA.Editor.undo(NSTextView,ViewEdit)", "FUMA.Editor.redo(NSTextView,ViewEdit)"]
#if FUMA_MACOS || FUMA_EDITS
@MainActor struct ПравкаПредставленияAPI {
    private weak var владелец: AnyObject?
    private let изменение: ПравкаAPI<String, [UInt8]>
    private let выделение: NSRange
    private let курсор: NSRange

    static func заменить(_ view: AnyObject, _ text: String, _ range: NSRange, _ replacement: String,
                         запись: (String, NSRange) -> Void) throws -> Self {
        guard replacement.utf8.count <= 65536 else { throw POSIXError(.E2BIG) }
        let before = try элементыПравки(text)
        let bounds = try ДиапазонТекстаAPI(text, utf16: range).indices(in: text)
        var next = text
        next.replaceSubrange(bounds, with: replacement)
        let change = try ПравкаAPI<String, [UInt8]>(before, элементыПравки(next))
        // Вставка или удаление может объединить соседние графемы.
        let target = range.location + replacement.utf16.count
        var offset = 0
        for character in next {
            if offset >= target { break }
            offset += String(character).utf16.count
        }
        let caret = NSRange(location: offset, length: 0)
        let edit = Self(владелец: view, изменение: change, выделение: range, курсор: caret)
        запись(next, caret)
        return edit
    }

    func применить(_ view: AnyObject, _ text: String, отмена: Bool,
                   запись: (String, NSRange) -> Void) throws {
        guard владелец === view else { throw POSIXError(.EINVAL) }
        let change = отмена ? try изменение.обратная() : изменение
        let result = try change.применить(элементыПравки(text))
        запись(String(decoding: result.flatMap { $0 }, as: UTF8.self), отмена ? выделение : курсор)
    }
}
let текстРедактораAPI = "@MainActor struct ПравкаПредставленияAPI {\n    private weak var владелец: AnyObject?\n    private let изменение: ПравкаAPI<String, [UInt8]>\n    private let выделение: NSRange\n    private let курсор: NSRange\n\n    static func заменить(_ view: AnyObject, _ text: String, _ range: NSRange, _ replacement: String,\n                         запись: (String, NSRange) -> Void) throws -> Self {\n        guard replacement.utf8.count <= 65536 else { throw POSIXError(.E2BIG) }\n        let before = try элементыПравки(text)\n        let bounds = try ДиапазонТекстаAPI(text, utf16: range).indices(in: text)\n        var next = text\n        next.replaceSubrange(bounds, with: replacement)\n        let change = try ПравкаAPI<String, [UInt8]>(before, элементыПравки(next))\n        // Вставка или удаление может объединить соседние графемы.\n        let target = range.location + replacement.utf16.count\n        var offset = 0\n        for character in next {\n            if offset >= target { break }\n            offset += String(character).utf16.count\n        }\n        let caret = NSRange(location: offset, length: 0)\n        let edit = Self(владелец: view, изменение: change, выделение: range, курсор: caret)\n        запись(next, caret)\n        return edit\n    }\n\n    func применить(_ view: AnyObject, _ text: String, отмена: Bool,\n                   запись: (String, NSRange) -> Void) throws {\n        guard владелец === view else { throw POSIXError(.EINVAL) }\n        let change = отмена ? try изменение.обратная() : изменение\n        let result = try change.применить(элементыПравки(text))\n        запись(String(decoding: result.flatMap { $0 }, as: UTF8.self), отмена ? выделение : курсор)\n    }\n}"
#endif
let текстВыделенияAPI = "extension ДиапазонТекстаAPI {\n    func nsRange(in text: String) throws -> NSRange {\n        NSRange(try indices(in: text), in: text)\n    }\n\n    init(_ text: String, utf16 range: NSRange) throws {\n        let size = text.utf16.count\n        guard range.location != NSNotFound, range.location >= 0, range.location <= size,\n              range.length >= 0, range.length <= size - range.location else { throw POSIXError(.ERANGE) }\n        let end = range.location + range.length\n        var offset = 0, position = 0\n        var start: Int?\n        var index = text.startIndex\n        while true {\n            if offset == range.location { start = position }\n            if offset == end, let start {\n                try self.init(text, start, position)\n                return\n            }\n            guard offset < end, index != text.endIndex else { throw POSIXError(.EINVAL) }\n            let next = text.index(after: index)\n            offset += text[index..<next].utf16.count\n            index = next\n            position += 1\n        }\n    }\n}"
