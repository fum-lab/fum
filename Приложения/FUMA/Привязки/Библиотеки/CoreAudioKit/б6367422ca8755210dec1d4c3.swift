// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AppKit
import CoreAudioKit
import Foundation

extension КаталогAPI {
    mutating func б6367422ca8755210dec1d4c3() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreAudioKit.AUGenericViewInternal.collectionView(AUGenericViewInternal,AppKit.NSCollectionView,AppKit.NSCollectionViewItem,Foundation.IndexPath)", "Void", "{ $0.collectionView($1, willDisplay: $2, forRepresentedObjectAt: $3) } as @MainActor @Sendable (AUGenericViewInternal, AppKit.NSCollectionView, AppKit.NSCollectionViewItem, Foundation.IndexPath) -> Void", { $0.collectionView($1, willDisplay: $2, forRepresentedObjectAt: $3) } as @MainActor @Sendable (AUGenericViewInternal, AppKit.NSCollectionView, AppKit.NSCollectionViewItem, Foundation.IndexPath) -> Void, зависимости: ["AppKit"], главныйАктор: true)
        добавить("CoreAudioKit.AUGenericViewInternal.owningController(AUGenericViewInternal)", "AppKit.NSViewController?", "{ $0.owningController } as @MainActor @Sendable (AUGenericViewInternal) -> AppKit.NSViewController?", { $0.owningController } as @MainActor @Sendable (AUGenericViewInternal) -> AppKit.NSViewController?, зависимости: ["AppKit"], главныйАктор: true)
    }
}
