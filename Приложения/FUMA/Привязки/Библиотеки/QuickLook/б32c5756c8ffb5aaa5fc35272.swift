// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import QuickLook

extension КаталогAPI {
    mutating func б32c5756c8ffb5aaa5fc35272() {
        часть0()
    }

    private mutating func часть0() {
        добавить("QuickLook.ARQuickLookPreviewItem.allowsContentScaling(ARQuickLookPreviewItem)", "Bool", "{ $0.allowsContentScaling } as @MainActor @Sendable (ARQuickLookPreviewItem) -> Bool", { $0.allowsContentScaling } as @MainActor @Sendable (ARQuickLookPreviewItem) -> Bool, главныйАктор: true)
        добавитьИзменение("QuickLook.ARQuickLookPreviewItem.allowsContentScaling(ARQuickLookPreviewItem,Bool) set", "Void", "{ $0.allowsContentScaling = $1 } as @MainActor @Sendable (inout ARQuickLookPreviewItem, Bool) -> Void", { $0.allowsContentScaling = $1 } as @MainActor @Sendable (inout ARQuickLookPreviewItem, Bool) -> Void, главныйАктор: true)
        добавить("QuickLook.ARQuickLookPreviewItem.canonicalWebPageURL(ARQuickLookPreviewItem)", "Foundation.URL?", "{ $0.canonicalWebPageURL } as @MainActor @Sendable (ARQuickLookPreviewItem) -> Foundation.URL?", { $0.canonicalWebPageURL } as @MainActor @Sendable (ARQuickLookPreviewItem) -> Foundation.URL?, главныйАктор: true)
        добавитьИзменение("QuickLook.ARQuickLookPreviewItem.canonicalWebPageURL(ARQuickLookPreviewItem,Foundation.URL?) set", "Void", "{ $0.canonicalWebPageURL = $1 } as @MainActor @Sendable (inout ARQuickLookPreviewItem, Foundation.URL?) -> Void", { $0.canonicalWebPageURL = $1 } as @MainActor @Sendable (inout ARQuickLookPreviewItem, Foundation.URL?) -> Void, главныйАктор: true)
        добавить("QuickLook.ARQuickLookPreviewItem.init(fileAt:Foundation.URL)", "ARQuickLookPreviewItem", "{ ARQuickLookPreviewItem(fileAt: $0) } as @MainActor @Sendable (Foundation.URL) -> ARQuickLookPreviewItem", { ARQuickLookPreviewItem(fileAt: $0) } as @MainActor @Sendable (Foundation.URL) -> ARQuickLookPreviewItem, главныйАктор: true)
        добавить("QuickLook.QLFilePreviewRequest.fileURL(QLFilePreviewRequest)", "Foundation.URL", "{ $0.fileURL } as @MainActor @Sendable (QLFilePreviewRequest) -> Foundation.URL", { $0.fileURL } as @MainActor @Sendable (QLFilePreviewRequest) -> Foundation.URL, главныйАктор: true)
        добавить("QuickLook.QLPreviewController.currentPreviewItemIndex(QLPreviewController)", "Int", "{ $0.currentPreviewItemIndex } as @MainActor @Sendable (QLPreviewController) -> Int", { $0.currentPreviewItemIndex } as @MainActor @Sendable (QLPreviewController) -> Int, главныйАктор: true)
        добавитьИзменение("QuickLook.QLPreviewController.currentPreviewItemIndex(QLPreviewController,Int) set", "Void", "{ $0.currentPreviewItemIndex = $1 } as @MainActor @Sendable (inout QLPreviewController, Int) -> Void", { $0.currentPreviewItemIndex = $1 } as @MainActor @Sendable (inout QLPreviewController, Int) -> Void, главныйАктор: true)
        добавить("QuickLook.QLPreviewController.refreshCurrentPreviewItem(QLPreviewController)", "Void", "{ $0.refreshCurrentPreviewItem() } as @MainActor @Sendable (QLPreviewController) -> Void", { $0.refreshCurrentPreviewItem() } as @MainActor @Sendable (QLPreviewController) -> Void, главныйАктор: true)
        добавить("QuickLook.QLPreviewController.reloadData(QLPreviewController)", "Void", "{ $0.reloadData() } as @MainActor @Sendable (QLPreviewController) -> Void", { $0.reloadData() } as @MainActor @Sendable (QLPreviewController) -> Void, главныйАктор: true)
        добавить("QuickLook.QLPreviewItemEditingMode.!=(QLPreviewItemEditingMode,QLPreviewItemEditingMode)", "Bool", "{ $0 != $1 } as @Sendable (QLPreviewItemEditingMode, QLPreviewItemEditingMode) -> Bool", { $0 != $1 } as @Sendable (QLPreviewItemEditingMode, QLPreviewItemEditingMode) -> Bool)
        добавить("QuickLook.QLPreviewItemEditingMode.createCopy()", "QLPreviewItemEditingMode", "{ QLPreviewItemEditingMode.createCopy } as @Sendable () -> QLPreviewItemEditingMode", { QLPreviewItemEditingMode.createCopy } as @Sendable () -> QLPreviewItemEditingMode)
        добавить("QuickLook.QLPreviewItemEditingMode.disabled()", "QLPreviewItemEditingMode", "{ QLPreviewItemEditingMode.disabled } as @Sendable () -> QLPreviewItemEditingMode", { QLPreviewItemEditingMode.disabled } as @Sendable () -> QLPreviewItemEditingMode)
        добавить("QuickLook.QLPreviewItemEditingMode.hashValue(QLPreviewItemEditingMode)", "Int", "{ $0.hashValue } as @Sendable (QLPreviewItemEditingMode) -> Int", { $0.hashValue } as @Sendable (QLPreviewItemEditingMode) -> Int)
        добавить("QuickLook.QLPreviewItemEditingMode.init(rawValue:Int)", "QLPreviewItemEditingMode?", "{ QLPreviewItemEditingMode(rawValue: $0) } as @Sendable (Int) -> QLPreviewItemEditingMode?", { QLPreviewItemEditingMode(rawValue: $0) } as @Sendable (Int) -> QLPreviewItemEditingMode?)
        добавить("QuickLook.QLPreviewItemEditingMode.updateContents()", "QLPreviewItemEditingMode", "{ QLPreviewItemEditingMode.updateContents } as @Sendable () -> QLPreviewItemEditingMode", { QLPreviewItemEditingMode.updateContents } as @Sendable () -> QLPreviewItemEditingMode)
        добавить("QuickLook.QLPreviewReply.attachments(QLPreviewReply)", "[String : QLPreviewReplyAttachment]", "{ $0.attachments } as @MainActor @Sendable (QLPreviewReply) -> [String : QLPreviewReplyAttachment]", { $0.attachments } as @MainActor @Sendable (QLPreviewReply) -> [String : QLPreviewReplyAttachment], главныйАктор: true)
        добавитьИзменение("QuickLook.QLPreviewReply.attachments(QLPreviewReply,[String : QLPreviewReplyAttachment]) set", "Void", "{ $0.attachments = $1 } as @MainActor @Sendable (inout QLPreviewReply, [String : QLPreviewReplyAttachment]) -> Void", { $0.attachments = $1 } as @MainActor @Sendable (inout QLPreviewReply, [String : QLPreviewReplyAttachment]) -> Void, главныйАктор: true)
        добавить("QuickLook.QLPreviewReply.init(fileURL:Foundation.URL)", "QLPreviewReply", "{ QLPreviewReply(fileURL: $0) } as @MainActor @Sendable (Foundation.URL) -> QLPreviewReply", { QLPreviewReply(fileURL: $0) } as @MainActor @Sendable (Foundation.URL) -> QLPreviewReply, главныйАктор: true)
        добавить("QuickLook.QLPreviewReply.title(QLPreviewReply)", "String", "{ $0.title } as @MainActor @Sendable (QLPreviewReply) -> String", { $0.title } as @MainActor @Sendable (QLPreviewReply) -> String, главныйАктор: true)
        добавитьИзменение("QuickLook.QLPreviewReply.title(QLPreviewReply,String) set", "Void", "{ $0.title = $1 } as @MainActor @Sendable (inout QLPreviewReply, String) -> Void", { $0.title = $1 } as @MainActor @Sendable (inout QLPreviewReply, String) -> Void, главныйАктор: true)
        добавить("QuickLook.QLPreviewReplyAttachment.data(QLPreviewReplyAttachment)", "Foundation.Data", "{ $0.data } as @MainActor @Sendable (QLPreviewReplyAttachment) -> Foundation.Data", { $0.data } as @MainActor @Sendable (QLPreviewReplyAttachment) -> Foundation.Data, главныйАктор: true)
    }
}
