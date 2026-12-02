// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AppKit
import CloudKit
import Foundation

extension КаталогAPI {
    mutating func б144c0ab473caf306cddf5e0b() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AppKit.NSItemProvider.registerCloudKitShare(Foundation.NSItemProvider,CloudKit.CKShare,CloudKit.CKContainer)", "Void", "{ $0.registerCloudKitShare($1, container: $2) } as @MainActor @Sendable (Foundation.NSItemProvider, CloudKit.CKShare, CloudKit.CKContainer) -> Void", { $0.registerCloudKitShare($1, container: $2) } as @MainActor @Sendable (Foundation.NSItemProvider, CloudKit.CKShare, CloudKit.CKContainer) -> Void, зависимости: ["CloudKit"], главныйАктор: true)
    }
}
