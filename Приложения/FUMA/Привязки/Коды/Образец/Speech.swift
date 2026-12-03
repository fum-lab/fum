// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import Speech

@MainActor func примерSpeech(_ значения: inout [String: String]) {
    значения["Speech.SFSpeechError.Code.init(rawValue:Int)"] = String(SFSpeechError.Code.assetLocaleNotAllocated.rawValue as Int)
    значения["Speech.SFSpeechRecognitionTaskHint.init(rawValue:Int)"] = String(SFSpeechRecognitionTaskHint.confirmation.rawValue as Int)
    значения["Speech.SFSpeechRecognitionTaskState.init(rawValue:Int)"] = String(SFSpeechRecognitionTaskState.canceling.rawValue as Int)
    значения["Speech.SFSpeechRecognizerAuthorizationStatus.init(rawValue:Int)"] = String(SFSpeechRecognizerAuthorizationStatus.authorized.rawValue as Int)
    значения["Speech.SpeechDetector.SensitivityLevel.init(rawValue:Int)"] = String(SpeechDetector.SensitivityLevel.high.rawValue as Int)
}
