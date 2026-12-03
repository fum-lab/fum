// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AppKit
import FinderSync
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бfaa54b9968110591f3d54d18_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("FinderSync.FIFinderSyncController.setBadgeImage(FIFinderSyncController,AppKit.NSImage,String?,String)", "Void", "{ $0.setBadgeImage($1, label: $2, forBadgeIdentifier: $3) } as @MainActor @Sendable (FIFinderSyncController, AppKit.NSImage, String?, String) -> Void", { $0.setBadgeImage($1, label: $2, forBadgeIdentifier: $3) } as @MainActor @Sendable (FIFinderSyncController, AppKit.NSImage, String?, String) -> Void, зависимости: ["AppKit"], главныйАктор: true)
    }
}
#endif
