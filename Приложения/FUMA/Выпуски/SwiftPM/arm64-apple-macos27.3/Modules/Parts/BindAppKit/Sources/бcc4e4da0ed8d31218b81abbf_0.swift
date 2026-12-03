// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AppKit
import CoreTransferable
import Foundation
import UniformTypeIdentifiers

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бcc4e4da0ed8d31218b81abbf_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AppKit.NSColor.exportedContentTypes(NSColor,CoreTransferable.TransferRepresentationVisibility)", "[UniformTypeIdentifiers.UTType]", "{ $0.exportedContentTypes($1) } as @Sendable (NSColor, CoreTransferable.TransferRepresentationVisibility) -> [UniformTypeIdentifiers.UTType]", { $0.exportedContentTypes($1) } as @Sendable (NSColor, CoreTransferable.TransferRepresentationVisibility) -> [UniformTypeIdentifiers.UTType], зависимости: ["CoreTransferable", "UniformTypeIdentifiers"])
        добавить("AppKit.NSColor.exportedContentTypes(visibility:CoreTransferable.TransferRepresentationVisibility)", "[UniformTypeIdentifiers.UTType]", "{ NSColor.exportedContentTypes(visibility: $0) } as @Sendable (CoreTransferable.TransferRepresentationVisibility) -> [UniformTypeIdentifiers.UTType]", { NSColor.exportedContentTypes(visibility: $0) } as @Sendable (CoreTransferable.TransferRepresentationVisibility) -> [UniformTypeIdentifiers.UTType], зависимости: ["CoreTransferable", "UniformTypeIdentifiers"])
        добавить("AppKit.NSImage.exportedContentTypes(NSImage,CoreTransferable.TransferRepresentationVisibility)", "[UniformTypeIdentifiers.UTType]", "{ $0.exportedContentTypes($1) } as @Sendable (NSImage, CoreTransferable.TransferRepresentationVisibility) -> [UniformTypeIdentifiers.UTType]", { $0.exportedContentTypes($1) } as @Sendable (NSImage, CoreTransferable.TransferRepresentationVisibility) -> [UniformTypeIdentifiers.UTType], зависимости: ["CoreTransferable", "UniformTypeIdentifiers"])
        добавить("AppKit.NSImage.exportedContentTypes(visibility:CoreTransferable.TransferRepresentationVisibility)", "[UniformTypeIdentifiers.UTType]", "{ NSImage.exportedContentTypes(visibility: $0) } as @Sendable (CoreTransferable.TransferRepresentationVisibility) -> [UniformTypeIdentifiers.UTType]", { NSImage.exportedContentTypes(visibility: $0) } as @Sendable (CoreTransferable.TransferRepresentationVisibility) -> [UniformTypeIdentifiers.UTType], зависимости: ["CoreTransferable", "UniformTypeIdentifiers"])
        добавить("AppKit.NSSound.exportedContentTypes(NSSound,CoreTransferable.TransferRepresentationVisibility)", "[UniformTypeIdentifiers.UTType]", "{ $0.exportedContentTypes($1) } as @Sendable (NSSound, CoreTransferable.TransferRepresentationVisibility) -> [UniformTypeIdentifiers.UTType]", { $0.exportedContentTypes($1) } as @Sendable (NSSound, CoreTransferable.TransferRepresentationVisibility) -> [UniformTypeIdentifiers.UTType], зависимости: ["CoreTransferable", "UniformTypeIdentifiers"])
        добавить("AppKit.NSSound.exportedContentTypes(visibility:CoreTransferable.TransferRepresentationVisibility)", "[UniformTypeIdentifiers.UTType]", "{ NSSound.exportedContentTypes(visibility: $0) } as @Sendable (CoreTransferable.TransferRepresentationVisibility) -> [UniformTypeIdentifiers.UTType]", { NSSound.exportedContentTypes(visibility: $0) } as @Sendable (CoreTransferable.TransferRepresentationVisibility) -> [UniformTypeIdentifiers.UTType], зависимости: ["CoreTransferable", "UniformTypeIdentifiers"])
    }
}
#endif
