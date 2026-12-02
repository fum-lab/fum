// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import MediaToolbox

extension КаталогAPI {
    mutating func модуль511() {
        часть0()
    }

    private mutating func часть0() {
        добавить("MediaToolbox.MTAudioProcessingTap.!=(MTAudioProcessingTap,MTAudioProcessingTap)", "Bool", "{ $0 != $1 } as @MainActor @Sendable (MTAudioProcessingTap, MTAudioProcessingTap) -> Bool", { $0 != $1 } as @MainActor @Sendable (MTAudioProcessingTap, MTAudioProcessingTap) -> Bool, главныйАктор: true)
        добавить("MediaToolbox.MTAudioProcessingTap.==(MTAudioProcessingTap,MTAudioProcessingTap)", "Bool", "{ $0 == $1 } as @MainActor @Sendable (MTAudioProcessingTap, MTAudioProcessingTap) -> Bool", { $0 == $1 } as @MainActor @Sendable (MTAudioProcessingTap, MTAudioProcessingTap) -> Bool, главныйАктор: true)
        добавить("MediaToolbox.MTAudioProcessingTap.hashValue(MTAudioProcessingTap)", "Int", "{ $0.hashValue } as @MainActor @Sendable (MTAudioProcessingTap) -> Int", { $0.hashValue } as @MainActor @Sendable (MTAudioProcessingTap) -> Int, главныйАктор: true)
        добавить("MediaToolbox.MTAudioProcessingTapCallbacks.version(MTAudioProcessingTapCallbacks)", "Int32", "{ $0.version } as @MainActor @Sendable (MTAudioProcessingTapCallbacks) -> Int32", { $0.version } as @MainActor @Sendable (MTAudioProcessingTapCallbacks) -> Int32, главныйАктор: true)
        добавить("MediaToolbox.MTRegisterProfessionalVideoWorkflowFormatReaders()", "Void", "MediaToolbox.MTRegisterProfessionalVideoWorkflowFormatReaders as @Sendable () -> Void", MediaToolbox.MTRegisterProfessionalVideoWorkflowFormatReaders as @Sendable () -> Void)
        добавить("MediaToolbox.kMTAudioProcessingTapCallbacksVersion_0() get", "Int32", "{ MediaToolbox.kMTAudioProcessingTapCallbacksVersion_0 } as @Sendable () -> Int32", { MediaToolbox.kMTAudioProcessingTapCallbacksVersion_0 } as @Sendable () -> Int32)
        добавить("MediaToolbox.kMTAudioProcessingTapCreationFlag_PostEffects() get", "MTAudioProcessingTapCreationFlags", "{ MediaToolbox.kMTAudioProcessingTapCreationFlag_PostEffects } as @Sendable () -> MTAudioProcessingTapCreationFlags", { MediaToolbox.kMTAudioProcessingTapCreationFlag_PostEffects } as @Sendable () -> MTAudioProcessingTapCreationFlags)
        добавить("MediaToolbox.kMTAudioProcessingTapCreationFlag_PreEffects() get", "MTAudioProcessingTapCreationFlags", "{ MediaToolbox.kMTAudioProcessingTapCreationFlag_PreEffects } as @Sendable () -> MTAudioProcessingTapCreationFlags", { MediaToolbox.kMTAudioProcessingTapCreationFlag_PreEffects } as @Sendable () -> MTAudioProcessingTapCreationFlags)
        добавить("MediaToolbox.kMTAudioProcessingTapFlag_EndOfStream() get", "MTAudioProcessingTapFlags", "{ MediaToolbox.kMTAudioProcessingTapFlag_EndOfStream } as @Sendable () -> MTAudioProcessingTapFlags", { MediaToolbox.kMTAudioProcessingTapFlag_EndOfStream } as @Sendable () -> MTAudioProcessingTapFlags)
        добавить("MediaToolbox.kMTAudioProcessingTapFlag_StartOfStream() get", "MTAudioProcessingTapFlags", "{ MediaToolbox.kMTAudioProcessingTapFlag_StartOfStream } as @Sendable () -> MTAudioProcessingTapFlags", { MediaToolbox.kMTAudioProcessingTapFlag_StartOfStream } as @Sendable () -> MTAudioProcessingTapFlags)
    }
}
