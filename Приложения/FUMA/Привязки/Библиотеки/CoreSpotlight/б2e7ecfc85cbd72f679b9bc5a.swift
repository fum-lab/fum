// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreSpotlight
import Foundation
import UniformTypeIdentifiers

extension КаталогAPI {
    mutating func б2e7ecfc85cbd72f679b9bc5a() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreSpotlight.CSSearchableItemAttributeSet.sharedItemContentType(CSSearchableItemAttributeSet)", "UniformTypeIdentifiers.UTType?", "{ $0.sharedItemContentType } as @MainActor @Sendable (CSSearchableItemAttributeSet) -> UniformTypeIdentifiers.UTType?", { $0.sharedItemContentType } as @MainActor @Sendable (CSSearchableItemAttributeSet) -> UniformTypeIdentifiers.UTType?, зависимости: ["UniformTypeIdentifiers"], главныйАктор: true)
        добавитьИзменение("CoreSpotlight.CSSearchableItemAttributeSet.sharedItemContentType(CSSearchableItemAttributeSet,UniformTypeIdentifiers.UTType?) set", "Void", "{ $0.sharedItemContentType = $1 } as @MainActor @Sendable (inout CSSearchableItemAttributeSet, UniformTypeIdentifiers.UTType?) -> Void", { $0.sharedItemContentType = $1 } as @MainActor @Sendable (inout CSSearchableItemAttributeSet, UniformTypeIdentifiers.UTType?) -> Void, зависимости: ["UniformTypeIdentifiers"], главныйАктор: true)
    }
}
