// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Foundation
import SoundAnalysis

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыSoundAnalysis() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("SoundAnalysis.SNClassifierIdentifier.rawValue(SNClassifierIdentifier)", "String", "{ $0.rawValue } as @Sendable (SNClassifierIdentifier) -> String", { $0.rawValue } as @Sendable (SNClassifierIdentifier) -> String)
        добавить("SoundAnalysis.SNError.Code.rawValue(SNError.Code)", "Int", "{ $0.rawValue } as @Sendable (SNError.Code) -> Int", { $0.rawValue } as @Sendable (SNError.Code) -> Int)
    }
}
#endif
