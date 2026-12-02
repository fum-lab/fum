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
        #if canImport(AppKit)
        добавить("AppKit.NSTextView.string(NSTextView)", "String", "{ $0.string } as @MainActor @Sendable (NSTextView) throws -> String", { $0.string } as @MainActor @Sendable (NSTextView) throws -> String, импорт: "AppKit", главныйАктор: true)
        добавить("AppKit.NSTextView.string(NSTextView,String) set", "Void", "{ $0.string = $1 } as @MainActor @Sendable (NSTextView, String) throws -> Void", { $0.string = $1 } as @MainActor @Sendable (NSTextView, String) throws -> Void, импорт: "AppKit", главныйАктор: true)
        добавить("AppKit.NSTextView.selectedRange(NSTextView)", "NSRange", "{ $0.selectedRange() } as @MainActor @Sendable (NSTextView) throws -> NSRange", { $0.selectedRange() } as @MainActor @Sendable (NSTextView) throws -> NSRange, импорт: "AppKit", главныйАктор: true)
        добавить("AppKit.NSTextView.setSelectedRange(NSTextView,NSRange)", "Void", "{ _ = try ДиапазонТекстаAPI($0.string, utf16: $1); $0.setSelectedRange($1) } as @MainActor @Sendable (NSTextView, NSRange) throws -> Void", { _ = try ДиапазонТекстаAPI($0.string, utf16: $1); $0.setSelectedRange($1) } as @MainActor @Sendable (NSTextView, NSRange) throws -> Void, импорт: "AppKit", главныйАктор: true)
        добавить("FUMA.Text.select(NSTextView,TextRange)", "Void", "{ let bounds = try $1.nsRange(in: $0.string); $0.setSelectedRange(bounds) } as @MainActor @Sendable (NSTextView, ДиапазонТекстаAPI) throws -> Void", { let bounds = try $1.nsRange(in: $0.string); $0.setSelectedRange(bounds) } as @MainActor @Sendable (NSTextView, ДиапазонТекстаAPI) throws -> Void, импорт: "AppKit", главныйАктор: true)
        добавить("FUMA.Text.selection(NSTextView)", "ДиапазонТекстаAPI", "{ try ДиапазонТекстаAPI($0.string, utf16: $0.selectedRange()) } as @MainActor @Sendable (NSTextView) throws -> ДиапазонТекстаAPI", { try ДиапазонТекстаAPI($0.string, utf16: $0.selectedRange()) } as @MainActor @Sendable (NSTextView) throws -> ДиапазонТекстаAPI, импорт: "AppKit", главныйАктор: true)
        #endif
    }
}
let ключиВыделенияAPI: Set<String> = ["FUMA.Text.nsRange(String,TextRange)", "FUMA.Text.fromNSRange(String,NSRange)", "AppKit.NSTextView.string(NSTextView)", "AppKit.NSTextView.string(NSTextView,String) set", "AppKit.NSTextView.selectedRange(NSTextView)", "AppKit.NSTextView.setSelectedRange(NSTextView,NSRange)", "FUMA.Text.select(NSTextView,TextRange)", "FUMA.Text.selection(NSTextView)"]
let текстВыделенияAPI = "extension ДиапазонТекстаAPI {\n    func nsRange(in text: String) throws -> NSRange {\n        NSRange(try indices(in: text), in: text)\n    }\n\n    init(_ text: String, utf16 range: NSRange) throws {\n        let size = text.utf16.count\n        guard range.location != NSNotFound, range.location >= 0, range.location <= size,\n              range.length >= 0, range.length <= size - range.location else { throw POSIXError(.ERANGE) }\n        let end = range.location + range.length\n        var offset = 0, position = 0\n        var start: Int?\n        var index = text.startIndex\n        while true {\n            if offset == range.location { start = position }\n            if offset == end, let start {\n                try self.init(text, start, position)\n                return\n            }\n            guard offset < end, index != text.endIndex else { throw POSIXError(.EINVAL) }\n            let next = text.index(after: index)\n            offset += text[index..<next].utf16.count\n            index = next\n            position += 1\n        }\n    }\n}"
