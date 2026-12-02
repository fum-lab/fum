// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import GameController

extension КаталогAPI {
    mutating func б9f3aa3d72fd7f8d8486120ad() {
        часть0()
    }

    private mutating func часть0() {
        добавить("GameController.GCEventInteraction.handledEventTypes(GCEventInteraction)", "GCUIEventTypes", "{ $0.handledEventTypes } as @MainActor @Sendable (GCEventInteraction) -> GCUIEventTypes", { $0.handledEventTypes } as @MainActor @Sendable (GCEventInteraction) -> GCUIEventTypes, главныйАктор: true)
        добавитьИзменение("GameController.GCEventInteraction.handledEventTypes(GCEventInteraction,GCUIEventTypes) set", "Void", "{ $0.handledEventTypes = $1 } as @MainActor @Sendable (inout GCEventInteraction, GCUIEventTypes) -> Void", { $0.handledEventTypes = $1 } as @MainActor @Sendable (inout GCEventInteraction, GCUIEventTypes) -> Void, главныйАктор: true)
        добавить("GameController.GCEventInteraction.init()", "GCEventInteraction", "{ GCEventInteraction() } as @MainActor @Sendable () -> GCEventInteraction", { GCEventInteraction() } as @MainActor @Sendable () -> GCEventInteraction, главныйАктор: true)
        добавить("GameController.GCEventInteraction.receivesEventsInView(GCEventInteraction)", "Bool", "{ $0.receivesEventsInView } as @MainActor @Sendable (GCEventInteraction) -> Bool", { $0.receivesEventsInView } as @MainActor @Sendable (GCEventInteraction) -> Bool, главныйАктор: true)
        добавитьИзменение("GameController.GCEventInteraction.receivesEventsInView(GCEventInteraction,Bool) set", "Void", "{ $0.receivesEventsInView = $1 } as @MainActor @Sendable (inout GCEventInteraction, Bool) -> Void", { $0.receivesEventsInView = $1 } as @MainActor @Sendable (inout GCEventInteraction, Bool) -> Void, главныйАктор: true)
        добавить("GameController.GCUIEventTypes.!=(GCUIEventTypes,GCUIEventTypes)", "Bool", "{ $0 != $1 } as @Sendable (GCUIEventTypes, GCUIEventTypes) -> Bool", { $0 != $1 } as @Sendable (GCUIEventTypes, GCUIEventTypes) -> Bool)
        добавить("GameController.GCUIEventTypes.contains(GCUIEventTypes,GCUIEventTypes)", "Bool", "{ $0.contains($1) } as @Sendable (GCUIEventTypes, GCUIEventTypes) -> Bool", { $0.contains($1) } as @Sendable (GCUIEventTypes, GCUIEventTypes) -> Bool)
        добавитьИзменение("GameController.GCUIEventTypes.formIntersection(GCUIEventTypes,GCUIEventTypes) mutating", "Void", "{ $0.formIntersection($1) } as @Sendable (inout GCUIEventTypes, GCUIEventTypes) -> Void", { $0.formIntersection($1) } as @Sendable (inout GCUIEventTypes, GCUIEventTypes) -> Void)
        добавитьИзменение("GameController.GCUIEventTypes.formSymmetricDifference(GCUIEventTypes,GCUIEventTypes) mutating", "Void", "{ $0.formSymmetricDifference($1) } as @Sendable (inout GCUIEventTypes, GCUIEventTypes) -> Void", { $0.formSymmetricDifference($1) } as @Sendable (inout GCUIEventTypes, GCUIEventTypes) -> Void)
        добавитьИзменение("GameController.GCUIEventTypes.formUnion(GCUIEventTypes,GCUIEventTypes) mutating", "Void", "{ $0.formUnion($1) } as @Sendable (inout GCUIEventTypes, GCUIEventTypes) -> Void", { $0.formUnion($1) } as @Sendable (inout GCUIEventTypes, GCUIEventTypes) -> Void)
        добавить("GameController.GCUIEventTypes.gamepad()", "GCUIEventTypes", "{ GCUIEventTypes.gamepad } as @Sendable () -> GCUIEventTypes", { GCUIEventTypes.gamepad } as @Sendable () -> GCUIEventTypes)
        добавить("GameController.GCUIEventTypes.init()", "GCUIEventTypes", "{ GCUIEventTypes() } as @Sendable () -> GCUIEventTypes", { GCUIEventTypes() } as @Sendable () -> GCUIEventTypes)
        добавить("GameController.GCUIEventTypes.init(rawValue:UInt)", "GCUIEventTypes", "{ GCUIEventTypes(rawValue: $0) } as @Sendable (UInt) -> GCUIEventTypes", { GCUIEventTypes(rawValue: $0) } as @Sendable (UInt) -> GCUIEventTypes)
        добавить("GameController.GCUIEventTypes.intersection(GCUIEventTypes,GCUIEventTypes)", "GCUIEventTypes", "{ $0.intersection($1) } as @Sendable (GCUIEventTypes, GCUIEventTypes) -> GCUIEventTypes", { $0.intersection($1) } as @Sendable (GCUIEventTypes, GCUIEventTypes) -> GCUIEventTypes)
        добавить("GameController.GCUIEventTypes.isDisjoint(GCUIEventTypes,GCUIEventTypes)", "Bool", "{ $0.isDisjoint(with: $1) } as @Sendable (GCUIEventTypes, GCUIEventTypes) -> Bool", { $0.isDisjoint(with: $1) } as @Sendable (GCUIEventTypes, GCUIEventTypes) -> Bool)
        добавить("GameController.GCUIEventTypes.isEmpty(GCUIEventTypes)", "Bool", "{ $0.isEmpty } as @Sendable (GCUIEventTypes) -> Bool", { $0.isEmpty } as @Sendable (GCUIEventTypes) -> Bool)
        добавить("GameController.GCUIEventTypes.isStrictSubset(GCUIEventTypes,GCUIEventTypes)", "Bool", "{ $0.isStrictSubset(of: $1) } as @Sendable (GCUIEventTypes, GCUIEventTypes) -> Bool", { $0.isStrictSubset(of: $1) } as @Sendable (GCUIEventTypes, GCUIEventTypes) -> Bool)
        добавить("GameController.GCUIEventTypes.isStrictSuperset(GCUIEventTypes,GCUIEventTypes)", "Bool", "{ $0.isStrictSuperset(of: $1) } as @Sendable (GCUIEventTypes, GCUIEventTypes) -> Bool", { $0.isStrictSuperset(of: $1) } as @Sendable (GCUIEventTypes, GCUIEventTypes) -> Bool)
        добавить("GameController.GCUIEventTypes.isSubset(GCUIEventTypes,GCUIEventTypes)", "Bool", "{ $0.isSubset(of: $1) } as @Sendable (GCUIEventTypes, GCUIEventTypes) -> Bool", { $0.isSubset(of: $1) } as @Sendable (GCUIEventTypes, GCUIEventTypes) -> Bool)
        добавить("GameController.GCUIEventTypes.isSuperset(GCUIEventTypes,GCUIEventTypes)", "Bool", "{ $0.isSuperset(of: $1) } as @Sendable (GCUIEventTypes, GCUIEventTypes) -> Bool", { $0.isSuperset(of: $1) } as @Sendable (GCUIEventTypes, GCUIEventTypes) -> Bool)
        добавитьИзменение("GameController.GCUIEventTypes.subtract(GCUIEventTypes,GCUIEventTypes) mutating", "Void", "{ $0.subtract($1) } as @Sendable (inout GCUIEventTypes, GCUIEventTypes) -> Void", { $0.subtract($1) } as @Sendable (inout GCUIEventTypes, GCUIEventTypes) -> Void)
        добавить("GameController.GCUIEventTypes.subtracting(GCUIEventTypes,GCUIEventTypes)", "GCUIEventTypes", "{ $0.subtracting($1) } as @Sendable (GCUIEventTypes, GCUIEventTypes) -> GCUIEventTypes", { $0.subtracting($1) } as @Sendable (GCUIEventTypes, GCUIEventTypes) -> GCUIEventTypes)
        добавить("GameController.GCUIEventTypes.symmetricDifference(GCUIEventTypes,GCUIEventTypes)", "GCUIEventTypes", "{ $0.symmetricDifference($1) } as @Sendable (GCUIEventTypes, GCUIEventTypes) -> GCUIEventTypes", { $0.symmetricDifference($1) } as @Sendable (GCUIEventTypes, GCUIEventTypes) -> GCUIEventTypes)
        добавить("GameController.GCUIEventTypes.union(GCUIEventTypes,GCUIEventTypes)", "GCUIEventTypes", "{ $0.union($1) } as @Sendable (GCUIEventTypes, GCUIEventTypes) -> GCUIEventTypes", { $0.union($1) } as @Sendable (GCUIEventTypes, GCUIEventTypes) -> GCUIEventTypes)
    }
}
