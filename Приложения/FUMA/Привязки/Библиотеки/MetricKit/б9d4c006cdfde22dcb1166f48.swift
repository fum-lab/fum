// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import MetricKit
import StateReporting

extension КаталогAPI {
    mutating func б9d4c006cdfde22dcb1166f48() {
        часть0()
    }

    private mutating func часть0() {
        добавить("MetricKit.MetricManager.ReportedState.stableMetadata(MetricManager.ReportedState)", "[String : StateReporting.ReportableMetadataValue]", "{ $0.stableMetadata } as @Sendable (MetricManager.ReportedState) -> [String : StateReporting.ReportableMetadataValue]", { $0.stableMetadata } as @Sendable (MetricManager.ReportedState) -> [String : StateReporting.ReportableMetadataValue], зависимости: ["StateReporting"])
    }
}
