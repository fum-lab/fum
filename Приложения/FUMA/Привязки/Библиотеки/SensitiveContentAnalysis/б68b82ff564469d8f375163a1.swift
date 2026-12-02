// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AVFoundation
import Foundation
import SensitiveContentAnalysis

extension КаталогAPI {
    mutating func б68b82ff564469d8f375163a1() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SensitiveContentAnalysis.SCVideoStreamAnalyzer.beginAnalysis(SCVideoStreamAnalyzer,AVFoundation.AVCaptureDeviceInput) throws", "Void", "{ try $0.beginAnalysis(of: $1) } as @MainActor @Sendable (SCVideoStreamAnalyzer, AVFoundation.AVCaptureDeviceInput) throws -> Void", { try $0.beginAnalysis(of: $1) } as @MainActor @Sendable (SCVideoStreamAnalyzer, AVFoundation.AVCaptureDeviceInput) throws -> Void, зависимости: ["AVFoundation"], главныйАктор: true)
    }
}
