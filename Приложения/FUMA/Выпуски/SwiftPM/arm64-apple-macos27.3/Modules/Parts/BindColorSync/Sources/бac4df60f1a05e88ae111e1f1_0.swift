// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import ColorSync
import Foundation
import class ColorSync.ColorSyncProfile

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бac4df60f1a05e88ae111e1f1_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ColorSync.COLORSYNC_PROFILE_INSTALL_ENTITLEMENT() get", "String", "{ ColorSync.COLORSYNC_PROFILE_INSTALL_ENTITLEMENT } as @Sendable () -> String", { ColorSync.COLORSYNC_PROFILE_INSTALL_ENTITLEMENT } as @Sendable () -> String)
        добавить("ColorSync.ColorSyncCMM.!=(ColorSyncCMM,ColorSyncCMM)", "Bool", "{ $0 != $1 } as @MainActor @Sendable (ColorSyncCMM, ColorSyncCMM) -> Bool", { $0 != $1 } as @MainActor @Sendable (ColorSyncCMM, ColorSyncCMM) -> Bool, главныйАктор: true)
        добавить("ColorSync.ColorSyncCMM.==(ColorSyncCMM,ColorSyncCMM)", "Bool", "{ $0 == $1 } as @MainActor @Sendable (ColorSyncCMM, ColorSyncCMM) -> Bool", { $0 == $1 } as @MainActor @Sendable (ColorSyncCMM, ColorSyncCMM) -> Bool, главныйАктор: true)
        добавить("ColorSync.ColorSyncCMM.hashValue(ColorSyncCMM)", "Int", "{ $0.hashValue } as @MainActor @Sendable (ColorSyncCMM) -> Int", { $0.hashValue } as @MainActor @Sendable (ColorSyncCMM) -> Int, главныйАктор: true)
    }
}
#endif
