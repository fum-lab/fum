// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import CoreTelephony
import Foundation

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыCoreTelephony() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("CoreTelephony.CTCellularDataRestrictedState.rawValue(CTCellularDataRestrictedState)", "UInt", "{ $0.rawValue } as @Sendable (CTCellularDataRestrictedState) -> UInt", { $0.rawValue } as @Sendable (CTCellularDataRestrictedState) -> UInt)
        добавить("CoreTelephony.CTCellularPlanCapability.rawValue(CTCellularPlanCapability)", "Int", "{ $0.rawValue } as @Sendable (CTCellularPlanCapability) -> Int", { $0.rawValue } as @Sendable (CTCellularPlanCapability) -> Int)
        добавить("CoreTelephony.CTCellularPlanProvisioningAddPlanResult.rawValue(CTCellularPlanProvisioningAddPlanResult)", "UInt", "{ $0.rawValue } as @Sendable (CTCellularPlanProvisioningAddPlanResult) -> UInt", { $0.rawValue } as @Sendable (CTCellularPlanProvisioningAddPlanResult) -> UInt)
    }
}
#endif
