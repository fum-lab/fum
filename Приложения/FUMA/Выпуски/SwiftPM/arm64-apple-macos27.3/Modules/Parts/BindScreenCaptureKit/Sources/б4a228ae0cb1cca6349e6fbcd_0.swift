// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreMedia
import Foundation
import ScreenCaptureKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б4a228ae0cb1cca6349e6fbcd_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ScreenCaptureKit.SCStream.synchronizationClock(SCStream)", "CoreMedia.CMClock?", "{ $0.synchronizationClock } as @MainActor @Sendable (SCStream) -> CoreMedia.CMClock?", { $0.synchronizationClock } as @MainActor @Sendable (SCStream) -> CoreMedia.CMClock?, зависимости: ["CoreMedia"], главныйАктор: true)
    }
}
#endif
