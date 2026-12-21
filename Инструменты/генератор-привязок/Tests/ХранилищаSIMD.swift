import Foundation
import Testing
@testable import FUMBindingGenerator

@Test func контрольХранилищSIMD() throws {
    let строки = [
        "Swift.Int8.SIMD2Storage.init()\tInt8.SIMD2Storage",
        "Swift.Int8.SIMD2Storage.scalarCount(Int8.SIMD2Storage)\tInt",
        "Swift.Int8.SIMD2Storage.subscript(Int8.SIMD2Storage,Int)\tInt8",
        "FUMA.SIMD.replacing(Int8.SIMD2Storage,Int,Int8)\tInt8.SIMD2Storage"
    ]
    let вход = try ПроверкаХранилищ.поток("входы", строки, типы: ["Int8"], размеры: [2])
    let запросы = try вход.split(separator: 10).map {
        try JSONDecoder().decode(ПроверкаЦелых.Запрос.self, from: $0)
    }
    #expect(запросы.prefix(4).map { $0.аргументы["2"] } == [nil, nil, "0", "1"])
    #expect(запросы.map(\.id) == запросы.indices.map { String($0) })
    #expect(запросы.filter { $0.операция.hasPrefix("FUMA.SIMD.") }.map { $0.аргументы["2"] } == ["-1", "2", "0", "1"])
    for набор in [Array(строки.dropLast()), строки + [строки[0]], строки + ["лишнее"], [строки[0], строки[1], строки[2] + "0", строки[3]]] {
        #expect(throws: Отказ.self) {
            try ПроверкаХранилищ.поток("входы", набор, типы: ["Int8"], размеры: [2])
        }
    }
}

