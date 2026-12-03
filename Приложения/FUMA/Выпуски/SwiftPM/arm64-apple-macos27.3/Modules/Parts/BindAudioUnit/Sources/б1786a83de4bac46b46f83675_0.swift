// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AudioUnit
import Foundation
import var AudioUnit.AUDIO_UNIT_VERSION

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б1786a83de4bac46b46f83675_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AudioUnit.AUDIO_UNIT_VERSION() get", "Int32", "{ AUDIO_UNIT_VERSION } as @Sendable () -> Int32", { AUDIO_UNIT_VERSION } as @Sendable () -> Int32, зависимости: ["var AudioUnit.AUDIO_UNIT_VERSION"])
    }
}
#endif
