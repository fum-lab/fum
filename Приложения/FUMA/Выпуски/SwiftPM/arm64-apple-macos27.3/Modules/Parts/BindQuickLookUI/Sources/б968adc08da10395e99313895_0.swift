// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import QuickLookUI

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б968adc08da10395e99313895_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("QuickLookUI.QLFilePreviewRequest.fileURL(QLFilePreviewRequest)", "Foundation.URL", "{ $0.fileURL } as @MainActor @Sendable (QLFilePreviewRequest) -> Foundation.URL", { $0.fileURL } as @MainActor @Sendable (QLFilePreviewRequest) -> Foundation.URL, главныйАктор: true)
        добавить("QuickLookUI.QLPreviewPanel.currentPreviewItemIndex(QLPreviewPanel)", "Int", "{ $0.currentPreviewItemIndex } as @MainActor @Sendable (QLPreviewPanel) -> Int", { $0.currentPreviewItemIndex } as @MainActor @Sendable (QLPreviewPanel) -> Int, главныйАктор: true)
        добавитьИзменение("QuickLookUI.QLPreviewPanel.currentPreviewItemIndex(QLPreviewPanel,Int) set", "Void", "{ $0.currentPreviewItemIndex = $1 } as @MainActor @Sendable (inout QLPreviewPanel, Int) -> Void", { $0.currentPreviewItemIndex = $1 } as @MainActor @Sendable (inout QLPreviewPanel, Int) -> Void, главныйАктор: true)
        добавить("QuickLookUI.QLPreviewPanel.isInFullScreenMode(QLPreviewPanel)", "Bool", "{ $0.isInFullScreenMode } as @MainActor @Sendable (QLPreviewPanel) -> Bool", { $0.isInFullScreenMode } as @MainActor @Sendable (QLPreviewPanel) -> Bool, главныйАктор: true)
        добавить("QuickLookUI.QLPreviewPanel.refreshCurrentPreviewItem(QLPreviewPanel)", "Void", "{ $0.refreshCurrentPreviewItem() } as @MainActor @Sendable (QLPreviewPanel) -> Void", { $0.refreshCurrentPreviewItem() } as @MainActor @Sendable (QLPreviewPanel) -> Void, главныйАктор: true)
        добавить("QuickLookUI.QLPreviewPanel.reloadData(QLPreviewPanel)", "Void", "{ $0.reloadData() } as @MainActor @Sendable (QLPreviewPanel) -> Void", { $0.reloadData() } as @MainActor @Sendable (QLPreviewPanel) -> Void, главныйАктор: true)
        добавить("QuickLookUI.QLPreviewPanel.shared()", "QLPreviewPanel?", "{ QLPreviewPanel.shared() } as @MainActor @Sendable () -> QLPreviewPanel?", { QLPreviewPanel.shared() } as @MainActor @Sendable () -> QLPreviewPanel?, главныйАктор: true)
        добавить("QuickLookUI.QLPreviewPanel.sharedPreviewPanelExists()", "Bool", "{ QLPreviewPanel.sharedPreviewPanelExists() } as @MainActor @Sendable () -> Bool", { QLPreviewPanel.sharedPreviewPanelExists() } as @MainActor @Sendable () -> Bool, главныйАктор: true)
        добавить("QuickLookUI.QLPreviewPanel.updateController(QLPreviewPanel)", "Void", "{ $0.updateController() } as @MainActor @Sendable (QLPreviewPanel) -> Void", { $0.updateController() } as @MainActor @Sendable (QLPreviewPanel) -> Void, главныйАктор: true)
        добавить("QuickLookUI.QLPreviewReply.attachments(QLPreviewReply)", "[String : QLPreviewReplyAttachment]", "{ $0.attachments } as @MainActor @Sendable (QLPreviewReply) -> [String : QLPreviewReplyAttachment]", { $0.attachments } as @MainActor @Sendable (QLPreviewReply) -> [String : QLPreviewReplyAttachment], главныйАктор: true)
        добавитьИзменение("QuickLookUI.QLPreviewReply.attachments(QLPreviewReply,[String : QLPreviewReplyAttachment]) set", "Void", "{ $0.attachments = $1 } as @MainActor @Sendable (inout QLPreviewReply, [String : QLPreviewReplyAttachment]) -> Void", { $0.attachments = $1 } as @MainActor @Sendable (inout QLPreviewReply, [String : QLPreviewReplyAttachment]) -> Void, главныйАктор: true)
        добавить("QuickLookUI.QLPreviewReply.init(fileURL:Foundation.URL)", "QLPreviewReply", "{ QLPreviewReply(fileURL: $0) } as @MainActor @Sendable (Foundation.URL) -> QLPreviewReply", { QLPreviewReply(fileURL: $0) } as @MainActor @Sendable (Foundation.URL) -> QLPreviewReply, главныйАктор: true)
        добавить("QuickLookUI.QLPreviewReply.title(QLPreviewReply)", "String", "{ $0.title } as @MainActor @Sendable (QLPreviewReply) -> String", { $0.title } as @MainActor @Sendable (QLPreviewReply) -> String, главныйАктор: true)
        добавитьИзменение("QuickLookUI.QLPreviewReply.title(QLPreviewReply,String) set", "Void", "{ $0.title = $1 } as @MainActor @Sendable (inout QLPreviewReply, String) -> Void", { $0.title = $1 } as @MainActor @Sendable (inout QLPreviewReply, String) -> Void, главныйАктор: true)
        добавить("QuickLookUI.QLPreviewReplyAttachment.data(QLPreviewReplyAttachment)", "Foundation.Data", "{ $0.data } as @MainActor @Sendable (QLPreviewReplyAttachment) -> Foundation.Data", { $0.data } as @MainActor @Sendable (QLPreviewReplyAttachment) -> Foundation.Data, главныйАктор: true)
        добавить("QuickLookUI.QLPreviewView.autostarts(QLPreviewView)", "Bool", "{ $0.autostarts } as @MainActor @Sendable (QLPreviewView) -> Bool", { $0.autostarts } as @MainActor @Sendable (QLPreviewView) -> Bool, главныйАктор: true)
        добавитьИзменение("QuickLookUI.QLPreviewView.autostarts(QLPreviewView,Bool) set", "Void", "{ $0.autostarts = $1 } as @MainActor @Sendable (inout QLPreviewView, Bool) -> Void", { $0.autostarts = $1 } as @MainActor @Sendable (inout QLPreviewView, Bool) -> Void, главныйАктор: true)
        добавить("QuickLookUI.QLPreviewView.close(QLPreviewView)", "Void", "{ $0.close() } as @MainActor @Sendable (QLPreviewView) -> Void", { $0.close() } as @MainActor @Sendable (QLPreviewView) -> Void, главныйАктор: true)
        добавить("QuickLookUI.QLPreviewView.refreshPreviewItem(QLPreviewView)", "Void", "{ $0.refreshPreviewItem() } as @MainActor @Sendable (QLPreviewView) -> Void", { $0.refreshPreviewItem() } as @MainActor @Sendable (QLPreviewView) -> Void, главныйАктор: true)
        добавить("QuickLookUI.QLPreviewView.shouldCloseWithWindow(QLPreviewView)", "Bool", "{ $0.shouldCloseWithWindow } as @MainActor @Sendable (QLPreviewView) -> Bool", { $0.shouldCloseWithWindow } as @MainActor @Sendable (QLPreviewView) -> Bool, главныйАктор: true)
        добавитьИзменение("QuickLookUI.QLPreviewView.shouldCloseWithWindow(QLPreviewView,Bool) set", "Void", "{ $0.shouldCloseWithWindow = $1 } as @MainActor @Sendable (inout QLPreviewView, Bool) -> Void", { $0.shouldCloseWithWindow = $1 } as @MainActor @Sendable (inout QLPreviewView, Bool) -> Void, главныйАктор: true)
        добавить("QuickLookUI.QLPreviewViewStyle.!=(QLPreviewViewStyle,QLPreviewViewStyle)", "Bool", "{ $0 != $1 } as @Sendable (QLPreviewViewStyle, QLPreviewViewStyle) -> Bool", { $0 != $1 } as @Sendable (QLPreviewViewStyle, QLPreviewViewStyle) -> Bool)
        добавить("QuickLookUI.QLPreviewViewStyle.compact()", "QLPreviewViewStyle", "{ QLPreviewViewStyle.compact } as @Sendable () -> QLPreviewViewStyle", { QLPreviewViewStyle.compact } as @Sendable () -> QLPreviewViewStyle)
        добавить("QuickLookUI.QLPreviewViewStyle.hashValue(QLPreviewViewStyle)", "Int", "{ $0.hashValue } as @Sendable (QLPreviewViewStyle) -> Int", { $0.hashValue } as @Sendable (QLPreviewViewStyle) -> Int)
        добавить("QuickLookUI.QLPreviewViewStyle.init(rawValue:UInt)", "QLPreviewViewStyle?", "{ QLPreviewViewStyle(rawValue: $0) } as @Sendable (UInt) -> QLPreviewViewStyle?", { QLPreviewViewStyle(rawValue: $0) } as @Sendable (UInt) -> QLPreviewViewStyle?)
        добавить("QuickLookUI.QLPreviewViewStyle.normal()", "QLPreviewViewStyle", "{ QLPreviewViewStyle.normal } as @Sendable () -> QLPreviewViewStyle", { QLPreviewViewStyle.normal } as @Sendable () -> QLPreviewViewStyle)
    }
}
#endif
