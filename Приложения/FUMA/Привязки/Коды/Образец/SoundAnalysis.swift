// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import SoundAnalysis

@MainActor func примерSoundAnalysis(_ значения: inout [String: String]) {
    значения["SoundAnalysis.SNClassifierIdentifier.init(rawValue:String)"] = String(SNClassifierIdentifier.version1.rawValue as String)
    значения["SoundAnalysis.SNError.Code.init(rawValue:Int)"] = String(SNError.Code.invalidFile.rawValue as Int)
}
