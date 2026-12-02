// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AVFoundation
import Foundation

extension КаталогAPI {
    mutating func б18342844a7303d90ad4bd8fa() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AVFoundation.AVComposition.preferredDisplayCriteria(AVComposition)", "AVDisplayCriteria", "{ $0.preferredDisplayCriteria } as @MainActor @Sendable (AVComposition) -> AVDisplayCriteria", { $0.preferredDisplayCriteria } as @MainActor @Sendable (AVComposition) -> AVDisplayCriteria, главныйАктор: true)
        добавить("AVFoundation.AVContinuityDevice.connectionID(AVContinuityDevice)", "Foundation.UUID", "{ $0.connectionID } as @MainActor @Sendable (AVContinuityDevice) -> Foundation.UUID", { $0.connectionID } as @MainActor @Sendable (AVContinuityDevice) -> Foundation.UUID, главныйАктор: true)
        добавить("AVFoundation.AVContinuityDevice.isConnected(AVContinuityDevice)", "Bool", "{ $0.isConnected } as @MainActor @Sendable (AVContinuityDevice) -> Bool", { $0.isConnected } as @MainActor @Sendable (AVContinuityDevice) -> Bool, главныйАктор: true)
        добавить("AVFoundation.AVContinuityDevice.videoDevices(AVContinuityDevice)", "[AVCaptureDevice]", "{ $0.videoDevices } as @MainActor @Sendable (AVContinuityDevice) -> [AVCaptureDevice]", { $0.videoDevices } as @MainActor @Sendable (AVContinuityDevice) -> [AVCaptureDevice], главныйАктор: true)
    }
}
