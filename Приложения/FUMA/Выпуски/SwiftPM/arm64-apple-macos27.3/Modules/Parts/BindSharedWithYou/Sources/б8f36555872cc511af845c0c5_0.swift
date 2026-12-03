// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AppKit
import Foundation
import SharedWithYou
import SharedWithYouCore

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б8f36555872cc511af845c0c5_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SharedWithYou.NSPasteboardItem.collaborationMetadata(AppKit.NSPasteboardItem)", "SharedWithYouCore.SWCollaborationMetadata?", "{ $0.collaborationMetadata } as @MainActor @Sendable (AppKit.NSPasteboardItem) -> SharedWithYouCore.SWCollaborationMetadata?", { $0.collaborationMetadata } as @MainActor @Sendable (AppKit.NSPasteboardItem) -> SharedWithYouCore.SWCollaborationMetadata?, зависимости: ["AppKit", "SharedWithYouCore"], главныйАктор: true)
        добавитьИзменение("SharedWithYou.NSPasteboardItem.collaborationMetadata(AppKit.NSPasteboardItem,SharedWithYouCore.SWCollaborationMetadata?) set", "Void", "{ $0.collaborationMetadata = $1 } as @MainActor @Sendable (inout AppKit.NSPasteboardItem, SharedWithYouCore.SWCollaborationMetadata?) -> Void", { $0.collaborationMetadata = $1 } as @MainActor @Sendable (inout AppKit.NSPasteboardItem, SharedWithYouCore.SWCollaborationMetadata?) -> Void, зависимости: ["AppKit", "SharedWithYouCore"], главныйАктор: true)
        добавить("SharedWithYou.SWRemoveParticipantAlert.show(withParticipant:SharedWithYouCore.SWPerson,highlight:SWCollaborationHighlight,in:AppKit.NSWindow?)", "Void", "{ SWRemoveParticipantAlert.show(withParticipant: $0, highlight: $1, in: $2) } as @MainActor @Sendable (SharedWithYouCore.SWPerson, SWCollaborationHighlight, AppKit.NSWindow?) -> Void", { SWRemoveParticipantAlert.show(withParticipant: $0, highlight: $1, in: $2) } as @MainActor @Sendable (SharedWithYouCore.SWPerson, SWCollaborationHighlight, AppKit.NSWindow?) -> Void, зависимости: ["AppKit", "SharedWithYouCore"], главныйАктор: true)
    }
}
#endif
