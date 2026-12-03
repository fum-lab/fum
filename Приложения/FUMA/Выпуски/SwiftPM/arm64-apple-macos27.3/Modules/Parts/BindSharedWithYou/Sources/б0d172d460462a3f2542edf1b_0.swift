// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import SharedWithYou

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б0d172d460462a3f2542edf1b_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SharedWithYou.SWCollaborationToolbarItem.activeParticipantCount(SWCollaborationToolbarItem)", "Int", "{ $0.activeParticipantCount } as @MainActor @Sendable (SWCollaborationToolbarItem) -> Int", { $0.activeParticipantCount } as @MainActor @Sendable (SWCollaborationToolbarItem) -> Int, главныйАктор: true)
        добавитьИзменение("SharedWithYou.SWCollaborationToolbarItem.activeParticipantCount(SWCollaborationToolbarItem,Int) set", "Void", "{ $0.activeParticipantCount = $1 } as @MainActor @Sendable (inout SWCollaborationToolbarItem, Int) -> Void", { $0.activeParticipantCount = $1 } as @MainActor @Sendable (inout SWCollaborationToolbarItem, Int) -> Void, главныйАктор: true)
        добавитьОжидание("SharedWithYou.SWCollaborationToolbarItem.dismissPopover(SWCollaborationToolbarItem,Bool) async", "Void", "{ await $0.dismissPopover(animated: $1) } as @Sendable (SWCollaborationToolbarItem, Bool) async -> Void", { await $0.dismissPopover(animated: $1) } as @Sendable (SWCollaborationToolbarItem, Bool) async -> Void)
        добавить("SharedWithYou.SWCollaborationToolbarItem.init(itemProvider:Foundation.NSItemProvider)", "SWCollaborationToolbarItem", "{ SWCollaborationToolbarItem(itemProvider: $0) } as @MainActor @Sendable (Foundation.NSItemProvider) -> SWCollaborationToolbarItem", { SWCollaborationToolbarItem(itemProvider: $0) } as @MainActor @Sendable (Foundation.NSItemProvider) -> SWCollaborationToolbarItem, главныйАктор: true)
        добавить("SharedWithYou.SWCollaborationToolbarItem.manageButtonTitle(SWCollaborationToolbarItem)", "String", "{ $0.manageButtonTitle } as @MainActor @Sendable (SWCollaborationToolbarItem) -> String", { $0.manageButtonTitle } as @MainActor @Sendable (SWCollaborationToolbarItem) -> String, главныйАктор: true)
        добавитьИзменение("SharedWithYou.SWCollaborationToolbarItem.manageButtonTitle(SWCollaborationToolbarItem,String) set", "Void", "{ $0.manageButtonTitle = $1 } as @MainActor @Sendable (inout SWCollaborationToolbarItem, String) -> Void", { $0.manageButtonTitle = $1 } as @MainActor @Sendable (inout SWCollaborationToolbarItem, String) -> Void, главныйАктор: true)
        добавить("SharedWithYou.SWCollaborationToolbarItem.pendingAccessRequestsCount(SWCollaborationToolbarItem)", "Int", "{ $0.pendingAccessRequestsCount } as @MainActor @Sendable (SWCollaborationToolbarItem) -> Int", { $0.pendingAccessRequestsCount } as @MainActor @Sendable (SWCollaborationToolbarItem) -> Int, главныйАктор: true)
        добавитьИзменение("SharedWithYou.SWCollaborationToolbarItem.pendingAccessRequestsCount(SWCollaborationToolbarItem,Int) set", "Void", "{ $0.pendingAccessRequestsCount = $1 } as @MainActor @Sendable (inout SWCollaborationToolbarItem, Int) -> Void", { $0.pendingAccessRequestsCount = $1 } as @MainActor @Sendable (inout SWCollaborationToolbarItem, Int) -> Void, главныйАктор: true)
        добавить("SharedWithYou.SWCollaborationToolbarItem.showManageButton(SWCollaborationToolbarItem)", "Bool", "{ $0.showManageButton } as @MainActor @Sendable (SWCollaborationToolbarItem) -> Bool", { $0.showManageButton } as @MainActor @Sendable (SWCollaborationToolbarItem) -> Bool, главныйАктор: true)
        добавитьИзменение("SharedWithYou.SWCollaborationToolbarItem.showManageButton(SWCollaborationToolbarItem,Bool) set", "Void", "{ $0.showManageButton = $1 } as @MainActor @Sendable (inout SWCollaborationToolbarItem, Bool) -> Void", { $0.showManageButton = $1 } as @MainActor @Sendable (inout SWCollaborationToolbarItem, Bool) -> Void, главныйАктор: true)
        добавить("SharedWithYou.SWCollaborationToolbarItem.showsParticipantCount(SWCollaborationToolbarItem)", "Bool", "{ $0.showsParticipantCount } as @MainActor @Sendable (SWCollaborationToolbarItem) -> Bool", { $0.showsParticipantCount } as @MainActor @Sendable (SWCollaborationToolbarItem) -> Bool, главныйАктор: true)
        добавитьИзменение("SharedWithYou.SWCollaborationToolbarItem.showsParticipantCount(SWCollaborationToolbarItem,Bool) set", "Void", "{ $0.showsParticipantCount = $1 } as @MainActor @Sendable (inout SWCollaborationToolbarItem, Bool) -> Void", { $0.showsParticipantCount = $1 } as @MainActor @Sendable (inout SWCollaborationToolbarItem, Bool) -> Void, главныйАктор: true)
    }
}
#endif
