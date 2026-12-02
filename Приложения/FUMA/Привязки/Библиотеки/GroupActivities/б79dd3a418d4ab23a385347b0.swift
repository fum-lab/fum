// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import GroupActivities
import UIKit

extension КаталогAPI {
    mutating func б79dd3a418d4ab23a385347b0() {
        часть0()
    }

    private mutating func часть0() {
        добавитьОжидание("GroupActivities.GroupActivitySharingController.result(GroupActivitySharingController) async", "GroupActivitySharingResult", "{ await $0.result } as @MainActor @Sendable (GroupActivitySharingController) async -> GroupActivitySharingResult", { await $0.result } as @MainActor @Sendable (GroupActivitySharingController) async -> GroupActivitySharingResult, зависимости: ["UIKit"], главныйАктор: true)
        добавить("GroupActivities.GroupActivitySharingController.viewDidLoad(GroupActivitySharingController)", "Void", "{ $0.viewDidLoad() } as @MainActor @Sendable (GroupActivitySharingController) -> Void", { $0.viewDidLoad() } as @MainActor @Sendable (GroupActivitySharingController) -> Void, зависимости: ["UIKit"], главныйАктор: true)
        добавить("GroupActivities.GroupActivitySharingController.viewWillAppear(GroupActivitySharingController,Bool)", "Void", "{ $0.viewWillAppear($1) } as @MainActor @Sendable (GroupActivitySharingController, Bool) -> Void", { $0.viewWillAppear($1) } as @MainActor @Sendable (GroupActivitySharingController, Bool) -> Void, зависимости: ["UIKit"], главныйАктор: true)
        добавить("GroupActivities.GroupActivitySharingResult.!=(GroupActivitySharingResult,GroupActivitySharingResult)", "Bool", "{ $0 != $1 } as @MainActor @Sendable (GroupActivitySharingResult, GroupActivitySharingResult) -> Bool", { $0 != $1 } as @MainActor @Sendable (GroupActivitySharingResult, GroupActivitySharingResult) -> Bool, зависимости: ["UIKit"], главныйАктор: true)
        добавить("GroupActivities.GroupActivitySharingResult.==(GroupActivitySharingResult,GroupActivitySharingResult)", "Bool", "{ $0 == $1 } as @MainActor @Sendable (GroupActivitySharingResult, GroupActivitySharingResult) -> Bool", { $0 == $1 } as @MainActor @Sendable (GroupActivitySharingResult, GroupActivitySharingResult) -> Bool, зависимости: ["UIKit"], главныйАктор: true)
        добавить("GroupActivities.GroupActivitySharingResult.cancelled()", "GroupActivitySharingResult", "{ GroupActivitySharingResult.cancelled } as @MainActor @Sendable () -> GroupActivitySharingResult", { GroupActivitySharingResult.cancelled } as @MainActor @Sendable () -> GroupActivitySharingResult, зависимости: ["UIKit"], главныйАктор: true)
        добавить("GroupActivities.GroupActivitySharingResult.hashValue(GroupActivitySharingResult)", "Int", "{ $0.hashValue } as @MainActor @Sendable (GroupActivitySharingResult) -> Int", { $0.hashValue } as @MainActor @Sendable (GroupActivitySharingResult) -> Int, зависимости: ["UIKit"], главныйАктор: true)
        добавить("GroupActivities.GroupActivitySharingResult.success()", "GroupActivitySharingResult", "{ GroupActivitySharingResult.success } as @MainActor @Sendable () -> GroupActivitySharingResult", { GroupActivitySharingResult.success } as @MainActor @Sendable () -> GroupActivitySharingResult, зависимости: ["UIKit"], главныйАктор: true)
    }
}
