// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreMedia
import Foundation
import ScreenCaptureKit

extension КаталогAPI {
    mutating func б4a228ae0cb1cca6349e6fbcd() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ScreenCaptureKit.SCStream.synchronizationClock(SCStream)", "CoreMedia.CMClock?", "{ $0.synchronizationClock } as @MainActor @Sendable (SCStream) -> CoreMedia.CMClock?", { $0.synchronizationClock } as @MainActor @Sendable (SCStream) -> CoreMedia.CMClock?, зависимости: ["CoreMedia"], главныйАктор: true)
    }
}
