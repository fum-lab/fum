// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьМножестваFoundation() {
        добавить("FUMA.Set.fromArray([URLResourceKey])", "Set<URLResourceKey>", "{ Set($0) } as @Sendable ([URLResourceKey]) -> Set<URLResourceKey>", { Set($0) } as @Sendable ([URLResourceKey]) -> Set<URLResourceKey>, импорт: "Foundation")
    }
}
