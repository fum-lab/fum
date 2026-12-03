// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Foundation
import QuartzCore

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыQuartzCore() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("QuartzCore.CAAutoresizingMask.rawValue(CAAutoresizingMask)", "UInt32", "{ $0.rawValue } as @Sendable (CAAutoresizingMask) -> UInt32", { $0.rawValue } as @Sendable (CAAutoresizingMask) -> UInt32)
        добавить("QuartzCore.CAConstraintAttribute.rawValue(CAConstraintAttribute)", "Int32", "{ $0.rawValue } as @Sendable (CAConstraintAttribute) -> Int32", { $0.rawValue } as @Sendable (CAConstraintAttribute) -> Int32)
        добавить("QuartzCore.CACornerMask.rawValue(CACornerMask)", "UInt", "{ $0.rawValue } as @Sendable (CACornerMask) -> UInt", { $0.rawValue } as @Sendable (CACornerMask) -> UInt)
        добавить("QuartzCore.CAEdgeAntialiasingMask.rawValue(CAEdgeAntialiasingMask)", "UInt32", "{ $0.rawValue } as @Sendable (CAEdgeAntialiasingMask) -> UInt32", { $0.rawValue } as @Sendable (CAEdgeAntialiasingMask) -> UInt32)
    }
}
#endif
