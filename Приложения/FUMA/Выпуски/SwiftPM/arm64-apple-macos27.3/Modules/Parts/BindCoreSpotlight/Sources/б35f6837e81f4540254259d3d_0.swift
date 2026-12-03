// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreSpotlight
import Foundation
import UniformTypeIdentifiers

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б35f6837e81f4540254259d3d_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreSpotlight.CSSearchableItemAttributeSet.init(contentType:UniformTypeIdentifiers.UTType)", "CSSearchableItemAttributeSet", "{ CSSearchableItemAttributeSet(contentType: $0) } as @MainActor @Sendable (UniformTypeIdentifiers.UTType) -> CSSearchableItemAttributeSet", { CSSearchableItemAttributeSet(contentType: $0) } as @MainActor @Sendable (UniformTypeIdentifiers.UTType) -> CSSearchableItemAttributeSet, зависимости: ["UniformTypeIdentifiers"], главныйАктор: true)
    }
}
#endif
