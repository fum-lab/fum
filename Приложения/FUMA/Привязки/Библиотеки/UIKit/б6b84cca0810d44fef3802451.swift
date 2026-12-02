// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import LinkPresentation
import UIKit

extension КаталогAPI {
    mutating func б6b84cca0810d44fef3802451() {
        часть0()
    }

    private mutating func часть0() {
        добавить("UIKit.UIDocumentProperties.init(metadata:LinkPresentation.LPLinkMetadata)", "UIDocumentProperties", "{ UIDocumentProperties(metadata: $0) } as @MainActor @Sendable (LinkPresentation.LPLinkMetadata) -> UIDocumentProperties", { UIDocumentProperties(metadata: $0) } as @MainActor @Sendable (LinkPresentation.LPLinkMetadata) -> UIDocumentProperties, зависимости: ["LinkPresentation"], главныйАктор: true)
        добавить("UIKit.UIDocumentProperties.metadata(UIDocumentProperties)", "LinkPresentation.LPLinkMetadata", "{ $0.metadata } as @MainActor @Sendable (UIDocumentProperties) -> LinkPresentation.LPLinkMetadata", { $0.metadata } as @MainActor @Sendable (UIDocumentProperties) -> LinkPresentation.LPLinkMetadata, зависимости: ["LinkPresentation"], главныйАктор: true)
        добавитьИзменение("UIKit.UIDocumentProperties.metadata(UIDocumentProperties,LinkPresentation.LPLinkMetadata) set", "Void", "{ $0.metadata = $1 } as @MainActor @Sendable (inout UIDocumentProperties, LinkPresentation.LPLinkMetadata) -> Void", { $0.metadata = $1 } as @MainActor @Sendable (inout UIDocumentProperties, LinkPresentation.LPLinkMetadata) -> Void, зависимости: ["LinkPresentation"], главныйАктор: true)
    }
}
