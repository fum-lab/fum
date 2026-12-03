// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Foundation
import Speech

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыSpeech() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("Speech.SFSpeechError.Code.rawValue(SFSpeechError.Code)", "Int", "{ $0.rawValue } as @Sendable (SFSpeechError.Code) -> Int", { $0.rawValue } as @Sendable (SFSpeechError.Code) -> Int)
        добавить("Speech.SFSpeechRecognitionTaskHint.rawValue(SFSpeechRecognitionTaskHint)", "Int", "{ $0.rawValue } as @Sendable (SFSpeechRecognitionTaskHint) -> Int", { $0.rawValue } as @Sendable (SFSpeechRecognitionTaskHint) -> Int)
        добавить("Speech.SFSpeechRecognitionTaskState.rawValue(SFSpeechRecognitionTaskState)", "Int", "{ $0.rawValue } as @Sendable (SFSpeechRecognitionTaskState) -> Int", { $0.rawValue } as @Sendable (SFSpeechRecognitionTaskState) -> Int)
        добавить("Speech.SFSpeechRecognizerAuthorizationStatus.rawValue(SFSpeechRecognizerAuthorizationStatus)", "Int", "{ $0.rawValue } as @Sendable (SFSpeechRecognizerAuthorizationStatus) -> Int", { $0.rawValue } as @Sendable (SFSpeechRecognizerAuthorizationStatus) -> Int)
    }
}
#endif
