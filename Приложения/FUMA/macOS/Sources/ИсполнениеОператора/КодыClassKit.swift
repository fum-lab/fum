// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import ClassKit
import Foundation

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыClassKit() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("ClassKit.CLSBinaryValueType.rawValue(CLSBinaryValueType)", "Int", "{ $0.rawValue } as @Sendable (CLSBinaryValueType) -> Int", { $0.rawValue } as @Sendable (CLSBinaryValueType) -> Int)
        добавить("ClassKit.CLSContextType.rawValue(CLSContextType)", "Int", "{ $0.rawValue } as @Sendable (CLSContextType) -> Int", { $0.rawValue } as @Sendable (CLSContextType) -> Int)
        добавить("ClassKit.CLSError.Code.rawValue(CLSError.Code)", "Int", "{ $0.rawValue } as @Sendable (CLSError.Code) -> Int", { $0.rawValue } as @Sendable (CLSError.Code) -> Int)
        добавить("ClassKit.CLSProgressReportingCapability.Kind.rawValue(CLSProgressReportingCapability.Kind)", "Int", "{ $0.rawValue } as @Sendable (CLSProgressReportingCapability.Kind) -> Int", { $0.rawValue } as @Sendable (CLSProgressReportingCapability.Kind) -> Int)
    }
}
#endif
