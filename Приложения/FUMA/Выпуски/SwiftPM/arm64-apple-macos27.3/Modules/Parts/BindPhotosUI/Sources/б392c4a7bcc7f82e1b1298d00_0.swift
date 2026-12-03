// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import PhotosUI
import SwiftUI
import UniformTypeIdentifiers

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б392c4a7bcc7f82e1b1298d00_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("PhotosUI.PhotosPickerItem.supportedContentTypes(PhotosPickerItem)", "[UniformTypeIdentifiers.UTType]", "{ $0.supportedContentTypes } as @Sendable (PhotosPickerItem) -> [UniformTypeIdentifiers.UTType]", { $0.supportedContentTypes } as @Sendable (PhotosPickerItem) -> [UniformTypeIdentifiers.UTType], зависимости: ["SwiftUI", "UniformTypeIdentifiers"])
    }
}
#endif
