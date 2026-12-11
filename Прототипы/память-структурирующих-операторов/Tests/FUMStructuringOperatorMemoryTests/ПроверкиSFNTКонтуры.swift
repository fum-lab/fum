import Foundation
import Testing
#if canImport(CoreText)
import CoreText
#endif
@testable import FUMStructuringOperatorMemory

@Test func байтыКомпонентаРазбираетИнтерпретаторFUMA() throws {
    #expect(try КонтурыSFNT.разобратьКомпонент([2, 38, 0, 41, 255, 1][...]) ==
        [41, -1, 1, 6, 1, 0, 1])
    #expect(try КонтурыSFNT.разобратьКомпонент([1, 7, 0, 73, 128, 0, 127, 255][...]) ==
        [73, -32768, 32767, 8, 0, 1, 0])
    #expect(throws: (any Error).self) {
        try КонтурыSFNT.разобратьКомпонент([0, 10, 0, 41, 0, 0][...])
    }
    #expect(throws: (any Error).self) {
        try КонтурыSFNT.разобратьКомпонент([1, 7, 0, 73, 128, 0, 127][...])
    }
}

@Suite
struct ПроверкиSFNTКонтуры {
    @Test func test_ЗаголовокГлифаЧитаетсяОтносительноСреза() throws {
        var байты = [UInt8](repeating: 0, count: 13)
        #expect(try КонтурыSFNT.разобрать(байты[3...]).isEmpty)
        байты[4] = 1
        #expect(throws: КонтурыSFNT.Ошибка.повреждение) { try КонтурыSFNT.разобрать(байты[3...]) }
        байты[3] = 255
        байты[4] = 255
        #expect(throws: КонтурыSFNT.Ошибка.составной) { try КонтурыSFNT.разобрать(байты[3...]) }
        #expect(throws: КонтурыSFNT.Ошибка.повреждение) { try КонтурыSFNT.разобрать(байты[3..<12]) }
    }

