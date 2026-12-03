// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreAudioTypes
import Foundation
import RealityKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б86186e466e8a37e2d535c3d0_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("RealityFoundation.AudioGeneratorConfiguration.init(layoutTag:CoreAudioTypes.AudioChannelLayoutTag,mixGroupName:String?)", "AudioGeneratorConfiguration", "{ AudioGeneratorConfiguration(layoutTag: $0, mixGroupName: $1) } as @MainActor @Sendable (CoreAudioTypes.AudioChannelLayoutTag, String?) -> AudioGeneratorConfiguration", { AudioGeneratorConfiguration(layoutTag: $0, mixGroupName: $1) } as @MainActor @Sendable (CoreAudioTypes.AudioChannelLayoutTag, String?) -> AudioGeneratorConfiguration, импорт: "RealityKit", зависимости: ["CoreAudioTypes"], главныйАктор: true)
        добавить("RealityFoundation.AudioGeneratorConfiguration.layoutTag(AudioGeneratorConfiguration)", "CoreAudioTypes.AudioChannelLayoutTag", "{ $0.layoutTag } as @MainActor @Sendable (AudioGeneratorConfiguration) -> CoreAudioTypes.AudioChannelLayoutTag", { $0.layoutTag } as @MainActor @Sendable (AudioGeneratorConfiguration) -> CoreAudioTypes.AudioChannelLayoutTag, импорт: "RealityKit", зависимости: ["CoreAudioTypes"], главныйАктор: true)
    }
}
#endif
