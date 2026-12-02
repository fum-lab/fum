// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import libkern

extension КаталогAPI {
    mutating func модуль840() {
        часть0()
    }

    private mutating func часть0() {
        добавить("libkern.OSPrintBacktrace()", "Void", "libkern.OSPrintBacktrace as @Sendable () -> Void", libkern.OSPrintBacktrace as @Sendable () -> Void)
        добавить("libkern.OSTYPES_K64_REV() get", "Int32", "{ libkern.OSTYPES_K64_REV } as @Sendable () -> Int32", { libkern.OSTYPES_K64_REV } as @Sendable () -> Int32)
        добавить("libkern.OSThermalPressureLevel.!=(OSThermalPressureLevel,OSThermalPressureLevel)", "Bool", "{ $0 != $1 } as @Sendable (OSThermalPressureLevel, OSThermalPressureLevel) -> Bool", { $0 != $1 } as @Sendable (OSThermalPressureLevel, OSThermalPressureLevel) -> Bool)
        добавить("libkern.OSThermalPressureLevel.hashValue(OSThermalPressureLevel)", "Int", "{ $0.hashValue } as @Sendable (OSThermalPressureLevel) -> Int", { $0.hashValue } as @Sendable (OSThermalPressureLevel) -> Int)
        добавить("libkern.OSThermalPressureLevel.init(UInt32)", "OSThermalPressureLevel", "{ OSThermalPressureLevel($0) } as @Sendable (UInt32) -> OSThermalPressureLevel", { OSThermalPressureLevel($0) } as @Sendable (UInt32) -> OSThermalPressureLevel)
        добавить("libkern.OSThermalPressureLevel.init(rawValue:UInt32)", "OSThermalPressureLevel", "{ OSThermalPressureLevel(rawValue: $0) } as @Sendable (UInt32) -> OSThermalPressureLevel", { OSThermalPressureLevel(rawValue: $0) } as @Sendable (UInt32) -> OSThermalPressureLevel)
        добавить("libkern.OSThermalPressureLevel.rawValue(OSThermalPressureLevel)", "UInt32", "{ $0.rawValue } as @Sendable (OSThermalPressureLevel) -> UInt32", { $0.rawValue } as @Sendable (OSThermalPressureLevel) -> UInt32)
        добавить("libkern.kCacheFunctionFlushDcache() get", "Int32", "{ libkern.kCacheFunctionFlushDcache } as @Sendable () -> Int32", { libkern.kCacheFunctionFlushDcache } as @Sendable () -> Int32)
        добавить("libkern.kCacheFunctionPrepareForExecution() get", "Int32", "{ libkern.kCacheFunctionPrepareForExecution } as @Sendable () -> Int32", { libkern.kCacheFunctionPrepareForExecution } as @Sendable () -> Int32)
        добавить("libkern.kIOKitPersonalitiesKey() get", "String", "{ libkern.kIOKitPersonalitiesKey } as @Sendable () -> String", { libkern.kIOKitPersonalitiesKey } as @Sendable () -> String)
        добавить("libkern.kIOPersonalityPublisherKey() get", "String", "{ libkern.kIOPersonalityPublisherKey } as @Sendable () -> String", { libkern.kIOPersonalityPublisherKey } as @Sendable () -> String)
        добавить("libkern.kOSBundleAllowUserLoadKey() get", "String", "{ libkern.kOSBundleAllowUserLoadKey } as @Sendable () -> String", { libkern.kOSBundleAllowUserLoadKey } as @Sendable () -> String)
        добавить("libkern.kOSBundleAllowUserTerminateKey() get", "String", "{ libkern.kOSBundleAllowUserTerminateKey } as @Sendable () -> String", { libkern.kOSBundleAllowUserTerminateKey } as @Sendable () -> String)
        добавить("libkern.kOSBundleCompatibleVersionKey() get", "String", "{ libkern.kOSBundleCompatibleVersionKey } as @Sendable () -> String", { libkern.kOSBundleCompatibleVersionKey } as @Sendable () -> String)
        добавить("libkern.kOSBundleDebugLevelKey() get", "String", "{ libkern.kOSBundleDebugLevelKey } as @Sendable () -> String", { libkern.kOSBundleDebugLevelKey } as @Sendable () -> String)
        добавить("libkern.kOSBundleEnableKextLoggingKey() get", "String", "{ libkern.kOSBundleEnableKextLoggingKey } as @Sendable () -> String", { libkern.kOSBundleEnableKextLoggingKey } as @Sendable () -> String)
        добавить("libkern.kOSBundleIsInterfaceKey() get", "String", "{ libkern.kOSBundleIsInterfaceKey } as @Sendable () -> String", { libkern.kOSBundleIsInterfaceKey } as @Sendable () -> String)
        добавить("libkern.kOSBundleLibrariesKey() get", "String", "{ libkern.kOSBundleLibrariesKey } as @Sendable () -> String", { libkern.kOSBundleLibrariesKey } as @Sendable () -> String)
        добавить("libkern.kOSBundleRequireExplicitLoadKey() get", "String", "{ libkern.kOSBundleRequireExplicitLoadKey } as @Sendable () -> String", { libkern.kOSBundleRequireExplicitLoadKey } as @Sendable () -> String)
        добавить("libkern.kOSBundleRequiredConsole() get", "String", "{ libkern.kOSBundleRequiredConsole } as @Sendable () -> String", { libkern.kOSBundleRequiredConsole } as @Sendable () -> String)
        добавить("libkern.kOSBundleRequiredDriverKit() get", "String", "{ libkern.kOSBundleRequiredDriverKit } as @Sendable () -> String", { libkern.kOSBundleRequiredDriverKit } as @Sendable () -> String)
        добавить("libkern.kOSBundleRequiredKey() get", "String", "{ libkern.kOSBundleRequiredKey } as @Sendable () -> String", { libkern.kOSBundleRequiredKey } as @Sendable () -> String)
        добавить("libkern.kOSBundleRequiredLocalRoot() get", "String", "{ libkern.kOSBundleRequiredLocalRoot } as @Sendable () -> String", { libkern.kOSBundleRequiredLocalRoot } as @Sendable () -> String)
        добавить("libkern.kOSBundleRequiredNetworkRoot() get", "String", "{ libkern.kOSBundleRequiredNetworkRoot } as @Sendable () -> String", { libkern.kOSBundleRequiredNetworkRoot } as @Sendable () -> String)
        добавить("libkern.kOSBundleRequiredRoot() get", "String", "{ libkern.kOSBundleRequiredRoot } as @Sendable () -> String", { libkern.kOSBundleRequiredRoot } as @Sendable () -> String)
        добавить("libkern.kOSBundleRequiredSafeBoot() get", "String", "{ libkern.kOSBundleRequiredSafeBoot } as @Sendable () -> String", { libkern.kOSBundleRequiredSafeBoot } as @Sendable () -> String)
        добавить("libkern.kOSBundleSharedExecutableIdentifierKey() get", "String", "{ libkern.kOSBundleSharedExecutableIdentifierKey } as @Sendable () -> String", { libkern.kOSBundleSharedExecutableIdentifierKey } as @Sendable () -> String)
        добавить("libkern.kOSKernelResourceKey() get", "String", "{ libkern.kOSKernelResourceKey } as @Sendable () -> String", { libkern.kOSKernelResourceKey } as @Sendable () -> String)
        добавить("libkern.kOSKextBundlePackageTypeDriverKit() get", "String", "{ libkern.kOSKextBundlePackageTypeDriverKit } as @Sendable () -> String", { libkern.kOSKextBundlePackageTypeDriverKit } as @Sendable () -> String)
        добавить("libkern.kOSKextBundlePackageTypeKext() get", "String", "{ libkern.kOSKextBundlePackageTypeKext } as @Sendable () -> String", { libkern.kOSKextBundlePackageTypeKext } as @Sendable () -> String)
        добавить("libkern.kOSKextKernelIdentifier() get", "String", "{ libkern.kOSKextKernelIdentifier } as @Sendable () -> String", { libkern.kOSKextKernelIdentifier } as @Sendable () -> String)
        добавить("libkern.kOSKextVariantOverrideKey() get", "String", "{ libkern.kOSKextVariantOverrideKey } as @Sendable () -> String", { libkern.kOSKextVariantOverrideKey } as @Sendable () -> String)
        добавить("libkern.kOSMutableSegmentCopy() get", "String", "{ libkern.kOSMutableSegmentCopy } as @Sendable () -> String", { libkern.kOSMutableSegmentCopy } as @Sendable () -> String)
        добавить("libkern.kOSReturnSuccess() get", "Int32", "{ libkern.kOSReturnSuccess } as @Sendable () -> Int32", { libkern.kOSReturnSuccess } as @Sendable () -> Int32)
        добавить("libkern.kOSThermalPressureLevelHeavy() get", "OSThermalPressureLevel", "{ libkern.kOSThermalPressureLevelHeavy } as @Sendable () -> OSThermalPressureLevel", { libkern.kOSThermalPressureLevelHeavy } as @Sendable () -> OSThermalPressureLevel)
        добавить("libkern.kOSThermalPressureLevelModerate() get", "OSThermalPressureLevel", "{ libkern.kOSThermalPressureLevelModerate } as @Sendable () -> OSThermalPressureLevel", { libkern.kOSThermalPressureLevelModerate } as @Sendable () -> OSThermalPressureLevel)
        добавить("libkern.kOSThermalPressureLevelNominal() get", "OSThermalPressureLevel", "{ libkern.kOSThermalPressureLevelNominal } as @Sendable () -> OSThermalPressureLevel", { libkern.kOSThermalPressureLevelNominal } as @Sendable () -> OSThermalPressureLevel)
        добавить("libkern.kOSThermalPressureLevelSleeping() get", "OSThermalPressureLevel", "{ libkern.kOSThermalPressureLevelSleeping } as @Sendable () -> OSThermalPressureLevel", { libkern.kOSThermalPressureLevelSleeping } as @Sendable () -> OSThermalPressureLevel)
        добавить("libkern.kOSThermalPressureLevelTrapping() get", "OSThermalPressureLevel", "{ libkern.kOSThermalPressureLevelTrapping } as @Sendable () -> OSThermalPressureLevel", { libkern.kOSThermalPressureLevelTrapping } as @Sendable () -> OSThermalPressureLevel)
    }
}
