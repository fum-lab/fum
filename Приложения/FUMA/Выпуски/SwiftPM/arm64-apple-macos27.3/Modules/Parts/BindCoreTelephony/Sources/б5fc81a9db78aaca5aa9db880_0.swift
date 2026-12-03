// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreTelephony
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б5fc81a9db78aaca5aa9db880_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreTelephony.CTCellularDataRestrictedState.!=(CTCellularDataRestrictedState,CTCellularDataRestrictedState)", "Bool", "{ $0 != $1 } as @Sendable (CTCellularDataRestrictedState, CTCellularDataRestrictedState) -> Bool", { $0 != $1 } as @Sendable (CTCellularDataRestrictedState, CTCellularDataRestrictedState) -> Bool)
        добавить("CoreTelephony.CTCellularDataRestrictedState.hashValue(CTCellularDataRestrictedState)", "Int", "{ $0.hashValue } as @Sendable (CTCellularDataRestrictedState) -> Int", { $0.hashValue } as @Sendable (CTCellularDataRestrictedState) -> Int)
        добавить("CoreTelephony.CTCellularDataRestrictedState.init(rawValue:UInt)", "CTCellularDataRestrictedState?", "{ CTCellularDataRestrictedState(rawValue: $0) } as @Sendable (UInt) -> CTCellularDataRestrictedState?", { CTCellularDataRestrictedState(rawValue: $0) } as @Sendable (UInt) -> CTCellularDataRestrictedState?)
        добавить("CoreTelephony.CTCellularDataRestrictedState.notRestricted()", "CTCellularDataRestrictedState", "{ CTCellularDataRestrictedState.notRestricted } as @Sendable () -> CTCellularDataRestrictedState", { CTCellularDataRestrictedState.notRestricted } as @Sendable () -> CTCellularDataRestrictedState)
        добавить("CoreTelephony.CTCellularDataRestrictedState.restricted()", "CTCellularDataRestrictedState", "{ CTCellularDataRestrictedState.restricted } as @Sendable () -> CTCellularDataRestrictedState", { CTCellularDataRestrictedState.restricted } as @Sendable () -> CTCellularDataRestrictedState)
        добавить("CoreTelephony.CTCellularDataRestrictedState.restrictedStateUnknown()", "CTCellularDataRestrictedState", "{ CTCellularDataRestrictedState.restrictedStateUnknown } as @Sendable () -> CTCellularDataRestrictedState", { CTCellularDataRestrictedState.restrictedStateUnknown } as @Sendable () -> CTCellularDataRestrictedState)
        добавить("CoreTelephony.CTCellularPlanCapability.!=(CTCellularPlanCapability,CTCellularPlanCapability)", "Bool", "{ $0 != $1 } as @Sendable (CTCellularPlanCapability, CTCellularPlanCapability) -> Bool", { $0 != $1 } as @Sendable (CTCellularPlanCapability, CTCellularPlanCapability) -> Bool)
        добавить("CoreTelephony.CTCellularPlanCapability.dataAndVoice()", "CTCellularPlanCapability", "{ CTCellularPlanCapability.dataAndVoice } as @Sendable () -> CTCellularPlanCapability", { CTCellularPlanCapability.dataAndVoice } as @Sendable () -> CTCellularPlanCapability)
        добавить("CoreTelephony.CTCellularPlanCapability.dataOnly()", "CTCellularPlanCapability", "{ CTCellularPlanCapability.dataOnly } as @Sendable () -> CTCellularPlanCapability", { CTCellularPlanCapability.dataOnly } as @Sendable () -> CTCellularPlanCapability)
        добавить("CoreTelephony.CTCellularPlanCapability.hashValue(CTCellularPlanCapability)", "Int", "{ $0.hashValue } as @Sendable (CTCellularPlanCapability) -> Int", { $0.hashValue } as @Sendable (CTCellularPlanCapability) -> Int)
        добавить("CoreTelephony.CTCellularPlanCapability.init(rawValue:Int)", "CTCellularPlanCapability?", "{ CTCellularPlanCapability(rawValue: $0) } as @Sendable (Int) -> CTCellularPlanCapability?", { CTCellularPlanCapability(rawValue: $0) } as @Sendable (Int) -> CTCellularPlanCapability?)
        добавить("CoreTelephony.CTCellularPlanProvisioningAddPlanResult.!=(CTCellularPlanProvisioningAddPlanResult,CTCellularPlanProvisioningAddPlanResult)", "Bool", "{ $0 != $1 } as @Sendable (CTCellularPlanProvisioningAddPlanResult, CTCellularPlanProvisioningAddPlanResult) -> Bool", { $0 != $1 } as @Sendable (CTCellularPlanProvisioningAddPlanResult, CTCellularPlanProvisioningAddPlanResult) -> Bool)
        добавить("CoreTelephony.CTCellularPlanProvisioningAddPlanResult.cancel()", "CTCellularPlanProvisioningAddPlanResult", "{ CTCellularPlanProvisioningAddPlanResult.cancel } as @Sendable () -> CTCellularPlanProvisioningAddPlanResult", { CTCellularPlanProvisioningAddPlanResult.cancel } as @Sendable () -> CTCellularPlanProvisioningAddPlanResult)
        добавить("CoreTelephony.CTCellularPlanProvisioningAddPlanResult.fail()", "CTCellularPlanProvisioningAddPlanResult", "{ CTCellularPlanProvisioningAddPlanResult.fail } as @Sendable () -> CTCellularPlanProvisioningAddPlanResult", { CTCellularPlanProvisioningAddPlanResult.fail } as @Sendable () -> CTCellularPlanProvisioningAddPlanResult)
        добавить("CoreTelephony.CTCellularPlanProvisioningAddPlanResult.hashValue(CTCellularPlanProvisioningAddPlanResult)", "Int", "{ $0.hashValue } as @Sendable (CTCellularPlanProvisioningAddPlanResult) -> Int", { $0.hashValue } as @Sendable (CTCellularPlanProvisioningAddPlanResult) -> Int)
        добавить("CoreTelephony.CTCellularPlanProvisioningAddPlanResult.init(rawValue:UInt)", "CTCellularPlanProvisioningAddPlanResult?", "{ CTCellularPlanProvisioningAddPlanResult(rawValue: $0) } as @Sendable (UInt) -> CTCellularPlanProvisioningAddPlanResult?", { CTCellularPlanProvisioningAddPlanResult(rawValue: $0) } as @Sendable (UInt) -> CTCellularPlanProvisioningAddPlanResult?)
        добавить("CoreTelephony.CTCellularPlanProvisioningAddPlanResult.success()", "CTCellularPlanProvisioningAddPlanResult", "{ CTCellularPlanProvisioningAddPlanResult.success } as @Sendable () -> CTCellularPlanProvisioningAddPlanResult", { CTCellularPlanProvisioningAddPlanResult.success } as @Sendable () -> CTCellularPlanProvisioningAddPlanResult)
        добавить("CoreTelephony.CTCellularPlanProvisioningAddPlanResult.unknown()", "CTCellularPlanProvisioningAddPlanResult", "{ CTCellularPlanProvisioningAddPlanResult.unknown } as @Sendable () -> CTCellularPlanProvisioningAddPlanResult", { CTCellularPlanProvisioningAddPlanResult.unknown } as @Sendable () -> CTCellularPlanProvisioningAddPlanResult)
        добавить("CoreTelephony.CTError.domain(CTError)", "Int32", "{ $0.domain } as @Sendable (CTError) -> Int32", { $0.domain } as @Sendable (CTError) -> Int32)
        добавить("CoreTelephony.CTError.error(CTError)", "Int32", "{ $0.error } as @Sendable (CTError) -> Int32", { $0.error } as @Sendable (CTError) -> Int32)
        добавить("CoreTelephony.CTError.init()", "CTError", "{ CTError() } as @Sendable () -> CTError", { CTError() } as @Sendable () -> CTError)
        добавить("CoreTelephony.CTError.init(domain:Int32,error:Int32)", "CTError", "{ CTError(domain: $0, error: $1) } as @Sendable (Int32, Int32) -> CTError", { CTError(domain: $0, error: $1) } as @Sendable (Int32, Int32) -> CTError)
        добавить("CoreTelephony.kCTErrorDomainMach() get", "Int", "{ CoreTelephony.kCTErrorDomainMach } as @Sendable () -> Int", { CoreTelephony.kCTErrorDomainMach } as @Sendable () -> Int)
        добавить("CoreTelephony.kCTErrorDomainNoError() get", "Int", "{ CoreTelephony.kCTErrorDomainNoError } as @Sendable () -> Int", { CoreTelephony.kCTErrorDomainNoError } as @Sendable () -> Int)
        добавить("CoreTelephony.kCTErrorDomainPOSIX() get", "Int", "{ CoreTelephony.kCTErrorDomainPOSIX } as @Sendable () -> Int", { CoreTelephony.kCTErrorDomainPOSIX } as @Sendable () -> Int)
    }
}
#endif
