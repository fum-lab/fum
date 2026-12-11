import Foundation
import FUMStructuringOperatorMemory
import Testing

@Test func прежний64БитныйАдресСохраняетКодирование() throws {
    let прежниеБайты = Data("18446744073709551615".utf8)
    let адрес = try JSONDecoder().decode(ЛогическийАдресFUMOS.self, from: прежниеБайты)
    #expect(адрес == ЛогическийАдресFUMOS(смещение: .max))
    #expect(try JSONEncoder().encode(адрес) == прежниеБайты)
}

@Test func одинаковыеСмещенияРазныхПространствНеСовпадают() throws {
    let локальный = ЛогическийАдресFUMOS(смещение: 4120)
    let удалённый = ЛогическийАдресFUMOS(пространство: .max, смещение: 4120)
    #expect(Set([локальный, удалённый]).count == 2)
    let кодировщик = JSONEncoder()
    кодировщик.outputFormatting = .sortedKeys
    let байты = try кодировщик.encode(удалённый)
    #expect(String(decoding: байты, as: UTF8.self) ==
        #"{"пространство":"ffffffffffffffff","смещение":"0000000000001018"}"#)
    #expect(try JSONDecoder().decode(ЛогическийАдресFUMOS.self, from: байты) == удалённый)
}

@Test func адресНеПереноситсяВДругоеПространствоПриИсчерпании() throws {
    let адрес = ЛогическийАдресFUMOS(пространство: 7, смещение: .max - 1)
    #expect(try адрес.сдвинуть(на: 1) == ЛогическийАдресFUMOS(пространство: 7, смещение: .max))
    #expect(throws: ЛогическийАдресFUMOS.Отказ.исчерпаноПространство) {
        try адрес.сдвинуть(на: 2)
    }
}

@Test(arguments: [
    "-1", "18446744073709551616",
    #"{"пространство":"0000000000000000","смещение":"0000000000001018"}"#,
    #"{"пространство":"FFFFFFFFFFFFFFFF","смещение":"0000000000001018"}"#,
    #"{"пространство":"0000000000000007","смещение":"1018"}"#
])
func некорректноеКодированиеЛогическогоАдресаОтклоняется(_ строка: String) {
    #expect(throws: DecodingError.self) {
        try JSONDecoder().decode(ЛогическийАдресFUMOS.self, from: Data(строка.utf8))
    }
}
