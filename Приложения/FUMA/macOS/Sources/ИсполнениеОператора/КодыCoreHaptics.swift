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
        добавить("CoreHaptics.CHHapticDynamicParameter.ID.rawValue(CHHapticDynamicParameter.ID)", "String", "{ $0.rawValue } as @Sendable (CHHapticDynamicParameter.ID) -> String", { $0.rawValue } as @Sendable (CHHapticDynamicParameter.ID) -> String)
        добавить("CoreHaptics.CHHapticEngine.FinishedAction.rawValue(CHHapticEngine.FinishedAction)", "Int", "{ $0.rawValue } as @Sendable (CHHapticEngine.FinishedAction) -> Int", { $0.rawValue } as @Sendable (CHHapticEngine.FinishedAction) -> Int)
        добавить("CoreHaptics.CHHapticEngine.StoppedReason.rawValue(CHHapticEngine.StoppedReason)", "Int", "{ $0.rawValue } as @Sendable (CHHapticEngine.StoppedReason) -> Int", { $0.rawValue } as @Sendable (CHHapticEngine.StoppedReason) -> Int)
        добавить("CoreHaptics.CHHapticError.Code.rawValue(CHHapticError.Code)", "Int", "{ $0.rawValue } as @Sendable (CHHapticError.Code) -> Int", { $0.rawValue } as @Sendable (CHHapticError.Code) -> Int)
        добавить("CoreHaptics.CHHapticEvent.EventType.rawValue(CHHapticEvent.EventType)", "String", "{ $0.rawValue } as @Sendable (CHHapticEvent.EventType) -> String", { $0.rawValue } as @Sendable (CHHapticEvent.EventType) -> String)
        добавить("CoreHaptics.CHHapticEvent.ParameterID.rawValue(CHHapticEvent.ParameterID)", "String", "{ $0.rawValue } as @Sendable (CHHapticEvent.ParameterID) -> String", { $0.rawValue } as @Sendable (CHHapticEvent.ParameterID) -> String)
        добавить("CoreHaptics.CHHapticPattern.Key.rawValue(CHHapticPattern.Key)", "String", "{ $0.rawValue } as @Sendable (CHHapticPattern.Key) -> String", { $0.rawValue } as @Sendable (CHHapticPattern.Key) -> String)
    }
}
#endif
