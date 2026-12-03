// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import CoreAudio
import Foundation

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыCoreAudio() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("CoreAudio.AudioHardwarePowerHint.rawValue(AudioHardwarePowerHint)", "UInt32", "{ $0.rawValue } as @Sendable (AudioHardwarePowerHint) -> UInt32", { $0.rawValue } as @Sendable (AudioHardwarePowerHint) -> UInt32)
        добавить("CoreAudio.AudioLevelControlTransferFunction.rawValue(AudioLevelControlTransferFunction)", "UInt32", "{ $0.rawValue } as @Sendable (AudioLevelControlTransferFunction) -> UInt32", { $0.rawValue } as @Sendable (AudioLevelControlTransferFunction) -> UInt32)
        добавить("CoreAudio.CATapMuteBehavior.rawValue(CATapMuteBehavior)", "Int", "{ $0.rawValue } as @Sendable (CATapMuteBehavior) -> Int", { $0.rawValue } as @Sendable (CATapMuteBehavior) -> Int)
    }
}
#endif
