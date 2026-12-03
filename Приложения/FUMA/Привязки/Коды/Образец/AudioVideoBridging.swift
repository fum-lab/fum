// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import AudioVideoBridging
import Foundation

@MainActor func примерAudioVideoBridging(_ значения: inout [String: String]) {
    значения["AudioVideoBridging.AVB17221ACMPFlags.init(rawValue:UInt16)"] = String(AVB17221ACMPFlags.classB.rawValue as UInt16)
    значения["AudioVideoBridging.AVB17221ACMPIPFlag.init(rawValue:UInt16)"] = подобрать { (n: UInt16) -> UInt16? in AVB17221ACMPIPFlag(rawValue: n).rawValue }
    значения["AudioVideoBridging.AVB17221ACMPMessageType.init(rawValue:UInt8)"] = String(AVB17221ACMPMessageType.connectRXCommand.rawValue as UInt8)
    значения["AudioVideoBridging.AVB17221ACMPStatusCode.init(rawValue:UInt8)"] = String(AVB17221ACMPStatusCode.controllerNotAuthorized.rawValue as UInt8)
    значения["AudioVideoBridging.AVB17221ADPControllerCapabilities.init(rawValue:UInt32)"] = String(AVB17221ADPControllerCapabilities.implemented.rawValue as UInt32)
    значения["AudioVideoBridging.AVB17221ADPEntityCapabilities.init(rawValue:UInt32)"] = String(AVB17221ADPEntityCapabilities.acmpAcquireWithAEM.rawValue as UInt32)
    значения["AudioVideoBridging.AVB17221ADPListenerCapabilities.init(rawValue:UInt16)"] = String(AVB17221ADPListenerCapabilities.hasAudioSink.rawValue as UInt16)
    значения["AudioVideoBridging.AVB17221ADPTalkerCapabilities.init(rawValue:UInt16)"] = String(AVB17221ADPTalkerCapabilities.hasAudioSource.rawValue as UInt16)
    значения["AudioVideoBridging.AVB17221AECPAddressAccessTLVMode.init(rawValue:UInt8)"] = String(AVB17221AECPAddressAccessTLVMode.execute.rawValue as UInt8)
    значения["AudioVideoBridging.AVB17221AECPMessageType.init(rawValue:UInt8)"] = String(AVB17221AECPMessageType.addressAccessCommand.rawValue as UInt8)
    значения["AudioVideoBridging.AVB17221AECPStatusCode.init(rawValue:UInt8)"] = String(AVB17221AECPStatusCode.addressAccessAddressInvalid.rawValue as UInt8)
    значения["AudioVideoBridging.AVB17221AEMCommandType.init(rawValue:UInt16)"] = String(AVB17221AEMCommandType.abortOperation.rawValue as UInt16)
    значения["AudioVideoBridging.AVB17221EntityPropertyChanged.init(rawValue:UInt)"] = String(AVB17221EntityPropertyChanged.associationID.rawValue as UInt)
}
