// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreTransferable
import Foundation
import Photos
import PhotosUI
import SwiftUI
import UniformTypeIdentifiers

extension КаталогAPI {
    mutating func б02435207413005188ae40daf() {
        часть0()
    }

    private mutating func часть0() {
        добавить("PhotosUI.PHLivePhoto.exportedContentTypes(Photos.PHLivePhoto,CoreTransferable.TransferRepresentationVisibility)", "[UniformTypeIdentifiers.UTType]", "{ $0.exportedContentTypes($1) } as @Sendable (Photos.PHLivePhoto, CoreTransferable.TransferRepresentationVisibility) -> [UniformTypeIdentifiers.UTType]", { $0.exportedContentTypes($1) } as @Sendable (Photos.PHLivePhoto, CoreTransferable.TransferRepresentationVisibility) -> [UniformTypeIdentifiers.UTType], зависимости: ["CoreTransferable", "Photos", "SwiftUI", "UniformTypeIdentifiers"])
        добавить("PhotosUI.PHLivePhoto.exportedContentTypes(visibility:CoreTransferable.TransferRepresentationVisibility)", "[UniformTypeIdentifiers.UTType]", "{ Photos.PHLivePhoto.exportedContentTypes(visibility: $0) } as @Sendable (CoreTransferable.TransferRepresentationVisibility) -> [UniformTypeIdentifiers.UTType]", { Photos.PHLivePhoto.exportedContentTypes(visibility: $0) } as @Sendable (CoreTransferable.TransferRepresentationVisibility) -> [UniformTypeIdentifiers.UTType], зависимости: ["CoreTransferable", "Photos", "SwiftUI", "UniformTypeIdentifiers"])
    }
}
