// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import System

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бc7579e894bf4fe4763115d42_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Foundation.URL.init(filePath:System.FilePath,directoryHint:URL.DirectoryHint)", "URL?", "{ URL(filePath: $0, directoryHint: $1) } as @Sendable (System.FilePath, URL.DirectoryHint) -> URL?", { URL(filePath: $0, directoryHint: $1) } as @Sendable (System.FilePath, URL.DirectoryHint) -> URL?, зависимости: ["System"])
    }
}
#endif
