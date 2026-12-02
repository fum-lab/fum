// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import UIKit
import UniformTypeIdentifiers

extension КаталогAPI {
    mutating func модуль689() {
        часть0()
    }

    private mutating func часть0() {
        добавить("UIKit.NSAdaptiveImageGlyph.contentType()", "UniformTypeIdentifiers.UTType", "{ NSAdaptiveImageGlyph.contentType } as @Sendable () -> UniformTypeIdentifiers.UTType", { NSAdaptiveImageGlyph.contentType } as @Sendable () -> UniformTypeIdentifiers.UTType, зависимости: ["UniformTypeIdentifiers"])
        добавить("UIKit.UIDocumentBrowserViewController.contentTypesForRecentDocuments(UIDocumentBrowserViewController)", "[UniformTypeIdentifiers.UTType]", "{ $0.contentTypesForRecentDocuments } as @MainActor @Sendable (UIDocumentBrowserViewController) -> [UniformTypeIdentifiers.UTType]", { $0.contentTypesForRecentDocuments } as @MainActor @Sendable (UIDocumentBrowserViewController) -> [UniformTypeIdentifiers.UTType], зависимости: ["UniformTypeIdentifiers"], главныйАктор: true)
        добавить("UIKit.UIDocumentBrowserViewController.init(forOpening:[UniformTypeIdentifiers.UTType]?)", "UIDocumentBrowserViewController", "{ UIDocumentBrowserViewController(forOpening: $0) } as @MainActor @Sendable ([UniformTypeIdentifiers.UTType]?) -> UIDocumentBrowserViewController", { UIDocumentBrowserViewController(forOpening: $0) } as @MainActor @Sendable ([UniformTypeIdentifiers.UTType]?) -> UIDocumentBrowserViewController, зависимости: ["UniformTypeIdentifiers"], главныйАктор: true)
        добавить("UIKit.UIDocumentPickerViewController.init(forOpeningContentTypes:[UniformTypeIdentifiers.UTType])", "UIDocumentPickerViewController", "{ UIDocumentPickerViewController(forOpeningContentTypes: $0) } as @MainActor @Sendable ([UniformTypeIdentifiers.UTType]) -> UIDocumentPickerViewController", { UIDocumentPickerViewController(forOpeningContentTypes: $0) } as @MainActor @Sendable ([UniformTypeIdentifiers.UTType]) -> UIDocumentPickerViewController, зависимости: ["UniformTypeIdentifiers"], главныйАктор: true)
        добавить("UIKit.UIDocumentPickerViewController.init(forOpeningContentTypes:[UniformTypeIdentifiers.UTType],asCopy:Bool)", "UIDocumentPickerViewController", "{ UIDocumentPickerViewController(forOpeningContentTypes: $0, asCopy: $1) } as @MainActor @Sendable ([UniformTypeIdentifiers.UTType], Bool) -> UIDocumentPickerViewController", { UIDocumentPickerViewController(forOpeningContentTypes: $0, asCopy: $1) } as @MainActor @Sendable ([UniformTypeIdentifiers.UTType], Bool) -> UIDocumentPickerViewController, зависимости: ["UniformTypeIdentifiers"], главныйАктор: true)
    }
}
