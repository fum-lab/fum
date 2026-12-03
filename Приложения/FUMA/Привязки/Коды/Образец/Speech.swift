// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import Speech

@MainActor func примерSpeech(_ числа: inout [String: String]) {
    числа["Speech.SFSpeechError.Code.init(rawValue:Int)"] = String(SFSpeechError.Code.assetLocaleNotAllocated.rawValue as Int)
    числа["Speech.SFSpeechRecognitionTaskHint.init(rawValue:Int)"] = String(SFSpeechRecognitionTaskHint.confirmation.rawValue as Int)
    числа["Speech.SFSpeechRecognitionTaskState.init(rawValue:Int)"] = String(SFSpeechRecognitionTaskState.canceling.rawValue as Int)
    числа["Speech.SFSpeechRecognizerAuthorizationStatus.init(rawValue:Int)"] = String(SFSpeechRecognizerAuthorizationStatus.authorized.rawValue as Int)
    числа["Speech.SpeechDetector.SensitivityLevel.init(rawValue:Int)"] = String(SpeechDetector.SensitivityLevel.high.rawValue as Int)
}
