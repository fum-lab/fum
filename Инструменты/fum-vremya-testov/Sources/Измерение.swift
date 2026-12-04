struct ПланЗамера {
    let фильтр: String?
    let порогСекунд: Int

    private static let флаги = [
        "--jobs", "3", "-Xswiftc", "-strict-concurrency=complete", "-Xswiftc", "-warnings-as-errors",
    ]

    var сборка: [String] {
        ["build", "--build-tests"] + Self.флаги
    }

    var тесты: [String] {
        let выбор = фильтр.map { ["--filter=\($0)"] } ?? []
        return ["test", "--skip-build"] + Self.флаги + выбор
    }
}

struct СтадияЗамера: Encodable {
    let миллисекунды: UInt64
    let код: Int32
}

struct ОтчётЗамера: Encodable {
    let схема = "fum.время-тестов-FUMA.1"
    let фильтр: String?
    let порогСекунд: Int
    let сборка: СтадияЗамера
    let тесты: СтадияЗамера?
    let всегоМиллисекунд: UInt64
    let порогДостигнут: Bool
    var код: Int32 { тесты?.код ?? сборка.код }
}

func измерить(
    _ план: ПланЗамера, часы: () throws -> UInt64, запуск: ([String]) throws -> Int32
) rethrows -> ОтчётЗамера {
    let начало = try часы()
    func стадия(_ аргументы: [String]) throws -> СтадияЗамера {
        let от = try часы()
        let код = try запуск(аргументы)
        return СтадияЗамера(миллисекунды: try часы() - от, код: код)
    }

    let сборка = try стадия(план.сборка)
    let тесты = сборка.код == 0 ? try стадия(план.тесты) : nil
    let всего = try часы() - начало
    return ОтчётЗамера(
        фильтр: план.фильтр, порогСекунд: план.порогСекунд, сборка: сборка, тесты: тесты,
        всегоМиллисекунд: всего, порогДостигнут: всего / 1_000 >= UInt64(план.порогСекунд))
}
