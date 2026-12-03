// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import Security
@MainActor func часть15423(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.AuthorizationFlags.destroyRights()", { AuthorizationFlags.destroyRights } as @Sendable () -> AuthorizationFlags)
    } else {
        try обработать("Security.AuthorizationFlags.destroyRights()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.AuthorizationFlags.rawValue(AuthorizationFlags)", { $0.rawValue } as @Sendable (AuthorizationFlags) -> UInt32)
    } else {
        try обработать("Security.AuthorizationFlags.rawValue(AuthorizationFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15426(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.AuthorizationFlags.init(rawValue:UInt32)", { AuthorizationFlags(rawValue: $0) } as @Sendable (UInt32) -> AuthorizationFlags)
    } else {
        try обработать("Security.AuthorizationFlags.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.AuthorizationFlags.rawValue(AuthorizationFlags)", { $0.rawValue } as @Sendable (AuthorizationFlags) -> UInt32)
    } else {
        try обработать("Security.AuthorizationFlags.rawValue(AuthorizationFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15429(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.CE_DataType.init(rawValue:UInt32)", { CE_DataType(rawValue: $0) } as @Sendable (UInt32) -> CE_DataType)
    } else {
        try обработать("Security.CE_DataType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.CE_DataType.rawValue(CE_DataType)", { $0.rawValue } as @Sendable (CE_DataType) -> UInt32)
    } else {
        try обработать("Security.CE_DataType.rawValue(CE_DataType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15432(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.CE_GeneralNameType.init(rawValue:UInt32)", { CE_GeneralNameType(rawValue: $0) } as @Sendable (UInt32) -> CE_GeneralNameType)
    } else {
        try обработать("Security.CE_GeneralNameType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.CE_GeneralNameType.rawValue(CE_GeneralNameType)", { $0.rawValue } as @Sendable (CE_GeneralNameType) -> UInt32)
    } else {
        try обработать("Security.CE_GeneralNameType.rawValue(CE_GeneralNameType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15435(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.CMSCertificateChainMode.chain()", { CMSCertificateChainMode.chain } as @Sendable () -> CMSCertificateChainMode)
    } else {
        try обработать("Security.CMSCertificateChainMode.chain()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.CMSCertificateChainMode.rawValue(CMSCertificateChainMode)", { $0.rawValue } as @Sendable (CMSCertificateChainMode) -> UInt32)
    } else {
        try обработать("Security.CMSCertificateChainMode.rawValue(CMSCertificateChainMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15438(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.CMSCertificateChainMode.init(rawValue:UInt32)", { CMSCertificateChainMode(rawValue: $0) } as @Sendable (UInt32) -> CMSCertificateChainMode?)
    } else {
        try обработать("Security.CMSCertificateChainMode.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.CMSCertificateChainMode.rawValue(CMSCertificateChainMode)", { $0.rawValue } as @Sendable (CMSCertificateChainMode) -> UInt32)
    } else {
        try обработать("Security.CMSCertificateChainMode.rawValue(CMSCertificateChainMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15441(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.CMSSignedAttributes.attrAppleCodesigningHashAgility()", { CMSSignedAttributes.attrAppleCodesigningHashAgility } as @Sendable () -> CMSSignedAttributes)
    } else {
        try обработать("Security.CMSSignedAttributes.attrAppleCodesigningHashAgility()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.CMSSignedAttributes.rawValue(CMSSignedAttributes)", { $0.rawValue } as @Sendable (CMSSignedAttributes) -> UInt32)
    } else {
        try обработать("Security.CMSSignedAttributes.rawValue(CMSSignedAttributes)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15444(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.CMSSignedAttributes.init(rawValue:UInt32)", { CMSSignedAttributes(rawValue: $0) } as @Sendable (UInt32) -> CMSSignedAttributes)
    } else {
        try обработать("Security.CMSSignedAttributes.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.CMSSignedAttributes.rawValue(CMSSignedAttributes)", { $0.rawValue } as @Sendable (CMSSignedAttributes) -> UInt32)
    } else {
        try обработать("Security.CMSSignedAttributes.rawValue(CMSSignedAttributes)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15447(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.CMSSignerStatus.invalidCert()", { CMSSignerStatus.invalidCert } as @Sendable () -> CMSSignerStatus)
    } else {
        try обработать("Security.CMSSignerStatus.invalidCert()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.CMSSignerStatus.rawValue(CMSSignerStatus)", { $0.rawValue } as @Sendable (CMSSignerStatus) -> UInt32)
    } else {
        try обработать("Security.CMSSignerStatus.rawValue(CMSSignerStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15450(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.CMSSignerStatus.init(rawValue:UInt32)", { CMSSignerStatus(rawValue: $0) } as @Sendable (UInt32) -> CMSSignerStatus?)
    } else {
        try обработать("Security.CMSSignerStatus.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.CMSSignerStatus.rawValue(CMSSignerStatus)", { $0.rawValue } as @Sendable (CMSSignerStatus) -> UInt32)
    } else {
        try обработать("Security.CMSSignerStatus.rawValue(CMSSignerStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15453(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SSLAuthenticate.alwaysAuthenticate()", { SSLAuthenticate.alwaysAuthenticate } as @Sendable () -> SSLAuthenticate)
    } else {
        try обработать("Security.SSLAuthenticate.alwaysAuthenticate()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SSLAuthenticate.rawValue(SSLAuthenticate)", { $0.rawValue } as @Sendable (SSLAuthenticate) -> Int32)
    } else {
        try обработать("Security.SSLAuthenticate.rawValue(SSLAuthenticate)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15456(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SSLAuthenticate.init(rawValue:Int32)", { SSLAuthenticate(rawValue: $0) } as @Sendable (Int32) -> SSLAuthenticate?)
    } else {
        try обработать("Security.SSLAuthenticate.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SSLAuthenticate.rawValue(SSLAuthenticate)", { $0.rawValue } as @Sendable (SSLAuthenticate) -> Int32)
    } else {
        try обработать("Security.SSLAuthenticate.rawValue(SSLAuthenticate)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15459(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SSLCiphersuiteGroup.ATS()", { SSLCiphersuiteGroup.ATS } as @Sendable () -> SSLCiphersuiteGroup)
    } else {
        try обработать("Security.SSLCiphersuiteGroup.ATS()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SSLCiphersuiteGroup.rawValue(SSLCiphersuiteGroup)", { $0.rawValue } as @Sendable (SSLCiphersuiteGroup) -> Int32)
    } else {
        try обработать("Security.SSLCiphersuiteGroup.rawValue(SSLCiphersuiteGroup)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15462(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SSLCiphersuiteGroup.init(rawValue:Int32)", { SSLCiphersuiteGroup(rawValue: $0) } as @Sendable (Int32) -> SSLCiphersuiteGroup?)
    } else {
        try обработать("Security.SSLCiphersuiteGroup.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SSLCiphersuiteGroup.rawValue(SSLCiphersuiteGroup)", { $0.rawValue } as @Sendable (SSLCiphersuiteGroup) -> Int32)
    } else {
        try обработать("Security.SSLCiphersuiteGroup.rawValue(SSLCiphersuiteGroup)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15465(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SSLClientCertificateState.init(rawValue:Int32)", { SSLClientCertificateState(rawValue: $0) } as @Sendable (Int32) -> SSLClientCertificateState?)
    } else {
        try обработать("Security.SSLClientCertificateState.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SSLClientCertificateState.rawValue(SSLClientCertificateState)", { $0.rawValue } as @Sendable (SSLClientCertificateState) -> Int32)
    } else {
        try обработать("Security.SSLClientCertificateState.rawValue(SSLClientCertificateState)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15468(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SSLConnectionType.init(rawValue:Int32)", { SSLConnectionType(rawValue: $0) } as @Sendable (Int32) -> SSLConnectionType?)
    } else {
        try обработать("Security.SSLConnectionType.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SSLConnectionType.rawValue(SSLConnectionType)", { $0.rawValue } as @Sendable (SSLConnectionType) -> Int32)
    } else {
        try обработать("Security.SSLConnectionType.rawValue(SSLConnectionType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15471(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SSLProtocol.init(rawValue:Int32)", { SSLProtocol(rawValue: $0) } as @Sendable (Int32) -> SSLProtocol?)
    } else {
        try обработать("Security.SSLProtocol.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SSLProtocol.rawValue(SSLProtocol)", { $0.rawValue } as @Sendable (SSLProtocol) -> Int32)
    } else {
        try обработать("Security.SSLProtocol.rawValue(SSLProtocol)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15474(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SSLProtocolSide.init(rawValue:Int32)", { SSLProtocolSide(rawValue: $0) } as @Sendable (Int32) -> SSLProtocolSide?)
    } else {
        try обработать("Security.SSLProtocolSide.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SSLProtocolSide.rawValue(SSLProtocolSide)", { $0.rawValue } as @Sendable (SSLProtocolSide) -> Int32)
    } else {
        try обработать("Security.SSLProtocolSide.rawValue(SSLProtocolSide)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15477(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SSLSessionOption.init(rawValue:Int32)", { SSLSessionOption(rawValue: $0) } as @Sendable (Int32) -> SSLSessionOption?)
    } else {
        try обработать("Security.SSLSessionOption.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SSLSessionOption.rawValue(SSLSessionOption)", { $0.rawValue } as @Sendable (SSLSessionOption) -> Int32)
    } else {
        try обработать("Security.SSLSessionOption.rawValue(SSLSessionOption)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15480(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SSLSessionState.init(rawValue:Int32)", { SSLSessionState(rawValue: $0) } as @Sendable (Int32) -> SSLSessionState?)
    } else {
        try обработать("Security.SSLSessionState.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SSLSessionState.rawValue(SSLSessionState)", { $0.rawValue } as @Sendable (SSLSessionState) -> Int32)
    } else {
        try обработать("Security.SSLSessionState.rawValue(SSLSessionState)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15483(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecAccessControlCreateFlags.and()", { SecAccessControlCreateFlags.and } as @Sendable () -> SecAccessControlCreateFlags)
    } else {
        try обработать("Security.SecAccessControlCreateFlags.and()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecAccessControlCreateFlags.rawValue(SecAccessControlCreateFlags)", { $0.rawValue } as @Sendable (SecAccessControlCreateFlags) -> UInt)
    } else {
        try обработать("Security.SecAccessControlCreateFlags.rawValue(SecAccessControlCreateFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15487(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecAccessControlCreateFlags.rawValue(SecAccessControlCreateFlags)", { $0.rawValue } as @Sendable (SecAccessControlCreateFlags) -> UInt)
    } else {
        try обработать("Security.SecAccessControlCreateFlags.rawValue(SecAccessControlCreateFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15489(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecCSDigestAlgorithm.codeSignatureHashSHA1()", { SecCSDigestAlgorithm.codeSignatureHashSHA1 } as @Sendable () -> SecCSDigestAlgorithm)
    } else {
        try обработать("Security.SecCSDigestAlgorithm.codeSignatureHashSHA1()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecCSDigestAlgorithm.rawValue(SecCSDigestAlgorithm)", { $0.rawValue } as @Sendable (SecCSDigestAlgorithm) -> UInt32)
    } else {
        try обработать("Security.SecCSDigestAlgorithm.rawValue(SecCSDigestAlgorithm)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15492(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecCSDigestAlgorithm.init(rawValue:UInt32)", { SecCSDigestAlgorithm(rawValue: $0) } as @Sendable (UInt32) -> SecCSDigestAlgorithm?)
    } else {
        try обработать("Security.SecCSDigestAlgorithm.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecCSDigestAlgorithm.rawValue(SecCSDigestAlgorithm)", { $0.rawValue } as @Sendable (SecCSDigestAlgorithm) -> UInt32)
    } else {
        try обработать("Security.SecCSDigestAlgorithm.rawValue(SecCSDigestAlgorithm)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15495(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecCSFlags.applyEmbeddedPolicy()", { SecCSFlags.applyEmbeddedPolicy } as @Sendable () -> SecCSFlags)
    } else {
        try обработать("Security.SecCSFlags.applyEmbeddedPolicy()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecCSFlags.rawValue(SecCSFlags)", { $0.rawValue } as @Sendable (SecCSFlags) -> UInt32)
    } else {
        try обработать("Security.SecCSFlags.rawValue(SecCSFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15498(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecCSFlags.init(rawValue:UInt32)", { SecCSFlags(rawValue: $0) } as @Sendable (UInt32) -> SecCSFlags)
    } else {
        try обработать("Security.SecCSFlags.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecCSFlags.rawValue(SecCSFlags)", { $0.rawValue } as @Sendable (SecCSFlags) -> UInt32)
    } else {
        try обработать("Security.SecCSFlags.rawValue(SecCSFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15501(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecCodeSignatureFlags.adhoc()", { SecCodeSignatureFlags.adhoc } as @Sendable () -> SecCodeSignatureFlags)
    } else {
        try обработать("Security.SecCodeSignatureFlags.adhoc()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecCodeSignatureFlags.rawValue(SecCodeSignatureFlags)", { $0.rawValue } as @Sendable (SecCodeSignatureFlags) -> UInt32)
    } else {
        try обработать("Security.SecCodeSignatureFlags.rawValue(SecCodeSignatureFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15504(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecCodeSignatureFlags.init(rawValue:UInt32)", { SecCodeSignatureFlags(rawValue: $0) } as @Sendable (UInt32) -> SecCodeSignatureFlags)
    } else {
        try обработать("Security.SecCodeSignatureFlags.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecCodeSignatureFlags.rawValue(SecCodeSignatureFlags)", { $0.rawValue } as @Sendable (SecCodeSignatureFlags) -> UInt32)
    } else {
        try обработать("Security.SecCodeSignatureFlags.rawValue(SecCodeSignatureFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15507(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecCodeStatus.debugged()", { SecCodeStatus.debugged } as @Sendable () -> SecCodeStatus)
    } else {
        try обработать("Security.SecCodeStatus.debugged()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecCodeStatus.rawValue(SecCodeStatus)", { $0.rawValue } as @Sendable (SecCodeStatus) -> UInt32)
    } else {
        try обработать("Security.SecCodeStatus.rawValue(SecCodeStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15510(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecCodeStatus.init(rawValue:UInt32)", { SecCodeStatus(rawValue: $0) } as @Sendable (UInt32) -> SecCodeStatus)
    } else {
        try обработать("Security.SecCodeStatus.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecCodeStatus.rawValue(SecCodeStatus)", { $0.rawValue } as @Sendable (SecCodeStatus) -> UInt32)
    } else {
        try обработать("Security.SecCodeStatus.rawValue(SecCodeStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15513(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecExternalFormat.formatBSAFE()", { SecExternalFormat.formatBSAFE } as @Sendable () -> SecExternalFormat)
    } else {
        try обработать("Security.SecExternalFormat.formatBSAFE()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecExternalFormat.rawValue(SecExternalFormat)", { $0.rawValue } as @Sendable (SecExternalFormat) -> UInt32)
    } else {
        try обработать("Security.SecExternalFormat.rawValue(SecExternalFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15516(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecExternalFormat.init(rawValue:UInt32)", { SecExternalFormat(rawValue: $0) } as @Sendable (UInt32) -> SecExternalFormat?)
    } else {
        try обработать("Security.SecExternalFormat.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecExternalFormat.rawValue(SecExternalFormat)", { $0.rawValue } as @Sendable (SecExternalFormat) -> UInt32)
    } else {
        try обработать("Security.SecExternalFormat.rawValue(SecExternalFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15519(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecExternalItemType.itemTypeAggregate()", { SecExternalItemType.itemTypeAggregate } as @Sendable () -> SecExternalItemType)
    } else {
        try обработать("Security.SecExternalItemType.itemTypeAggregate()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecExternalItemType.rawValue(SecExternalItemType)", { $0.rawValue } as @Sendable (SecExternalItemType) -> UInt32)
    } else {
        try обработать("Security.SecExternalItemType.rawValue(SecExternalItemType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15522(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecExternalItemType.init(rawValue:UInt32)", { SecExternalItemType(rawValue: $0) } as @Sendable (UInt32) -> SecExternalItemType?)
    } else {
        try обработать("Security.SecExternalItemType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecExternalItemType.rawValue(SecExternalItemType)", { $0.rawValue } as @Sendable (SecExternalItemType) -> UInt32)
    } else {
        try обработать("Security.SecExternalItemType.rawValue(SecExternalItemType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15525(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecItemImportExportFlags.pemArmour()", { SecItemImportExportFlags.pemArmour } as @Sendable () -> SecItemImportExportFlags)
    } else {
        try обработать("Security.SecItemImportExportFlags.pemArmour()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecItemImportExportFlags.rawValue(SecItemImportExportFlags)", { $0.rawValue } as @Sendable (SecItemImportExportFlags) -> UInt32)
    } else {
        try обработать("Security.SecItemImportExportFlags.rawValue(SecItemImportExportFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15528(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecItemImportExportFlags.init(rawValue:UInt32)", { SecItemImportExportFlags(rawValue: $0) } as @Sendable (UInt32) -> SecItemImportExportFlags)
    } else {
        try обработать("Security.SecItemImportExportFlags.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecItemImportExportFlags.rawValue(SecItemImportExportFlags)", { $0.rawValue } as @Sendable (SecItemImportExportFlags) -> UInt32)
    } else {
        try обработать("Security.SecItemImportExportFlags.rawValue(SecItemImportExportFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15531(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecKeyImportExportFlags.importOnlyOne()", { SecKeyImportExportFlags.importOnlyOne } as @Sendable () -> SecKeyImportExportFlags)
    } else {
        try обработать("Security.SecKeyImportExportFlags.importOnlyOne()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecKeyImportExportFlags.rawValue(SecKeyImportExportFlags)", { $0.rawValue } as @Sendable (SecKeyImportExportFlags) -> UInt32)
    } else {
        try обработать("Security.SecKeyImportExportFlags.rawValue(SecKeyImportExportFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15534(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecKeyImportExportFlags.init(rawValue:UInt32)", { SecKeyImportExportFlags(rawValue: $0) } as @Sendable (UInt32) -> SecKeyImportExportFlags)
    } else {
        try обработать("Security.SecKeyImportExportFlags.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecKeyImportExportFlags.rawValue(SecKeyImportExportFlags)", { $0.rawValue } as @Sendable (SecKeyImportExportFlags) -> UInt32)
    } else {
        try обработать("Security.SecKeyImportExportFlags.rawValue(SecKeyImportExportFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15537(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecKeyOperationType.decrypt()", { SecKeyOperationType.decrypt } as @Sendable () -> SecKeyOperationType)
    } else {
        try обработать("Security.SecKeyOperationType.decrypt()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecKeyOperationType.rawValue(SecKeyOperationType)", { $0.rawValue } as @Sendable (SecKeyOperationType) -> Int)
    } else {
        try обработать("Security.SecKeyOperationType.rawValue(SecKeyOperationType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15541(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecKeyOperationType.rawValue(SecKeyOperationType)", { $0.rawValue } as @Sendable (SecKeyOperationType) -> Int)
    } else {
        try обработать("Security.SecKeyOperationType.rawValue(SecKeyOperationType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15543(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecKeyUsage.all()", { SecKeyUsage.all } as @Sendable () -> SecKeyUsage)
    } else {
        try обработать("Security.SecKeyUsage.all()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecKeyUsage.rawValue(SecKeyUsage)", { $0.rawValue } as @Sendable (SecKeyUsage) -> UInt32)
    } else {
        try обработать("Security.SecKeyUsage.rawValue(SecKeyUsage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15546(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecKeyUsage.init(rawValue:UInt32)", { SecKeyUsage(rawValue: $0) } as @Sendable (UInt32) -> SecKeyUsage)
    } else {
        try обработать("Security.SecKeyUsage.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecKeyUsage.rawValue(SecKeyUsage)", { $0.rawValue } as @Sendable (SecKeyUsage) -> UInt32)
    } else {
        try обработать("Security.SecKeyUsage.rawValue(SecKeyUsage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15549(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecKeychainEvent.addEvent()", { SecKeychainEvent.addEvent } as @Sendable () -> SecKeychainEvent)
    } else {
        try обработать("Security.SecKeychainEvent.addEvent()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecKeychainEvent.rawValue(SecKeychainEvent)", { $0.rawValue } as @Sendable (SecKeychainEvent) -> UInt32)
    } else {
        try обработать("Security.SecKeychainEvent.rawValue(SecKeychainEvent)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15552(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecKeychainEvent.init(rawValue:UInt32)", { SecKeychainEvent(rawValue: $0) } as @Sendable (UInt32) -> SecKeychainEvent?)
    } else {
        try обработать("Security.SecKeychainEvent.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecKeychainEvent.rawValue(SecKeychainEvent)", { $0.rawValue } as @Sendable (SecKeychainEvent) -> UInt32)
    } else {
        try обработать("Security.SecKeychainEvent.rawValue(SecKeychainEvent)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15555(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecKeychainEventMask.addEventMask()", { SecKeychainEventMask.addEventMask } as @Sendable () -> SecKeychainEventMask)
    } else {
        try обработать("Security.SecKeychainEventMask.addEventMask()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecKeychainEventMask.rawValue(SecKeychainEventMask)", { $0.rawValue } as @Sendable (SecKeychainEventMask) -> UInt32)
    } else {
        try обработать("Security.SecKeychainEventMask.rawValue(SecKeychainEventMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15558(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecKeychainEventMask.init(rawValue:UInt32)", { SecKeychainEventMask(rawValue: $0) } as @Sendable (UInt32) -> SecKeychainEventMask)
    } else {
        try обработать("Security.SecKeychainEventMask.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecKeychainEventMask.rawValue(SecKeychainEventMask)", { $0.rawValue } as @Sendable (SecKeychainEventMask) -> UInt32)
    } else {
        try обработать("Security.SecKeychainEventMask.rawValue(SecKeychainEventMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15561(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecKeychainPromptSelector.invalid()", { SecKeychainPromptSelector.invalid } as @Sendable () -> SecKeychainPromptSelector)
    } else {
        try обработать("Security.SecKeychainPromptSelector.invalid()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecKeychainPromptSelector.rawValue(SecKeychainPromptSelector)", { $0.rawValue } as @Sendable (SecKeychainPromptSelector) -> UInt16)
    } else {
        try обработать("Security.SecKeychainPromptSelector.rawValue(SecKeychainPromptSelector)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15564(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecKeychainPromptSelector.init(rawValue:uint16)", { SecKeychainPromptSelector(rawValue: $0) } as @Sendable (uint16) -> SecKeychainPromptSelector)
    } else {
        try обработать("Security.SecKeychainPromptSelector.init(rawValue:uint16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecKeychainPromptSelector.rawValue(SecKeychainPromptSelector)", { $0.rawValue } as @Sendable (SecKeychainPromptSelector) -> UInt16)
    } else {
        try обработать("Security.SecKeychainPromptSelector.rawValue(SecKeychainPromptSelector)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15567(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecPreferencesDomain.common()", { SecPreferencesDomain.common } as @Sendable () -> SecPreferencesDomain)
    } else {
        try обработать("Security.SecPreferencesDomain.common()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecPreferencesDomain.rawValue(SecPreferencesDomain)", { $0.rawValue } as @Sendable (SecPreferencesDomain) -> Int32)
    } else {
        try обработать("Security.SecPreferencesDomain.rawValue(SecPreferencesDomain)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15570(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecPreferencesDomain.init(rawValue:Int32)", { SecPreferencesDomain(rawValue: $0) } as @Sendable (Int32) -> SecPreferencesDomain?)
    } else {
        try обработать("Security.SecPreferencesDomain.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecPreferencesDomain.rawValue(SecPreferencesDomain)", { $0.rawValue } as @Sendable (SecPreferencesDomain) -> Int32)
    } else {
        try обработать("Security.SecPreferencesDomain.rawValue(SecPreferencesDomain)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15573(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecQWACTLSBindingError.certificate()", { SecQWACTLSBindingError.certificate } as @Sendable () -> SecQWACTLSBindingError)
    } else {
        try обработать("Security.SecQWACTLSBindingError.certificate()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecQWACTLSBindingError.rawValue(SecQWACTLSBindingError)", { $0.rawValue } as @Sendable (SecQWACTLSBindingError) -> Int)
    } else {
        try обработать("Security.SecQWACTLSBindingError.rawValue(SecQWACTLSBindingError)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15577(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecQWACTLSBindingError.rawValue(SecQWACTLSBindingError)", { $0.rawValue } as @Sendable (SecQWACTLSBindingError) -> Int)
    } else {
        try обработать("Security.SecQWACTLSBindingError.rawValue(SecQWACTLSBindingError)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15579(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecRequirementType.designatedRequirementType()", { SecRequirementType.designatedRequirementType } as @Sendable () -> SecRequirementType)
    } else {
        try обработать("Security.SecRequirementType.designatedRequirementType()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecRequirementType.rawValue(SecRequirementType)", { $0.rawValue } as @Sendable (SecRequirementType) -> UInt32)
    } else {
        try обработать("Security.SecRequirementType.rawValue(SecRequirementType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15582(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecRequirementType.init(rawValue:UInt32)", { SecRequirementType(rawValue: $0) } as @Sendable (UInt32) -> SecRequirementType?)
    } else {
        try обработать("Security.SecRequirementType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecRequirementType.rawValue(SecRequirementType)", { $0.rawValue } as @Sendable (SecRequirementType) -> UInt32)
    } else {
        try обработать("Security.SecRequirementType.rawValue(SecRequirementType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15585(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecTrustOptionFlags.allowExpired()", { SecTrustOptionFlags.allowExpired } as @Sendable () -> SecTrustOptionFlags)
    } else {
        try обработать("Security.SecTrustOptionFlags.allowExpired()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecTrustOptionFlags.rawValue(SecTrustOptionFlags)", { $0.rawValue } as @Sendable (SecTrustOptionFlags) -> UInt32)
    } else {
        try обработать("Security.SecTrustOptionFlags.rawValue(SecTrustOptionFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15588(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecTrustOptionFlags.init(rawValue:UInt32)", { SecTrustOptionFlags(rawValue: $0) } as @Sendable (UInt32) -> SecTrustOptionFlags)
    } else {
        try обработать("Security.SecTrustOptionFlags.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecTrustOptionFlags.rawValue(SecTrustOptionFlags)", { $0.rawValue } as @Sendable (SecTrustOptionFlags) -> UInt32)
    } else {
        try обработать("Security.SecTrustOptionFlags.rawValue(SecTrustOptionFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15591(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecTrustResultType.deny()", { SecTrustResultType.deny } as @Sendable () -> SecTrustResultType)
    } else {
        try обработать("Security.SecTrustResultType.deny()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecTrustResultType.rawValue(SecTrustResultType)", { $0.rawValue } as @Sendable (SecTrustResultType) -> UInt32)
    } else {
        try обработать("Security.SecTrustResultType.rawValue(SecTrustResultType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15594(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecTrustResultType.init(rawValue:UInt32)", { SecTrustResultType(rawValue: $0) } as @Sendable (UInt32) -> SecTrustResultType?)
    } else {
        try обработать("Security.SecTrustResultType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecTrustResultType.rawValue(SecTrustResultType)", { $0.rawValue } as @Sendable (SecTrustResultType) -> UInt32)
    } else {
        try обработать("Security.SecTrustResultType.rawValue(SecTrustResultType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15597(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecTrustSettingsDomain.admin()", { SecTrustSettingsDomain.admin } as @Sendable () -> SecTrustSettingsDomain)
    } else {
        try обработать("Security.SecTrustSettingsDomain.admin()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecTrustSettingsDomain.rawValue(SecTrustSettingsDomain)", { $0.rawValue } as @Sendable (SecTrustSettingsDomain) -> UInt32)
    } else {
        try обработать("Security.SecTrustSettingsDomain.rawValue(SecTrustSettingsDomain)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15600(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecTrustSettingsDomain.init(rawValue:UInt32)", { SecTrustSettingsDomain(rawValue: $0) } as @Sendable (UInt32) -> SecTrustSettingsDomain?)
    } else {
        try обработать("Security.SecTrustSettingsDomain.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecTrustSettingsDomain.rawValue(SecTrustSettingsDomain)", { $0.rawValue } as @Sendable (SecTrustSettingsDomain) -> UInt32)
    } else {
        try обработать("Security.SecTrustSettingsDomain.rawValue(SecTrustSettingsDomain)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15603(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecTrustSettingsKeyUsage.useAny()", { SecTrustSettingsKeyUsage.useAny } as @Sendable () -> SecTrustSettingsKeyUsage)
    } else {
        try обработать("Security.SecTrustSettingsKeyUsage.useAny()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecTrustSettingsKeyUsage.rawValue(SecTrustSettingsKeyUsage)", { $0.rawValue } as @Sendable (SecTrustSettingsKeyUsage) -> UInt32)
    } else {
        try обработать("Security.SecTrustSettingsKeyUsage.rawValue(SecTrustSettingsKeyUsage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15606(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecTrustSettingsKeyUsage.init(rawValue:UInt32)", { SecTrustSettingsKeyUsage(rawValue: $0) } as @Sendable (UInt32) -> SecTrustSettingsKeyUsage)
    } else {
        try обработать("Security.SecTrustSettingsKeyUsage.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecTrustSettingsKeyUsage.rawValue(SecTrustSettingsKeyUsage)", { $0.rawValue } as @Sendable (SecTrustSettingsKeyUsage) -> UInt32)
    } else {
        try обработать("Security.SecTrustSettingsKeyUsage.rawValue(SecTrustSettingsKeyUsage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15609(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecTrustSettingsResult.deny()", { SecTrustSettingsResult.deny } as @Sendable () -> SecTrustSettingsResult)
    } else {
        try обработать("Security.SecTrustSettingsResult.deny()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecTrustSettingsResult.rawValue(SecTrustSettingsResult)", { $0.rawValue } as @Sendable (SecTrustSettingsResult) -> UInt32)
    } else {
        try обработать("Security.SecTrustSettingsResult.rawValue(SecTrustSettingsResult)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15612(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecTrustSettingsResult.init(rawValue:UInt32)", { SecTrustSettingsResult(rawValue: $0) } as @Sendable (UInt32) -> SecTrustSettingsResult?)
    } else {
        try обработать("Security.SecTrustSettingsResult.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecTrustSettingsResult.rawValue(SecTrustSettingsResult)", { $0.rawValue } as @Sendable (SecTrustSettingsResult) -> UInt32)
    } else {
        try обработать("Security.SecTrustSettingsResult.rawValue(SecTrustSettingsResult)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15615(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SessionAttributeBits.sessionHasGraphicAccess()", { SessionAttributeBits.sessionHasGraphicAccess } as @Sendable () -> SessionAttributeBits)
    } else {
        try обработать("Security.SessionAttributeBits.sessionHasGraphicAccess()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SessionAttributeBits.rawValue(SessionAttributeBits)", { $0.rawValue } as @Sendable (SessionAttributeBits) -> UInt32)
    } else {
        try обработать("Security.SessionAttributeBits.rawValue(SessionAttributeBits)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15618(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SessionAttributeBits.init(rawValue:UInt32)", { SessionAttributeBits(rawValue: $0) } as @Sendable (UInt32) -> SessionAttributeBits)
    } else {
        try обработать("Security.SessionAttributeBits.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SessionAttributeBits.rawValue(SessionAttributeBits)", { $0.rawValue } as @Sendable (SessionAttributeBits) -> UInt32)
    } else {
        try обработать("Security.SessionAttributeBits.rawValue(SessionAttributeBits)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15621(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SessionCreationFlags.sessionKeepCurrentBootstrap()", { SessionCreationFlags.sessionKeepCurrentBootstrap } as @Sendable () -> SessionCreationFlags)
    } else {
        try обработать("Security.SessionCreationFlags.sessionKeepCurrentBootstrap()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SessionCreationFlags.rawValue(SessionCreationFlags)", { $0.rawValue } as @Sendable (SessionCreationFlags) -> UInt32)
    } else {
        try обработать("Security.SessionCreationFlags.rawValue(SessionCreationFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15624(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SessionCreationFlags.init(rawValue:UInt32)", { SessionCreationFlags(rawValue: $0) } as @Sendable (UInt32) -> SessionCreationFlags)
    } else {
        try обработать("Security.SessionCreationFlags.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SessionCreationFlags.rawValue(SessionCreationFlags)", { $0.rawValue } as @Sendable (SessionCreationFlags) -> UInt32)
    } else {
        try обработать("Security.SessionCreationFlags.rawValue(SessionCreationFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15627(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.cssm_appledl_open_parameters_mask.init(rawValue:UInt32)", { cssm_appledl_open_parameters_mask(rawValue: $0) } as @Sendable (UInt32) -> cssm_appledl_open_parameters_mask)
    } else {
        try обработать("Security.cssm_appledl_open_parameters_mask.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.cssm_appledl_open_parameters_mask.rawValue(cssm_appledl_open_parameters_mask)", { $0.rawValue } as @Sendable (cssm_appledl_open_parameters_mask) -> UInt32)
    } else {
        try обработать("Security.cssm_appledl_open_parameters_mask.rawValue(cssm_appledl_open_parameters_mask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15630(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.extension_data_format.init(rawValue:UInt32)", { extension_data_format(rawValue: $0) } as @Sendable (UInt32) -> extension_data_format)
    } else {
        try обработать("Security.extension_data_format.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.extension_data_format.rawValue(extension_data_format)", { $0.rawValue } as @Sendable (extension_data_format) -> UInt32)
    } else {
        try обработать("Security.extension_data_format.rawValue(extension_data_format)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15633(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.tls_ciphersuite_group_t.ats()", { tls_ciphersuite_group_t.ats } as @Sendable () -> tls_ciphersuite_group_t)
    } else {
        try обработать("Security.tls_ciphersuite_group_t.ats()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.tls_ciphersuite_group_t.rawValue(tls_ciphersuite_group_t)", { $0.rawValue } as @Sendable (tls_ciphersuite_group_t) -> UInt16)
    } else {
        try обработать("Security.tls_ciphersuite_group_t.rawValue(tls_ciphersuite_group_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15636(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.tls_ciphersuite_group_t.init(rawValue:UInt16)", { tls_ciphersuite_group_t(rawValue: $0) } as @Sendable (UInt16) -> tls_ciphersuite_group_t?)
    } else {
        try обработать("Security.tls_ciphersuite_group_t.init(rawValue:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.tls_ciphersuite_group_t.rawValue(tls_ciphersuite_group_t)", { $0.rawValue } as @Sendable (tls_ciphersuite_group_t) -> UInt16)
    } else {
        try обработать("Security.tls_ciphersuite_group_t.rawValue(tls_ciphersuite_group_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15639(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.tls_ciphersuite_t.AES_128_GCM_SHA256()", { tls_ciphersuite_t.AES_128_GCM_SHA256 } as @Sendable () -> tls_ciphersuite_t)
    } else {
        try обработать("Security.tls_ciphersuite_t.AES_128_GCM_SHA256()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.tls_ciphersuite_t.rawValue(tls_ciphersuite_t)", { $0.rawValue } as @Sendable (tls_ciphersuite_t) -> UInt16)
    } else {
        try обработать("Security.tls_ciphersuite_t.rawValue(tls_ciphersuite_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15642(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.tls_ciphersuite_t.init(rawValue:UInt16)", { tls_ciphersuite_t(rawValue: $0) } as @Sendable (UInt16) -> tls_ciphersuite_t?)
    } else {
        try обработать("Security.tls_ciphersuite_t.init(rawValue:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.tls_ciphersuite_t.rawValue(tls_ciphersuite_t)", { $0.rawValue } as @Sendable (tls_ciphersuite_t) -> UInt16)
    } else {
        try обработать("Security.tls_ciphersuite_t.rawValue(tls_ciphersuite_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15645(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.tls_protocol_version_t.DTLSv12()", { tls_protocol_version_t.DTLSv12 } as @Sendable () -> tls_protocol_version_t)
    } else {
        try обработать("Security.tls_protocol_version_t.DTLSv12()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.tls_protocol_version_t.rawValue(tls_protocol_version_t)", { $0.rawValue } as @Sendable (tls_protocol_version_t) -> UInt16)
    } else {
        try обработать("Security.tls_protocol_version_t.rawValue(tls_protocol_version_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15648(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.tls_protocol_version_t.init(rawValue:UInt16)", { tls_protocol_version_t(rawValue: $0) } as @Sendable (UInt16) -> tls_protocol_version_t?)
    } else {
        try обработать("Security.tls_protocol_version_t.init(rawValue:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.tls_protocol_version_t.rawValue(tls_protocol_version_t)", { $0.rawValue } as @Sendable (tls_protocol_version_t) -> UInt16)
    } else {
        try обработать("Security.tls_protocol_version_t.rawValue(tls_protocol_version_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