@Test func порядокВектораSIMD() throws {
    let строки = [
        "Swift.SIMD3<Int8>.scalarCount(SIMD3<Int8>)\tInt",
        "Swift.Int.==(Int,Int)\tBool",
        "Swift.SIMD3<Int8>.random(in:ClosedRange<Int8>)\tSIMD3<Int8>",
        "Swift.SIMD3<Int8>.random(in:Range<Int8>)\tSIMD3<Int8>",
        "Swift.SIMD3<Int8>.hashValue(SIMD3<Int8>)\tInt",
        "Swift.SIMD3<Int8>.indices(SIMD3<Int8>)\tRange<Int>",
        "Swift.SIMD3<Int8>.description(SIMD3<Int8>)\tString",
        "Swift.SIMD3<Int8>.debugDescription(SIMD3<Int8>)\tString",
        "Swift.SIMD3<Int8>.min(SIMD3<Int8>)\tInt8",
        "Swift.SIMD3<Int8>.max(SIMD3<Int8>)\tInt8",
        "Swift.SIMD3<Int8>.wrappedSum(SIMD3<Int8>)\tInt8",
        "Swift.SIMD3<Int8>.&-(Int8,SIMD3<Int8>)\tSIMD3<Int8>",
        "Swift.SIMD3<Int8>.&-(SIMD3<Int8>,Int8)\tSIMD3<Int8>",
        "Swift.SIMD3<Int8>.&-(SIMD3<Int8>,SIMD3<Int8>)\tSIMD3<Int8>",
        "Swift.SIMD3<Int8>.x(SIMD3<Int8>)\tInt8",
        "Swift.SIMD3<Int8>.y(SIMD3<Int8>)\tInt8",
        "Swift.SIMD3<Int8>.z(SIMD3<Int8>)\tInt8",
        "Swift.SIMD3<Int8>.==(SIMD3<Int8>,SIMD3<Int8>)\tBool",
        "Swift.SIMD3<Int8>.!=(SIMD3<Int8>,SIMD3<Int8>)\tBool",
        "Swift.SIMD3<Int8>.subscript(SIMD3<Int8>,Int)\tInt8",
        "Swift.SIMD3<Int8>.init(Int8,Int8,Int8)\tSIMD3<Int8>"
    ]
    let вектор = "SIMD3<Int8>"
    let маска = "SIMDMask<\(вектор).MaskStorage>"
    var каталог = строки
    for поле in ["x", "y", "z"] {
        каталог.append("Swift.\(вектор).\(поле)(\(вектор),Int8) set\tVoid")
    }
    каталог.append("Swift.\(вектор).clamp(\(вектор),\(вектор),\(вектор)) mutating\tVoid")
    каталог.append("Swift.\(вектор).clamped(\(вектор),\(вектор),\(вектор))\t\(вектор)")
    каталог.append("Swift.SIMD2<Int8>.init(Int8,Int8)\tSIMD2<Int8>")
    for вызов in ["init()", "zero()", "one()", "init(repeating:Int8)",
                  "init(x:Int8,y:Int8,z:Int8)", "init(SIMD2<Int8>,Int8)"] {
        каталог.append("Swift.\(вектор).\(вызов)\t\(вектор)")
    }
    for знак in ["==", "!=", "<", "<=", ">", ">="] {
        for пара in ["Int8,\(вектор)", "\(вектор),Int8", "\(вектор),\(вектор)"] {
            каталог.append("Swift.\(вектор)..\(знак)(\(пара))\t\(маска)")
        }
    }
    for тип in ["Int8", вектор] {
        каталог.append("Swift.\(вектор).replacing(\(вектор),\(тип),\(маска))\t\(вектор)")
        каталог.append("Swift.\(вектор).replace(\(вектор),\(тип),\(маска)) mutating\tVoid")
    }
    каталог.append("Swift.\(вектор).~(\(вектор))\t\(вектор)")
    let изменяющие = ["&", "|", "^", "&<<", "&>>", "&+", "&*", "&-"]
    for знак in изменяющие {
        for правый in ["Int8", вектор] {
            каталог.append("Swift.\(вектор).\(знак)=(\(вектор),\(правый)) mutating\tVoid")
        }
    }
    for знак in ["/=", "%="] {
        for делитель in ["Int8", вектор] {
            каталог.append("Swift.\(вектор).\(знак)(\(вектор),\(делитель)) mutating\tVoid")
        }
    }
    for знак in ["/", "%", "&", "|", "^", "&<<", "&>>", "&+", "&*"] {
        for пара in ["Int8,\(вектор)", "\(вектор),Int8", "\(вектор),\(вектор)"] {
            каталог.append("Swift.\(вектор).\(знак)(\(пара))\t\(вектор)")
        }
    }
    for метод in ["nonzeroBitCount", "leadingZeroBitCount", "trailingZeroBitCount"] {
        каталог.append("Swift.\(вектор).\(метод)(\(вектор))\t\(вектор)")
    }
    func поток(_ часть: String) throws -> Data {
        try ПроверкаХранилищ.поток(часть, каталог, типы: ["Int8"], размеры: [3], векторы: true)
    }
    let вход = try поток("входы")
    let запросы = try вход.split(separator: 10).map {
        try JSONDecoder().decode(ПроверкаЦелых.Запрос.self, from: $0)
    }
    #expect(запросы.first?.аргументы == ["1":"1", "2":"2", "3":"3", "сохранить":"s0"])
    #expect(запросы.dropFirst().prefix(3).map { $0.аргументы["2"] } == ["0","1","2"])
    let выход = try поток("ожидания")
    let ответы = try выход.split(separator: 10).map {
        try JSONDecoder().decode([String:String].self, from: $0)["результат"]
    }
    #expect(Array(ответы.prefix(7)) == ["\"@s0\"", "1", "2", "3", "1", "2", "3"])
    #expect(Array(ответы[7...10]) == ["3", "1", "3", "6"])
    #expect(Array(ответы[11...13]) == ["[0,3]", "\"SIMD3<Int8>(1, 2, 3)\"", "\"SIMD3<Int8>(1, 2, 3)\""])
    #expect(запросы.filter { $0.операция.contains(".random(") }.map { $0.аргументы["1"] } == ["[7,7]", "[7,8]"])
    let хеши = запросы.filter { $0.операция.contains(".hashValue(") }
    try #require(хеши.count == 2)
    #expect(хеши[0].аргументы["1"] != хеши[1].аргументы["1"])
    let сравнение = try #require(запросы.firstIndex { $0.операция == "Swift.Int.==(Int,Int)" })
    #expect(ответы[сравнение] == "true")
    let разности = запросы.indices.filter { запросы[$0].операция.contains(".&-(") }
    #expect(разности.map { Array(ответы[($0 + 1)...($0 + 3)]) } ==
            [["127", "126", "125"], ["-1", "0", "1"], ["-1", "1", "0"]])
    let замены = запросы.indices.filter { запросы[$0].операция.contains(".replacing(") }
    try #require(замены.count == 18)
    let изменения = запросы.indices.filter { запросы[$0].операция.contains(".replace(") }
    try #require(изменения.count == 18)
    for (i, j) in zip(замены, изменения) {
        #expect(ответы[j] == "null")
        #expect(запросы[i].аргументы["1"] != запросы[j].аргументы["1"])
        #expect(запросы[i].аргументы["2"] == запросы[j].аргументы["2"])
        #expect(запросы[i].аргументы["3"] == запросы[j].аргументы["3"])
    }
    let образцы = замены.map { i in ["1", "2", "3"].compactMap { запросы[i + 1].аргументы[$0] } }
    #expect(Array(образцы[6...8]) == [["1","2","0"], ["0","2","3"], ["64","2","3"]])
    let деления = запросы.indices.filter {
        запросы[$0].операция.contains("./(") || запросы[$0].операция.contains(".%(")
    }
    try #require(деления.count == 6)
    let присваивания = запросы.indices.filter { запросы[$0].операция.contains("./=(") || запросы[$0].операция.contains(".%=(") }
    try #require(присваивания.count == 4)
    let итоги = присваивания.map { i in ["1", "2", "3"].compactMap { запросы[i + 1].аргументы[$0] } }
    #expect(итоги == [["-3","-3","-3"], ["32","16","8"], ["-1","-1","-1"], ["0","1","2"]])
    for i in присваивания {
        #expect(ответы[i] == "null")
        #expect(запросы[i].аргументы["1"] == запросы[i + 2].аргументы["1"])
    }
    let эталоны = деления.map { i in ["1", "2", "3"].compactMap { запросы[i + 1].аргументы[$0] } }
    #expect(эталоны == [["-3","-1","0"], ["0","1","1"], ["32","16","8"],
                         ["-1","-3","-7"], ["1","0","1"], ["0","1","2"]])
    func результат(_ вызов: String) throws -> [String] {
        let i = try #require(запросы.firstIndex { $0.операция == "Swift.\(вектор).\(вызов)" })
        return ["1", "2", "3"].compactMap { запросы[i + 1].аргументы[$0] }
    }
    for знак in изменяющие {
        for правый in ["Int8", вектор] {
            let ключ = "Swift.\(вектор).\(знак)=(\(вектор),\(правый)) mutating"
            let i = try #require(запросы.firstIndex { $0.операция == ключ })
            #expect(ответы[i] == "null")
            #expect(запросы[i].аргументы["1"] == запросы[i + 2].аргументы["1"])
        }
    }
    #expect(try результат("^=(\(вектор),\(вектор)) mutating") == ["65","67","65"])
    #expect(try результат("&<<=(\(вектор),Int8) mutating") == ["-128","-126","-124"])
    #expect(try результат("&>>=(\(вектор),\(вектор)) mutating") == ["0","65","33"])
    #expect(try результат("&+=(\(вектор),\(вектор)) mutating") == ["-128","-127","-126"])
    #expect(try результат("&*=(\(вектор),\(вектор)) mutating") == ["127","-2","125"])
    #expect(try результат("&-=(\(вектор),\(вектор)) mutating") == ["127","126","125"])
    #expect(try результат("clamp(\(вектор),\(вектор),\(вектор)) mutating") == ["2","1","3"])
    #expect(try результат("clamped(\(вектор),\(вектор),\(вектор))") == ["2","1","3"])
    #expect(try результат("&>>(Int8,\(вектор))") == ["-1", "-7", "-4"])
    #expect(try результат("&<<(Int8,\(вектор))") == ["-128", "-7", "-14"])
    #expect(try результат("~(\(вектор))") == ["-2", "-3", "-4"])
    #expect(try результат("^(\(вектор),\(вектор))") == ["65", "67", "65"])
    #expect(try результат("nonzeroBitCount(\(вектор))") == ["0","1","2"])
    #expect(try результат("leadingZeroBitCount(\(вектор))") == ["8","0","4"])
    #expect(try результат("trailingZeroBitCount(\(вектор))") == ["8","7","2"])
    #expect(try результат("&+(Int8,\(вектор))") == ["-128","-127","-126"])
    #expect(try результат("&*(Int8,\(вектор))") == ["127","-2","125"])
    #expect(try результат("&+(\(вектор),Int8)") == ["-65","-64","-63"])
    #expect(try результат("&*(\(вектор),Int8)") == ["-64","63","-66"])
    #expect(try результат("&+(\(вектор),\(вектор))") == ["-128","-127","-126"])
    #expect(try результат("&*(\(вектор),\(вектор))") == ["127","-2","125"])
    #expect(try результат("y(\(вектор),Int8) set") == ["1","99","3"])
    #expect(try результат("init()") == ["0","0","0"])
    #expect(try результат("zero()") == ["0","0","0"])
    #expect(try результат("one()") == ["1","1","1"])
    #expect(try результат("init(repeating:Int8)") == ["7","7","7"])
    #expect(try результат("init(x:Int8,y:Int8,z:Int8)") == ["1","2","3"])
    #expect(try результат("init(SIMD2<Int8>,Int8)") == ["1","2","3"])
    #expect(запросы.suffix(5).allSatisfy { $0.операция == "освободить-значение" })
    #expect(Set(запросы.compactMap { $0.аргументы["сохранить"] }) == Set(запросы.compactMap { $0.аргументы["имя"] }))
    #expect(Array(ответы.suffix(2)) == ["true", "true"])
}

