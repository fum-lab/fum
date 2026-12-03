// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AVFoundation
import CoreAudioTypes
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б03c1df023e542ed526ef2cc3_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AVFoundation.AVAssetVariant.AudioAttributes.formatIDs(AVAssetVariant.AudioAttributes)", "[CoreAudioTypes.AudioFormatID]", "{ $0.formatIDs } as @Sendable (AVAssetVariant.AudioAttributes) -> [CoreAudioTypes.AudioFormatID]", { $0.formatIDs } as @Sendable (AVAssetVariant.AudioAttributes) -> [CoreAudioTypes.AudioFormatID], зависимости: ["CoreAudioTypes"])
    }
}
#endif
