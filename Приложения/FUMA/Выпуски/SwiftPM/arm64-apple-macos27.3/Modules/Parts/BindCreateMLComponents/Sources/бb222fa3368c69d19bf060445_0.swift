// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CreateMLComponents
import Foundation
import UniformTypeIdentifiers

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бb222fa3368c69d19bf060445_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CreateMLComponents.AnnotatedFiles.init(labeledBySubdirectoryNamesAt:Foundation.URL,type:UniformTypeIdentifiers.UTType,continueOnFailure:Bool) throws", "AnnotatedFiles", "{ try AnnotatedFiles(labeledBySubdirectoryNamesAt: $0, type: $1, continueOnFailure: $2) } as @Sendable (Foundation.URL, UniformTypeIdentifiers.UTType, Bool) throws -> AnnotatedFiles", { try AnnotatedFiles(labeledBySubdirectoryNamesAt: $0, type: $1, continueOnFailure: $2) } as @Sendable (Foundation.URL, UniformTypeIdentifiers.UTType, Bool) throws -> AnnotatedFiles, зависимости: ["UniformTypeIdentifiers"])
    }
}
#endif
