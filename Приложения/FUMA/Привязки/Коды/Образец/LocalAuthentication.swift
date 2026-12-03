// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import LocalAuthentication

@MainActor func примерLocalAuthentication(_ числа: inout [String: String]) {
    числа["LocalAuthentication.LAAccessControlOperation.init(rawValue:Int)"] = String(LAAccessControlOperation.createItem.rawValue as Int)
    числа["LocalAuthentication.LABiometryType.init(rawValue:Int)"] = String(LABiometryType.faceID.rawValue as Int)
    числа["LocalAuthentication.LACompanionType.init(rawValue:Int)"] = String(LACompanionType.watch.rawValue as Int)
    числа["LocalAuthentication.LACredentialType.init(rawValue:Int)"] = String(LACredentialType.applicationPassword.rawValue as Int)
    числа["LocalAuthentication.LAError.Code.init(rawValue:Int)"] = String(LAError.Code.appCancel.rawValue as Int)
    числа["LocalAuthentication.LAPolicy.init(rawValue:Int)"] = String(LAPolicy.deviceOwnerAuthentication.rawValue as Int)
    числа["LocalAuthentication.LARight.State.init(rawValue:Int)"] = String(LARight.State.authorized.rawValue as Int)
}
