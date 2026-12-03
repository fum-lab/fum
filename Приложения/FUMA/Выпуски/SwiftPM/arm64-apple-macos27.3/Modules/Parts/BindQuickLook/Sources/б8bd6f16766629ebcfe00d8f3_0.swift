// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import QuickLook

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б8bd6f16766629ebcfe00d8f3_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("QuickLook.QLGeneratorInterfaceStruct.init()", "QLGeneratorInterfaceStruct", "{ QLGeneratorInterfaceStruct() } as @MainActor @Sendable () -> QLGeneratorInterfaceStruct", { QLGeneratorInterfaceStruct() } as @MainActor @Sendable () -> QLGeneratorInterfaceStruct, главныйАктор: true)
        добавить("QuickLook.QLPreviewPDFStyle.!=(QLPreviewPDFStyle,QLPreviewPDFStyle)", "Bool", "{ $0 != $1 } as @Sendable (QLPreviewPDFStyle, QLPreviewPDFStyle) -> Bool", { $0 != $1 } as @Sendable (QLPreviewPDFStyle, QLPreviewPDFStyle) -> Bool)
        добавить("QuickLook.QLPreviewPDFStyle.hashValue(QLPreviewPDFStyle)", "Int", "{ $0.hashValue } as @Sendable (QLPreviewPDFStyle) -> Int", { $0.hashValue } as @Sendable (QLPreviewPDFStyle) -> Int)
        добавить("QuickLook.QLPreviewPDFStyle.init(UInt32)", "QLPreviewPDFStyle", "{ QLPreviewPDFStyle($0) } as @Sendable (UInt32) -> QLPreviewPDFStyle", { QLPreviewPDFStyle($0) } as @Sendable (UInt32) -> QLPreviewPDFStyle)
        добавить("QuickLook.QLPreviewPDFStyle.init(rawValue:UInt32)", "QLPreviewPDFStyle", "{ QLPreviewPDFStyle(rawValue: $0) } as @Sendable (UInt32) -> QLPreviewPDFStyle", { QLPreviewPDFStyle(rawValue: $0) } as @Sendable (UInt32) -> QLPreviewPDFStyle)
        добавить("QuickLook.QLPreviewPDFStyle.rawValue(QLPreviewPDFStyle)", "UInt32", "{ $0.rawValue } as @Sendable (QLPreviewPDFStyle) -> UInt32", { $0.rawValue } as @Sendable (QLPreviewPDFStyle) -> UInt32)
        добавить("QuickLook.QLPreviewRequest.!=(QLPreviewRequest,QLPreviewRequest)", "Bool", "{ $0 != $1 } as @MainActor @Sendable (QLPreviewRequest, QLPreviewRequest) -> Bool", { $0 != $1 } as @MainActor @Sendable (QLPreviewRequest, QLPreviewRequest) -> Bool, главныйАктор: true)
        добавить("QuickLook.QLPreviewRequest.==(QLPreviewRequest,QLPreviewRequest)", "Bool", "{ $0 == $1 } as @MainActor @Sendable (QLPreviewRequest, QLPreviewRequest) -> Bool", { $0 == $1 } as @MainActor @Sendable (QLPreviewRequest, QLPreviewRequest) -> Bool, главныйАктор: true)
        добавить("QuickLook.QLPreviewRequest.hashValue(QLPreviewRequest)", "Int", "{ $0.hashValue } as @MainActor @Sendable (QLPreviewRequest) -> Int", { $0.hashValue } as @MainActor @Sendable (QLPreviewRequest) -> Int, главныйАктор: true)
        добавить("QuickLook.QLThumbnail.!=(QLThumbnail,QLThumbnail)", "Bool", "{ $0 != $1 } as @MainActor @Sendable (QLThumbnail, QLThumbnail) -> Bool", { $0 != $1 } as @MainActor @Sendable (QLThumbnail, QLThumbnail) -> Bool, главныйАктор: true)
        добавить("QuickLook.QLThumbnail.==(QLThumbnail,QLThumbnail)", "Bool", "{ $0 == $1 } as @MainActor @Sendable (QLThumbnail, QLThumbnail) -> Bool", { $0 == $1 } as @MainActor @Sendable (QLThumbnail, QLThumbnail) -> Bool, главныйАктор: true)
        добавить("QuickLook.QLThumbnail.hashValue(QLThumbnail)", "Int", "{ $0.hashValue } as @MainActor @Sendable (QLThumbnail) -> Int", { $0.hashValue } as @MainActor @Sendable (QLThumbnail) -> Int, главныйАктор: true)
        добавить("QuickLook.QLThumbnailRequest.!=(QLThumbnailRequest,QLThumbnailRequest)", "Bool", "{ $0 != $1 } as @MainActor @Sendable (QLThumbnailRequest, QLThumbnailRequest) -> Bool", { $0 != $1 } as @MainActor @Sendable (QLThumbnailRequest, QLThumbnailRequest) -> Bool, главныйАктор: true)
        добавить("QuickLook.QLThumbnailRequest.==(QLThumbnailRequest,QLThumbnailRequest)", "Bool", "{ $0 == $1 } as @MainActor @Sendable (QLThumbnailRequest, QLThumbnailRequest) -> Bool", { $0 == $1 } as @MainActor @Sendable (QLThumbnailRequest, QLThumbnailRequest) -> Bool, главныйАктор: true)
        добавить("QuickLook.QLThumbnailRequest.hashValue(QLThumbnailRequest)", "Int", "{ $0.hashValue } as @MainActor @Sendable (QLThumbnailRequest) -> Int", { $0.hashValue } as @MainActor @Sendable (QLThumbnailRequest) -> Int, главныйАктор: true)
        добавить("QuickLook.QUICKLOOK_VERSION() get", "Int32", "{ QuickLook.QUICKLOOK_VERSION } as @Sendable () -> Int32", { QuickLook.QUICKLOOK_VERSION } as @Sendable () -> Int32)
        добавить("QuickLook.kQLPreviewPDFPagesWithThumbnailsOnLeftStyle() get", "QLPreviewPDFStyle", "{ QuickLook.kQLPreviewPDFPagesWithThumbnailsOnLeftStyle } as @Sendable () -> QLPreviewPDFStyle", { QuickLook.kQLPreviewPDFPagesWithThumbnailsOnLeftStyle } as @Sendable () -> QLPreviewPDFStyle)
        добавить("QuickLook.kQLPreviewPDFPagesWithThumbnailsOnRightStyle() get", "QLPreviewPDFStyle", "{ QuickLook.kQLPreviewPDFPagesWithThumbnailsOnRightStyle } as @Sendable () -> QLPreviewPDFStyle", { QuickLook.kQLPreviewPDFPagesWithThumbnailsOnRightStyle } as @Sendable () -> QLPreviewPDFStyle)
        добавить("QuickLook.kQLPreviewPDFStandardStyle() get", "QLPreviewPDFStyle", "{ QuickLook.kQLPreviewPDFStandardStyle } as @Sendable () -> QLPreviewPDFStyle", { QuickLook.kQLPreviewPDFStandardStyle } as @Sendable () -> QLPreviewPDFStyle)
        добавить("QuickLook.kQLReturnHasMore() get", "Int32", "{ QuickLook.kQLReturnHasMore } as @Sendable () -> Int32", { QuickLook.kQLReturnHasMore } as @Sendable () -> Int32)
        добавить("QuickLook.kQLReturnMask() get", "Int32", "{ QuickLook.kQLReturnMask } as @Sendable () -> Int32", { QuickLook.kQLReturnMask } as @Sendable () -> Int32)
    }
}
#endif
