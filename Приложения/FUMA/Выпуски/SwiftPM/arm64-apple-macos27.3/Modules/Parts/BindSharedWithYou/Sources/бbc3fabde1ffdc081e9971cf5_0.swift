// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import SharedWithYou
import SharedWithYouCore

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бbc3fabde1ffdc081e9971cf5_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SharedWithYou.SWCollaborationMetadata.suggestedFilename(SharedWithYouCore.SWCollaborationMetadata)", "String?", "{ $0.suggestedFilename } as @Sendable (SharedWithYouCore.SWCollaborationMetadata) -> String?", { $0.suggestedFilename } as @Sendable (SharedWithYouCore.SWCollaborationMetadata) -> String?, зависимости: ["SharedWithYouCore"])
    }
}
#endif
