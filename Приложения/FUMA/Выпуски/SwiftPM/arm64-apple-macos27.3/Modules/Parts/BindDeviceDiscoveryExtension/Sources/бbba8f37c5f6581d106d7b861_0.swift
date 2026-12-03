// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import DeviceDiscoveryExtension
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бbba8f37c5f6581d106d7b861_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("DeviceDiscoveryExtension.DDDevice.mediaContentSubtitle(DDDevice)", "String?", "{ $0.mediaContentSubtitle } as @MainActor @Sendable (DDDevice) -> String?", { $0.mediaContentSubtitle } as @MainActor @Sendable (DDDevice) -> String?, главныйАктор: true)
        добавитьИзменение("DeviceDiscoveryExtension.DDDevice.mediaContentSubtitle(DDDevice,String?) set", "Void", "{ $0.mediaContentSubtitle = $1 } as @MainActor @Sendable (inout DDDevice, String?) -> Void", { $0.mediaContentSubtitle = $1 } as @MainActor @Sendable (inout DDDevice, String?) -> Void, главныйАктор: true)
        добавить("DeviceDiscoveryExtension.DDDevice.mediaContentTitle(DDDevice)", "String?", "{ $0.mediaContentTitle } as @MainActor @Sendable (DDDevice) -> String?", { $0.mediaContentTitle } as @MainActor @Sendable (DDDevice) -> String?, главныйАктор: true)
        добавитьИзменение("DeviceDiscoveryExtension.DDDevice.mediaContentTitle(DDDevice,String?) set", "Void", "{ $0.mediaContentTitle = $1 } as @MainActor @Sendable (inout DDDevice, String?) -> Void", { $0.mediaContentTitle = $1 } as @MainActor @Sendable (inout DDDevice, String?) -> Void, главныйАктор: true)
        добавить("DeviceDiscoveryExtension.DDDevice.mediaPlaybackState(DDDevice)", "DDDevice.MediaPlaybackState", "{ $0.mediaPlaybackState } as @MainActor @Sendable (DDDevice) -> DDDevice.MediaPlaybackState", { $0.mediaPlaybackState } as @MainActor @Sendable (DDDevice) -> DDDevice.MediaPlaybackState, главныйАктор: true)
        добавитьИзменение("DeviceDiscoveryExtension.DDDevice.mediaPlaybackState(DDDevice,DDDevice.MediaPlaybackState) set", "Void", "{ $0.mediaPlaybackState = $1 } as @MainActor @Sendable (inout DDDevice, DDDevice.MediaPlaybackState) -> Void", { $0.mediaPlaybackState = $1 } as @MainActor @Sendable (inout DDDevice, DDDevice.MediaPlaybackState) -> Void, главныйАктор: true)
    }
}
#endif
