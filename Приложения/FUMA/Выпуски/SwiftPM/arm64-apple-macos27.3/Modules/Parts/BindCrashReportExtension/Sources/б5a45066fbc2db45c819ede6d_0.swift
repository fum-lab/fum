// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CrashReportExtension
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б5a45066fbc2db45c819ede6d_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CrashReportExtension.BinaryImageInfo.baseAddress(BinaryImageInfo)", "UInt64", "{ $0.baseAddress } as @Sendable (BinaryImageInfo) -> UInt64", { $0.baseAddress } as @Sendable (BinaryImageInfo) -> UInt64)
        добавить("CrashReportExtension.BinaryImageInfo.path(BinaryImageInfo)", "String", "{ $0.path } as @Sendable (BinaryImageInfo) -> String", { $0.path } as @Sendable (BinaryImageInfo) -> String)
        добавить("CrashReportExtension.BinaryImageInfo.size(BinaryImageInfo)", "UInt64", "{ $0.size } as @Sendable (BinaryImageInfo) -> UInt64", { $0.size } as @Sendable (BinaryImageInfo) -> UInt64)
        добавить("CrashReportExtension.BinaryImageInfo.uuid(BinaryImageInfo)", "Foundation.UUID?", "{ $0.uuid } as @Sendable (BinaryImageInfo) -> Foundation.UUID?", { $0.uuid } as @Sendable (BinaryImageInfo) -> Foundation.UUID?)
        добавить("CrashReportExtension.CrashReason.codes(CrashReason)", "[UInt64]", "{ $0.codes } as @MainActor @Sendable (CrashReason) -> [UInt64]", { $0.codes } as @MainActor @Sendable (CrashReason) -> [UInt64], главныйАктор: true)
        добавить("CrashReportExtension.CrashReason.exception(CrashReason)", "Int32", "{ $0.exception } as @MainActor @Sendable (CrashReason) -> Int32", { $0.exception } as @MainActor @Sendable (CrashReason) -> Int32, главныйАктор: true)
        добавить("CrashReportExtension.CrashReason.init(exception:Int32,codes:[UInt64])", "CrashReason", "{ CrashReason(exception: $0, codes: $1) } as @MainActor @Sendable (Int32, [UInt64]) -> CrashReason", { CrashReason(exception: $0, codes: $1) } as @MainActor @Sendable (Int32, [UInt64]) -> CrashReason, главныйАктор: true)
        добавить("CrashReportExtension.CrashedProcess.binaryImages(CrashedProcess)", "[BinaryImageInfo]", "{ $0.binaryImages } as @MainActor @Sendable (CrashedProcess) -> [BinaryImageInfo]", { $0.binaryImages } as @MainActor @Sendable (CrashedProcess) -> [BinaryImageInfo], главныйАктор: true)
        добавить("CrashReportExtension.CrashedProcess.reason(CrashedProcess)", "CrashReason", "{ $0.reason } as @MainActor @Sendable (CrashedProcess) -> CrashReason", { $0.reason } as @MainActor @Sendable (CrashedProcess) -> CrashReason, главныйАктор: true)
        добавить("CrashReportExtension.CrashedProcess.symbolAddress(CrashedProcess,String?,String)", "UInt64", "{ $0.symbolAddress(imageName: $1, symbolName: $2) } as @MainActor @Sendable (CrashedProcess, String?, String) -> UInt64", { $0.symbolAddress(imageName: $1, symbolName: $2) } as @MainActor @Sendable (CrashedProcess, String?, String) -> UInt64, главныйАктор: true)
        добавить("CrashReportExtension.CrashedProcess.symbolicateAddress(CrashedProcess,UInt64)", "[SymbolicatedFrame]", "{ $0.symbolicateAddress($1) } as @MainActor @Sendable (CrashedProcess, UInt64) -> [SymbolicatedFrame]", { $0.symbolicateAddress($1) } as @MainActor @Sendable (CrashedProcess, UInt64) -> [SymbolicatedFrame], главныйАктор: true)
        добавить("CrashReportExtension.CrashedProcess.symbolicateAddresses(CrashedProcess,[UInt64])", "[[SymbolicatedFrame]]", "{ $0.symbolicateAddresses($1) } as @MainActor @Sendable (CrashedProcess, [UInt64]) -> [[SymbolicatedFrame]]", { $0.symbolicateAddresses($1) } as @MainActor @Sendable (CrashedProcess, [UInt64]) -> [[SymbolicatedFrame]], главныйАктор: true)
        добавить("CrashReportExtension.SymbolicatedFrame.init(symbol:String,symbolOffset:UInt64,sourceFile:String?,sourceLine:Int?,isInline:Bool)", "SymbolicatedFrame", "{ SymbolicatedFrame(symbol: $0, symbolOffset: $1, sourceFile: $2, sourceLine: $3, isInline: $4) } as @Sendable (String, UInt64, String?, Int?, Bool) -> SymbolicatedFrame", { SymbolicatedFrame(symbol: $0, symbolOffset: $1, sourceFile: $2, sourceLine: $3, isInline: $4) } as @Sendable (String, UInt64, String?, Int?, Bool) -> SymbolicatedFrame)
        добавить("CrashReportExtension.SymbolicatedFrame.isInline(SymbolicatedFrame)", "Bool", "{ $0.isInline } as @Sendable (SymbolicatedFrame) -> Bool", { $0.isInline } as @Sendable (SymbolicatedFrame) -> Bool)
        добавить("CrashReportExtension.SymbolicatedFrame.sourceFile(SymbolicatedFrame)", "String?", "{ $0.sourceFile } as @Sendable (SymbolicatedFrame) -> String?", { $0.sourceFile } as @Sendable (SymbolicatedFrame) -> String?)
        добавить("CrashReportExtension.SymbolicatedFrame.sourceLine(SymbolicatedFrame)", "Int?", "{ $0.sourceLine } as @Sendable (SymbolicatedFrame) -> Int?", { $0.sourceLine } as @Sendable (SymbolicatedFrame) -> Int?)
        добавить("CrashReportExtension.SymbolicatedFrame.symbol(SymbolicatedFrame)", "String", "{ $0.symbol } as @Sendable (SymbolicatedFrame) -> String", { $0.symbol } as @Sendable (SymbolicatedFrame) -> String)
        добавить("CrashReportExtension.SymbolicatedFrame.symbolOffset(SymbolicatedFrame)", "UInt64", "{ $0.symbolOffset } as @Sendable (SymbolicatedFrame) -> UInt64", { $0.symbolOffset } as @Sendable (SymbolicatedFrame) -> UInt64)
    }
}
#endif
