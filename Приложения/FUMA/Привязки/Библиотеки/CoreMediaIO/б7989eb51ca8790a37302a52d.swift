// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreMedia
import CoreMediaIO
import Foundation

extension КаталогAPI {
    mutating func б7989eb51ca8790a37302a52d() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreMediaIO.CMIOExtensionStream.send(CMIOExtensionStream,CoreMedia.CMSampleBuffer,CMIOExtensionStream.DiscontinuityFlags,UInt64)", "Void", "{ $0.send($1, discontinuity: $2, hostTimeInNanoseconds: $3) } as @MainActor @Sendable (CMIOExtensionStream, CoreMedia.CMSampleBuffer, CMIOExtensionStream.DiscontinuityFlags, UInt64) -> Void", { $0.send($1, discontinuity: $2, hostTimeInNanoseconds: $3) } as @MainActor @Sendable (CMIOExtensionStream, CoreMedia.CMSampleBuffer, CMIOExtensionStream.DiscontinuityFlags, UInt64) -> Void, зависимости: ["CoreMedia"], главныйАктор: true)
        добавить("CoreMediaIO.CMIOExtensionStreamFormat.formatDescription(CMIOExtensionStreamFormat)", "CoreMedia.CMFormatDescription", "{ $0.formatDescription } as @MainActor @Sendable (CMIOExtensionStreamFormat) -> CoreMedia.CMFormatDescription", { $0.formatDescription } as @MainActor @Sendable (CMIOExtensionStreamFormat) -> CoreMedia.CMFormatDescription, зависимости: ["CoreMedia"], главныйАктор: true)
    }
}
