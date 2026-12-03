// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import Photos
import PhotosUI
import SwiftUI
import UniformTypeIdentifiers

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бa9fa70e7e7570cf217a279d5_0() {
        часть0()
    }

    private mutating func часть0() {
        добавитьОжидание("PhotosUI.PHLivePhoto.export(Photos.PHLivePhoto,Foundation.URL,UniformTypeIdentifiers.UTType?) async throws", "Foundation.URL", "{ try await $0.export(to: $1, contentType: $2) } as @Sendable (Photos.PHLivePhoto, Foundation.URL, UniformTypeIdentifiers.UTType?) async throws -> Foundation.URL", { try await $0.export(to: $1, contentType: $2) } as @Sendable (Photos.PHLivePhoto, Foundation.URL, UniformTypeIdentifiers.UTType?) async throws -> Foundation.URL, зависимости: ["Photos", "SwiftUI", "UniformTypeIdentifiers"])
        добавитьОжидание("PhotosUI.PHLivePhoto.exported(Photos.PHLivePhoto,UniformTypeIdentifiers.UTType?) async throws", "Foundation.Data", "{ try await $0.exported(as: $1) } as @Sendable (Photos.PHLivePhoto, UniformTypeIdentifiers.UTType?) async throws -> Foundation.Data", { try await $0.exported(as: $1) } as @Sendable (Photos.PHLivePhoto, UniformTypeIdentifiers.UTType?) async throws -> Foundation.Data, зависимости: ["Photos", "SwiftUI", "UniformTypeIdentifiers"])
        добавить("PhotosUI.PHLivePhoto.importedContentTypes(Photos.PHLivePhoto)", "[UniformTypeIdentifiers.UTType]", "{ $0.importedContentTypes() } as @Sendable (Photos.PHLivePhoto) -> [UniformTypeIdentifiers.UTType]", { $0.importedContentTypes() } as @Sendable (Photos.PHLivePhoto) -> [UniformTypeIdentifiers.UTType], зависимости: ["Photos", "SwiftUI", "UniformTypeIdentifiers"])
        добавитьОжидание("PhotosUI.PHLivePhoto.init(importing:Foundation.Data,contentType:UniformTypeIdentifiers.UTType?) async throws", "Photos.PHLivePhoto", "{ try await Photos.PHLivePhoto(importing: $0, contentType: $1) } as @Sendable (Foundation.Data, UniformTypeIdentifiers.UTType?) async throws -> Photos.PHLivePhoto", { try await Photos.PHLivePhoto(importing: $0, contentType: $1) } as @Sendable (Foundation.Data, UniformTypeIdentifiers.UTType?) async throws -> Photos.PHLivePhoto, зависимости: ["Photos", "SwiftUI", "UniformTypeIdentifiers"])
        добавитьОжидание("PhotosUI.PHLivePhoto.init(importing:Foundation.URL,contentType:UniformTypeIdentifiers.UTType?) async throws", "Photos.PHLivePhoto", "{ try await Photos.PHLivePhoto(importing: $0, contentType: $1) } as @Sendable (Foundation.URL, UniformTypeIdentifiers.UTType?) async throws -> Photos.PHLivePhoto", { try await Photos.PHLivePhoto(importing: $0, contentType: $1) } as @Sendable (Foundation.URL, UniformTypeIdentifiers.UTType?) async throws -> Photos.PHLivePhoto, зависимости: ["Photos", "SwiftUI", "UniformTypeIdentifiers"])
    }
}
#endif
