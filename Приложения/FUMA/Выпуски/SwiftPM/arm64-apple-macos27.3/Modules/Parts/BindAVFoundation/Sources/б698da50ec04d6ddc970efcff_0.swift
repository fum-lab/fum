// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AVFoundation
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б698da50ec04d6ddc970efcff_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AVFoundation.AVAssetPlaybackConfigurationOption.appleImmersiveVideo()", "AVAssetPlaybackConfigurationOption", "{ AVAssetPlaybackConfigurationOption.appleImmersiveVideo } as @Sendable () -> AVAssetPlaybackConfigurationOption", { AVAssetPlaybackConfigurationOption.appleImmersiveVideo } as @Sendable () -> AVAssetPlaybackConfigurationOption)
    }
}
#endif
