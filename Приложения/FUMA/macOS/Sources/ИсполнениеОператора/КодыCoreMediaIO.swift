// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import CoreMediaIO
import Foundation

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыCoreMediaIO() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("CoreMediaIO.CMIOExtensionProperty.rawValue(CMIOExtensionProperty)", "String", "{ $0.rawValue } as @Sendable (CMIOExtensionProperty) -> String", { $0.rawValue } as @Sendable (CMIOExtensionProperty) -> String)
        добавить("CoreMediaIO.CMIOExtensionStream.ClockType.rawValue(CMIOExtensionStream.ClockType)", "Int", "{ $0.rawValue } as @Sendable (CMIOExtensionStream.ClockType) -> Int", { $0.rawValue } as @Sendable (CMIOExtensionStream.ClockType) -> Int)
        добавить("CoreMediaIO.CMIOExtensionStream.Direction.rawValue(CMIOExtensionStream.Direction)", "Int", "{ $0.rawValue } as @Sendable (CMIOExtensionStream.Direction) -> Int", { $0.rawValue } as @Sendable (CMIOExtensionStream.Direction) -> Int)
        добавить("CoreMediaIO.CMIOExtensionStream.DiscontinuityFlags.rawValue(CMIOExtensionStream.DiscontinuityFlags)", "UInt32", "{ $0.rawValue } as @Sendable (CMIOExtensionStream.DiscontinuityFlags) -> UInt32", { $0.rawValue } as @Sendable (CMIOExtensionStream.DiscontinuityFlags) -> UInt32)
    }
}
#endif
