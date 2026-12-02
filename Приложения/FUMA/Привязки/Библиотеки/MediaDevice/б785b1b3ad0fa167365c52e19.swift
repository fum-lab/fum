// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import MediaDevice
import Network

extension КаталогAPI {
    mutating func б785b1b3ad0fa167365c52e19() {
        часть0()
    }

    private mutating func часть0() {
        добавить("MediaDevice.MediaOutputDevice.init(id:Foundation.UUID,displayName:String,capabilities:MediaOutputDevice.Capabilities,canGroupWithCurrentlyActivatedDevices:Bool,deviceType:MediaOutputDevice.DeviceType,volumeControl:MediaOutputDevice.VolumeControl,canMute:Bool,requiredNetworkEndpoints:[Network.NWEndpoint],txtRecords:[Network.NWTXTRecord],supportsSimultaneousSessions:Bool)", "MediaOutputDevice?", "{ MediaOutputDevice(id: $0, displayName: $1, capabilities: $2, canGroupWithCurrentlyActivatedDevices: $3, deviceType: $4, volumeControl: $5, canMute: $6, requiredNetworkEndpoints: $7, txtRecords: $8, supportsSimultaneousSessions: $9) } as @Sendable (Foundation.UUID, String, MediaOutputDevice.Capabilities, Bool, MediaOutputDevice.DeviceType, MediaOutputDevice.VolumeControl, Bool, [Network.NWEndpoint], [Network.NWTXTRecord], Bool) -> MediaOutputDevice?", { MediaOutputDevice(id: $0, displayName: $1, capabilities: $2, canGroupWithCurrentlyActivatedDevices: $3, deviceType: $4, volumeControl: $5, canMute: $6, requiredNetworkEndpoints: $7, txtRecords: $8, supportsSimultaneousSessions: $9) } as @Sendable (Foundation.UUID, String, MediaOutputDevice.Capabilities, Bool, MediaOutputDevice.DeviceType, MediaOutputDevice.VolumeControl, Bool, [Network.NWEndpoint], [Network.NWTXTRecord], Bool) -> MediaOutputDevice?, зависимости: ["Network"])
        добавить("MediaDevice.MediaOutputDevice.networkEndpoints(MediaOutputDevice)", "[Network.NWEndpoint]", "{ $0.networkEndpoints } as @Sendable (MediaOutputDevice) -> [Network.NWEndpoint]", { $0.networkEndpoints } as @Sendable (MediaOutputDevice) -> [Network.NWEndpoint], зависимости: ["Network"])
        добавить("MediaDevice.MediaOutputDevice.txtRecords(MediaOutputDevice)", "[Network.NWTXTRecord]", "{ $0.txtRecords } as @Sendable (MediaOutputDevice) -> [Network.NWTXTRecord]", { $0.txtRecords } as @Sendable (MediaOutputDevice) -> [Network.NWTXTRecord], зависимости: ["Network"])
    }
}
