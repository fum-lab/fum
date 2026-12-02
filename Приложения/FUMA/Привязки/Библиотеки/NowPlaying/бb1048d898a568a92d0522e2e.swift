// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import NowPlaying

extension КаталогAPI {
    mutating func бb1048d898a568a92d0522e2e() {
        часть0()
    }

    private mutating func часть0() {
        добавить("NowPlaying.MediaDevice.!=(MediaDevice,MediaDevice)", "Bool", "{ $0 != $1 } as @Sendable (MediaDevice, MediaDevice) -> Bool", { $0 != $1 } as @Sendable (MediaDevice, MediaDevice) -> Bool)
        добавить("NowPlaying.MediaDevice.==(MediaDevice,MediaDevice)", "Bool", "{ $0 == $1 } as @Sendable (MediaDevice, MediaDevice) -> Bool", { $0 == $1 } as @Sendable (MediaDevice, MediaDevice) -> Bool)
        добавить("NowPlaying.MediaDevice.DeviceType.!=(MediaDevice.DeviceType,MediaDevice.DeviceType)", "Bool", "{ $0 != $1 } as @Sendable (MediaDevice.DeviceType, MediaDevice.DeviceType) -> Bool", { $0 != $1 } as @Sendable (MediaDevice.DeviceType, MediaDevice.DeviceType) -> Bool)
        добавить("NowPlaying.MediaDevice.DeviceType.==(MediaDevice.DeviceType,MediaDevice.DeviceType)", "Bool", "{ $0 == $1 } as @Sendable (MediaDevice.DeviceType, MediaDevice.DeviceType) -> Bool", { $0 == $1 } as @Sendable (MediaDevice.DeviceType, MediaDevice.DeviceType) -> Bool)
        добавить("NowPlaying.MediaDevice.DeviceType.car()", "MediaDevice.DeviceType", "{ MediaDevice.DeviceType.car } as @Sendable () -> MediaDevice.DeviceType", { MediaDevice.DeviceType.car } as @Sendable () -> MediaDevice.DeviceType)
        добавить("NowPlaying.MediaDevice.DeviceType.desktop()", "MediaDevice.DeviceType", "{ MediaDevice.DeviceType.desktop } as @Sendable () -> MediaDevice.DeviceType", { MediaDevice.DeviceType.desktop } as @Sendable () -> MediaDevice.DeviceType)
        добавить("NowPlaying.MediaDevice.DeviceType.gamingConsole()", "MediaDevice.DeviceType", "{ MediaDevice.DeviceType.gamingConsole } as @Sendable () -> MediaDevice.DeviceType", { MediaDevice.DeviceType.gamingConsole } as @Sendable () -> MediaDevice.DeviceType)
        добавить("NowPlaying.MediaDevice.DeviceType.hashValue(MediaDevice.DeviceType)", "Int", "{ $0.hashValue } as @Sendable (MediaDevice.DeviceType) -> Int", { $0.hashValue } as @Sendable (MediaDevice.DeviceType) -> Int)
        добавить("NowPlaying.MediaDevice.DeviceType.laptop()", "MediaDevice.DeviceType", "{ MediaDevice.DeviceType.laptop } as @Sendable () -> MediaDevice.DeviceType", { MediaDevice.DeviceType.laptop } as @Sendable () -> MediaDevice.DeviceType)
        добавить("NowPlaying.MediaDevice.DeviceType.mediaStick()", "MediaDevice.DeviceType", "{ MediaDevice.DeviceType.mediaStick } as @Sendable () -> MediaDevice.DeviceType", { MediaDevice.DeviceType.mediaStick } as @Sendable () -> MediaDevice.DeviceType)
        добавить("NowPlaying.MediaDevice.DeviceType.phone()", "MediaDevice.DeviceType", "{ MediaDevice.DeviceType.phone } as @Sendable () -> MediaDevice.DeviceType", { MediaDevice.DeviceType.phone } as @Sendable () -> MediaDevice.DeviceType)
        добавить("NowPlaying.MediaDevice.DeviceType.setTopBox()", "MediaDevice.DeviceType", "{ MediaDevice.DeviceType.setTopBox } as @Sendable () -> MediaDevice.DeviceType", { MediaDevice.DeviceType.setTopBox } as @Sendable () -> MediaDevice.DeviceType)
        добавить("NowPlaying.MediaDevice.DeviceType.speaker()", "MediaDevice.DeviceType", "{ MediaDevice.DeviceType.speaker } as @Sendable () -> MediaDevice.DeviceType", { MediaDevice.DeviceType.speaker } as @Sendable () -> MediaDevice.DeviceType)
        добавить("NowPlaying.MediaDevice.DeviceType.speakerGroup()", "MediaDevice.DeviceType", "{ MediaDevice.DeviceType.speakerGroup } as @Sendable () -> MediaDevice.DeviceType", { MediaDevice.DeviceType.speakerGroup } as @Sendable () -> MediaDevice.DeviceType)
        добавить("NowPlaying.MediaDevice.DeviceType.tablet()", "MediaDevice.DeviceType", "{ MediaDevice.DeviceType.tablet } as @Sendable () -> MediaDevice.DeviceType", { MediaDevice.DeviceType.tablet } as @Sendable () -> MediaDevice.DeviceType)
        добавить("NowPlaying.MediaDevice.DeviceType.tv()", "MediaDevice.DeviceType", "{ MediaDevice.DeviceType.tv } as @Sendable () -> MediaDevice.DeviceType", { MediaDevice.DeviceType.tv } as @Sendable () -> MediaDevice.DeviceType)
        добавить("NowPlaying.MediaDevice.DeviceType.tvAndSpeaker()", "MediaDevice.DeviceType", "{ MediaDevice.DeviceType.tvAndSpeaker } as @Sendable () -> MediaDevice.DeviceType", { MediaDevice.DeviceType.tvAndSpeaker } as @Sendable () -> MediaDevice.DeviceType)
        добавить("NowPlaying.MediaDevice.DeviceType.wearable()", "MediaDevice.DeviceType", "{ MediaDevice.DeviceType.wearable } as @Sendable () -> MediaDevice.DeviceType", { MediaDevice.DeviceType.wearable } as @Sendable () -> MediaDevice.DeviceType)
        добавить("NowPlaying.MediaDevice.DeviceType.web()", "MediaDevice.DeviceType", "{ MediaDevice.DeviceType.web } as @Sendable () -> MediaDevice.DeviceType", { MediaDevice.DeviceType.web } as @Sendable () -> MediaDevice.DeviceType)
        добавить("NowPlaying.MediaDevice.capabilities(MediaDevice)", "[MediaDevice.Capability]", "{ $0.capabilities } as @Sendable (MediaDevice) -> [MediaDevice.Capability]", { $0.capabilities } as @Sendable (MediaDevice) -> [MediaDevice.Capability])
        добавить("NowPlaying.MediaDevice.id(MediaDevice)", "String", "{ $0.id } as @Sendable (MediaDevice) -> String", { $0.id } as @Sendable (MediaDevice) -> String)
        добавить("NowPlaying.MediaDevice.init(id:String,name:String,type:MediaDevice.DeviceType,capabilities:[MediaDevice.Capability])", "MediaDevice", "{ MediaDevice(id: $0, name: $1, type: $2, capabilities: $3) } as @Sendable (String, String, MediaDevice.DeviceType, [MediaDevice.Capability]) -> MediaDevice", { MediaDevice(id: $0, name: $1, type: $2, capabilities: $3) } as @Sendable (String, String, MediaDevice.DeviceType, [MediaDevice.Capability]) -> MediaDevice)
        добавить("NowPlaying.MediaDevice.name(MediaDevice)", "String", "{ $0.name } as @Sendable (MediaDevice) -> String", { $0.name } as @Sendable (MediaDevice) -> String)
        добавить("NowPlaying.MediaDevice.type(MediaDevice)", "MediaDevice.DeviceType", "{ $0.type } as @Sendable (MediaDevice) -> MediaDevice.DeviceType", { $0.type } as @Sendable (MediaDevice) -> MediaDevice.DeviceType)
        добавить("NowPlaying.RemoteMediaSessionError.!=(RemoteMediaSessionError,RemoteMediaSessionError)", "Bool", "{ $0 != $1 } as @Sendable (RemoteMediaSessionError, RemoteMediaSessionError) -> Bool", { $0 != $1 } as @Sendable (RemoteMediaSessionError, RemoteMediaSessionError) -> Bool)
        добавить("NowPlaying.RemoteMediaSessionError.==(RemoteMediaSessionError,RemoteMediaSessionError)", "Bool", "{ $0 == $1 } as @Sendable (RemoteMediaSessionError, RemoteMediaSessionError) -> Bool", { $0 == $1 } as @Sendable (RemoteMediaSessionError, RemoteMediaSessionError) -> Bool)
        добавить("NowPlaying.RemoteMediaSessionError.hashValue(RemoteMediaSessionError)", "Int", "{ $0.hashValue } as @Sendable (RemoteMediaSessionError) -> Int", { $0.hashValue } as @Sendable (RemoteMediaSessionError) -> Int)
        добавить("NowPlaying.RemoteMediaSessionError.internalFailure()", "RemoteMediaSessionError", "{ RemoteMediaSessionError.internalFailure } as @Sendable () -> RemoteMediaSessionError", { RemoteMediaSessionError.internalFailure } as @Sendable () -> RemoteMediaSessionError)
        добавить("NowPlaying.RemoteMediaSessionError.invalidAttributes()", "RemoteMediaSessionError", "{ RemoteMediaSessionError.invalidAttributes } as @Sendable () -> RemoteMediaSessionError", { RemoteMediaSessionError.invalidAttributes } as @Sendable () -> RemoteMediaSessionError)
        добавить("NowPlaying.RemoteMediaSessionError.localizedDescription(RemoteMediaSessionError)", "String", "{ $0.localizedDescription } as @Sendable (RemoteMediaSessionError) -> String", { $0.localizedDescription } as @Sendable (RemoteMediaSessionError) -> String)
    }
}
