// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import BackgroundAssets
import Foundation

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыBackgroundAssets() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("BackgroundAssets.BAContentRequest.rawValue(BAContentRequest)", "Int", "{ $0.rawValue } as @Sendable (BAContentRequest) -> Int", { $0.rawValue } as @Sendable (BAContentRequest) -> Int)
        добавить("BackgroundAssets.BADownload.Priority.rawValue(BADownload.Priority)", "Int", "{ $0.rawValue } as @Sendable (BADownload.Priority) -> Int", { $0.rawValue } as @Sendable (BADownload.Priority) -> Int)
        добавить("BackgroundAssets.BADownload.State.rawValue(BADownload.State)", "Int", "{ $0.rawValue } as @Sendable (BADownload.State) -> Int", { $0.rawValue } as @Sendable (BADownload.State) -> Int)
        добавить("BackgroundAssets.BAErrorCode.rawValue(BAErrorCode)", "Int", "{ $0.rawValue } as @Sendable (BAErrorCode) -> Int", { $0.rawValue } as @Sendable (BAErrorCode) -> Int)
        добавить("BackgroundAssets.SizeCalculationMethod.rawValue(SizeCalculationMethod)", "Int", "{ $0.rawValue } as @Sendable (SizeCalculationMethod) -> Int", { $0.rawValue } as @Sendable (SizeCalculationMethod) -> Int)
    }
}
#endif
