// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import AppleArchive
import Foundation
@MainActor func часть3600(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppleArchive.ArchiveCompression.lz4()", { ArchiveCompression.lz4 } as @MainActor @Sendable () -> ArchiveCompression)
    } else {
        try обработать("AppleArchive.ArchiveCompression.lz4()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppleArchive.ArchiveCompression.rawValue(ArchiveCompression)", { $0.rawValue } as @MainActor @Sendable (ArchiveCompression) -> ArchiveCompression.RawValue)
    } else {
        try обработать("AppleArchive.ArchiveCompression.rawValue(ArchiveCompression)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3603(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppleArchive.ArchiveCompression.init(rawValue:UInt32)", { ArchiveCompression(rawValue: $0) } as @MainActor @Sendable (UInt32) -> ArchiveCompression)
    } else {
        try обработать("AppleArchive.ArchiveCompression.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppleArchive.ArchiveCompression.rawValue(ArchiveCompression)", { $0.rawValue } as @MainActor @Sendable (ArchiveCompression) -> ArchiveCompression.RawValue)
    } else {
        try обработать("AppleArchive.ArchiveCompression.rawValue(ArchiveCompression)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3606(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppleArchive.ArchiveEncryptionContext.ChecksumMode.murmurhash64()", { ArchiveEncryptionContext.ChecksumMode.murmurhash64 } as @MainActor @Sendable () -> ArchiveEncryptionContext.ChecksumMode)
    } else {
        try обработать("AppleArchive.ArchiveEncryptionContext.ChecksumMode.murmurhash64()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppleArchive.ArchiveEncryptionContext.ChecksumMode.rawValue(ArchiveEncryptionContext.ChecksumMode)", { $0.rawValue } as @MainActor @Sendable (ArchiveEncryptionContext.ChecksumMode) -> UInt32)
    } else {
        try обработать("AppleArchive.ArchiveEncryptionContext.ChecksumMode.rawValue(ArchiveEncryptionContext.ChecksumMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3609(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppleArchive.ArchiveEncryptionContext.ChecksumMode.init(rawValue:UInt32)", { ArchiveEncryptionContext.ChecksumMode(rawValue: $0) } as @MainActor @Sendable (UInt32) -> ArchiveEncryptionContext.ChecksumMode)
    } else {
        try обработать("AppleArchive.ArchiveEncryptionContext.ChecksumMode.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppleArchive.ArchiveEncryptionContext.ChecksumMode.rawValue(ArchiveEncryptionContext.ChecksumMode)", { $0.rawValue } as @MainActor @Sendable (ArchiveEncryptionContext.ChecksumMode) -> UInt32)
    } else {
        try обработать("AppleArchive.ArchiveEncryptionContext.ChecksumMode.rawValue(ArchiveEncryptionContext.ChecksumMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3612(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppleArchive.ArchiveEncryptionContext.EncryptionMode.ecdhe_p256()", { ArchiveEncryptionContext.EncryptionMode.ecdhe_p256 } as @MainActor @Sendable () -> ArchiveEncryptionContext.EncryptionMode)
    } else {
        try обработать("AppleArchive.ArchiveEncryptionContext.EncryptionMode.ecdhe_p256()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppleArchive.ArchiveEncryptionContext.EncryptionMode.rawValue(ArchiveEncryptionContext.EncryptionMode)", { $0.rawValue } as @MainActor @Sendable (ArchiveEncryptionContext.EncryptionMode) -> UInt32)
    } else {
        try обработать("AppleArchive.ArchiveEncryptionContext.EncryptionMode.rawValue(ArchiveEncryptionContext.EncryptionMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3615(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppleArchive.ArchiveEncryptionContext.EncryptionMode.init(rawValue:UInt32)", { ArchiveEncryptionContext.EncryptionMode(rawValue: $0) } as @MainActor @Sendable (UInt32) -> ArchiveEncryptionContext.EncryptionMode)
    } else {
        try обработать("AppleArchive.ArchiveEncryptionContext.EncryptionMode.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppleArchive.ArchiveEncryptionContext.EncryptionMode.rawValue(ArchiveEncryptionContext.EncryptionMode)", { $0.rawValue } as @MainActor @Sendable (ArchiveEncryptionContext.EncryptionMode) -> UInt32)
    } else {
        try обработать("AppleArchive.ArchiveEncryptionContext.EncryptionMode.rawValue(ArchiveEncryptionContext.EncryptionMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3618(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppleArchive.ArchiveEncryptionContext.Profile.hkdf_sha256_aesctr_hmac__ecdhe_p256__ecdsa_p256()", { ArchiveEncryptionContext.Profile.hkdf_sha256_aesctr_hmac__ecdhe_p256__ecdsa_p256 } as @MainActor @Sendable () -> ArchiveEncryptionContext.Profile)
    } else {
        try обработать("AppleArchive.ArchiveEncryptionContext.Profile.hkdf_sha256_aesctr_hmac__ecdhe_p256__ecdsa_p256()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppleArchive.ArchiveEncryptionContext.Profile.rawValue(ArchiveEncryptionContext.Profile)", { $0.rawValue } as @MainActor @Sendable (ArchiveEncryptionContext.Profile) -> UInt32)
    } else {
        try обработать("AppleArchive.ArchiveEncryptionContext.Profile.rawValue(ArchiveEncryptionContext.Profile)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3621(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppleArchive.ArchiveEncryptionContext.Profile.init(rawValue:UInt32)", { ArchiveEncryptionContext.Profile(rawValue: $0) } as @MainActor @Sendable (UInt32) -> ArchiveEncryptionContext.Profile)
    } else {
        try обработать("AppleArchive.ArchiveEncryptionContext.Profile.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppleArchive.ArchiveEncryptionContext.Profile.rawValue(ArchiveEncryptionContext.Profile)", { $0.rawValue } as @MainActor @Sendable (ArchiveEncryptionContext.Profile) -> UInt32)
    } else {
        try обработать("AppleArchive.ArchiveEncryptionContext.Profile.rawValue(ArchiveEncryptionContext.Profile)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3624(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppleArchive.ArchiveEncryptionContext.SignatureMode.ecdsa_p256()", { ArchiveEncryptionContext.SignatureMode.ecdsa_p256 } as @MainActor @Sendable () -> ArchiveEncryptionContext.SignatureMode)
    } else {
        try обработать("AppleArchive.ArchiveEncryptionContext.SignatureMode.ecdsa_p256()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppleArchive.ArchiveEncryptionContext.SignatureMode.rawValue(ArchiveEncryptionContext.SignatureMode)", { $0.rawValue } as @MainActor @Sendable (ArchiveEncryptionContext.SignatureMode) -> UInt32)
    } else {
        try обработать("AppleArchive.ArchiveEncryptionContext.SignatureMode.rawValue(ArchiveEncryptionContext.SignatureMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3627(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppleArchive.ArchiveEncryptionContext.SignatureMode.init(rawValue:UInt32)", { ArchiveEncryptionContext.SignatureMode(rawValue: $0) } as @MainActor @Sendable (UInt32) -> ArchiveEncryptionContext.SignatureMode)
    } else {
        try обработать("AppleArchive.ArchiveEncryptionContext.SignatureMode.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppleArchive.ArchiveEncryptionContext.SignatureMode.rawValue(ArchiveEncryptionContext.SignatureMode)", { $0.rawValue } as @MainActor @Sendable (ArchiveEncryptionContext.SignatureMode) -> UInt32)
    } else {
        try обработать("AppleArchive.ArchiveEncryptionContext.SignatureMode.rawValue(ArchiveEncryptionContext.SignatureMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3630(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppleArchive.ArchiveFlags.archiveDeduplicateData()", { ArchiveFlags.archiveDeduplicateData } as @MainActor @Sendable () -> ArchiveFlags)
    } else {
        try обработать("AppleArchive.ArchiveFlags.archiveDeduplicateData()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppleArchive.ArchiveFlags.rawValue(ArchiveFlags)", { $0.rawValue } as @MainActor @Sendable (ArchiveFlags) -> UInt64)
    } else {
        try обработать("AppleArchive.ArchiveFlags.rawValue(ArchiveFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3633(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppleArchive.ArchiveFlags.init(rawValue:UInt64)", { ArchiveFlags(rawValue: $0) } as @MainActor @Sendable (UInt64) -> ArchiveFlags)
    } else {
        try обработать("AppleArchive.ArchiveFlags.init(rawValue:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppleArchive.ArchiveFlags.rawValue(ArchiveFlags)", { $0.rawValue } as @MainActor @Sendable (ArchiveFlags) -> UInt64)
    } else {
        try обработать("AppleArchive.ArchiveFlags.rawValue(ArchiveFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3636(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppleArchive.ArchiveHash.crc32()", { ArchiveHash.crc32 } as @MainActor @Sendable () -> ArchiveHash)
    } else {
        try обработать("AppleArchive.ArchiveHash.crc32()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppleArchive.ArchiveHash.rawValue(ArchiveHash)", { $0.rawValue } as @MainActor @Sendable (ArchiveHash) -> UInt32)
    } else {
        try обработать("AppleArchive.ArchiveHash.rawValue(ArchiveHash)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3639(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppleArchive.ArchiveHash.init(rawValue:UInt32)", { ArchiveHash(rawValue: $0) } as @MainActor @Sendable (UInt32) -> ArchiveHash)
    } else {
        try обработать("AppleArchive.ArchiveHash.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppleArchive.ArchiveHash.rawValue(ArchiveHash)", { $0.rawValue } as @MainActor @Sendable (ArchiveHash) -> UInt32)
    } else {
        try обработать("AppleArchive.ArchiveHash.rawValue(ArchiveHash)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3642(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppleArchive.ArchiveHeader.EntryMessage.convertExclude()", { ArchiveHeader.EntryMessage.convertExclude } as @MainActor @Sendable () -> ArchiveHeader.EntryMessage)
    } else {
        try обработать("AppleArchive.ArchiveHeader.EntryMessage.convertExclude()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppleArchive.ArchiveHeader.EntryMessage.rawValue(ArchiveHeader.EntryMessage)", { $0.rawValue } as @MainActor @Sendable (ArchiveHeader.EntryMessage) -> UInt32)
    } else {
        try обработать("AppleArchive.ArchiveHeader.EntryMessage.rawValue(ArchiveHeader.EntryMessage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3645(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppleArchive.ArchiveHeader.EntryMessage.init(rawValue:UInt32)", { ArchiveHeader.EntryMessage(rawValue: $0) } as @MainActor @Sendable (UInt32) -> ArchiveHeader.EntryMessage)
    } else {
        try обработать("AppleArchive.ArchiveHeader.EntryMessage.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppleArchive.ArchiveHeader.EntryMessage.rawValue(ArchiveHeader.EntryMessage)", { $0.rawValue } as @MainActor @Sendable (ArchiveHeader.EntryMessage) -> UInt32)
    } else {
        try обработать("AppleArchive.ArchiveHeader.EntryMessage.rawValue(ArchiveHeader.EntryMessage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3648(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppleArchive.ArchiveHeader.EntryMessageStatus.cancel()", { ArchiveHeader.EntryMessageStatus.cancel } as @MainActor @Sendable () -> ArchiveHeader.EntryMessageStatus)
    } else {
        try обработать("AppleArchive.ArchiveHeader.EntryMessageStatus.cancel()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppleArchive.ArchiveHeader.EntryMessageStatus.rawValue(ArchiveHeader.EntryMessageStatus)", { $0.rawValue } as @MainActor @Sendable (ArchiveHeader.EntryMessageStatus) -> Int32)
    } else {
        try обработать("AppleArchive.ArchiveHeader.EntryMessageStatus.rawValue(ArchiveHeader.EntryMessageStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3651(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppleArchive.ArchiveHeader.EntryMessageStatus.init(rawValue:Int32)", { ArchiveHeader.EntryMessageStatus(rawValue: $0) } as @MainActor @Sendable (Int32) -> ArchiveHeader.EntryMessageStatus)
    } else {
        try обработать("AppleArchive.ArchiveHeader.EntryMessageStatus.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppleArchive.ArchiveHeader.EntryMessageStatus.rawValue(ArchiveHeader.EntryMessageStatus)", { $0.rawValue } as @MainActor @Sendable (ArchiveHeader.EntryMessageStatus) -> Int32)
    } else {
        try обработать("AppleArchive.ArchiveHeader.EntryMessageStatus.rawValue(ArchiveHeader.EntryMessageStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3654(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppleArchive.ArchiveHeader.EntryType.blockSpecial()", { ArchiveHeader.EntryType.blockSpecial } as @MainActor @Sendable () -> ArchiveHeader.EntryType)
    } else {
        try обработать("AppleArchive.ArchiveHeader.EntryType.blockSpecial()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppleArchive.ArchiveHeader.EntryType.rawValue(ArchiveHeader.EntryType)", { $0.rawValue } as @MainActor @Sendable (ArchiveHeader.EntryType) -> UInt32)
    } else {
        try обработать("AppleArchive.ArchiveHeader.EntryType.rawValue(ArchiveHeader.EntryType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3657(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppleArchive.ArchiveHeader.EntryType.init(rawValue:UInt32)", { ArchiveHeader.EntryType(rawValue: $0) } as @MainActor @Sendable (UInt32) -> ArchiveHeader.EntryType)
    } else {
        try обработать("AppleArchive.ArchiveHeader.EntryType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppleArchive.ArchiveHeader.EntryType.rawValue(ArchiveHeader.EntryType)", { $0.rawValue } as @MainActor @Sendable (ArchiveHeader.EntryType) -> UInt32)
    } else {
        try обработать("AppleArchive.ArchiveHeader.EntryType.rawValue(ArchiveHeader.EntryType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3660(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppleArchive.ArchiveHeader.FieldType.blob()", { ArchiveHeader.FieldType.blob } as @MainActor @Sendable () -> ArchiveHeader.FieldType)
    } else {
        try обработать("AppleArchive.ArchiveHeader.FieldType.blob()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppleArchive.ArchiveHeader.FieldType.rawValue(ArchiveHeader.FieldType)", { $0.rawValue } as @MainActor @Sendable (ArchiveHeader.FieldType) -> UInt32)
    } else {
        try обработать("AppleArchive.ArchiveHeader.FieldType.rawValue(ArchiveHeader.FieldType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3663(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppleArchive.ArchiveHeader.FieldType.init(rawValue:UInt32)", { ArchiveHeader.FieldType(rawValue: $0) } as @MainActor @Sendable (UInt32) -> ArchiveHeader.FieldType)
    } else {
        try обработать("AppleArchive.ArchiveHeader.FieldType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppleArchive.ArchiveHeader.FieldType.rawValue(ArchiveHeader.FieldType)", { $0.rawValue } as @MainActor @Sendable (ArchiveHeader.FieldType) -> UInt32)
    } else {
        try обработать("AppleArchive.ArchiveHeader.FieldType.rawValue(ArchiveHeader.FieldType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
