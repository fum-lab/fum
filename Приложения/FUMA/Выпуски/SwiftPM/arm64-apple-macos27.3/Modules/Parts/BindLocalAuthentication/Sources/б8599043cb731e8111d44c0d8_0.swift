// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Combine
import Foundation
import LocalAuthentication

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б8599043cb731e8111d44c0d8_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("LocalAuthentication.LAContext.objectWillChange(LAContext)", "Combine.ObservableObjectPublisher", "{ $0.objectWillChange } as @MainActor @Sendable (LAContext) -> Combine.ObservableObjectPublisher", { $0.objectWillChange } as @MainActor @Sendable (LAContext) -> Combine.ObservableObjectPublisher, зависимости: ["Combine"], главныйАктор: true)
    }
}
#endif
