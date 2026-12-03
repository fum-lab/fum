// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьСловариFoundation() {
        добавить("FUMA.Dictionary.fromArrays([URL.Template.VariableName],[URL.Template.Value]) throws", "[URL.Template.VariableName : URL.Template.Value]", "{ keys, values in guard keys.count == values.count else { throw NSError(domain: \"FUMA.Dictionary\", code: 1) }; var result = [URL.Template.VariableName : URL.Template.Value](); for (key, value) in zip(keys, values) { guard result.updateValue(value, forKey: key) == nil else { throw NSError(domain: \"FUMA.Dictionary\", code: 2) } }; return result } as @Sendable ([URL.Template.VariableName], [URL.Template.Value]) throws -> [URL.Template.VariableName : URL.Template.Value]", { keys, values in guard keys.count == values.count else { throw NSError(domain: "FUMA.Dictionary", code: 1) }; var result = [URL.Template.VariableName : URL.Template.Value](); for (key, value) in zip(keys, values) { guard result.updateValue(value, forKey: key) == nil else { throw NSError(domain: "FUMA.Dictionary", code: 2) } }; return result } as @Sendable ([URL.Template.VariableName], [URL.Template.Value]) throws -> [URL.Template.VariableName : URL.Template.Value], импорт: "Foundation")
    }
}
