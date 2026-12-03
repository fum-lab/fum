// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import SwiftUI
import UniformTypeIdentifiers

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бf598c6572588836062a20ffe_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SwiftUI.NewDocumentAction.callAsFunction(NewDocumentAction,UniformTypeIdentifiers.UTType)", "Void", "{ $0.callAsFunction(contentType: $1) } as @MainActor @Sendable (NewDocumentAction, UniformTypeIdentifiers.UTType) -> Void", { $0.callAsFunction(contentType: $1) } as @MainActor @Sendable (NewDocumentAction, UniformTypeIdentifiers.UTType) -> Void, зависимости: ["UniformTypeIdentifiers"], главныйАктор: true)
    }
}
#endif
