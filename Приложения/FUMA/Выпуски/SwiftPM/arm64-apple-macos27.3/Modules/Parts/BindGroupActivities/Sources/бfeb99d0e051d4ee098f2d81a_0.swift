// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AppKit
import Foundation
import GroupActivities

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бfeb99d0e051d4ee098f2d81a_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("GroupActivities.GroupActivitySharingController.loadView(GroupActivitySharingController)", "Void", "{ $0.loadView() } as @MainActor @Sendable (GroupActivitySharingController) -> Void", { $0.loadView() } as @MainActor @Sendable (GroupActivitySharingController) -> Void, зависимости: ["AppKit"], главныйАктор: true)
        добавитьОжидание("GroupActivities.GroupActivitySharingController.result(GroupActivitySharingController) async", "GroupActivitySharingResult", "{ await $0.result } as @MainActor @Sendable (GroupActivitySharingController) async -> GroupActivitySharingResult", { await $0.result } as @MainActor @Sendable (GroupActivitySharingController) async -> GroupActivitySharingResult, зависимости: ["AppKit"], главныйАктор: true)
        добавить("GroupActivities.GroupActivitySharingController.viewDidLoad(GroupActivitySharingController)", "Void", "{ $0.viewDidLoad() } as @MainActor @Sendable (GroupActivitySharingController) -> Void", { $0.viewDidLoad() } as @MainActor @Sendable (GroupActivitySharingController) -> Void, зависимости: ["AppKit"], главныйАктор: true)
        добавить("GroupActivities.GroupActivitySharingController.viewWillAppear(GroupActivitySharingController)", "Void", "{ $0.viewWillAppear() } as @MainActor @Sendable (GroupActivitySharingController) -> Void", { $0.viewWillAppear() } as @MainActor @Sendable (GroupActivitySharingController) -> Void, зависимости: ["AppKit"], главныйАктор: true)
        добавить("GroupActivities.GroupActivitySharingResult.!=(GroupActivitySharingResult,GroupActivitySharingResult)", "Bool", "{ $0 != $1 } as @MainActor @Sendable (GroupActivitySharingResult, GroupActivitySharingResult) -> Bool", { $0 != $1 } as @MainActor @Sendable (GroupActivitySharingResult, GroupActivitySharingResult) -> Bool, зависимости: ["AppKit"], главныйАктор: true)
        добавить("GroupActivities.GroupActivitySharingResult.==(GroupActivitySharingResult,GroupActivitySharingResult)", "Bool", "{ $0 == $1 } as @MainActor @Sendable (GroupActivitySharingResult, GroupActivitySharingResult) -> Bool", { $0 == $1 } as @MainActor @Sendable (GroupActivitySharingResult, GroupActivitySharingResult) -> Bool, зависимости: ["AppKit"], главныйАктор: true)
        добавить("GroupActivities.GroupActivitySharingResult.cancelled()", "GroupActivitySharingResult", "{ GroupActivitySharingResult.cancelled } as @MainActor @Sendable () -> GroupActivitySharingResult", { GroupActivitySharingResult.cancelled } as @MainActor @Sendable () -> GroupActivitySharingResult, зависимости: ["AppKit"], главныйАктор: true)
        добавить("GroupActivities.GroupActivitySharingResult.hashValue(GroupActivitySharingResult)", "Int", "{ $0.hashValue } as @MainActor @Sendable (GroupActivitySharingResult) -> Int", { $0.hashValue } as @MainActor @Sendable (GroupActivitySharingResult) -> Int, зависимости: ["AppKit"], главныйАктор: true)
        добавить("GroupActivities.GroupActivitySharingResult.success()", "GroupActivitySharingResult", "{ GroupActivitySharingResult.success } as @MainActor @Sendable () -> GroupActivitySharingResult", { GroupActivitySharingResult.success } as @MainActor @Sendable () -> GroupActivitySharingResult, зависимости: ["AppKit"], главныйАктор: true)
    }
}
#endif
