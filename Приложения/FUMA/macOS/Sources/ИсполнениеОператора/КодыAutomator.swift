// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Automator
import Foundation

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыAutomator() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("Automator.AMError.Code.rawValue(AMError.Code)", "Int", "{ $0.rawValue } as @Sendable (AMError.Code) -> Int", { $0.rawValue } as @Sendable (AMError.Code) -> Int)
        добавить("Automator.AMLogLevel.rawValue(AMLogLevel)", "UInt", "{ $0.rawValue } as @Sendable (AMLogLevel) -> UInt", { $0.rawValue } as @Sendable (AMLogLevel) -> UInt)
    }
}
#endif
