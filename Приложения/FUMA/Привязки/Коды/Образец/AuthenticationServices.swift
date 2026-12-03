// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import AuthenticationServices
import Foundation

@MainActor func примерAuthenticationServices(_ числа: inout [String: String]) {
    числа["AuthenticationServices.ASAuthorizationAppleIDButton.ButtonType.init(rawValue:Int)"] = String(ASAuthorizationAppleIDButton.ButtonType.default.rawValue as Int)
    числа["AuthenticationServices.ASAuthorizationAppleIDButton.Style.init(rawValue:Int)"] = String(ASAuthorizationAppleIDButton.Style.black.rawValue as Int)
    числа["AuthenticationServices.ASAuthorizationAppleIDProvider.CredentialState.init(rawValue:Int)"] = String(ASAuthorizationAppleIDProvider.CredentialState.authorized.rawValue as Int)
    числа["AuthenticationServices.ASAuthorizationController.RequestOptions.init(rawValue:UInt)"] = String(ASAuthorizationController.RequestOptions.preferImmediatelyAvailableCredentials.rawValue as UInt)
    числа["AuthenticationServices.ASAuthorizationError.Code.init(rawValue:Int)"] = String(ASAuthorizationError.Code.canceled.rawValue as Int)
    числа["AuthenticationServices.ASAuthorizationPlatformPublicKeyCredentialRegistrationRequest.RequestStyle.init(rawValue:Int)"] = String(ASAuthorizationPlatformPublicKeyCredentialRegistrationRequest.RequestStyle.conditional.rawValue as Int)
    числа["AuthenticationServices.ASAuthorizationProviderExtensionAuthenticationMethod.init(rawValue:Int)"] = String(ASAuthorizationProviderExtensionAuthenticationMethod.openID.rawValue as Int)
    числа["AuthenticationServices.ASAuthorizationProviderExtensionKeyType.init(rawValue:Int)"] = String(ASAuthorizationProviderExtensionKeyType.currentDeviceEncryption.rawValue as Int)
    числа["AuthenticationServices.ASAuthorizationProviderExtensionLoginConfiguration.FederationType.init(rawValue:Int)"] = String(ASAuthorizationProviderExtensionLoginConfiguration.FederationType.dynamicOpenID.rawValue as Int)
    числа["AuthenticationServices.ASAuthorizationProviderExtensionLoginConfiguration.UserSecureEnclaveKeyBiometricPolicy.init(rawValue:UInt)"] = String(ASAuthorizationProviderExtensionLoginConfiguration.UserSecureEnclaveKeyBiometricPolicy.passwordFallback.rawValue as UInt)
    числа["AuthenticationServices.ASAuthorizationProviderExtensionPlatformSSOProtocolVersion.init(rawValue:Int)"] = String(ASAuthorizationProviderExtensionPlatformSSOProtocolVersion.version1_0.rawValue as Int)
    числа["AuthenticationServices.ASAuthorizationProviderExtensionRegistrationResult.init(rawValue:Int)"] = String(ASAuthorizationProviderExtensionRegistrationResult.failed.rawValue as Int)
    числа["AuthenticationServices.ASAuthorizationProviderExtensionRequestOptions.init(rawValue:UInt)"] = String(ASAuthorizationProviderExtensionRequestOptions.registrationDeviceKeyMigration.rawValue as UInt)
    числа["AuthenticationServices.ASAuthorizationProviderExtensionSupportedGrantTypes.init(rawValue:Int)"] = String(ASAuthorizationProviderExtensionSupportedGrantTypes.jwtBearer.rawValue as Int)
    числа["AuthenticationServices.ASAuthorizationPublicKeyCredentialAttachment.init(rawValue:Int)"] = String(ASAuthorizationPublicKeyCredentialAttachment.crossPlatform.rawValue as Int)
    числа["AuthenticationServices.ASAuthorizationWebBrowserPublicKeyCredentialManager.AuthorizationState.init(rawValue:Int)"] = String(ASAuthorizationWebBrowserPublicKeyCredentialManager.AuthorizationState.authorized.rawValue as Int)
    числа["AuthenticationServices.ASCOSEAlgorithmIdentifier.init(rawValue:Int)"] = String(ASCOSEAlgorithmIdentifier.ES256.rawValue as Int)
    числа["AuthenticationServices.ASCOSEEllipticCurveIdentifier.init(rawValue:Int)"] = String(ASCOSEEllipticCurveIdentifier.P256.rawValue as Int)
    числа["AuthenticationServices.ASCredentialIdentityStore.IdentityTypes.init(rawValue:UInt)"] = String(ASCredentialIdentityStore.IdentityTypes.oneTimeCode.rawValue as UInt)
    числа["AuthenticationServices.ASCredentialIdentityStoreError.Code.init(rawValue:Int)"] = String(ASCredentialIdentityStoreError.Code.internalError.rawValue as Int)
    числа["AuthenticationServices.ASCredentialRequestType.init(rawValue:Int)"] = String(ASCredentialRequestType.oneTimeCode.rawValue as Int)
    числа["AuthenticationServices.ASCredentialServiceIdentifier.IdentifierType.init(rawValue:Int)"] = String(ASCredentialServiceIdentifier.IdentifierType.URL.rawValue as Int)
    числа["AuthenticationServices.ASDeliveredVerificationCodesManager.VerificationError.Code.init(rawValue:Int)"] = String(ASDeliveredVerificationCodesManager.VerificationError.Code.appIsNotEnabledCredentialProvider.rawValue as Int)
    числа["AuthenticationServices.ASExtensionError.Code.init(rawValue:Int)"] = String(ASExtensionError.Code.credentialIdentityNotFound.rawValue as Int)
    числа["AuthenticationServices.ASPublicKeyCredentialClientDataCrossOriginValue.init(rawValue:Int)"] = String(ASPublicKeyCredentialClientDataCrossOriginValue.crossOrigin.rawValue as Int)
    числа["AuthenticationServices.ASUserAgeRange.init(rawValue:Int)"] = String(ASUserAgeRange.child.rawValue as Int)
    числа["AuthenticationServices.ASUserDetectionStatus.init(rawValue:Int)"] = String(ASUserDetectionStatus.likelyReal.rawValue as Int)
    числа["AuthenticationServices.ASWebAuthenticationSessionError.Code.init(rawValue:Int)"] = String(ASWebAuthenticationSessionError.Code.canceledLogin.rawValue as Int)
}
