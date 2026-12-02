// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import System

extension КаталогAPI {
    mutating func бc7579e894bf4fe4763115d42() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Foundation.URL.init(filePath:System.FilePath,directoryHint:URL.DirectoryHint)", "URL?", "{ URL(filePath: $0, directoryHint: $1) } as @Sendable (System.FilePath, URL.DirectoryHint) -> URL?", { URL(filePath: $0, directoryHint: $1) } as @Sendable (System.FilePath, URL.DirectoryHint) -> URL?, зависимости: ["System"])
    }
}
