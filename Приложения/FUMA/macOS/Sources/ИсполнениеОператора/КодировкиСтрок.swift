// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation

extension КаталогAPI {
    mutating func подключитьКодировкиСтрок() {
        добавить("Foundation.String.Encoding.ascii()", "String.Encoding", "{ String.Encoding.ascii } as @Sendable () -> String.Encoding", { String.Encoding.ascii } as @Sendable () -> String.Encoding)
        добавить("Foundation.String.Encoding.iso2022JP()", "String.Encoding", "{ String.Encoding.iso2022JP } as @Sendable () -> String.Encoding", { String.Encoding.iso2022JP } as @Sendable () -> String.Encoding)
        добавить("Foundation.String.Encoding.isoLatin1()", "String.Encoding", "{ String.Encoding.isoLatin1 } as @Sendable () -> String.Encoding", { String.Encoding.isoLatin1 } as @Sendable () -> String.Encoding)
        добавить("Foundation.String.Encoding.isoLatin2()", "String.Encoding", "{ String.Encoding.isoLatin2 } as @Sendable () -> String.Encoding", { String.Encoding.isoLatin2 } as @Sendable () -> String.Encoding)
        добавить("Foundation.String.Encoding.japaneseEUC()", "String.Encoding", "{ String.Encoding.japaneseEUC } as @Sendable () -> String.Encoding", { String.Encoding.japaneseEUC } as @Sendable () -> String.Encoding)
        добавить("Foundation.String.Encoding.macOSRoman()", "String.Encoding", "{ String.Encoding.macOSRoman } as @Sendable () -> String.Encoding", { String.Encoding.macOSRoman } as @Sendable () -> String.Encoding)
        добавить("Foundation.String.Encoding.nextstep()", "String.Encoding", "{ String.Encoding.nextstep } as @Sendable () -> String.Encoding", { String.Encoding.nextstep } as @Sendable () -> String.Encoding)
        добавить("Foundation.String.Encoding.nonLossyASCII()", "String.Encoding", "{ String.Encoding.nonLossyASCII } as @Sendable () -> String.Encoding", { String.Encoding.nonLossyASCII } as @Sendable () -> String.Encoding)
        добавить("Foundation.String.Encoding.shiftJIS()", "String.Encoding", "{ String.Encoding.shiftJIS } as @Sendable () -> String.Encoding", { String.Encoding.shiftJIS } as @Sendable () -> String.Encoding)
        добавить("Foundation.String.Encoding.symbol()", "String.Encoding", "{ String.Encoding.symbol } as @Sendable () -> String.Encoding", { String.Encoding.symbol } as @Sendable () -> String.Encoding)
        добавить("Foundation.String.Encoding.unicode()", "String.Encoding", "{ String.Encoding.unicode } as @Sendable () -> String.Encoding", { String.Encoding.unicode } as @Sendable () -> String.Encoding)
        добавить("Foundation.String.Encoding.utf16()", "String.Encoding", "{ String.Encoding.utf16 } as @Sendable () -> String.Encoding", { String.Encoding.utf16 } as @Sendable () -> String.Encoding)
        добавить("Foundation.String.Encoding.utf16BigEndian()", "String.Encoding", "{ String.Encoding.utf16BigEndian } as @Sendable () -> String.Encoding", { String.Encoding.utf16BigEndian } as @Sendable () -> String.Encoding)
        добавить("Foundation.String.Encoding.utf16LittleEndian()", "String.Encoding", "{ String.Encoding.utf16LittleEndian } as @Sendable () -> String.Encoding", { String.Encoding.utf16LittleEndian } as @Sendable () -> String.Encoding)
        добавить("Foundation.String.Encoding.utf32()", "String.Encoding", "{ String.Encoding.utf32 } as @Sendable () -> String.Encoding", { String.Encoding.utf32 } as @Sendable () -> String.Encoding)
        добавить("Foundation.String.Encoding.utf32BigEndian()", "String.Encoding", "{ String.Encoding.utf32BigEndian } as @Sendable () -> String.Encoding", { String.Encoding.utf32BigEndian } as @Sendable () -> String.Encoding)
        добавить("Foundation.String.Encoding.utf32LittleEndian()", "String.Encoding", "{ String.Encoding.utf32LittleEndian } as @Sendable () -> String.Encoding", { String.Encoding.utf32LittleEndian } as @Sendable () -> String.Encoding)
        добавить("Foundation.String.Encoding.utf8()", "String.Encoding", "{ String.Encoding.utf8 } as @Sendable () -> String.Encoding", { String.Encoding.utf8 } as @Sendable () -> String.Encoding)
        добавить("Foundation.String.Encoding.windowsCP1250()", "String.Encoding", "{ String.Encoding.windowsCP1250 } as @Sendable () -> String.Encoding", { String.Encoding.windowsCP1250 } as @Sendable () -> String.Encoding)
        добавить("Foundation.String.Encoding.windowsCP1251()", "String.Encoding", "{ String.Encoding.windowsCP1251 } as @Sendable () -> String.Encoding", { String.Encoding.windowsCP1251 } as @Sendable () -> String.Encoding)
        добавить("Foundation.String.Encoding.windowsCP1252()", "String.Encoding", "{ String.Encoding.windowsCP1252 } as @Sendable () -> String.Encoding", { String.Encoding.windowsCP1252 } as @Sendable () -> String.Encoding)
        добавить("Foundation.String.Encoding.windowsCP1253()", "String.Encoding", "{ String.Encoding.windowsCP1253 } as @Sendable () -> String.Encoding", { String.Encoding.windowsCP1253 } as @Sendable () -> String.Encoding)
        добавить("Foundation.String.Encoding.windowsCP1254()", "String.Encoding", "{ String.Encoding.windowsCP1254 } as @Sendable () -> String.Encoding", { String.Encoding.windowsCP1254 } as @Sendable () -> String.Encoding)
        добавить("Foundation.String.Encoding.init(rawValue:UInt)", "String.Encoding", "{ String.Encoding(rawValue: $0) } as @Sendable (UInt) -> String.Encoding", { String.Encoding(rawValue: $0) } as @Sendable (UInt) -> String.Encoding)
        добавить("Foundation.String.Encoding.rawValue(String.Encoding)", "UInt", "{ $0.rawValue } as @Sendable (String.Encoding) -> UInt", { $0.rawValue } as @Sendable (String.Encoding) -> UInt)
        добавить("Foundation.String.data(String,using:String.Encoding)", "Data?", "{ $0.data(using: $1) } as @Sendable (String, String.Encoding) -> Data?", { $0.data(using: $1) } as @Sendable (String, String.Encoding) -> Data?)
        добавить("Foundation.String.data(String,using:String.Encoding,allowLossyConversion:Bool)", "Data?", "{ $0.data(using: $1, allowLossyConversion: $2) } as @Sendable (String, String.Encoding, Bool) -> Data?", { $0.data(using: $1, allowLossyConversion: $2) } as @Sendable (String, String.Encoding, Bool) -> Data?)
        добавить("Foundation.String.init(data:Data,encoding:String.Encoding)", "String?", "{ String(data: $0, encoding: $1) } as @Sendable (Data, String.Encoding) -> String?", { String(data: $0, encoding: $1) } as @Sendable (Data, String.Encoding) -> String?)
        добавить("Foundation.String.init(bytes:[UInt8],encoding:String.Encoding)", "String?", "{ String(bytes: $0, encoding: $1) } as @Sendable ([UInt8], String.Encoding) -> String?", { String(bytes: $0, encoding: $1) } as @Sendable ([UInt8], String.Encoding) -> String?)
        добавить("Foundation.String.init(bytes:Data,encoding:String.Encoding)", "String?", "{ String(bytes: $0, encoding: $1) } as @Sendable (Data, String.Encoding) -> String?", { String(bytes: $0, encoding: $1) } as @Sendable (Data, String.Encoding) -> String?)
    }
}
