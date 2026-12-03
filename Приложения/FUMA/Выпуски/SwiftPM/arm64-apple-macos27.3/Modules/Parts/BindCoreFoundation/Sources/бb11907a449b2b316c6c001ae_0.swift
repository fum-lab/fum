// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бb11907a449b2b316c6c001ae_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreFoundation.kCFURLVolumeAvailableCapacityForImportantUsageKey() get", "CFString?", "{ CoreFoundation.kCFURLVolumeAvailableCapacityForImportantUsageKey } as @MainActor @Sendable () -> CFString?", { CoreFoundation.kCFURLVolumeAvailableCapacityForImportantUsageKey } as @MainActor @Sendable () -> CFString?, главныйАктор: true)
        добавить("CoreFoundation.kCFURLVolumeAvailableCapacityForOpportunisticUsageKey() get", "CFString?", "{ CoreFoundation.kCFURLVolumeAvailableCapacityForOpportunisticUsageKey } as @MainActor @Sendable () -> CFString?", { CoreFoundation.kCFURLVolumeAvailableCapacityForOpportunisticUsageKey } as @MainActor @Sendable () -> CFString?, главныйАктор: true)
    }
}
#endif
