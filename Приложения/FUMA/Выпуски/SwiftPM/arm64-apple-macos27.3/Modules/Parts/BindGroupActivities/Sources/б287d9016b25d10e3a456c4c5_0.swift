// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Combine
import Foundation
import GroupActivities

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б287d9016b25d10e3a456c4c5_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("GroupActivities.GroupStateObserver.objectWillChange(GroupStateObserver)", "Combine.ObservableObjectPublisher", "{ $0.objectWillChange } as @MainActor @Sendable (GroupStateObserver) -> Combine.ObservableObjectPublisher", { $0.objectWillChange } as @MainActor @Sendable (GroupStateObserver) -> Combine.ObservableObjectPublisher, зависимости: ["Combine"], главныйАктор: true)
    }
}
#endif
