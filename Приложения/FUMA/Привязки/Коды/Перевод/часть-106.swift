// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import Security
@MainActor func часть12582(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть12585(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть12588(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть12591(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть12594(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть12597(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть12600(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть12603(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть12606(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть12609(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть12612(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть12615(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть12618(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть12621(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть12624(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть12627(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть12630(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть12633(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть12636(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть12639(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть12642(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть12645(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть12648(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть12651(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть12654(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть12657(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть12660(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть12663(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть12666(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть12669(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть12672(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть12675(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть12678(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть12681(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть12684(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть12687(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть12690(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть12693(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть12696(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть12699(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть12702(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть12705(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть12708(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть12711(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть12714(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть12717(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть12720(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть12723(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть12726(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть12729(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть12732(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть12735(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть12738(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть12741(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть12744(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть12747(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть12750(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть12753(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть12756(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть12759(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть12762(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть12765(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть12768(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть12771(_ память: inout ПамятьAPI) throws {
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
