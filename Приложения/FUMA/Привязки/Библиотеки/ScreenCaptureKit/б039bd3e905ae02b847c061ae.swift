// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import ScreenCaptureKit

extension КаталогAPI {
    mutating func б039bd3e905ae02b847c061ae() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ScreenCaptureKit.SCRecordingEditor.Mode.!=(SCRecordingEditor.Mode,SCRecordingEditor.Mode)", "Bool", "{ $0 != $1 } as @Sendable (SCRecordingEditor.Mode, SCRecordingEditor.Mode) -> Bool", { $0 != $1 } as @Sendable (SCRecordingEditor.Mode, SCRecordingEditor.Mode) -> Bool)
        добавить("ScreenCaptureKit.SCRecordingEditor.Mode.hashValue(SCRecordingEditor.Mode)", "Int", "{ $0.hashValue } as @Sendable (SCRecordingEditor.Mode) -> Int", { $0.hashValue } as @Sendable (SCRecordingEditor.Mode) -> Int)
        добавить("ScreenCaptureKit.SCRecordingEditor.Mode.init(rawValue:Int)", "SCRecordingEditor.Mode?", "{ SCRecordingEditor.Mode(rawValue: $0) } as @Sendable (Int) -> SCRecordingEditor.Mode?", { SCRecordingEditor.Mode(rawValue: $0) } as @Sendable (Int) -> SCRecordingEditor.Mode?)
        добавить("ScreenCaptureKit.SCRecordingEditor.Mode.preview()", "SCRecordingEditor.Mode", "{ SCRecordingEditor.Mode.preview } as @Sendable () -> SCRecordingEditor.Mode", { SCRecordingEditor.Mode.preview } as @Sendable () -> SCRecordingEditor.Mode)
        добавить("ScreenCaptureKit.SCRecordingEditor.Mode.share()", "SCRecordingEditor.Mode", "{ SCRecordingEditor.Mode.share } as @Sendable () -> SCRecordingEditor.Mode", { SCRecordingEditor.Mode.share } as @Sendable () -> SCRecordingEditor.Mode)
    }
}
