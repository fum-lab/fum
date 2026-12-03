// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import CoreAudioKit
import Foundation

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыCoreAudioKit() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("CoreAudioKit.AUGenericViewDisplayFlags.rawValue(AUGenericViewDisplayFlags)", "UInt32", "{ $0.rawValue } as @Sendable (AUGenericViewDisplayFlags) -> UInt32", { $0.rawValue } as @Sendable (AUGenericViewDisplayFlags) -> UInt32)
    }
}
#endif
