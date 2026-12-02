// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CreateMLComponents
import Foundation
import UniformTypeIdentifiers

extension КаталогAPI {
    mutating func бb222fa3368c69d19bf060445() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CreateMLComponents.AnnotatedFiles.init(labeledBySubdirectoryNamesAt:Foundation.URL,type:UniformTypeIdentifiers.UTType,continueOnFailure:Bool) throws", "AnnotatedFiles", "{ try AnnotatedFiles(labeledBySubdirectoryNamesAt: $0, type: $1, continueOnFailure: $2) } as @Sendable (Foundation.URL, UniformTypeIdentifiers.UTType, Bool) throws -> AnnotatedFiles", { try AnnotatedFiles(labeledBySubdirectoryNamesAt: $0, type: $1, continueOnFailure: $2) } as @Sendable (Foundation.URL, UniformTypeIdentifiers.UTType, Bool) throws -> AnnotatedFiles, зависимости: ["UniformTypeIdentifiers"])
    }
}
