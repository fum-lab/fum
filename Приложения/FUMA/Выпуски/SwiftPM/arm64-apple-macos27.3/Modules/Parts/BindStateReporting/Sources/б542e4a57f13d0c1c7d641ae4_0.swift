// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import StateReporting

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б542e4a57f13d0c1c7d641ae4_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("StateReporting.ReportableMetadataValue.!=(ReportableMetadataValue,ReportableMetadataValue)", "Bool", "{ $0 != $1 } as @Sendable (ReportableMetadataValue, ReportableMetadataValue) -> Bool", { $0 != $1 } as @Sendable (ReportableMetadataValue, ReportableMetadataValue) -> Bool)
        добавить("StateReporting.ReportableMetadataValue.==(ReportableMetadataValue,ReportableMetadataValue)", "Bool", "{ $0 == $1 } as @Sendable (ReportableMetadataValue, ReportableMetadataValue) -> Bool", { $0 == $1 } as @Sendable (ReportableMetadataValue, ReportableMetadataValue) -> Bool)
        добавить("StateReporting.ReportableMetadataValue.date(Foundation.Date)", "ReportableMetadataValue", "{ ReportableMetadataValue.date($0) } as @Sendable (Foundation.Date) -> ReportableMetadataValue", { ReportableMetadataValue.date($0) } as @Sendable (Foundation.Date) -> ReportableMetadataValue)
        добавить("StateReporting.ReportableMetadataValue.floatingPoint(Double)", "ReportableMetadataValue", "{ ReportableMetadataValue.floatingPoint($0) } as @Sendable (Double) -> ReportableMetadataValue", { ReportableMetadataValue.floatingPoint($0) } as @Sendable (Double) -> ReportableMetadataValue)
        добавить("StateReporting.ReportableMetadataValue.hashValue(ReportableMetadataValue)", "Int", "{ $0.hashValue } as @Sendable (ReportableMetadataValue) -> Int", { $0.hashValue } as @Sendable (ReportableMetadataValue) -> Int)
        добавить("StateReporting.ReportableMetadataValue.init(Bool)", "ReportableMetadataValue", "{ ReportableMetadataValue($0) } as @Sendable (Bool) -> ReportableMetadataValue", { ReportableMetadataValue($0) } as @Sendable (Bool) -> ReportableMetadataValue)
        добавить("StateReporting.ReportableMetadataValue.init(CGFloat)", "ReportableMetadataValue", "{ ReportableMetadataValue($0) } as @Sendable (CGFloat) -> ReportableMetadataValue", { ReportableMetadataValue($0) } as @Sendable (CGFloat) -> ReportableMetadataValue)
        добавить("StateReporting.ReportableMetadataValue.init(Double)", "ReportableMetadataValue", "{ ReportableMetadataValue($0) } as @Sendable (Double) -> ReportableMetadataValue", { ReportableMetadataValue($0) } as @Sendable (Double) -> ReportableMetadataValue)
        добавить("StateReporting.ReportableMetadataValue.init(Float)", "ReportableMetadataValue", "{ ReportableMetadataValue($0) } as @Sendable (Float) -> ReportableMetadataValue", { ReportableMetadataValue($0) } as @Sendable (Float) -> ReportableMetadataValue)
        добавить("StateReporting.ReportableMetadataValue.init(Foundation.Date)", "ReportableMetadataValue", "{ ReportableMetadataValue($0) } as @Sendable (Foundation.Date) -> ReportableMetadataValue", { ReportableMetadataValue($0) } as @Sendable (Foundation.Date) -> ReportableMetadataValue)
        добавить("StateReporting.ReportableMetadataValue.init(Int)", "ReportableMetadataValue", "{ ReportableMetadataValue($0) } as @Sendable (Int) -> ReportableMetadataValue", { ReportableMetadataValue($0) } as @Sendable (Int) -> ReportableMetadataValue)
        добавить("StateReporting.ReportableMetadataValue.init(Int16)", "ReportableMetadataValue", "{ ReportableMetadataValue($0) } as @Sendable (Int16) -> ReportableMetadataValue", { ReportableMetadataValue($0) } as @Sendable (Int16) -> ReportableMetadataValue)
        добавить("StateReporting.ReportableMetadataValue.init(Int32)", "ReportableMetadataValue", "{ ReportableMetadataValue($0) } as @Sendable (Int32) -> ReportableMetadataValue", { ReportableMetadataValue($0) } as @Sendable (Int32) -> ReportableMetadataValue)
        добавить("StateReporting.ReportableMetadataValue.init(Int64)", "ReportableMetadataValue", "{ ReportableMetadataValue($0) } as @Sendable (Int64) -> ReportableMetadataValue", { ReportableMetadataValue($0) } as @Sendable (Int64) -> ReportableMetadataValue)
        добавить("StateReporting.ReportableMetadataValue.init(Int8)", "ReportableMetadataValue", "{ ReportableMetadataValue($0) } as @Sendable (Int8) -> ReportableMetadataValue", { ReportableMetadataValue($0) } as @Sendable (Int8) -> ReportableMetadataValue)
        добавить("StateReporting.ReportableMetadataValue.init(String)", "ReportableMetadataValue", "{ ReportableMetadataValue($0) } as @Sendable (String) -> ReportableMetadataValue", { ReportableMetadataValue($0) } as @Sendable (String) -> ReportableMetadataValue)
        добавить("StateReporting.ReportableMetadataValue.init(UInt)", "ReportableMetadataValue", "{ ReportableMetadataValue($0) } as @Sendable (UInt) -> ReportableMetadataValue", { ReportableMetadataValue($0) } as @Sendable (UInt) -> ReportableMetadataValue)
        добавить("StateReporting.ReportableMetadataValue.init(UInt16)", "ReportableMetadataValue", "{ ReportableMetadataValue($0) } as @Sendable (UInt16) -> ReportableMetadataValue", { ReportableMetadataValue($0) } as @Sendable (UInt16) -> ReportableMetadataValue)
        добавить("StateReporting.ReportableMetadataValue.init(UInt32)", "ReportableMetadataValue", "{ ReportableMetadataValue($0) } as @Sendable (UInt32) -> ReportableMetadataValue", { ReportableMetadataValue($0) } as @Sendable (UInt32) -> ReportableMetadataValue)
        добавить("StateReporting.ReportableMetadataValue.init(UInt64)", "ReportableMetadataValue", "{ ReportableMetadataValue($0) } as @Sendable (UInt64) -> ReportableMetadataValue", { ReportableMetadataValue($0) } as @Sendable (UInt64) -> ReportableMetadataValue)
        добавить("StateReporting.ReportableMetadataValue.init(UInt8)", "ReportableMetadataValue", "{ ReportableMetadataValue($0) } as @Sendable (UInt8) -> ReportableMetadataValue", { ReportableMetadataValue($0) } as @Sendable (UInt8) -> ReportableMetadataValue)
        добавить("StateReporting.ReportableMetadataValue.string(String)", "ReportableMetadataValue", "{ ReportableMetadataValue.string($0) } as @Sendable (String) -> ReportableMetadataValue", { ReportableMetadataValue.string($0) } as @Sendable (String) -> ReportableMetadataValue)
    }
}
#endif
