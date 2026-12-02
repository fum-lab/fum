// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import SharedWithYou

extension КаталогAPI {
    mutating func б721653b719c46f75386aa330() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SharedWithYou.SWCollaborationBarButtonItem.activeParticipantCount(SWCollaborationBarButtonItem)", "Int", "{ $0.activeParticipantCount } as @MainActor @Sendable (SWCollaborationBarButtonItem) -> Int", { $0.activeParticipantCount } as @MainActor @Sendable (SWCollaborationBarButtonItem) -> Int, главныйАктор: true)
        добавитьИзменение("SharedWithYou.SWCollaborationBarButtonItem.activeParticipantCount(SWCollaborationBarButtonItem,Int) set", "Void", "{ $0.activeParticipantCount = $1 } as @MainActor @Sendable (inout SWCollaborationBarButtonItem, Int) -> Void", { $0.activeParticipantCount = $1 } as @MainActor @Sendable (inout SWCollaborationBarButtonItem, Int) -> Void, главныйАктор: true)
        добавитьОжидание("SharedWithYou.SWCollaborationBarButtonItem.dismissPopover(SWCollaborationBarButtonItem,Bool) async", "Void", "{ await $0.dismissPopover(animated: $1) } as @Sendable (SWCollaborationBarButtonItem, Bool) async -> Void", { await $0.dismissPopover(animated: $1) } as @Sendable (SWCollaborationBarButtonItem, Bool) async -> Void)
        добавить("SharedWithYou.SWCollaborationBarButtonItem.init(itemProvider:Foundation.NSItemProvider)", "SWCollaborationBarButtonItem", "{ SWCollaborationBarButtonItem(itemProvider: $0) } as @MainActor @Sendable (Foundation.NSItemProvider) -> SWCollaborationBarButtonItem", { SWCollaborationBarButtonItem(itemProvider: $0) } as @MainActor @Sendable (Foundation.NSItemProvider) -> SWCollaborationBarButtonItem, главныйАктор: true)
        добавить("SharedWithYou.SWCollaborationBarButtonItem.manageButtonTitle(SWCollaborationBarButtonItem)", "String", "{ $0.manageButtonTitle } as @MainActor @Sendable (SWCollaborationBarButtonItem) -> String", { $0.manageButtonTitle } as @MainActor @Sendable (SWCollaborationBarButtonItem) -> String, главныйАктор: true)
        добавитьИзменение("SharedWithYou.SWCollaborationBarButtonItem.manageButtonTitle(SWCollaborationBarButtonItem,String) set", "Void", "{ $0.manageButtonTitle = $1 } as @MainActor @Sendable (inout SWCollaborationBarButtonItem, String) -> Void", { $0.manageButtonTitle = $1 } as @MainActor @Sendable (inout SWCollaborationBarButtonItem, String) -> Void, главныйАктор: true)
        добавить("SharedWithYou.SWCollaborationBarButtonItem.pendingAccessRequestsCount(SWCollaborationBarButtonItem)", "Int", "{ $0.pendingAccessRequestsCount } as @MainActor @Sendable (SWCollaborationBarButtonItem) -> Int", { $0.pendingAccessRequestsCount } as @MainActor @Sendable (SWCollaborationBarButtonItem) -> Int, главныйАктор: true)
        добавитьИзменение("SharedWithYou.SWCollaborationBarButtonItem.pendingAccessRequestsCount(SWCollaborationBarButtonItem,Int) set", "Void", "{ $0.pendingAccessRequestsCount = $1 } as @MainActor @Sendable (inout SWCollaborationBarButtonItem, Int) -> Void", { $0.pendingAccessRequestsCount = $1 } as @MainActor @Sendable (inout SWCollaborationBarButtonItem, Int) -> Void, главныйАктор: true)
        добавить("SharedWithYou.SWCollaborationBarButtonItem.showManageButton(SWCollaborationBarButtonItem)", "Bool", "{ $0.showManageButton } as @MainActor @Sendable (SWCollaborationBarButtonItem) -> Bool", { $0.showManageButton } as @MainActor @Sendable (SWCollaborationBarButtonItem) -> Bool, главныйАктор: true)
        добавитьИзменение("SharedWithYou.SWCollaborationBarButtonItem.showManageButton(SWCollaborationBarButtonItem,Bool) set", "Void", "{ $0.showManageButton = $1 } as @MainActor @Sendable (inout SWCollaborationBarButtonItem, Bool) -> Void", { $0.showManageButton = $1 } as @MainActor @Sendable (inout SWCollaborationBarButtonItem, Bool) -> Void, главныйАктор: true)
        добавить("SharedWithYou.SWCollaborationBarButtonItem.showsParticipantCount(SWCollaborationBarButtonItem)", "Bool", "{ $0.showsParticipantCount } as @MainActor @Sendable (SWCollaborationBarButtonItem) -> Bool", { $0.showsParticipantCount } as @MainActor @Sendable (SWCollaborationBarButtonItem) -> Bool, главныйАктор: true)
        добавитьИзменение("SharedWithYou.SWCollaborationBarButtonItem.showsParticipantCount(SWCollaborationBarButtonItem,Bool) set", "Void", "{ $0.showsParticipantCount = $1 } as @MainActor @Sendable (inout SWCollaborationBarButtonItem, Bool) -> Void", { $0.showsParticipantCount = $1 } as @MainActor @Sendable (inout SWCollaborationBarButtonItem, Bool) -> Void, главныйАктор: true)
    }
}
