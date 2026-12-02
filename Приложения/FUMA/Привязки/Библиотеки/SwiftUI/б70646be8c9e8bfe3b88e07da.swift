// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import SwiftUI
import UniformTypeIdentifiers

extension КаталогAPI {
    mutating func б70646be8c9e8bfe3b88e07da() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SwiftUI.FileDocumentReadConfiguration.contentType(FileDocumentReadConfiguration)", "UniformTypeIdentifiers.UTType", "{ $0.contentType } as @MainActor @Sendable (FileDocumentReadConfiguration) -> UniformTypeIdentifiers.UTType", { $0.contentType } as @MainActor @Sendable (FileDocumentReadConfiguration) -> UniformTypeIdentifiers.UTType, зависимости: ["UniformTypeIdentifiers"], главныйАктор: true)
        добавить("SwiftUI.FileDocumentWriteConfiguration.contentType(FileDocumentWriteConfiguration)", "UniformTypeIdentifiers.UTType", "{ $0.contentType } as @MainActor @Sendable (FileDocumentWriteConfiguration) -> UniformTypeIdentifiers.UTType", { $0.contentType } as @MainActor @Sendable (FileDocumentWriteConfiguration) -> UniformTypeIdentifiers.UTType, зависимости: ["UniformTypeIdentifiers"], главныйАктор: true)
    }
}
