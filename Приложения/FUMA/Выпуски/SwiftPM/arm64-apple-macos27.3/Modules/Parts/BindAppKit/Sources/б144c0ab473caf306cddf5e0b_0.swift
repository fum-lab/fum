// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AppKit
import CloudKit
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б144c0ab473caf306cddf5e0b_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AppKit.NSItemProvider.registerCloudKitShare(Foundation.NSItemProvider,CloudKit.CKShare,CloudKit.CKContainer)", "Void", "{ $0.registerCloudKitShare($1, container: $2) } as @MainActor @Sendable (Foundation.NSItemProvider, CloudKit.CKShare, CloudKit.CKContainer) -> Void", { $0.registerCloudKitShare($1, container: $2) } as @MainActor @Sendable (Foundation.NSItemProvider, CloudKit.CKShare, CloudKit.CKContainer) -> Void, зависимости: ["CloudKit"], главныйАктор: true)
    }
}
#endif
