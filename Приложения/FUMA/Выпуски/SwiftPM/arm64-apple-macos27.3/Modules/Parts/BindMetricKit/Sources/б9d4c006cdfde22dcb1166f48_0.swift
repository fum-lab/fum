// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import MetricKit
import StateReporting

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б9d4c006cdfde22dcb1166f48_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("MetricKit.MetricManager.ReportedState.stableMetadata(MetricManager.ReportedState)", "[String : StateReporting.ReportableMetadataValue]", "{ $0.stableMetadata } as @Sendable (MetricManager.ReportedState) -> [String : StateReporting.ReportableMetadataValue]", { $0.stableMetadata } as @Sendable (MetricManager.ReportedState) -> [String : StateReporting.ReportableMetadataValue], зависимости: ["StateReporting"])
    }
}
#endif
