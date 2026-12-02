// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Dispatch
import Foundation

extension КаталогAPI {
    mutating func б14271e13a5a1a73278c18456() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Dispatch.DispatchSource.resume(DispatchSource)", "Void", "{ $0.resume() } as @Sendable (DispatchSource) -> Void", { $0.resume() } as @Sendable (DispatchSource) -> Void)
        добавить("Dispatch.DispatchSource.suspend(DispatchSource)", "Void", "{ $0.suspend() } as @Sendable (DispatchSource) -> Void", { $0.suspend() } as @Sendable (DispatchSource) -> Void)
        добавить("Dispatch.dispatch_allow_send_signals(Int32)", "Int32", "Dispatch.dispatch_allow_send_signals as @Sendable (Int32) -> Int32", Dispatch.dispatch_allow_send_signals as @Sendable (Int32) -> Int32)
    }
}
