// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import SwiftUI
import UniformTypeIdentifiers

extension КаталогAPI {
    mutating func б1f6f5a99889adc48384270da() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SwiftUI.DocumentReadConfiguration.contentType(DocumentReadConfiguration)", "UniformTypeIdentifiers.UTType", "{ $0.contentType } as @MainActor @Sendable (DocumentReadConfiguration) -> UniformTypeIdentifiers.UTType", { $0.contentType } as @MainActor @Sendable (DocumentReadConfiguration) -> UniformTypeIdentifiers.UTType, зависимости: ["UniformTypeIdentifiers"], главныйАктор: true)
        добавить("SwiftUI.DocumentWriteConfiguration.contentType(DocumentWriteConfiguration)", "UniformTypeIdentifiers.UTType", "{ $0.contentType } as @MainActor @Sendable (DocumentWriteConfiguration) -> UniformTypeIdentifiers.UTType", { $0.contentType } as @MainActor @Sendable (DocumentWriteConfiguration) -> UniformTypeIdentifiers.UTType, зависимости: ["UniformTypeIdentifiers"], главныйАктор: true)
        добавить("SwiftUI.DropInfo.hasItemsConforming(DropInfo,[UniformTypeIdentifiers.UTType])", "Bool", "{ $0.hasItemsConforming(to: $1) } as @MainActor @Sendable (DropInfo, [UniformTypeIdentifiers.UTType]) -> Bool", { $0.hasItemsConforming(to: $1) } as @MainActor @Sendable (DropInfo, [UniformTypeIdentifiers.UTType]) -> Bool, зависимости: ["UniformTypeIdentifiers"], главныйАктор: true)
        добавить("SwiftUI.DropInfo.itemProviders(DropInfo,[UniformTypeIdentifiers.UTType])", "[Foundation.NSItemProvider]", "{ $0.itemProviders(for: $1) } as @MainActor @Sendable (DropInfo, [UniformTypeIdentifiers.UTType]) -> [Foundation.NSItemProvider]", { $0.itemProviders(for: $1) } as @MainActor @Sendable (DropInfo, [UniformTypeIdentifiers.UTType]) -> [Foundation.NSItemProvider], зависимости: ["UniformTypeIdentifiers"], главныйАктор: true)
    }
}
