// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import QuickLook

extension КаталогAPI {
    mutating func б0276634c1544b5caf21f3d75() {
        часть0()
    }

    private mutating func часть0() {
        добавить("QuickLook.PreviewApplication.open(items:[PreviewItem],selectedItem:PreviewItem?)", "PreviewSession", "{ PreviewApplication.open(items: $0, selectedItem: $1) } as @Sendable ([PreviewItem], PreviewItem?) -> PreviewSession", { PreviewApplication.open(items: $0, selectedItem: $1) } as @Sendable ([PreviewItem], PreviewItem?) -> PreviewSession)
        добавить("QuickLook.PreviewApplication.open(urls:[Foundation.URL],selectedURL:Foundation.URL?)", "PreviewSession", "{ PreviewApplication.open(urls: $0, selectedURL: $1) } as @Sendable ([Foundation.URL], Foundation.URL?) -> PreviewSession", { PreviewApplication.open(urls: $0, selectedURL: $1) } as @Sendable ([Foundation.URL], Foundation.URL?) -> PreviewSession)
        добавить("QuickLook.PreviewItem.!=(PreviewItem,PreviewItem)", "Bool", "{ $0 != $1 } as @Sendable (PreviewItem, PreviewItem) -> Bool", { $0 != $1 } as @Sendable (PreviewItem, PreviewItem) -> Bool)
        добавить("QuickLook.PreviewItem.==(PreviewItem,PreviewItem)", "Bool", "{ $0 == $1 } as @Sendable (PreviewItem, PreviewItem) -> Bool", { $0 == $1 } as @Sendable (PreviewItem, PreviewItem) -> Bool)
        добавить("QuickLook.PreviewItem.displayName(PreviewItem)", "String?", "{ $0.displayName } as @Sendable (PreviewItem) -> String?", { $0.displayName } as @Sendable (PreviewItem) -> String?)
        добавить("QuickLook.PreviewItem.hashValue(PreviewItem)", "Int", "{ $0.hashValue } as @Sendable (PreviewItem) -> Int", { $0.hashValue } as @Sendable (PreviewItem) -> Int)
        добавить("QuickLook.PreviewItem.id(PreviewItem)", "Foundation.UUID", "{ $0.id } as @Sendable (PreviewItem) -> Foundation.UUID", { $0.id } as @Sendable (PreviewItem) -> Foundation.UUID)
        добавить("QuickLook.PreviewSession.Event.didClose()", "PreviewSession.Event", "{ PreviewSession.Event.didClose } as @Sendable () -> PreviewSession.Event", { PreviewSession.Event.didClose } as @Sendable () -> PreviewSession.Event)
        добавить("QuickLook.PreviewSession.Event.didOpen()", "PreviewSession.Event", "{ PreviewSession.Event.didOpen } as @Sendable () -> PreviewSession.Event", { PreviewSession.Event.didOpen } as @Sendable () -> PreviewSession.Event)
        добавитьОжидание("QuickLook.PreviewSession.close(PreviewSession) async throws", "Void", "{ try await $0.close() } as @Sendable (PreviewSession) async throws -> Void", { try await $0.close() } as @Sendable (PreviewSession) async throws -> Void)
    }
}
