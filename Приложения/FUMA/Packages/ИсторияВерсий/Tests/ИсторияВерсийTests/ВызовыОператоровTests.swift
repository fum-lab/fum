import Darwin
import Foundation
import Testing
import FUMStructuringOperatorMemory
@testable import ИсторияВерсий

@Test func вызовыПовторяютсяПоСохранённымВерсиям() throws {
    var корень = URL(fileURLWithPath: #filePath)
    for _ in 0..<7 { корень.deleteLastPathComponent() }
    let план = try Data(contentsOf: корень.appendingPathComponent("fuma/packages/история-версий/переход.json"))
    let временныйКаталог = FileManager.default.temporaryDirectory.appendingPathComponent("вызовы-\(UUID())")
    try FileManager.default.createDirectory(at: временныйКаталог, withIntermediateDirectories: false,
        attributes: [.posixPermissions: 0o700])
    defer { try? FileManager.default.removeItem(at: временныйКаталог) }
    let физическийПуть = try #require(realpath(временныйКаталог.path, nil))
    defer { free(физическийПуть) }
    let каталог = URL(fileURLWithPath: String(cString: физическийПуть), isDirectory: true)

    func определение(_ версия: Int, множитель: Int) -> Data {
        Data("""
        {
          "схема":"fum.определение-оператора.2", "идентификатор":"масштаб", "версия":\(версия),
          "правила":[], "определения":[], "шаги":[{
            "идентификатор":"вычисление", "оператор":"вычислить-JSON", "аргументы":{"граф":{
              "схема":"fuma.граф-JSON.2", "числа":"целые64-без-дробей", "переменные":[],
              "результат":["умножить",["переменная","вход"],\(множитель)]
            }}
          }]
        }
        """.utf8)
    }

    let первый: СсылкаНаВерсиюFUMA
    let второй: СсылкаНаВерсиюFUMA
    do {
        let история = try ИсторияВызововОператоровFUMA(каталог: каталог, план: план)
        try история.сохранитьОпределение(определение(1, множитель: 2))
        первый = try история.вызвать("7")
        try история.сохранитьОпределение(определение(2, множитель: 3))
        второй = try история.вызвать("7")
    }
    let открытая = try ИсторияВызововОператоровFUMA(открыть: каталог)
    #expect(try открытая.повторить(первый).результат == .текст("14"))
    #expect(try открытая.повторить(второй).результат == .текст("21"))
    #expect(try открытая.повторить(первый).версияОпределения == 1)
    #expect(try открытая.повторить(второй).версияОпределения == 2)
    let чужой = СсылкаНаВерсиюFUMA(номер: первый.номер, хэшЗаписи: второй.хэшЗаписи)
    #expect(throws: ОтказИстории.невернаяЗапись(первый.номер)) {
        try открытая.повторить(чужой)
    }
}
