// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б575883a62ed4b540dc18df6b_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Foundation.CocoaError.Code.fileManagerUnmountBusy()", "CocoaError.Code", "{ CocoaError.Code.fileManagerUnmountBusy } as @Sendable () -> CocoaError.Code", { CocoaError.Code.fileManagerUnmountBusy } as @Sendable () -> CocoaError.Code)
        добавить("Foundation.CocoaError.Code.fileManagerUnmountUnknown()", "CocoaError.Code", "{ CocoaError.Code.fileManagerUnmountUnknown } as @Sendable () -> CocoaError.Code", { CocoaError.Code.fileManagerUnmountUnknown } as @Sendable () -> CocoaError.Code)
        добавить("Foundation.CocoaError.fileManagerUnmountBusy()", "CocoaError.Code", "{ CocoaError.fileManagerUnmountBusy } as @Sendable () -> CocoaError.Code", { CocoaError.fileManagerUnmountBusy } as @Sendable () -> CocoaError.Code)
        добавить("Foundation.CocoaError.fileManagerUnmountUnknown()", "CocoaError.Code", "{ CocoaError.fileManagerUnmountUnknown } as @Sendable () -> CocoaError.Code", { CocoaError.fileManagerUnmountUnknown } as @Sendable () -> CocoaError.Code)
    }
}
#endif
