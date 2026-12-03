// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import SharedWithYou
import UniformTypeIdentifiers

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бa5f73b2faefde627d93edb1b_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SharedWithYou.SWCollaborationHighlight.contentType(SWCollaborationHighlight)", "UniformTypeIdentifiers.UTType", "{ $0.contentType } as @MainActor @Sendable (SWCollaborationHighlight) -> UniformTypeIdentifiers.UTType", { $0.contentType } as @MainActor @Sendable (SWCollaborationHighlight) -> UniformTypeIdentifiers.UTType, зависимости: ["UniformTypeIdentifiers"], главныйАктор: true)
    }
}
#endif
