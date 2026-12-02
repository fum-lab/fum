// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CreateMLComponents
import Foundation
import Vision

extension КаталогAPI {
    mutating func бbcc4fcb192a7ff5de950aeaf() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CreateMLComponents.Pose.init(Vision.VNRecognizedPointsObservation) throws", "Pose", "{ try Pose($0) } as @MainActor @Sendable (Vision.VNRecognizedPointsObservation) throws -> Pose", { try Pose($0) } as @MainActor @Sendable (Vision.VNRecognizedPointsObservation) throws -> Pose, зависимости: ["Vision"], главныйАктор: true)
    }
}
