// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Foundation
import SharedWithYouCore

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыSharedWithYouCore() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("SharedWithYouCore.SWCollaborationIdentifier.rawValue(SWCollaborationIdentifier)", "String", "{ $0.rawValue } as @Sendable (SWCollaborationIdentifier) -> String", { $0.rawValue } as @Sendable (SWCollaborationIdentifier) -> String)
        добавить("SharedWithYouCore.SWLocalCollaborationIdentifier.rawValue(SWLocalCollaborationIdentifier)", "String", "{ $0.rawValue } as @Sendable (SWLocalCollaborationIdentifier) -> String", { $0.rawValue } as @Sendable (SWLocalCollaborationIdentifier) -> String)
    }
}
#endif
