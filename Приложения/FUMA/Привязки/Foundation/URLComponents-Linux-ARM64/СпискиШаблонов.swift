// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation

extension КаталогAPI {
    mutating func `подключитьСпискиШаблоновURL`() {
        часть0()
    }

    private mutating func часть0() {
        добавить("FoundationEssentials.URL.Template.Value.associativeList([[String]])", "URL.Template.Value", "{ guard $0.allSatisfy({ $0.count == 2 }) else { throw POSIXError(.EINVAL) }; let pairs = $0.map { (key: $0[0], value: $0[1]) }; guard Set(pairs.map { $0.key }).count == pairs.count else { throw POSIXError(.EEXIST) }; return URL.Template.Value.associativeList(pairs) } as @Sendable ([[String]]) throws -> URL.Template.Value", { guard $0.allSatisfy({ $0.count == 2 }) else { throw POSIXError(.EINVAL) }; let pairs = $0.map { (key: $0[0], value: $0[1]) }; guard Set(pairs.map { $0.key }).count == pairs.count else { throw POSIXError(.EEXIST) }; return URL.Template.Value.associativeList(pairs) } as @Sendable ([[String]]) throws -> URL.Template.Value)
        добавить("FoundationEssentials.URL.Template.Value.list([String])", "URL.Template.Value", "{ URL.Template.Value.list($0) } as @Sendable ([String]) -> URL.Template.Value", { URL.Template.Value.list($0) } as @Sendable ([String]) -> URL.Template.Value)
    }
}
