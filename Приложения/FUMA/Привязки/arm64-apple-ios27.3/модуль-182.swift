// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreSpotlight
import Foundation
import UniformTypeIdentifiers

extension КаталогAPI {
    mutating func модуль182() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreSpotlight.CSSearchableItemAttributeSet.init(contentType:UniformTypeIdentifiers.UTType)", "CSSearchableItemAttributeSet", "{ CSSearchableItemAttributeSet(contentType: $0) } as @MainActor @Sendable (UniformTypeIdentifiers.UTType) -> CSSearchableItemAttributeSet", { CSSearchableItemAttributeSet(contentType: $0) } as @MainActor @Sendable (UniformTypeIdentifiers.UTType) -> CSSearchableItemAttributeSet, зависимости: ["UniformTypeIdentifiers"], главныйАктор: true)
        добавить("CoreSpotlight.CSSearchableItemAttributeSet.sharedItemContentType(CSSearchableItemAttributeSet)", "UniformTypeIdentifiers.UTType?", "{ $0.sharedItemContentType } as @MainActor @Sendable (CSSearchableItemAttributeSet) -> UniformTypeIdentifiers.UTType?", { $0.sharedItemContentType } as @MainActor @Sendable (CSSearchableItemAttributeSet) -> UniformTypeIdentifiers.UTType?, зависимости: ["UniformTypeIdentifiers"], главныйАктор: true)
        добавитьИзменение("CoreSpotlight.CSSearchableItemAttributeSet.sharedItemContentType(CSSearchableItemAttributeSet,UniformTypeIdentifiers.UTType?) set", "Void", "{ $0.sharedItemContentType = $1 } as @MainActor @Sendable (inout CSSearchableItemAttributeSet, UniformTypeIdentifiers.UTType?) -> Void", { $0.sharedItemContentType = $1 } as @MainActor @Sendable (inout CSSearchableItemAttributeSet, UniformTypeIdentifiers.UTType?) -> Void, зависимости: ["UniformTypeIdentifiers"], главныйАктор: true)
    }
}