@Test func дробныйВекторSIMD() throws {
    let v = "SIMD2<Float16>", f = "Float16", m = "SIMDMask<\(v).MaskStorage>"
    var строки = ["Swift.FloatingPointRoundingRule.toNearestOrEven()\tFloatingPointRoundingRule"]
    func ключ(_ имя: String, _ типы: String, _ тип: String) {
        let окончание = тип == "Void" ? " mutating" : ""
        строки.append("Swift.\(v).\(имя)(\(типы))\(окончание)\t\(тип)")
    }
    for имя in ["init", "zero", "one"] { ключ(имя, "", v) }
    ключ("init", "repeating:Float16", v)
    ключ("init", "x:Float16,y:Float16", v)
    ключ("init", "\(f),\(f)", v)
    ключ("scalarCount", v, "Int")
    ключ("indices", v, "Range<Int>")
    строки.append("Swift.Int.==(Int,Int)\tBool")
    ключ("random", "in:ClosedRange<Float16>", v)
    ключ("random", "in:Range<Float16>", v)
    ключ("hashValue", v, "Int")
    ключ("description", v, "String")
    ключ("debugDescription", v, "String")
    for поле in ["x", "y"] { строки.append("Swift.\(v).\(поле)(\(v),Float16) set\tVoid") }
    ключ("subscript", "\(v),Int", f)
    for имя in ["x","y","sum","min","max"] { ключ(имя, v, f) }
    for имя in ["==","!="] { ключ(имя, "\(v),\(v)", "Bool") }
    for пара in ["\(f),\(v)", "\(v),\(f)", "\(v),\(v)"] {
        for имя in ["+","-","*","/"] {
            ключ(имя, пара, v)
            if пара.hasPrefix(v) { ключ(имя + "=", пара, "Void") }
        }
        for имя in [".==",".!=",".<",".<=",".>",".>="] { ключ(имя, пара, m) }
        ключ("addingProduct", "\(v),\(пара)", v)
        ключ("addProduct", "\(v),\(пара)", "Void")
    }
    for тип in [v, f] {
        ключ("replacing", "\(v),\(тип),\(m)", v)
        ключ("replace", "\(v),\(тип),\(m)", "Void")
    }
    ключ("clamp", "\(v),\(v),\(v)", "Void")
    ключ("clamped", "\(v),\(v),\(v)", v)
    ключ("-", v, v)
    ключ("squareRoot", v, v)
    ключ("formSquareRoot", v, "Void")
    ключ("rounded", "\(v),FloatingPointRoundingRule", v)
    ключ("round", "\(v),FloatingPointRoundingRule", "Void")
    let вход = try ПроверкаХранилищ.поток("входы", строки, типы: [f], размеры: [2], векторы: true)
    let выход = try ПроверкаХранилищ.поток("ожидания", строки, типы: [f], размеры: [2], векторы: true)
    let ответы = try выход.split(separator: 10).map { try JSONDecoder().decode([String:String].self, from: $0)["результат"] }
    #expect(Array(ответы[9...11]) == ["[0,2]", "\"SIMD2<Float16>(1.0, 2.0)\"", "\"SIMD2<Float16>(1.0, 2.0)\""])
    let запросы = try вход.split(separator: 10).map {
        try JSONDecoder().decode(ПроверкаЦелых.Запрос.self, from: $0)
    }
    let выборки = запросы.filter { $0.операция.contains(".random(") }
    #expect(выборки.map { $0.аргументы["1"] } == ["[7,7]", "[0,1]"])
    let имяВыборки = try #require(выборки.last?.аргументы["сохранить"])
    let проверки = запросы.filter { $0.аргументы["1"] == "@" + имяВыборки }
    #expect(проверки.map(\.операция) == ["Swift.\(v)..<(\(v),\(f))", "Swift.\(v)..>=(\(v),\(f))"])
    #expect(проверки.map { $0.аргументы["2"] } == ["1", "0"])
    func сверить(_ вызов: String, _ x: String, _ y: String) throws {
        let i = try #require(запросы.firstIndex { $0.операция == "Swift.\(v).\(вызов)" })
        #expect(запросы[i + 1].аргументы["1"] == x)
        #expect(запросы[i + 1].аргументы["2"] == y)
        if вызов.hasSuffix(" mutating") {
            #expect(запросы[i].аргументы["1"] == запросы[i + 2].аргументы["1"])
        }
    }
    try сверить("*(\(v),\(f))", "-0.5", "-1.0")
    try сверить("-=(\(v),\(f)) mutating", "1.5", "2.5")
    try сверить("addProduct(\(v),\(f),\(v)) mutating", "0.0", "1.5")
    try сверить("x(\(v),Float16) set", "99", "2")
    try сверить("squareRoot(\(v))", "0.5", "1.5")
    try сверить("round(\(v),FloatingPointRoundingRule) mutating", "-2.0", "2.0")
}
