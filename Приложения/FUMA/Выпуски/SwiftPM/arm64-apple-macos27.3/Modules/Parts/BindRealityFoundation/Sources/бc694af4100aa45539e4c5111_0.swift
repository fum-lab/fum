// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AVFAudio
import Foundation
import RealityKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бc694af4100aa45539e4c5111_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("RealityFoundation.AudioBufferResource.init(buffer:AVFAudio.AVAudioBuffer,configuration:AudioBufferResource.Configuration) throws", "AudioBufferResource", "{ try AudioBufferResource(buffer: $0, configuration: $1) } as @MainActor @Sendable (AVFAudio.AVAudioBuffer, AudioBufferResource.Configuration) throws -> AudioBufferResource", { try AudioBufferResource(buffer: $0, configuration: $1) } as @MainActor @Sendable (AVFAudio.AVAudioBuffer, AudioBufferResource.Configuration) throws -> AudioBufferResource, импорт: "RealityKit", зависимости: ["AVFAudio"], главныйАктор: true)
        добавить("RealityFoundation.AudioPlaybackController.play(AudioPlaybackController,AVFAudio.AVAudioTime) throws", "Void", "{ try $0.play(at: $1) } as @MainActor @Sendable (AudioPlaybackController, AVFAudio.AVAudioTime) throws -> Void", { try $0.play(at: $1) } as @MainActor @Sendable (AudioPlaybackController, AVFAudio.AVAudioTime) throws -> Void, импорт: "RealityKit", зависимости: ["AVFAudio"], главныйАктор: true)
        добавить("RealityFoundation.AudioPlaybackGroupController.play(AudioPlaybackGroupController,AVFAudio.AVAudioTime) throws", "Void", "{ try $0.play(at: $1) } as @MainActor @Sendable (AudioPlaybackGroupController, AVFAudio.AVAudioTime) throws -> Void", { try $0.play(at: $1) } as @MainActor @Sendable (AudioPlaybackGroupController, AVFAudio.AVAudioTime) throws -> Void, импорт: "RealityKit", зависимости: ["AVFAudio"], главныйАктор: true)
        добавить("RealityFoundation.Entity.playAudio(Entity,AudioResource,AVFAudio.AVAudioTime) throws", "AudioPlaybackController", "{ try $0.playAudio($1, at: $2) } as @MainActor @Sendable (Entity, AudioResource, AVFAudio.AVAudioTime) throws -> AudioPlaybackController", { try $0.playAudio($1, at: $2) } as @MainActor @Sendable (Entity, AudioResource, AVFAudio.AVAudioTime) throws -> AudioPlaybackController, импорт: "RealityKit", зависимости: ["AVFAudio"], главныйАктор: true)
    }
}
#endif
