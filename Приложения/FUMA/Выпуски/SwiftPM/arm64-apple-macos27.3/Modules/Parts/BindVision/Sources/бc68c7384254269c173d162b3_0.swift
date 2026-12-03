// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import Vision

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бc68c7384254269c173d162b3_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Vision.VNVideoProcessor.TimeIntervalCadence.init(CoreFoundation.CFTimeInterval)", "VNVideoProcessor.TimeIntervalCadence", "{ VNVideoProcessor.TimeIntervalCadence($0) } as @MainActor @Sendable (CoreFoundation.CFTimeInterval) -> VNVideoProcessor.TimeIntervalCadence", { VNVideoProcessor.TimeIntervalCadence($0) } as @MainActor @Sendable (CoreFoundation.CFTimeInterval) -> VNVideoProcessor.TimeIntervalCadence, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("Vision.VNVideoProcessor.TimeIntervalCadence.timeInterval(VNVideoProcessor.TimeIntervalCadence)", "CoreFoundation.CFTimeInterval", "{ $0.timeInterval } as @MainActor @Sendable (VNVideoProcessor.TimeIntervalCadence) -> CoreFoundation.CFTimeInterval", { $0.timeInterval } as @MainActor @Sendable (VNVideoProcessor.TimeIntervalCadence) -> CoreFoundation.CFTimeInterval, зависимости: ["CoreFoundation"], главныйАктор: true)
    }
}
#endif
