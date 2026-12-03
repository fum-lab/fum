// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import PhotosUI
import SwiftUI

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б6fc2f76b486d642f76555ebe_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("PhotosUI.PhotosPickerItem.!=(PhotosPickerItem,PhotosPickerItem)", "Bool", "{ $0 != $1 } as @Sendable (PhotosPickerItem, PhotosPickerItem) -> Bool", { $0 != $1 } as @Sendable (PhotosPickerItem, PhotosPickerItem) -> Bool, зависимости: ["SwiftUI"])
        добавить("PhotosUI.PhotosPickerItem.==(PhotosPickerItem,PhotosPickerItem)", "Bool", "{ $0 == $1 } as @Sendable (PhotosPickerItem, PhotosPickerItem) -> Bool", { $0 == $1 } as @Sendable (PhotosPickerItem, PhotosPickerItem) -> Bool, зависимости: ["SwiftUI"])
        добавить("PhotosUI.PhotosPickerItem.EncodingDisambiguationPolicy.!=(PhotosPickerItem.EncodingDisambiguationPolicy,PhotosPickerItem.EncodingDisambiguationPolicy)", "Bool", "{ $0 != $1 } as @Sendable (PhotosPickerItem.EncodingDisambiguationPolicy, PhotosPickerItem.EncodingDisambiguationPolicy) -> Bool", { $0 != $1 } as @Sendable (PhotosPickerItem.EncodingDisambiguationPolicy, PhotosPickerItem.EncodingDisambiguationPolicy) -> Bool, зависимости: ["SwiftUI"])
        добавить("PhotosUI.PhotosPickerItem.EncodingDisambiguationPolicy.==(PhotosPickerItem.EncodingDisambiguationPolicy,PhotosPickerItem.EncodingDisambiguationPolicy)", "Bool", "{ $0 == $1 } as @Sendable (PhotosPickerItem.EncodingDisambiguationPolicy, PhotosPickerItem.EncodingDisambiguationPolicy) -> Bool", { $0 == $1 } as @Sendable (PhotosPickerItem.EncodingDisambiguationPolicy, PhotosPickerItem.EncodingDisambiguationPolicy) -> Bool, зависимости: ["SwiftUI"])
        добавить("PhotosUI.PhotosPickerItem.EncodingDisambiguationPolicy.automatic()", "PhotosPickerItem.EncodingDisambiguationPolicy", "{ PhotosPickerItem.EncodingDisambiguationPolicy.automatic } as @Sendable () -> PhotosPickerItem.EncodingDisambiguationPolicy", { PhotosPickerItem.EncodingDisambiguationPolicy.automatic } as @Sendable () -> PhotosPickerItem.EncodingDisambiguationPolicy, зависимости: ["SwiftUI"])
        добавить("PhotosUI.PhotosPickerItem.EncodingDisambiguationPolicy.compatible()", "PhotosPickerItem.EncodingDisambiguationPolicy", "{ PhotosPickerItem.EncodingDisambiguationPolicy.compatible } as @Sendable () -> PhotosPickerItem.EncodingDisambiguationPolicy", { PhotosPickerItem.EncodingDisambiguationPolicy.compatible } as @Sendable () -> PhotosPickerItem.EncodingDisambiguationPolicy, зависимости: ["SwiftUI"])
        добавить("PhotosUI.PhotosPickerItem.EncodingDisambiguationPolicy.current()", "PhotosPickerItem.EncodingDisambiguationPolicy", "{ PhotosPickerItem.EncodingDisambiguationPolicy.current } as @Sendable () -> PhotosPickerItem.EncodingDisambiguationPolicy", { PhotosPickerItem.EncodingDisambiguationPolicy.current } as @Sendable () -> PhotosPickerItem.EncodingDisambiguationPolicy, зависимости: ["SwiftUI"])
        добавить("PhotosUI.PhotosPickerItem.EncodingDisambiguationPolicy.hashValue(PhotosPickerItem.EncodingDisambiguationPolicy)", "Int", "{ $0.hashValue } as @Sendable (PhotosPickerItem.EncodingDisambiguationPolicy) -> Int", { $0.hashValue } as @Sendable (PhotosPickerItem.EncodingDisambiguationPolicy) -> Int, зависимости: ["SwiftUI"])
        добавить("PhotosUI.PhotosPickerItem.hashValue(PhotosPickerItem)", "Int", "{ $0.hashValue } as @Sendable (PhotosPickerItem) -> Int", { $0.hashValue } as @Sendable (PhotosPickerItem) -> Int, зависимости: ["SwiftUI"])
        добавить("PhotosUI.PhotosPickerItem.init(itemIdentifier:String)", "PhotosPickerItem", "{ PhotosPickerItem(itemIdentifier: $0) } as @Sendable (String) -> PhotosPickerItem", { PhotosPickerItem(itemIdentifier: $0) } as @Sendable (String) -> PhotosPickerItem, зависимости: ["SwiftUI"])
        добавить("PhotosUI.PhotosPickerItem.itemIdentifier(PhotosPickerItem)", "String?", "{ $0.itemIdentifier } as @Sendable (PhotosPickerItem) -> String?", { $0.itemIdentifier } as @Sendable (PhotosPickerItem) -> String?, зависимости: ["SwiftUI"])
        добавить("PhotosUI.PhotosPickerSelectionBehavior.!=(PhotosPickerSelectionBehavior,PhotosPickerSelectionBehavior)", "Bool", "{ $0 != $1 } as @Sendable (PhotosPickerSelectionBehavior, PhotosPickerSelectionBehavior) -> Bool", { $0 != $1 } as @Sendable (PhotosPickerSelectionBehavior, PhotosPickerSelectionBehavior) -> Bool, зависимости: ["SwiftUI"])
        добавить("PhotosUI.PhotosPickerSelectionBehavior.==(PhotosPickerSelectionBehavior,PhotosPickerSelectionBehavior)", "Bool", "{ $0 == $1 } as @Sendable (PhotosPickerSelectionBehavior, PhotosPickerSelectionBehavior) -> Bool", { $0 == $1 } as @Sendable (PhotosPickerSelectionBehavior, PhotosPickerSelectionBehavior) -> Bool, зависимости: ["SwiftUI"])
        добавить("PhotosUI.PhotosPickerSelectionBehavior.continuous()", "PhotosPickerSelectionBehavior", "{ PhotosPickerSelectionBehavior.continuous } as @Sendable () -> PhotosPickerSelectionBehavior", { PhotosPickerSelectionBehavior.continuous } as @Sendable () -> PhotosPickerSelectionBehavior, зависимости: ["SwiftUI"])
        добавить("PhotosUI.PhotosPickerSelectionBehavior.continuousAndOrdered()", "PhotosPickerSelectionBehavior", "{ PhotosPickerSelectionBehavior.continuousAndOrdered } as @Sendable () -> PhotosPickerSelectionBehavior", { PhotosPickerSelectionBehavior.continuousAndOrdered } as @Sendable () -> PhotosPickerSelectionBehavior, зависимости: ["SwiftUI"])
        добавить("PhotosUI.PhotosPickerSelectionBehavior.default()", "PhotosPickerSelectionBehavior", "{ PhotosPickerSelectionBehavior.default } as @Sendable () -> PhotosPickerSelectionBehavior", { PhotosPickerSelectionBehavior.default } as @Sendable () -> PhotosPickerSelectionBehavior, зависимости: ["SwiftUI"])
        добавить("PhotosUI.PhotosPickerSelectionBehavior.hashValue(PhotosPickerSelectionBehavior)", "Int", "{ $0.hashValue } as @Sendable (PhotosPickerSelectionBehavior) -> Int", { $0.hashValue } as @Sendable (PhotosPickerSelectionBehavior) -> Int, зависимости: ["SwiftUI"])
        добавить("PhotosUI.PhotosPickerSelectionBehavior.ordered()", "PhotosPickerSelectionBehavior", "{ PhotosPickerSelectionBehavior.ordered } as @Sendable () -> PhotosPickerSelectionBehavior", { PhotosPickerSelectionBehavior.ordered } as @Sendable () -> PhotosPickerSelectionBehavior, зависимости: ["SwiftUI"])
        добавить("PhotosUI.PhotosPickerStyle.!=(PhotosPickerStyle,PhotosPickerStyle)", "Bool", "{ $0 != $1 } as @Sendable (PhotosPickerStyle, PhotosPickerStyle) -> Bool", { $0 != $1 } as @Sendable (PhotosPickerStyle, PhotosPickerStyle) -> Bool, зависимости: ["SwiftUI"])
        добавить("PhotosUI.PhotosPickerStyle.==(PhotosPickerStyle,PhotosPickerStyle)", "Bool", "{ $0 == $1 } as @Sendable (PhotosPickerStyle, PhotosPickerStyle) -> Bool", { $0 == $1 } as @Sendable (PhotosPickerStyle, PhotosPickerStyle) -> Bool, зависимости: ["SwiftUI"])
        добавить("PhotosUI.PhotosPickerStyle.compact()", "PhotosPickerStyle", "{ PhotosPickerStyle.compact } as @Sendable () -> PhotosPickerStyle", { PhotosPickerStyle.compact } as @Sendable () -> PhotosPickerStyle, зависимости: ["SwiftUI"])
        добавить("PhotosUI.PhotosPickerStyle.hashValue(PhotosPickerStyle)", "Int", "{ $0.hashValue } as @Sendable (PhotosPickerStyle) -> Int", { $0.hashValue } as @Sendable (PhotosPickerStyle) -> Int, зависимости: ["SwiftUI"])
        добавить("PhotosUI.PhotosPickerStyle.inline()", "PhotosPickerStyle", "{ PhotosPickerStyle.inline } as @Sendable () -> PhotosPickerStyle", { PhotosPickerStyle.inline } as @Sendable () -> PhotosPickerStyle, зависимости: ["SwiftUI"])
        добавить("PhotosUI.PhotosPickerStyle.presentation()", "PhotosPickerStyle", "{ PhotosPickerStyle.presentation } as @Sendable () -> PhotosPickerStyle", { PhotosPickerStyle.presentation } as @Sendable () -> PhotosPickerStyle, зависимости: ["SwiftUI"])
    }
}
#endif
