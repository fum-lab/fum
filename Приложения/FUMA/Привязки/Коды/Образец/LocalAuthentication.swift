// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import LocalAuthentication

@MainActor func примерLocalAuthentication(_ значения: inout [String: String]) {
    значения["LocalAuthentication.LAAccessControlOperation.init(rawValue:Int)"] = String(LAAccessControlOperation.createItem.rawValue as Int)
    значения["LocalAuthentication.LABiometryType.init(rawValue:Int)"] = String(LABiometryType.faceID.rawValue as Int)
    значения["LocalAuthentication.LACompanionType.init(rawValue:Int)"] = String(LACompanionType.watch.rawValue as Int)
    значения["LocalAuthentication.LACredentialType.init(rawValue:Int)"] = String(LACredentialType.applicationPassword.rawValue as Int)
    значения["LocalAuthentication.LAError.Code.init(rawValue:Int)"] = String(LAError.Code.appCancel.rawValue as Int)
    значения["LocalAuthentication.LAPolicy.init(rawValue:Int)"] = String(LAPolicy.deviceOwnerAuthentication.rawValue as Int)
    значения["LocalAuthentication.LARight.State.init(rawValue:Int)"] = String(LARight.State.authorized.rawValue as Int)
}
