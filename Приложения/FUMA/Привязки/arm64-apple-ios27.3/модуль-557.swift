// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import PhotosUI
import SwiftUI
import UniformTypeIdentifiers

extension КаталогAPI {
    mutating func модуль557() {
        часть0()
    }

    private mutating func часть0() {
        добавить("PhotosUI.PhotosPickerItem.supportedContentTypes(PhotosPickerItem)", "[UniformTypeIdentifiers.UTType]", "{ $0.supportedContentTypes } as @Sendable (PhotosPickerItem) -> [UniformTypeIdentifiers.UTType]", { $0.supportedContentTypes } as @Sendable (PhotosPickerItem) -> [UniformTypeIdentifiers.UTType], зависимости: ["SwiftUI", "UniformTypeIdentifiers"])
    }
}