    @Test func test_ПроисхождениеПростогоИСоставногоГлифа() throws {
        let байты = try synthax(), шрифт = try КонтурыSFNT(байты)
        let простой = try шрифт.прочитатьСПроисхождением("A")
        let составной = try шрифт.прочитатьСПроисхождением("В")
        #expect(простой.скаляр == 65)
        #expect(простой.источникСопоставления == шрифт.карта.источник("A"))
        #expect(простой.запись.глиф == (try шрифт.прочитать("A")).глиф)
        #expect(простой.ссылки.isEmpty)
        #expect(простой.тела.count == 1)
        #expect(простой.тела.first?.контуры == 0..<простой.запись.глиф.контурнаяМодель.контуры.count)
        #expect(составной.скаляр == 1042)
        #expect(!составной.ссылки.isEmpty)
        #expect(составной.ссылки.map(\.цель) == составной.запись.компоненты)
        #expect(составной.ссылки.allSatisfy {
            let начало = $0.исходнаяЗапись.lowerBound
            return Int(байты[начало + 2]) * 256 + Int(байты[начало + 3]) == $0.потомок
        })
        #expect(составной.определения["метрики-ttf"]?.версия == 2)
        #expect(составной.тела.flatMap(\.поля).allSatisfy { составной.определения[$0.граф] != nil })
        for отчёт in [простой, составной] {
            for тело in отчёт.тела {
                let ссылки = отчёт.ссылки.filter { $0.родитель == тело.номер }.map(\.исходнаяЗапись)
                let интервалы = (тело.поля.map(\.байты) + тело.неразобранныеДиапазоны + ссылки)
                    .filter { !$0.isEmpty }.sorted { $0.lowerBound < $1.lowerBound }
                var следующий = тело.байты.lowerBound
                for интервал in интервалы {
                    #expect(интервал.lowerBound == следующий)
                    следующий = интервал.upperBound
                }
                #expect(следующий == тело.байты.upperBound)
            }
        }
        #expect(try каноническиеДанные(составной) ==
            каноническиеДанные(шрифт.прочитатьСПроисхождением("В")))
    }

    @Test func test_ОтказыГлифаСохраняютАбсолютноеОкно() throws {
        let байты = try synthax(), шрифт = try КонтурыSFNT(байты)
        let простой = try шрифт.прочитатьСПроисхождением("A")
        let тело = try #require(простой.тела.first)
        let флаги = try #require(тело.поля.first { $0.имя == "flags" })
        let начало = флаги.байты.lowerBound
        var копия = байты
        копия[начало] |= 128
        do {
            _ = try КонтурыSFNT.прочитатьСПроисхождением(копия, скаляр: "A")
            Issue.record("Ожидался отказ флагов")
        } catch let отказ as ДиагностикаТаблицSFNT {
            #expect(отказ.стадия == "флаги-точек-глифа")
            #expect(отказ.байты == [начало..<min(начало + 16, тело.байты.upperBound)])
        }
        let составной = try шрифт.прочитатьСПроисхождением("В")
        let ссылка = try #require(составной.ссылки.first)
        let номер = ссылка.исходнаяЗапись.lowerBound + 2
        копия = байты
        копия.replaceSubrange(номер..<(номер + 2), with: [255, 255])
        do {
            _ = try КонтурыSFNT.прочитатьСПроисхождением(копия, скаляр: "В")
            Issue.record("Ожидался отказ ссылки на компонент")
        } catch let отказ as ДиагностикаТаблицSFNT {
            #expect(отказ.стадия == "переход-составного-глифа")
            #expect(отказ.байты == [ссылка.исходнаяЗапись])
        }
    }

    @Test func test_СледСохраняетДействительныеВызовыВПорядкеЧтения() throws {
        let байты = try synthax(), шрифт = try КонтурыSFNT(байты)
        let простой = try шрифт.прочитатьСПроисхождением("A")
        let составной = try КонтурыSFNT.прочитатьСПроисхождением(байты, скаляр: "В")
        #expect(простой.след.prefix(2).map(\.определение) == ["метрики-ttf", "метрики-ttf"])
        #expect(!простой.след.contains { $0.определение == "составной-глиф-ttf" })
        #expect(составной.след.prefix(2).map(\.определение) == ["каталог-sfnt", "каталог-sfnt"])
        let ссылка = try #require(составной.ссылки.first)
        #expect(составной.след.contains {
            $0.определение == "переход-составного-глифа-ttf" && $0.байты == [ссылка.исходнаяЗапись]
        })
        #expect(составной.пропущеноВызовов == 0)
        #expect(составной.след.allSatisfy { !$0.шаги.isEmpty && !$0.хэшОпределения.isEmpty })
        let толькоГлиф = try шрифт.прочитатьСПроисхождением("В")
        #expect(Array(составной.след.suffix(толькоГлиф.след.count)) == толькоГлиф.след)
    }

    @Test func test_ИсточникиПараметровШрифтаСвязаныСВходнымиТаблицами() throws {
        let байты = try synthax(), шрифт = try КонтурыSFNT(байты)
        let отчёт = try шрифт.прочитатьСПроисхождением("A")
        let каталог = try ОператорРазбораSFNT.выполнить(байты)
        #expect(отчёт.таблицыПараметров.map(\.тег) == ["head", "maxp", "hhea"])
        let ожидается = [
            "head": ["unitsPerEm": 18, "indexToLocFormat": 50, "glyphDataFormat": 52],
            "maxp": ["numGlyphs": 4],
            "hhea": ["numberOfHMetrics": 34],
        ]
        for таблица in отчёт.таблицыПараметров {
            let запись = try #require(каталог.таблицы.first { $0.тег == таблица.тег })
            let начало = Int(запись.смещение.значение)
            #expect(таблица.байты == начало..<Int(запись.диапазонДанных.upperBound))
            let позиции = try #require(ожидается[таблица.тег])
            #expect(таблица.поля.count == позиции.count)
            for поле in таблица.поля {
                let смещение = try #require(позиции[поле.имя])
                let p = начало + смещение
                #expect(поле.байты == p..<(p + 2))
                #expect(поле.значение == Int(байты[p]) * 256 + Int(байты[p + 1]))
            }
            let покрытие = (таблица.поля.map(\.байты) + таблица.неразобранныеДиапазоны)
                .sorted { $0.lowerBound < $1.lowerBound }
            #expect(покрытие.flatMap { Array($0) } == Array(таблица.байты))
        }
        #expect(отчёт.определения["параметры-глифов"]?.версия == 3)
    }

    @Test func test_СоставнойГлифРазличаетОбщийКомпонентЦиклИПредел() throws {
        let байты = шрифтСКомпонентами(2, номер: 2)
        let отчёт = try КонтурыSFNT.прочитатьСПроисхождением(байты, скаляр: "A")
        let точки = отчёт.запись.глиф.контурнаяМодель.контуры.flatMap(\.точки)
        #expect(точки.map(\.икс) == [0, 7])
        #expect(точки.map(\.игрек) == [0, 0])
        #expect(Set(точки.map(\.идентификатор)).count == 2)
        #expect(отчёт.ссылки.map(\.потомок) == [2, 2])
        #expect(Set(отчёт.ссылки.map(\.цель)).count == 1)
        #expect(Set(отчёт.ссылки.map(\.исходнаяЗапись)).count == 2)
        #expect(отчёт.след.filter { $0.определение == "заголовок-глифа-ttf" }.count == 2)

        let предельный = шрифтСКомпонентами(256, номер: 0)
        #expect(try КонтурыSFNT(предельный).прочитать(номер: 1).компоненты.count == 256)

        let отказы: [(Int, UInt8, ДиагностикаТаблицSFNT.Код)] = [(1, 1, .повреждение), (257, 0, .предел)]
        for (повторов, номер, код) in отказы {
            let неверный = шрифтСКомпонентами(повторов, номер: номер)
            let каталог = try ОператорРазбораSFNT.выполнить(неверный)
            let glyf = try #require(каталог.таблицы.first { $0.тег == "glyf" })
            let начало = Int(glyf.смещение.значение) + 10 + (повторов - 1) * 6
            do {
                _ = try КонтурыSFNT.прочитатьСПроисхождением(неверный, скаляр: "A")
                Issue.record("Ожидался отказ обхода компонентов")
            } catch let отказ as ДиагностикаТаблицSFNT {
                #expect(отказ.код == код)
                #expect(отказ.стадия == "переход-составного-глифа")
                #expect(отказ.байты == [начало..<(начало + 6)])
            }
        }
        #expect(throws: КонтурыSFNT.Ошибка.предел) {
            try КонтурыSFNT(шрифтСКомпонентами(257, номер: 0)).прочитать(номер: 1)
        }
    }

    @Test func test_ПределТочекСчитаетВхожденияИУникальныеГлифы() throws {
        let байты = шрифтСКомпонентами(256, номер: 6, корней: 5, точек: 256)
        let шрифт = try КонтурыSFNT(байты)
        let модель = try шрифт.модель("AABCD")
        let числоТочек = модель.идентификаторыГлифов.compactMap { модель.найтиГлиф(идентификатор: $0) }
            .flatMap { $0.контурнаяМодель.контуры }.reduce(0) { $0 + $1.точки.count }
        #expect(модель.идентификаторыГлифов.count == 4)
        #expect(числоТочек == 262144)
        #expect(throws: КонтурыSFNT.Ошибка.предел) { try шрифт.модель("ABCDE") }

        let лишние = шрифтСКомпонентами(256, номер: 2, точек: 257)
        let каталог = try ОператорРазбораSFNT.выполнить(лишние)
        let glyf = try #require(каталог.таблицы.first { $0.тег == "glyf" })
        let ссылка = Int(glyf.смещение.значение) + 10 + 255 * 6
        let дочернееТело = (ссылка + 6)..<Int(glyf.диапазонДанных.upperBound)
        do {
            _ = try КонтурыSFNT.прочитатьСПроисхождением(лишние, скаляр: "A")
            Issue.record("Ожидался предел после 65 535 уже добавленных точек")
        } catch let отказ as ДиагностикаТаблицSFNT {
            #expect(отказ.код == .предел)
            #expect(отказ.стадия == "точки-глифа")
            #expect(отказ.байты == [дочернееТело])
        }
    }

    private func шрифтСКомпонентами(_ число: Int, номер: UInt8, корней: Int = 1, точек: Int = 1) -> [UInt8] {
        func слова(_ значения: [UInt16]) -> [UInt8] {
            значения.flatMap { [UInt8($0 >> 8), UInt8(truncatingIfNeeded: $0)] }
        }
        func длинноеСлово(_ число: Int) -> [UInt8] {
            слова([UInt16(число >> 16), UInt16(truncatingIfNeeded: число)])
        }

        // После пустого глифа идут составные корни и один простой компонент с точками в (0, 0).
        var составной = слова([65535, 0, 0, 0, 0])
        for i in 0..<число {
            let флаг: UInt8 = i + 1 == число ? 0x02 : 0x22
            составной += [0, флаг, 0, номер, UInt8(i == 1 ? 7 : 0), 0]
        }
        var простой = слова([1, 0, 0, 0, 0, UInt16(точек - 1), 0])
        for начало in stride(from: 0, to: точек, by: 256) {
            let повторов = min(256, точек - начало) - 1
            простой += повторов == 0 ? [0x31] : [0x39, UInt8(повторов)]
        }
        if !простой.count.isMultiple(of: 2) { простой.append(0) }
        let концыКорней = (1...корней).map { UInt16($0 * составной.count / 2) }
        let конецГлифов = UInt16((корней * составной.count + простой.count) / 2)
        let loca = слова([0, 0] + концыКорней + [конецГлифов])
        var head = [UInt8](repeating: 0, count: 54)
        head.replaceSubrange(18..<20, with: слова([1000]))
        var hhea = [UInt8](repeating: 0, count: 36)
        hhea[35] = 1
        let формат4 = слова([4, 32, 0, 4, 4, 1, 0, UInt16(64 + корней), 65535, 0, 65, 65535, 65472, 1, 0, 0])
        let таблицы: [(String, [UInt8])] = [
            ("cmap", слова([0, 1, 3, 1, 0, 12]) + формат4),
            ("glyf", Array(repeating: составной, count: корней).flatMap { $0 } + простой), ("head", head), ("hhea", hhea),
            ("hmtx", слова([500, 0] + Array(repeating: 0, count: корней + 1))),
            ("loca", loca), ("maxp", слова([1, 0, UInt16(корней + 2)])),
        ]
        var каталог = слова([1, 0, UInt16(таблицы.count), 64, 2, 48])
        var тела: [UInt8] = []
        let начало = 12 + 16 * таблицы.count
        for (тег, байты) in таблицы {
            каталог += Array(тег.utf8) + длинноеСлово(0) + длинноеСлово(начало + тела.count) + длинноеСлово(байты.count)
            тела += байты
            тела += [UInt8](repeating: 0, count: (4 - тела.count % 4) % 4)
        }
        return каталог + тела
    }

    @Test func test_ЗагружаетКаноническийГрафЗаголовкаГлифа() throws {
        _ = try ОпределениеОператора.разобрать(РесурсыОпределений.прочитать("заголовок-глифа"))
    }
    @Test func test_ДельтыКоординатИПереносМеждуПорциями() throws {
        let данные: [UInt8] = [255, 7, 2, 255, 252, 99]
        let x = try КонтурыSFNT.декодироватьКоординаты(данные[1...], флаги: [18, 2, 16, 0], ось: 0)
        #expect(x.точки == [7, 5, 5, 1])
        #expect(x.конец == 5)
        let y = try КонтурыSFNT.декодироватьКоординаты(данные[1...], флаги: [36, 4, 32, 0], ось: 1)
        #expect(y.точки == x.точки)
        #expect(y.конец == 5)
        let флаги = Array(repeating: 18, count: 129)
        let плюсы = Array(repeating: UInt8(2), count: 129)
        let порции = try КонтурыSFNT.декодироватьКоординаты(плюсы[...], флаги: флаги, ось: 0)
        #expect(порции.точки == (1...129).map { Int32($0 * 2) })
        #expect(порции.конец == 129)
        #expect(throws: КонтурыSFNT.Ошибка.повреждение) {
            try КонтурыSFNT.декодироватьКоординаты([255][...], флаги: [0], ось: 0)
        }
        let переполнение = [UInt8(127), 255, 1]
        let флагиПереполнения = [0] + Array(repeating: 16, count: 127) + [18]
        #expect(throws: КонтурыSFNT.Ошибка.повреждение) {
            try КонтурыSFNT.декодироватьКоординаты(переполнение[...], флаги: флагиПереполнения, ось: 0)
        }
    }

    @Test func test_ФлагиТочекИПовторыВПорциях() throws {
        let байты = [UInt8(255)] + Array(repeating: UInt8(0x31), count: 7) + [0x39, 255, 0x30, 0xff]
        let результат = try КонтурыSFNT.декодироватьФлаги(байты[1...], количество: 264)
        #expect(результат.конец == байты.count - 1)
        #expect(результат.флаги == Array(repeating: 0x31, count: 7)
            + Array(repeating: 0x39, count: 256) + [0x30])
        let одиночный = try КонтурыSFNT.декодироватьФлаги([0x39, 0, 0xff][...], количество: 1)
        #expect(одиночный.флаги == [0x39])
        #expect(одиночный.конец == 2)
        let повреждённые: [[UInt8]] = [[], [0x39], [0x39, 1], [0x80]]
        for запись in повреждённые {
            #expect(throws: КонтурыSFNT.Ошибка.повреждение) {
                try КонтурыSFNT.декодироватьФлаги(запись[...], количество: 1)
            }
        }
    }

    @Test func test_КонцыКонтуровСтрогоВозрастают() throws {
        let слова = (0...128).flatMap { [UInt8(0), UInt8($0)] }
        #expect(try КонтурыSFNT.концыКонтуров(слова[...]) == Array(0...128))
        var повтор = слова
        повтор[257] = 127
        let повреждённые: [[UInt8]] = [повтор, [0, 0, 0, 0], [0, 1, 0, 0], [0]]
        for байты in повреждённые {
            #expect(throws: КонтурыSFNT.Ошибка.повреждение) { try КонтурыSFNT.концыКонтуров(байты[...]) }
        }
        let глиф: [UInt8] = [0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0x31, 0x31]
        #expect(try КонтурыSFNT.разобрать(глиф[...]).map { $0.точки.count } == [1, 1])
    }

    @Test func test_КоличествоГлифовЧитаетсяБезHeadИХhea() throws {
        let программа = try ОпределениеОператора.разобрать(РесурсыОпределений.прочитать("параметры-глифов"))
        let вход = """
            {"толькоКоличество":true,"maxp":[0,1,0,0,1,191]}
            """
        let ответ = try AutomationExecutor.выполнить(программа, вход: .текст(вход))
        #expect(ответ.результат == .текст("447"))
    }

    @Test func test_ОтдельнаяКартаИКартаКонтуровИспользуютОдниСопоставления() throws {
        var байты = try synthax()
        let отдельно = try КартаSFNT(байты)
        let вместе = try КонтурыSFNT(байты).карта
        #expect(отдельно.подтаблица == вместе.подтаблица)
        for код in UInt32(0)...65535 {
            guard let скаляр = Unicode.Scalar(код) else { continue }
            #expect(отдельно.глиф(скаляр) == вместе.глиф(скаляр))
            #expect(отдельно.источник(скаляр) == вместе.источник(скаляр))
        }

        let каталог = try ОператорРазбораSFNT.выполнить(байты)
        let cmap = try #require(каталог.таблицы.first { $0.тег == "cmap" })
        байты.replaceSubrange(cmap.длина.диапазонИсходныхБайтов, with: [0, 0, 0, 4])
        #expect(throws: КартаSFNT.Ошибка.повреждение) { try КартаSFNT(байты) }
        #expect(throws: КартаSFNT.Ошибка.повреждение) { try КонтурыSFNT(байты) }
    }

    @Test func test_ЗаголовкиИРазмерыТаблицГлифов() throws {
        var head = Array(repeating: UInt8(0), count: 54)
        head[18] = 4
        let maxp: [UInt8] = [0, 1, 0, 0, 1, 1]
        var hhea = Array(repeating: UInt8(0), count: 36)
        hhea[35] = 2
        func прочитать(_ head: [UInt8], _ maxp: [UInt8], _ hhea: [UInt8]) throws -> КонтурыSFNT.ПараметрыГлифов {
            try КонтурыSFNT.параметрыГлифов(head: head[...], maxp: maxp[...], hhea: hhea[...])
        }
        #expect(try прочитать(head, maxp, hhea) == .init(единицНаEm: 1024, форматLoca: 0,
            числоГлифов: 257, полныхМетрик: 2, длинаLoca: 516, длинаHmtx: 518, поля: [
                .init(имя: "unitsPerEm", таблица: "head", значение: 1024, байты: 18..<20),
                .init(имя: "indexToLocFormat", таблица: "head", значение: 0, байты: 50..<52),
                .init(имя: "glyphDataFormat", таблица: "head", значение: 0, байты: 52..<54),
                .init(имя: "numGlyphs", таблица: "maxp", значение: 257, байты: 4..<6),
                .init(имя: "numberOfHMetrics", таблица: "hhea", значение: 2, байты: 34..<36),
            ]))
        head[51] = 1
        #expect(try прочитать(head, maxp, hhea).длинаLoca == 1032)
        for (позиция, значение): (Int, UInt8) in [(18, 0), (51, 2), (53, 1)] {
            var неверный = head
            неверный[позиция] = значение
            #expect(throws: КонтурыSFNT.Ошибка.повреждение) { try прочитать(неверный, maxp, hhea) }
        }
        var неверныеМетрики = hhea
        неверныеМетрики[34] = 2
        #expect(throws: КонтурыSFNT.Ошибка.повреждение) { try прочитать(head, maxp, неверныеМетрики) }
        #expect(throws: КонтурыSFNT.Ошибка.повреждение) { try прочитать(head, Array(maxp.dropLast()), hhea) }
    }

    @Test func test_СмещенияLocaИГраницаПорции() throws {
        #expect(try КонтурыSFNT.смещенияГлифов([0, 0, 0, 2, 0, 2, 1, 0][...], формат: 0, предел: 512)
            == [0, 4, 4, 512])
        #expect(try КонтурыSFNT.смещенияГлифов([0, 0, 0, 3, 1, 0, 0, 0][...], формат: 1, предел: 1 << 24)
            == [3, 1 << 24])
        let запись: [UInt8] = [0, 2]
        let порция = Array(repeating: запись, count: 128).flatMap { $0 }
        #expect(try КонтурыSFNT.смещенияГлифов((порция + [0, 3])[...], формат: 0, предел: 6)
            == Array(repeating: 4, count: 128) + [6])
        let повреждённые: [[UInt8]] = [[0, 1, 0], [0, 4], [0, 2, 0, 1], порция + [0, 1]]
        for байты in повреждённые {
            #expect(throws: КонтурыSFNT.Ошибка.повреждение) {
                try КонтурыSFNT.смещенияГлифов(байты[...], формат: 0, предел: 6)
            }
        }
    }

    @Test func test_ПереходСоставногоГлифа() throws {
        let начало = КонтурыSFNT.СостояниеКомпонентов(позиция: 10, ещё: true,
            инструкции: false, занятыМетрики: false)
        func переход(_ поля: [Int], _ состояние: КонтурыSFNT.СостояниеКомпонентов,
                     _ метрики: [[Int32]] = [], путь: [Int] = [3], компонентов: Int = 0)
            throws -> КонтурыSFNT.СостояниеКомпонентов {
            try КонтурыSFNT.перейтиКомпонент(состояние, поля: поля, метрики: метрики,
                обход: .init(путь: путь, числоГлифов: 20, компонентов: компонентов))
        }
        let первые = [12, -1, 2, 6, 1, 1, 1]
        let метрики: [[Int32]] = [[400, -3], [400, -3]]
        let середина = try переход(первые, начало, метрики)
        #expect(середина == .init(позиция: 16, ещё: true, инструкции: true, занятыМетрики: true))
        #expect(try переход([13, 0, 0, 8, 0, 0, 0], середина)
            == .init(позиция: 24, ещё: false, инструкции: true, занятыМетрики: true))
        #expect(throws: КонтурыSFNT.Ошибка.составной) { try переход(первые, середина, метрики) }
        for другой: [[Int32]] in [[[401, -3], [400, -3]], [[400, 3], [400, -3]], []] {
            #expect(throws: КонтурыSFNT.Ошибка.составной) { try переход(первые, начало, другой) }
        }
        let следующий = [13, 0, 0, 8, 0, 0, 0]
        #expect(throws: КонтурыSFNT.Ошибка.повреждение) {
            try переход(следующий, середина, путь: [3, 13])
        }
        #expect(throws: КонтурыSFNT.Ошибка.повреждение) {
            try переход([20, 0, 0, 8, 0, 0, 0], середина)
        }
        #expect(try переход(следующий, середина, путь: Array(0...15).filter { $0 != 13 },
                           компонентов: 255).позиция == 24)
        #expect(throws: КонтурыSFNT.Ошибка.предел) {
            try переход(следующий, середина, путь: Array(0...16).filter { $0 != 13 })
        }
        #expect(throws: КонтурыSFNT.Ошибка.предел) {
            try переход(следующий, середина, компонентов: 256)
        }
    }

    @Test func test_ДиапазонИнструкцийХинтинга() throws {
        let данные: [UInt8] = [255, 0, 3, 0xB0, 0x01, 0x2F, 255]
        #expect(try КонтурыSFNT.диапазонИнструкций(данные[1..<6]) == 3..<6)
        #expect(try КонтурыSFNT.диапазонИнструкций(данные[1...]) == 3..<6)
        #expect(try КонтурыSFNT.диапазонИнструкций([0, 0][...]) == 2..<2)
        #expect(try КонтурыSFNT.диапазонИнструкций(([1, 0] + Array(repeating: 0, count: 256))[...]) == 2..<258)
        for конец in 1...5 {
            #expect(throws: КонтурыSFNT.Ошибка.повреждение) {
                try КонтурыSFNT.диапазонИнструкций(данные[1..<конец])
            }
        }
    }

    func synthax() throws -> [UInt8] {
        var путь = URL(fileURLWithPath: #filePath)
        for _ in 0..<5 { путь.deleteLastPathComponent() }
        return Array(try Data(contentsOf: путь.appendingPathComponent(
            "Приложения/FUMA/Операторы/Шрифт/Ресурсы/Synthax-Regular.ttf")))
    }
    @Test
    func test_РусскаяСтрока() throws {
        let байты = try synthax()
        let шрифт = try КонтурыSFNT(байты)
        let строка = "FUMA Живая строка Ёжик Йй Дд Щщ Юю Яя"
        let модель = try шрифт.модель(строка)
        #expect(модель.сопоставленияСкалярныхЗначений.count == Set(строка.unicodeScalars).count)
        for символ in строка.unicodeScalars {
            let запись = try шрифт.прочитать(символ)
            #expect(запись.глиф.контурнаяМодель.контуры.isEmpty == (символ == " "))
            #expect(запись.глиф.метрики.ширинаПродвижения > 0)
            #expect(запись.ширина.count == 2)
            #expect(запись.вынос.count == 2)
        }
        #expect(throws: (any Error).self) { try шрифт.прочитать("😀") }
    }
    @Test
    func test_ДельтыПовторИУсечение() throws {
        let запись: [UInt8] = [0,1,0,0,0,0,0,7,0,0,0,2,0,0,0x3b,1,0x22,3,4,5]
        let точки = try #require(КонтурыSFNT.разобрать(запись[...]).first).точки
        #expect(точки.map(\.икс) == [3,7,2])
        #expect(точки.map(\.наКривой) == [true,true,false])
        for n in 1..<запись.count { #expect(throws: (any Error).self) { try КонтурыSFNT.разобрать(запись.prefix(n)) } }
        var копия = запись
        копия[15] = 3
        #expect(throws: (any Error).self) { try КонтурыSFNT.разобрать(копия[...]) }
    }
    @Test
    func test_МетрикиFUMA() throws {
        var корень = URL(fileURLWithPath: #filePath)
        for _ in 0..<5 { корень.deleteLastPathComponent() }
        let файл = корень.appendingPathComponent("fuma/packages/метрики-ttf/определение.json")
        #expect(try РесурсыОпределений.прочитать("метрики-ttf") == Data(contentsOf: файл))
        let программа = try ОпределениеОператора.разобрать(Data(contentsOf: файл))
        func выполнить(_ n: Int, _ m: Int, _ байты: [Int], _ номера: [Int]) throws -> [[String:Int]] {
            let вход: [String:Any] = ["число":n, "полных":m, "байты":байты, "номера":номера]
            let данные = try JSONSerialization.data(withJSONObject: вход, options: .sortedKeys)
            let итог = try AutomationExecutor.выполнить(программа, вход:.текст(String(decoding: данные, as: UTF8.self)))
            guard case .текст(let текст) = итог.результат else { throw КонтурыSFNT.Ошибка.повреждение }
            return try JSONDecoder().decode([[String:Int]].self, from: Data(текст.utf8))
        }
        let запросАдресов = """
            {"толькоАдреса":true,"число":65535,"полных":65534,"номера":[65532,65533,65534,0]}
            """
        let адреса = try AutomationExecutor.выполнить(программа, вход: .текст(запросАдресов))
        let ожидается = [
            ["номер": 65532, "пШ": 262128, "пВ": 262130],
            ["номер": 65533, "пШ": 262132, "пВ": 262134],
            ["номер": 65534, "пШ": 262132, "пВ": 262136],
            ["номер": 0, "пШ": 0, "пВ": 2],
        ]
        let текст = try каноническиеДанные(ожидается)
        #expect(адреса.результат == .текст(String(decoding: текст, as: UTF8.self)))
        let короткая = [255,255,128,0,127,255,255,255]
        let эталон = try выполнить(3,1,короткая,[2,0,1])
        #expect(эталон.map { $0["ширина"] } == [65535,65535,65535])
        #expect(эталон.map { $0["вынос"] } == [-1,-32768,32767])
        #expect(throws: (any Error).self) { try выполнить(3,0,короткая,[0]) }
        #expect(throws: (any Error).self) { try выполнить(3,1,короткая,[3]) }
        #expect(throws: (any Error).self) { try выполнить(3,1,Array(короткая.dropLast()),[0]) }
        #expect(throws: (any Error).self) { try выполнить(1,1,[0,256,0,0],[0]) }

        let байты = try synthax(), шрифт = try КонтурыSFNT(байты)
        let каталог = try ОператорРазбораSFNT.выполнить(байты)
        let h = Int(try #require(каталог.таблицы.first { $0.тег == "hhea" }).смещение.значение)
        let m = Int(байты[h+34]) * 256 + Int(байты[h+35])
        let r = try #require(каталог.таблицы.first { $0.тег == "hmtx" }).диапазонДанных
        let начало = Int(r.lowerBound)
        let таблица = байты[начало..<Int(r.upperBound)].map(Int.init)
        for i in stride(from: 0, to: шрифт.числоГлифов, by: 32) {
            let номера = Array(i..<min(i+32,шрифт.числоГлифов))
            let ответы = try выполнить(шрифт.числоГлифов,m,таблица,номера)
            #expect(ответы.count == номера.count)
            for (номер, ответ) in zip(номера, ответы) {
                let запись = try шрифт.прочитать(номер: номер)
                #expect(ответ == ["номер":номер, "ширина":Int(запись.глиф.метрики.ширинаПродвижения),
                    "вынос":Int(запись.глиф.метрики.левыйБоковойВынос),
                    "пШ":запись.ширина.lowerBound - начало, "пВ":запись.вынос.lowerBound - начало])
            }
        }
        let строка = "Живая строка Ёжик"
        let модель = try шрифт.модель(строка, метрики: программа)
        for s in строка.unicodeScalars {
            let ожидается = try шрифт.прочитать(s).глиф
            #expect(модель.найтиГлиф(идентификатор: ожидается.идентификатор) == ожидается)
        }
        let дерево = try JSONSerialization.jsonObject(with: Data(contentsOf: файл))
        let источник = String(decoding: try JSONSerialization.data(withJSONObject: дерево), as: UTF8.self)
        let другой = источник.replacingOccurrences(of: #""ширина":["путь",["переменная","с"],"пара",0]"#, with: #""ширина":123"#)
        #expect(другой != источник)
        let изменённый = try ОпределениеОператора.разобрать(Data(другой.utf8))
        let новый = try шрифт.модель("Ж", метрики: изменённый)
        let id = try шрифт.прочитать("Ж").глиф.идентификатор
        #expect(новый.найтиГлиф(идентификатор: id)?.метрики.ширинаПродвижения == 123)
        print("Метрики FUMA", шрифт.числоГлифов)
    }

    @Test
    func test_КомандыКонтураFUMA() throws {
        var корень = URL(fileURLWithPath: #filePath)
        for _ in 0..<5 { корень.deleteLastPathComponent() }
        let файл = корень.appendingPathComponent("fuma/packages/контур-ttf/определение.json")
        let граф = try ОпределениеОператора.разобрать(Data(contentsOf: файл))
        func команды(_ точки: [[Int]]) throws -> [[Int]] {
            try КонтурыSFNT.команды(точки, программа: граф)
        }
        #expect(try команды([[0,0,1],[5,0,1],[0,5,1]]) == [[0,0,10],[1,0,0],[1,10,0],[1,0,10],[3]])
        #expect(try команды([[0,3,0],[3,0,0]]) == [[0,3,3],[2,0,6,3,3],[2,6,0,3,3],[3]])
        #expect(try команды([[0,0,1],[1,2,0],[3,1,0]]) == [[0,0,0],[1,0,0],[2,2,4,4,3],[2,6,2,0,0],[3]])
        #expect(throws: (any Error).self) { try команды([]) }
        #expect(throws: (any Error).self) { try команды([[0,0,2]]) }
        #if canImport(CoreGraphics)
        func маска(_ линии: [[[Int]]]) throws -> [UInt8] {
            let холст = try #require(CGContext(data: nil, width: 4, height: 4, bitsPerComponent: 8,
                bytesPerRow: 4, space: CGColorSpaceCreateDeviceGray(), bitmapInfo: 0))
            холст.setFillColor(gray: 0, alpha: 1)
            холст.fill(CGRect(x: 0, y: 0, width: 4, height: 4))
            холст.setFillColor(gray: 1, alpha: 1)
            for линия in линии {
                for к in try команды(линия) {
                    func точка(_ i: Int) -> CGPoint {
                        CGPoint(x: Double(к[i])/2, y: Double(к[i+1])/2)
                    }
                    switch к[0] {
                    case 0: холст.move(to: точка(1))
                    case 1: холст.addLine(to: точка(1))
                    case 2: холст.addQuadCurve(to: точка(3), control: точка(1))
                    default: холст.closePath()
                    }
                }
            }
            холст.fillPath()
            let память = try #require(холст.data)
            return withExtendedLifetime(холст) { Array(Data(bytes: память, count: 16)) }
        }
        let рамка = [[0,0,1],[4,0,1],[4,4,1],[0,4,1]]
        let центр = [[1,1,1],[1,3,1],[3,3,1],[3,1,1]]
        #expect(try маска([рамка,центр]) == [255,255,255,255,255,0,0,255,255,0,0,255,255,255,255,255])
        let дуга = [[0,0,1],[0,4,0],[4,4,0],[4,0,1]]
        let образец = try маска([дуга])
        #expect(образец.contains { $0 > 0 && $0 < 255 })
        for i in дуга.indices {
            #expect(try маска([Array(дуга[i...]) + Array(дуга[..<i])]) == образец)
        }
        #endif
    }

    #if canImport(Metal)
    @Test
    func test_РастрНаMetal() throws {
        var корень = URL(fileURLWithPath: #filePath)
        for _ in 0..<5 { корень.deleteLastPathComponent() }
        func граф(_ имя: String) throws -> ОпределениеОператора {
            try ОпределениеОператора.разобрать(Data(contentsOf: корень.appendingPathComponent(
                "fuma/packages/" + имя + "/определение.json")))
        }
        let контур = try граф("контур-ttf")
        let растр = try РастрMetal(программа: граф("растр-metal"), сетка: 4)
        let сохранённый = try Data(contentsOf: корень.appendingPathComponent("fuma/packages/растр-metal/покрытие.metal"))
        #expect(Data(растр.исходник.utf8) == сохранённый)
        let одиночный = try РастрMetal(программа: граф("растр-metal"), сетка: 1)
        #expect(растр.исходник != одиночный.исходник)
        #expect(try одиночный.маска(.init(), ширина: 3, высота: 1) == [0,0,0])
        func маска(_ линии: [[[Int]]]) throws -> [UInt8] {
            let пути = try линии.map { try КонтурыSFNT.команды($0, программа: контур) }
            var сцена = РастрMetal.Сцена()
            for путь in пути { try сцена.добавить(путь, масштаб: 1, x: 0, y: 0) }
            return try растр.маска(сцена, ширина: 4, высота: 4)
        }
        let рамка = [[0,0,1],[4,0,1],[4,4,1],[0,4,1]]
        let центр = [[1,1,1],[1,3,1],[3,3,1],[3,1,1]]
        #expect(try маска([рамка,центр]) == [255,255,255,255,255,0,0,255,255,0,0,255,255,255,255,255])
        let дуга = [[0,0,1],[0,4,0],[4,4,0],[4,0,1]]
        let образец = try маска([дуга])
        #expect(образец.contains { $0 > 0 && $0 < 255 })
        for i in дуга.indices {
            #expect(try маска([Array(дуга[i...]) + Array(дуга[..<i])]) == образец)
        }
        #expect(throws: (any Error).self) { try растр.маска(.init(), ширина: Int.max, высота: 1) }
        #expect(throws: (any Error).self) { try РастрMetal(программа: граф("растр-metal"), сетка: 0) }
        print("Metal", растр.устройство)
    }
    #endif

    @Test
    func test_Повреждения() throws {
        let байты = try synthax()
        let каталог = try ОператорРазбораSFNT.выполнить(байты)
        for (имя, позиция) in [("head",50),("hhea",34),("loca",0)] {
            let t = try #require(каталог.таблицы.first { $0.тег == имя })
            var копия = байты
            копия[Int(t.смещение.значение) + позиция] = 255
            #expect(throws: (any Error).self) { try КонтурыSFNT(копия) }
        }
    }
    #if canImport(CoreText)
    @Test
    func test_ШиринаКаждогоГлифа() throws {
        let байты = try synthax(), шрифт = try КонтурыSFNT(байты)
        let данные = try #require(CGDataProvider(data: Data(байты) as CFData))
        let системный = CTFontCreateWithGraphicsFont(try #require(CGFont(данные)),
            CGFloat(шрифт.единицНаEm), nil, nil)
        #expect(CTFontGetGlyphCount(системный) == шрифт.числоГлифов)
        var простых = 0, составных = 0
        for i in 0..<шрифт.числоГлифов {
            var номер = UInt16(i)
            let шаг = CTFontGetAdvancesForGlyphs(системный, .horizontal, &номер, nil, 1)
            #expect(abs(Double(try шрифт.метрики(i).ширинаПродвижения) - шаг) <= 0.01)
            let запись = try шрифт.прочитать(номер: i)
            if запись.компоненты.isEmpty { простых += 1 }
            else {
                составных += 1
                var цикл = байты
                цикл[запись.контур.lowerBound + 12] = UInt8(i >> 8)
                цикл[запись.контур.lowerBound + 13] = UInt8(i & 255)
                #expect(throws: (any Error).self) { try КонтурыSFNT(цикл).прочитать(номер: i) }
            }
        }
        #expect(простых == 421)
        #expect(составных == 26)
        print("Глифы Synthax", простых, "составные", составных)
    }
    #endif
}
