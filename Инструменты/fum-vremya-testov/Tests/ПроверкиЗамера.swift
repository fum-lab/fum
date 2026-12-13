import Testing
@testable import ВремяТестовFUMA

@Test func полныйПрогонИзмеряетДвеСтадииОднократно() throws {
    let план = ПланЗамера(фильтр: nil, порогСекунд: 60)
    var показания = [0, 0, 4_000, 4_000, 26_000, 26_000].map(UInt64.init).makeIterator()
    var команды: [[String]] = []
    let отчёт = try измерить(план, часы: {
        let чтение = показания.next()
        return try #require(чтение)
    }) { команда in
        команды.append(команда)
        return 0
    }

    try #require(команды.count == 2)
    #expect(команды[0].first == "build" && команды[0].contains("--build-tests"))
    #expect(команды[1].first == "test" && команды[1].contains("--skip-build"))
    #expect(отчёт.сборка?.миллисекунды == 4_000)
    #expect(отчёт.тесты?.миллисекунды == 22_000)
    #expect(отчёт.всегоМиллисекунд == 26_000)
    #expect(!отчёт.порогДостигнут)
}

@Test func адресныйПрогонСохраняетОтказИПредупреждает() throws {
    let план = ПланЗамера(фильтр: "самосборкаFUMA", порогСекунд: 60)
    var показания = [0, 0, 1_000, 1_000, 60_000, 60_000].map(UInt64.init).makeIterator()
    let отчёт = try измерить(план, часы: {
        let чтение = показания.next()
        return try #require(чтение)
    }) { команда in
        if команда.first == "test" {
            #expect(команда.contains("--filter=самосборкаFUMA"))
            return 7
        }
        return 0
    }

    #expect(отчёт.фильтр == "самосборкаFUMA")
    #expect(отчёт.порогДостигнут)
    #expect(отчёт.код == 7)
}

@Test func отказСборкиСохраняетВремяИПропускаетТесты() throws {
    let план = ПланЗамера(фильтр: nil, порогСекунд: 60)
    var показания = [0, 0, 700, 700].map(UInt64.init).makeIterator()
    let отчёт = try измерить(план, часы: {
        let чтение = показания.next()
        return try #require(чтение)
    }) { команда in
        #expect(команда.first == "build")
        return 10
    }

    #expect(отчёт.сборка?.миллисекунды == 700)
    #expect(отчёт.тесты == nil)
    #expect(отчёт.код == 10)
}

@Test func готоваяСборкаЗапускаетТолькоТесты() throws {
    let план = ПланЗамера(фильтр: "выбранныйТест", порогСекунд: 60, собирает: false)
    var показания = [0, 0, 700, 700].map(UInt64.init).makeIterator()
    let отчёт = try измерить(план, часы: {
        let чтение = показания.next()
        return try #require(чтение)
    }) { команда in
        #expect(команда.first == "test")
        #expect(команда.contains("--skip-build"))
        #expect(команда.contains("--filter=выбранныйТест"))
        return 9
    }
    #expect(отчёт.сборка == nil)
    #expect(отчёт.тесты?.миллисекунды == 700)
    #expect(отчёт.код == 9)
}
