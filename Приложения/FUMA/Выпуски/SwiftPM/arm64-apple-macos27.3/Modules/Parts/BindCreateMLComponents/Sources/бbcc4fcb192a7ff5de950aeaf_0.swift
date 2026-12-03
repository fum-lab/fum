// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CreateMLComponents
import Foundation
import Vision

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бbcc4fcb192a7ff5de950aeaf_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CreateMLComponents.Pose.init(Vision.VNRecognizedPointsObservation) throws", "Pose", "{ try Pose($0) } as @MainActor @Sendable (Vision.VNRecognizedPointsObservation) throws -> Pose", { try Pose($0) } as @MainActor @Sendable (Vision.VNRecognizedPointsObservation) throws -> Pose, зависимости: ["Vision"], главныйАктор: true)
    }
}
#endif
