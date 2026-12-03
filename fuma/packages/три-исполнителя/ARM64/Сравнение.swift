import Foundation

private typealias Вызов = @convention(c) (Int64, Int64, Int64) -> FUMResult
private struct Случай: Decodable {
    let вход: [String]
    let ответ: String
}
private struct Тройка {
    let а, б, в: Int64
}
private func часы() -> UInt64 { DispatchTime.now().uptimeNanoseconds }

@inline(never) private func серия(_ входы: [Тройка], _ раз: Int, _ вызов: Вызов) -> (UInt64, Int64) {
    var сумма: Int64 = 0
    let начало = часы()
    for i in 0..<раз {
        let t = входы[i % входы.count]
        let r = вызов(t.а, t.б, t.в)
        precondition(r.valid == 1)
        сумма &+= r.value
    }
    return (часы() - начало, сумма)
}

// Прямой вызов с обычным Optional позволяет отдельно оценить цену общего интерфейса.
@inline(never) private func напрямую(_ входы: [Тройка], _ раз: Int) -> (UInt64, Int64) {
    var сумма: Int64 = 0
    let начало = часы()
    for i in 0..<раз {
        let t = входы[i % входы.count]
        сумма &+= вычислить(t.а, t.б, t.в)!
    }
    return (часы() - начало, сумма)
}

@main private enum Сравнение {
    static func main() throws {
        let swift: Вызов = { a, b, c in
            guard let число = вычислить(a, b, c) else { return FUMResult(value: 0, valid: 0) }
            return FUMResult(value: число, valid: 1)
        }
        let пустой: Вызов = { a, _, _ in FUMResult(value: a, valid: 1) }
        let случаи = try JSONDecoder().decode([Случай].self, from: FileHandle.standardInput.readDataToEndOfFile())
        var входы: [Тройка] = [], ответы: [String] = []
        var первый: [String: UInt64] = [:]
        for пример in случаи {
            let v = пример.вход.map { Int64($0)! }
            precondition(v.count == 3)
            for (имя, вызов) in [("arm64", fum_arithmetic as Вызов), ("swift", swift)] {
                let начало = часы()
                let r = вызов(v[0], v[1], v[2])
                let время = часы() - начало
                if первый[имя] == nil { первый[имя] = время }
                precondition(r.valid == 1 || (r.valid == 0 && r.value == 0))
                let текст = r.valid == 1 ? String(r.value) : "отказ"
                precondition(текст == пример.ответ, "\(имя) \(v) \(текст)")
            }
            ответы.append(пример.ответ)
            if пример.ответ != "отказ" { входы.append(Тройка(а: v[0], б: v[1], в: v[2])) }
        }
        precondition(!входы.isEmpty)
        var итог: [String: Any] = ["совпалиSwiftИARM64": ответы, "первыйВызовНс": первый]
        if CommandLine.arguments.dropFirst() == ["--измерить"] {
            let раз = 1_200_000
            var времена: [String: [UInt64]] = [:]
            let числа = ответы.compactMap(Int64.init)
            precondition(раз % числа.count == 0)
            let сумма = числа.reduce(0, &+) &* Int64(раз / числа.count)
            let контроль = входы.map(\.а).reduce(0, &+) &* Int64(раз / числа.count)
            let режимы = ["arm64", "swiftC", "swift", "контроль"]
            for круг in 0...12 {
                for i in режимы.indices {
                    let имя = режимы[(круг + i) % режимы.count]
                    let результат: (UInt64, Int64)
                    switch имя {
                    case "arm64": результат = серия(входы, раз, fum_arithmetic)
                    case "swiftC": результат = серия(входы, раз, swift)
                    case "swift": результат = напрямую(входы, раз)
                    default: результат = серия(входы, раз, пустой)
                    }
                    precondition(результат.1 == (имя == "контроль" ? контроль : сумма))
                    if круг > 0 { времена[имя, default: []].append(результат.0) }
                }
            }
            итог["вызововВСерии"] = раз
            итог["сумма"] = String(сумма)
            итог["серииНс"] = времена
        }
        let данные = try JSONSerialization.data(withJSONObject: итог, options: [.sortedKeys, .prettyPrinted])
        print(String(decoding: данные, as: UTF8.self))
    }
}
