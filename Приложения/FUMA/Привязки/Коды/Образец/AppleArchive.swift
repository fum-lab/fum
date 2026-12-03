// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import AppleArchive
import Foundation

@MainActor func примерAppleArchive(_ числа: inout [String: String]) {
    let _: UInt32.Type = ArchiveCompression.RawValue.self
    числа["AppleArchive.ArchiveCompression.init(rawValue:UInt32)"] = String(ArchiveCompression.lz4.rawValue as UInt32)
    числа["AppleArchive.ArchiveEncryptionContext.ChecksumMode.init(rawValue:UInt32)"] = String(ArchiveEncryptionContext.ChecksumMode.murmurhash64.rawValue as UInt32)
    числа["AppleArchive.ArchiveEncryptionContext.EncryptionMode.init(rawValue:UInt32)"] = String(ArchiveEncryptionContext.EncryptionMode.ecdhe_p256.rawValue as UInt32)
    числа["AppleArchive.ArchiveEncryptionContext.Profile.init(rawValue:UInt32)"] = String(ArchiveEncryptionContext.Profile.hkdf_sha256_aesctr_hmac__ecdhe_p256__ecdsa_p256.rawValue as UInt32)
    числа["AppleArchive.ArchiveEncryptionContext.SignatureMode.init(rawValue:UInt32)"] = String(ArchiveEncryptionContext.SignatureMode.ecdsa_p256.rawValue as UInt32)
    числа["AppleArchive.ArchiveFlags.init(rawValue:UInt64)"] = String(ArchiveFlags.archiveDeduplicateData.rawValue as UInt64)
    числа["AppleArchive.ArchiveHash.init(rawValue:UInt32)"] = String(ArchiveHash.crc32.rawValue as UInt32)
    числа["AppleArchive.ArchiveHeader.EntryMessage.init(rawValue:UInt32)"] = String(ArchiveHeader.EntryMessage.convertExclude.rawValue as UInt32)
    числа["AppleArchive.ArchiveHeader.EntryMessageStatus.init(rawValue:Int32)"] = String(ArchiveHeader.EntryMessageStatus.cancel.rawValue as Int32)
    числа["AppleArchive.ArchiveHeader.EntryType.init(rawValue:UInt32)"] = String(ArchiveHeader.EntryType.blockSpecial.rawValue as UInt32)
    числа["AppleArchive.ArchiveHeader.FieldType.init(rawValue:UInt32)"] = String(ArchiveHeader.FieldType.blob.rawValue as UInt32)
}
