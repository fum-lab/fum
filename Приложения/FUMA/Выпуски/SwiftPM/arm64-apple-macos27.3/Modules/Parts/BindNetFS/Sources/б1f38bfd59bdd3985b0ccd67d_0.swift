// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import NetFS

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б1f38bfd59bdd3985b0ccd67d_0() {
        часть0()
        часть48()
    }

    private mutating func часть0() {
        добавить("NetFS.ENETFSACCOUNTRESTRICTED() get", "Int32", "{ NetFS.ENETFSACCOUNTRESTRICTED } as @Sendable () -> Int32", { NetFS.ENETFSACCOUNTRESTRICTED } as @Sendable () -> Int32)
        добавить("NetFS.ENETFSNOAUTHMECHSUPP() get", "Int32", "{ NetFS.ENETFSNOAUTHMECHSUPP } as @Sendable () -> Int32", { NetFS.ENETFSNOAUTHMECHSUPP } as @Sendable () -> Int32)
        добавить("NetFS.ENETFSNOPROTOVERSSUPP() get", "Int32", "{ NetFS.ENETFSNOPROTOVERSSUPP } as @Sendable () -> Int32", { NetFS.ENETFSNOPROTOVERSSUPP } as @Sendable () -> Int32)
        добавить("NetFS.ENETFSNOSHARESAVAIL() get", "Int32", "{ NetFS.ENETFSNOSHARESAVAIL } as @Sendable () -> Int32", { NetFS.ENETFSNOSHARESAVAIL } as @Sendable () -> Int32)
        добавить("NetFS.ENETFSPWDNEEDSCHANGE() get", "Int32", "{ NetFS.ENETFSPWDNEEDSCHANGE } as @Sendable () -> Int32", { NetFS.ENETFSPWDNEEDSCHANGE } as @Sendable () -> Int32)
        добавить("NetFS.ENETFSPWDPOLICY() get", "Int32", "{ NetFS.ENETFSPWDPOLICY } as @Sendable () -> Int32", { NetFS.ENETFSPWDPOLICY } as @Sendable () -> Int32)
        добавить("NetFS.kNAUIOptionAllowUI() get", "String", "{ NetFS.kNAUIOptionAllowUI } as @Sendable () -> String", { NetFS.kNAUIOptionAllowUI } as @Sendable () -> String)
        добавить("NetFS.kNAUIOptionForceUI() get", "String", "{ NetFS.kNAUIOptionForceUI } as @Sendable () -> String", { NetFS.kNAUIOptionForceUI } as @Sendable () -> String)
        добавить("NetFS.kNAUIOptionKey() get", "String", "{ NetFS.kNAUIOptionKey } as @Sendable () -> String", { NetFS.kNAUIOptionKey } as @Sendable () -> String)
        добавить("NetFS.kNAUIOptionNoUI() get", "String", "{ NetFS.kNAUIOptionNoUI } as @Sendable () -> String", { NetFS.kNAUIOptionNoUI } as @Sendable () -> String)
        добавить("NetFS.kNetFSAccessRightsKey() get", "String", "{ NetFS.kNetFSAccessRightsKey } as @Sendable () -> String", { NetFS.kNetFSAccessRightsKey } as @Sendable () -> String)
        добавить("NetFS.kNetFSAllowLoopbackKey() get", "String", "{ NetFS.kNetFSAllowLoopbackKey } as @Sendable () -> String", { NetFS.kNetFSAllowLoopbackKey } as @Sendable () -> String)
        добавить("NetFS.kNetFSAllowSubMountsKey() get", "String", "{ NetFS.kNetFSAllowSubMountsKey } as @Sendable () -> String", { NetFS.kNetFSAllowSubMountsKey } as @Sendable () -> String)
        добавить("NetFS.kNetFSAlreadyMountedKey() get", "String", "{ NetFS.kNetFSAlreadyMountedKey } as @Sendable () -> String", { NetFS.kNetFSAlreadyMountedKey } as @Sendable () -> String)
        добавить("NetFS.kNetFSAlternatePortKey() get", "String", "{ NetFS.kNetFSAlternatePortKey } as @Sendable () -> String", { NetFS.kNetFSAlternatePortKey } as @Sendable () -> String)
        добавить("NetFS.kNetFSAuthenticationInfoKey() get", "String", "{ NetFS.kNetFSAuthenticationInfoKey } as @Sendable () -> String", { NetFS.kNetFSAuthenticationInfoKey } as @Sendable () -> String)
        добавить("NetFS.kNetFSAuthorityParamsKey() get", "String", "{ NetFS.kNetFSAuthorityParamsKey } as @Sendable () -> String", { NetFS.kNetFSAuthorityParamsKey } as @Sendable () -> String)
        добавить("NetFS.kNetFSChangePasswordKey() get", "String", "{ NetFS.kNetFSChangePasswordKey } as @Sendable () -> String", { NetFS.kNetFSChangePasswordKey } as @Sendable () -> String)
        добавить("NetFS.kNetFSConnectedAsGuestKey() get", "String", "{ NetFS.kNetFSConnectedAsGuestKey } as @Sendable () -> String", { NetFS.kNetFSConnectedAsGuestKey } as @Sendable () -> String)
        добавить("NetFS.kNetFSConnectedAsUserKey() get", "String", "{ NetFS.kNetFSConnectedAsUserKey } as @Sendable () -> String", { NetFS.kNetFSConnectedAsUserKey } as @Sendable () -> String)
        добавить("NetFS.kNetFSConnectedMultiUserKey() get", "String", "{ NetFS.kNetFSConnectedMultiUserKey } as @Sendable () -> String", { NetFS.kNetFSConnectedMultiUserKey } as @Sendable () -> String)
        добавить("NetFS.kNetFSConnectedWithAuthenticationInfoKey() get", "String", "{ NetFS.kNetFSConnectedWithAuthenticationInfoKey } as @Sendable () -> String", { NetFS.kNetFSConnectedWithAuthenticationInfoKey } as @Sendable () -> String)
        добавить("NetFS.kNetFSDisplayNameKey() get", "String", "{ NetFS.kNetFSDisplayNameKey } as @Sendable () -> String", { NetFS.kNetFSDisplayNameKey } as @Sendable () -> String)
        добавить("NetFS.kNetFSForceNewSessionKey() get", "String", "{ NetFS.kNetFSForceNewSessionKey } as @Sendable () -> String", { NetFS.kNetFSForceNewSessionKey } as @Sendable () -> String)
        добавить("NetFS.kNetFSGetAccessRightsKey() get", "String", "{ NetFS.kNetFSGetAccessRightsKey } as @Sendable () -> String", { NetFS.kNetFSGetAccessRightsKey } as @Sendable () -> String)
        добавить("NetFS.kNetFSGuestOnlyKey() get", "String", "{ NetFS.kNetFSGuestOnlyKey } as @Sendable () -> String", { NetFS.kNetFSGuestOnlyKey } as @Sendable () -> String)
        добавить("NetFS.kNetFSHasPasswordKey() get", "String", "{ NetFS.kNetFSHasPasswordKey } as @Sendable () -> String", { NetFS.kNetFSHasPasswordKey } as @Sendable () -> String)
        добавить("NetFS.kNetFSHostKey() get", "String", "{ NetFS.kNetFSHostKey } as @Sendable () -> String", { NetFS.kNetFSHostKey } as @Sendable () -> String)
        добавить("NetFS.kNetFSIsHiddenKey() get", "String", "{ NetFS.kNetFSIsHiddenKey } as @Sendable () -> String", { NetFS.kNetFSIsHiddenKey } as @Sendable () -> String)
        добавить("NetFS.kNetFSMechTypesSupportedKey() get", "String", "{ NetFS.kNetFSMechTypesSupportedKey } as @Sendable () -> String", { NetFS.kNetFSMechTypesSupportedKey } as @Sendable () -> String)
        добавить("NetFS.kNetFSMountAtMountDirKey() get", "String", "{ NetFS.kNetFSMountAtMountDirKey } as @Sendable () -> String", { NetFS.kNetFSMountAtMountDirKey } as @Sendable () -> String)
        добавить("NetFS.kNetFSMountFlagsKey() get", "String", "{ NetFS.kNetFSMountFlagsKey } as @Sendable () -> String", { NetFS.kNetFSMountFlagsKey } as @Sendable () -> String)
        добавить("NetFS.kNetFSMountPathKey() get", "String", "{ NetFS.kNetFSMountPathKey } as @Sendable () -> String", { NetFS.kNetFSMountPathKey } as @Sendable () -> String)
        добавить("NetFS.kNetFSMountedByGuestKey() get", "String", "{ NetFS.kNetFSMountedByGuestKey } as @Sendable () -> String", { NetFS.kNetFSMountedByGuestKey } as @Sendable () -> String)
        добавить("NetFS.kNetFSMountedByKerberosKey() get", "String", "{ NetFS.kNetFSMountedByKerberosKey } as @Sendable () -> String", { NetFS.kNetFSMountedByKerberosKey } as @Sendable () -> String)
        добавить("NetFS.kNetFSMountedByUserKey() get", "String", "{ NetFS.kNetFSMountedByUserKey } as @Sendable () -> String", { NetFS.kNetFSMountedByUserKey } as @Sendable () -> String)
        добавить("NetFS.kNetFSMountedMultiUserKey() get", "String", "{ NetFS.kNetFSMountedMultiUserKey } as @Sendable () -> String", { NetFS.kNetFSMountedMultiUserKey } as @Sendable () -> String)
        добавить("NetFS.kNetFSMountedURLKey() get", "String", "{ NetFS.kNetFSMountedURLKey } as @Sendable () -> String", { NetFS.kNetFSMountedURLKey } as @Sendable () -> String)
        добавить("NetFS.kNetFSMountedWithAuthenticationInfoKey() get", "String", "{ NetFS.kNetFSMountedWithAuthenticationInfoKey } as @Sendable () -> String", { NetFS.kNetFSMountedWithAuthenticationInfoKey } as @Sendable () -> String)
        добавить("NetFS.kNetFSNoMountAuthenticationKey() get", "String", "{ NetFS.kNetFSNoMountAuthenticationKey } as @Sendable () -> String", { NetFS.kNetFSNoMountAuthenticationKey } as @Sendable () -> String)
        добавить("NetFS.kNetFSNoUserPreferencesKey() get", "String", "{ NetFS.kNetFSNoUserPreferencesKey } as @Sendable () -> String", { NetFS.kNetFSNoUserPreferencesKey } as @Sendable () -> String)
        добавить("NetFS.kNetFSOpenURLMountKey() get", "String", "{ NetFS.kNetFSOpenURLMountKey } as @Sendable () -> String", { NetFS.kNetFSOpenURLMountKey } as @Sendable () -> String)
        добавить("NetFS.kNetFSPasswordKey() get", "String", "{ NetFS.kNetFSPasswordKey } as @Sendable () -> String", { NetFS.kNetFSPasswordKey } as @Sendable () -> String)
        добавить("NetFS.kNetFSPathKey() get", "String", "{ NetFS.kNetFSPathKey } as @Sendable () -> String", { NetFS.kNetFSPathKey } as @Sendable () -> String)
        добавить("NetFS.kNetFSPrinterShareKey() get", "String", "{ NetFS.kNetFSPrinterShareKey } as @Sendable () -> String", { NetFS.kNetFSPrinterShareKey } as @Sendable () -> String)
        добавить("NetFS.kNetFSSchemeKey() get", "String", "{ NetFS.kNetFSSchemeKey } as @Sendable () -> String", { NetFS.kNetFSSchemeKey } as @Sendable () -> String)
        добавить("NetFS.kNetFSServerDisplayNameKey() get", "String", "{ NetFS.kNetFSServerDisplayNameKey } as @Sendable () -> String", { NetFS.kNetFSServerDisplayNameKey } as @Sendable () -> String)
        добавить("NetFS.kNetFSSoftMountKey() get", "String", "{ NetFS.kNetFSSoftMountKey } as @Sendable () -> String", { NetFS.kNetFSSoftMountKey } as @Sendable () -> String)
    }

    private mutating func часть48() {
        добавить("NetFS.kNetFSSupportsChangePasswordKey() get", "String", "{ NetFS.kNetFSSupportsChangePasswordKey } as @Sendable () -> String", { NetFS.kNetFSSupportsChangePasswordKey } as @Sendable () -> String)
        добавить("NetFS.kNetFSSupportsGuestKey() get", "String", "{ NetFS.kNetFSSupportsGuestKey } as @Sendable () -> String", { NetFS.kNetFSSupportsGuestKey } as @Sendable () -> String)
        добавить("NetFS.kNetFSSupportsKerberosKey() get", "String", "{ NetFS.kNetFSSupportsKerberosKey } as @Sendable () -> String", { NetFS.kNetFSSupportsKerberosKey } as @Sendable () -> String)
        добавить("NetFS.kNetFSURLOptionsKey() get", "String", "{ NetFS.kNetFSURLOptionsKey } as @Sendable () -> String", { NetFS.kNetFSURLOptionsKey } as @Sendable () -> String)
        добавить("NetFS.kNetFSUseAuthenticationInfoKey() get", "String", "{ NetFS.kNetFSUseAuthenticationInfoKey } as @Sendable () -> String", { NetFS.kNetFSUseAuthenticationInfoKey } as @Sendable () -> String)
        добавить("NetFS.kNetFSUseGuestKey() get", "String", "{ NetFS.kNetFSUseGuestKey } as @Sendable () -> String", { NetFS.kNetFSUseGuestKey } as @Sendable () -> String)
        добавить("NetFS.kNetFSUseKerberosKey() get", "String", "{ NetFS.kNetFSUseKerberosKey } as @Sendable () -> String", { NetFS.kNetFSUseKerberosKey } as @Sendable () -> String)
        добавить("NetFS.kNetFSUserNameKey() get", "String", "{ NetFS.kNetFSUserNameKey } as @Sendable () -> String", { NetFS.kNetFSUserNameKey } as @Sendable () -> String)
    }
}
#endif
