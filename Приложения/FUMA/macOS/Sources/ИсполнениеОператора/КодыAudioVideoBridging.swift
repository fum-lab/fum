// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import AudioVideoBridging
import Foundation

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыAudioVideoBridging() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("AudioVideoBridging.AVB17221ACMPFlags.rawValue(AVB17221ACMPFlags)", "UInt16", "{ $0.rawValue } as @Sendable (AVB17221ACMPFlags) -> UInt16", { $0.rawValue } as @Sendable (AVB17221ACMPFlags) -> UInt16)
        добавить("AudioVideoBridging.AVB17221ACMPIPFlag.rawValue(AVB17221ACMPIPFlag)", "UInt16", "{ $0.rawValue } as @Sendable (AVB17221ACMPIPFlag) -> UInt16", { $0.rawValue } as @Sendable (AVB17221ACMPIPFlag) -> UInt16)
        добавить("AudioVideoBridging.AVB17221ACMPMessageType.rawValue(AVB17221ACMPMessageType)", "UInt8", "{ $0.rawValue } as @Sendable (AVB17221ACMPMessageType) -> UInt8", { $0.rawValue } as @Sendable (AVB17221ACMPMessageType) -> UInt8)
        добавить("AudioVideoBridging.AVB17221ACMPStatusCode.rawValue(AVB17221ACMPStatusCode)", "UInt8", "{ $0.rawValue } as @Sendable (AVB17221ACMPStatusCode) -> UInt8", { $0.rawValue } as @Sendable (AVB17221ACMPStatusCode) -> UInt8)
        добавить("AudioVideoBridging.AVB17221ADPControllerCapabilities.rawValue(AVB17221ADPControllerCapabilities)", "UInt32", "{ $0.rawValue } as @Sendable (AVB17221ADPControllerCapabilities) -> UInt32", { $0.rawValue } as @Sendable (AVB17221ADPControllerCapabilities) -> UInt32)
        добавить("AudioVideoBridging.AVB17221ADPEntityCapabilities.rawValue(AVB17221ADPEntityCapabilities)", "UInt32", "{ $0.rawValue } as @Sendable (AVB17221ADPEntityCapabilities) -> UInt32", { $0.rawValue } as @Sendable (AVB17221ADPEntityCapabilities) -> UInt32)
        добавить("AudioVideoBridging.AVB17221ADPListenerCapabilities.rawValue(AVB17221ADPListenerCapabilities)", "UInt16", "{ $0.rawValue } as @Sendable (AVB17221ADPListenerCapabilities) -> UInt16", { $0.rawValue } as @Sendable (AVB17221ADPListenerCapabilities) -> UInt16)
        добавить("AudioVideoBridging.AVB17221ADPTalkerCapabilities.rawValue(AVB17221ADPTalkerCapabilities)", "UInt16", "{ $0.rawValue } as @Sendable (AVB17221ADPTalkerCapabilities) -> UInt16", { $0.rawValue } as @Sendable (AVB17221ADPTalkerCapabilities) -> UInt16)
        добавить("AudioVideoBridging.AVB17221AECPAddressAccessTLVMode.rawValue(AVB17221AECPAddressAccessTLVMode)", "UInt8", "{ $0.rawValue } as @Sendable (AVB17221AECPAddressAccessTLVMode) -> UInt8", { $0.rawValue } as @Sendable (AVB17221AECPAddressAccessTLVMode) -> UInt8)
        добавить("AudioVideoBridging.AVB17221AECPMessageType.rawValue(AVB17221AECPMessageType)", "UInt8", "{ $0.rawValue } as @Sendable (AVB17221AECPMessageType) -> UInt8", { $0.rawValue } as @Sendable (AVB17221AECPMessageType) -> UInt8)
        добавить("AudioVideoBridging.AVB17221AECPStatusCode.rawValue(AVB17221AECPStatusCode)", "UInt8", "{ $0.rawValue } as @Sendable (AVB17221AECPStatusCode) -> UInt8", { $0.rawValue } as @Sendable (AVB17221AECPStatusCode) -> UInt8)
        добавить("AudioVideoBridging.AVB17221AEMCommandType.rawValue(AVB17221AEMCommandType)", "UInt16", "{ $0.rawValue } as @Sendable (AVB17221AEMCommandType) -> UInt16", { $0.rawValue } as @Sendable (AVB17221AEMCommandType) -> UInt16)
        добавить("AudioVideoBridging.AVB17221EntityPropertyChanged.rawValue(AVB17221EntityPropertyChanged)", "UInt", "{ $0.rawValue } as @Sendable (AVB17221EntityPropertyChanged) -> UInt", { $0.rawValue } as @Sendable (AVB17221EntityPropertyChanged) -> UInt)
    }
}
#endif
