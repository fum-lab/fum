// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import CoreHaptics
import Foundation

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыCoreHaptics() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("CoreHaptics.CHHapticEngine.FinishedAction.rawValue(CHHapticEngine.FinishedAction)", "Int", "{ $0.rawValue } as @Sendable (CHHapticEngine.FinishedAction) -> Int", { $0.rawValue } as @Sendable (CHHapticEngine.FinishedAction) -> Int)
        добавить("CoreHaptics.CHHapticEngine.StoppedReason.rawValue(CHHapticEngine.StoppedReason)", "Int", "{ $0.rawValue } as @Sendable (CHHapticEngine.StoppedReason) -> Int", { $0.rawValue } as @Sendable (CHHapticEngine.StoppedReason) -> Int)
        добавить("CoreHaptics.CHHapticError.Code.rawValue(CHHapticError.Code)", "Int", "{ $0.rawValue } as @Sendable (CHHapticError.Code) -> Int", { $0.rawValue } as @Sendable (CHHapticError.Code) -> Int)
    }
}
#endif
