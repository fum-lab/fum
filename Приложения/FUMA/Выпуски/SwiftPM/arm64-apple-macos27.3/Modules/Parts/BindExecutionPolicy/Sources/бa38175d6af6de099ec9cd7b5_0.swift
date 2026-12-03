// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import ExecutionPolicy
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бa38175d6af6de099ec9cd7b5_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ExecutionPolicy.EPDeveloperTool.authorizationStatus(EPDeveloperTool)", "EPDeveloperToolStatus", "{ $0.authorizationStatus } as @MainActor @Sendable (EPDeveloperTool) -> EPDeveloperToolStatus", { $0.authorizationStatus } as @MainActor @Sendable (EPDeveloperTool) -> EPDeveloperToolStatus, главныйАктор: true)
        добавить("ExecutionPolicy.EPDeveloperTool.init()", "EPDeveloperTool", "{ EPDeveloperTool() } as @MainActor @Sendable () -> EPDeveloperTool", { EPDeveloperTool() } as @MainActor @Sendable () -> EPDeveloperTool, главныйАктор: true)
        добавитьОжидание("ExecutionPolicy.EPDeveloperTool.requestAccess(EPDeveloperTool) async", "Bool", "{ await $0.requestAccess() } as @MainActor @Sendable (EPDeveloperTool) async -> Bool", { await $0.requestAccess() } as @MainActor @Sendable (EPDeveloperTool) async -> Bool, главныйАктор: true)
        добавить("ExecutionPolicy.EPDeveloperToolStatus.!=(EPDeveloperToolStatus,EPDeveloperToolStatus)", "Bool", "{ $0 != $1 } as @Sendable (EPDeveloperToolStatus, EPDeveloperToolStatus) -> Bool", { $0 != $1 } as @Sendable (EPDeveloperToolStatus, EPDeveloperToolStatus) -> Bool)
        добавить("ExecutionPolicy.EPDeveloperToolStatus.authorized()", "EPDeveloperToolStatus", "{ EPDeveloperToolStatus.authorized } as @Sendable () -> EPDeveloperToolStatus", { EPDeveloperToolStatus.authorized } as @Sendable () -> EPDeveloperToolStatus)
        добавить("ExecutionPolicy.EPDeveloperToolStatus.denied()", "EPDeveloperToolStatus", "{ EPDeveloperToolStatus.denied } as @Sendable () -> EPDeveloperToolStatus", { EPDeveloperToolStatus.denied } as @Sendable () -> EPDeveloperToolStatus)
        добавить("ExecutionPolicy.EPDeveloperToolStatus.hashValue(EPDeveloperToolStatus)", "Int", "{ $0.hashValue } as @Sendable (EPDeveloperToolStatus) -> Int", { $0.hashValue } as @Sendable (EPDeveloperToolStatus) -> Int)
        добавить("ExecutionPolicy.EPDeveloperToolStatus.init(rawValue:Int)", "EPDeveloperToolStatus?", "{ EPDeveloperToolStatus(rawValue: $0) } as @Sendable (Int) -> EPDeveloperToolStatus?", { EPDeveloperToolStatus(rawValue: $0) } as @Sendable (Int) -> EPDeveloperToolStatus?)
        добавить("ExecutionPolicy.EPDeveloperToolStatus.notDetermined()", "EPDeveloperToolStatus", "{ EPDeveloperToolStatus.notDetermined } as @Sendable () -> EPDeveloperToolStatus", { EPDeveloperToolStatus.notDetermined } as @Sendable () -> EPDeveloperToolStatus)
        добавить("ExecutionPolicy.EPDeveloperToolStatus.restricted()", "EPDeveloperToolStatus", "{ EPDeveloperToolStatus.restricted } as @Sendable () -> EPDeveloperToolStatus", { EPDeveloperToolStatus.restricted } as @Sendable () -> EPDeveloperToolStatus)
        добавить("ExecutionPolicy.EPError.!=(EPError,EPError)", "Bool", "{ $0 != $1 } as @Sendable (EPError, EPError) -> Bool", { $0 != $1 } as @Sendable (EPError, EPError) -> Bool)
        добавить("ExecutionPolicy.EPError.==(EPError,EPError)", "Bool", "{ $0 == $1 } as @Sendable (EPError, EPError) -> Bool", { $0 == $1 } as @Sendable (EPError, EPError) -> Bool)
        добавить("ExecutionPolicy.EPError.Code.!=(EPError.Code,EPError.Code)", "Bool", "{ $0 != $1 } as @Sendable (EPError.Code, EPError.Code) -> Bool", { $0 != $1 } as @Sendable (EPError.Code, EPError.Code) -> Bool)
        добавить("ExecutionPolicy.EPError.Code.generic()", "EPError.Code", "{ EPError.Code.generic } as @Sendable () -> EPError.Code", { EPError.Code.generic } as @Sendable () -> EPError.Code)
        добавить("ExecutionPolicy.EPError.Code.hashValue(EPError.Code)", "Int", "{ $0.hashValue } as @Sendable (EPError.Code) -> Int", { $0.hashValue } as @Sendable (EPError.Code) -> Int)
        добавить("ExecutionPolicy.EPError.Code.init(rawValue:Int)", "EPError.Code?", "{ EPError.Code(rawValue: $0) } as @Sendable (Int) -> EPError.Code?", { EPError.Code(rawValue: $0) } as @Sendable (Int) -> EPError.Code?)
        добавить("ExecutionPolicy.EPError.Code.notADeveloperTool()", "EPError.Code", "{ EPError.Code.notADeveloperTool } as @Sendable () -> EPError.Code", { EPError.Code.notADeveloperTool } as @Sendable () -> EPError.Code)
        добавить("ExecutionPolicy.EPError.errorCode(EPError)", "Int", "{ $0.errorCode } as @Sendable (EPError) -> Int", { $0.errorCode } as @Sendable (EPError) -> Int)
        добавить("ExecutionPolicy.EPError.errorDomain()", "String", "{ EPError.errorDomain } as @Sendable () -> String", { EPError.errorDomain } as @Sendable () -> String)
        добавить("ExecutionPolicy.EPError.generic()", "EPError.Code", "{ EPError.generic } as @Sendable () -> EPError.Code", { EPError.generic } as @Sendable () -> EPError.Code)
        добавить("ExecutionPolicy.EPError.hashValue(EPError)", "Int", "{ $0.hashValue } as @Sendable (EPError) -> Int", { $0.hashValue } as @Sendable (EPError) -> Int)
        добавить("ExecutionPolicy.EPError.localizedDescription(EPError)", "String", "{ $0.localizedDescription } as @Sendable (EPError) -> String", { $0.localizedDescription } as @Sendable (EPError) -> String)
        добавить("ExecutionPolicy.EPError.notADeveloperTool()", "EPError.Code", "{ EPError.notADeveloperTool } as @Sendable () -> EPError.Code", { EPError.notADeveloperTool } as @Sendable () -> EPError.Code)
        добавить("ExecutionPolicy.EPErrorDomain() get", "String", "{ ExecutionPolicy.EPErrorDomain } as @Sendable () -> String", { ExecutionPolicy.EPErrorDomain } as @Sendable () -> String)
        добавить("ExecutionPolicy.EPExecutionPolicy.addException(EPExecutionPolicy,Foundation.URL) throws", "Void", "{ try $0.addException(for: $1) } as @MainActor @Sendable (EPExecutionPolicy, Foundation.URL) throws -> Void", { try $0.addException(for: $1) } as @MainActor @Sendable (EPExecutionPolicy, Foundation.URL) throws -> Void, главныйАктор: true)
        добавить("ExecutionPolicy.EPExecutionPolicy.init()", "EPExecutionPolicy", "{ EPExecutionPolicy() } as @MainActor @Sendable () -> EPExecutionPolicy", { EPExecutionPolicy() } as @MainActor @Sendable () -> EPExecutionPolicy, главныйАктор: true)
    }
}
#endif
