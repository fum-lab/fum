// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import ExecutionPolicy
import Foundation

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыExecutionPolicy() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("ExecutionPolicy.EPDeveloperToolStatus.rawValue(EPDeveloperToolStatus)", "Int", "{ $0.rawValue } as @Sendable (EPDeveloperToolStatus) -> Int", { $0.rawValue } as @Sendable (EPDeveloperToolStatus) -> Int)
        добавить("ExecutionPolicy.EPError.Code.rawValue(EPError.Code)", "Int", "{ $0.rawValue } as @Sendable (EPError.Code) -> Int", { $0.rawValue } as @Sendable (EPError.Code) -> Int)
    }
}
#endif
