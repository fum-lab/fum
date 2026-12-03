// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import EventKit
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б964dfedb3068a714190ef2a7_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("EventKit.EKAlarm.emailAddress(EKAlarm)", "String?", "{ $0.emailAddress } as @MainActor @Sendable (EKAlarm) -> String?", { $0.emailAddress } as @MainActor @Sendable (EKAlarm) -> String?, главныйАктор: true)
        добавитьИзменение("EventKit.EKAlarm.emailAddress(EKAlarm,String?) set", "Void", "{ $0.emailAddress = $1 } as @MainActor @Sendable (inout EKAlarm, String?) -> Void", { $0.emailAddress = $1 } as @MainActor @Sendable (inout EKAlarm, String?) -> Void, главныйАктор: true)
        добавить("EventKit.EKAlarm.soundName(EKAlarm)", "String?", "{ $0.soundName } as @MainActor @Sendable (EKAlarm) -> String?", { $0.soundName } as @MainActor @Sendable (EKAlarm) -> String?, главныйАктор: true)
        добавитьИзменение("EventKit.EKAlarm.soundName(EKAlarm,String?) set", "Void", "{ $0.soundName = $1 } as @MainActor @Sendable (inout EKAlarm, String?) -> Void", { $0.soundName = $1 } as @MainActor @Sendable (inout EKAlarm, String?) -> Void, главныйАктор: true)
        добавить("EventKit.EKAlarm.type(EKAlarm)", "EKAlarmType", "{ $0.type } as @MainActor @Sendable (EKAlarm) -> EKAlarmType", { $0.type } as @MainActor @Sendable (EKAlarm) -> EKAlarmType, главныйАктор: true)
    }
}
#endif
