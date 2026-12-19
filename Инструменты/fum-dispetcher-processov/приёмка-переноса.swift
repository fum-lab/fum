import Foundation

#if !canImport(CryptoKit) || FUM_EXTERNAL_SHA256
extension ИсторияДиспетчера {
    static func сумма(_ данные: Data) throws -> String {
        guard let путь = ProcessInfo.processInfo.environment["FUM_SHA256SUM"] else {
            throw Отказ.недопустимыйФайл
        }
        let процесс = Process()
        процесс.executableURL = URL(fileURLWithPath: путь)
        процесс.arguments = ["-b"]
        let вход = Pipe(), выход = Pipe()
        процесс.standardInput = вход
        процесс.standardOutput = выход
        try процесс.run()
        do {
            try вход.fileHandleForWriting.write(contentsOf: данные)
            try вход.fileHandleForWriting.close()
        } catch {
            try? вход.fileHandleForWriting.close()
            процесс.waitUntilExit()
            throw error
        }
        let ответ = try выход.fileHandleForReading.readToEnd() ?? Data()
        процесс.waitUntilExit()
        let значение = String(decoding: ответ, as: UTF8.self).prefix(while: { !$0.isWhitespace })
        guard процесс.terminationStatus == 0, значение.count == 64,
              значение.allSatisfy({ "0123456789abcdef".contains($0) })
        else { throw Отказ.недопустимыйФайл }
        return String(значение)
    }
}
#endif

// Тестовый транспорт передаёт снимки между процессами через отдельный Git.
@main
struct Перенос {
    static func main() throws {
        let args = CommandLine.arguments
        let начало = Планировщик(политика: .очередь)
        var перенос = try ИсторияДиспетчера(начало: начало, переходы: Data())
        var модель: Планировщик { перенос.снимок }
        let журнал = URL(fileURLWithPath: "calls.jsonl")
        var история = Data()
        func шаг(_ вызов: СистемныйВызов) throws {
            let поколение = модель.поколение
            история.append(try перенос.добавить(вызов, поколение: поколение))
        }
        func блок(_ имя: String, _ диалог: Bool) -> БлокУправленияПроцессом {
            .init(схема: 1, номерПроцесса: имя, ревизия: 1,
                  вид: диалог ? .обработчикПрерывания : .задача,
                  цель: "Проверить перенос", критерийПриёмки: "Сохранён ответ",
                  команды: [.init(исполнитель: диалог ? .человек : .агент,
                                   инструкция: диалог ? "Что проверяем?" : "Продолжить", программа: nil)])
        }
        let файл = URL(fileURLWithPath: "state.json")
        guard args.count >= 2 else { throw Отказ.невернаяКоманда }
#if !FUM_TRANSFER
        if args[1].hasPrefix("disk-") {
            guard args.count >= 3 else { throw Отказ.невернаяКоманда }
            let путь = args[2]
            switch args[1] {
            case "disk-start":
                try JSONEncoder().encode(начало).write(to: URL(fileURLWithPath: "начало.json"), options: .withoutOverwriting)
                let данные = try Data(contentsOf: URL(fileURLWithPath: "../verified/state.json"))
                let снимок = try JSONDecoder().decode(Планировщик.self, from: данные)
                guard снимок.поколение == 9, try ИсторияДиспетчера.выполнить(путь) == снимок
                else { throw Отказ.некорректныйСнимок }
            case "disk-write" where args.count == 4:
                do {
                    _ = try ИсторияДиспетчера.выполнить(путь, запрос: (.сохранитьКонтекст("demo", args[3]), 9))
                } catch Отказ.занято {
                    print("BUSY")
                    exit(3)
                } catch Отказ.устаревшееПоколение {
                    print("STALE")
                    exit(3)
                }
            case "disk-read" where args.count == 4:
                let данные = try Data(contentsOf: URL(fileURLWithPath: "../verified/state.json"))
                let снимок = try JSONDecoder().decode(Планировщик.self, from: данные)
                let итог = try снимок.применить(.сохранитьКонтекст("demo", args[3]), поколение: 9)
                guard try ИсторияДиспетчера.выполнить(путь) == итог else { throw Отказ.некорректныйСнимок }
            default: throw Отказ.невернаяКоманда
            }
            return
        }
#endif
        if args[1] == "start" {
            try шаг(.создать(блок("demo", false), []))
            try шаг(.диспетчеризовать)
            let исходный = UUID()
            try шаг(.начатьКоманду("demo", исходный))
            print(исходный.uuidString)
            try шаг(.сохранитьКонтекст("demo", "Продолжить"))
            try шаг(.прервать(блок("question", true)))
            let вопрос = UUID()
            try шаг(.начатьКоманду("question", вопрос))
            try шаг(.завершитьКоманду("question", вопрос, "Ответ дан"))
            guard модель.процессорныйСлот == "question" else { throw Отказ.некорректныйСнимок }
        } else {
            do {
                let снимок = try JSONDecoder().decode(Планировщик.self, from: Data(contentsOf: файл))
                история = try Data(contentsOf: журнал)
                перенос = try ИсторияДиспетчера(начало: начало, переходы: история)
                guard модель == снимок else { throw Отказ.некорректныйСнимок }
            } catch {
                print("FUM REPLAY MISMATCH")
                exit(1)
            }
            try модель.проверитьСнимок()
            guard let задача = модель.процессы.first(where: { $0.блок.номерПроцесса == "demo" }),
                  задача.контекст == "Продолжить" else { throw Отказ.некорректныйСнимок }
            if args[1] == "resume", args.count == 5, let запуск = задача.начатаяКоманда {
                guard запуск.uuidString == args[4] else {
                    print("FUM UUID MISMATCH")
                    exit(1)
                }
                let отчёт = try String(contentsOfFile: "answer.md", encoding: .utf8)
                try модель.проверитьСвязиДиалога(запрос: "Что проверяем?", отчёт: отчёт)
                let запись = Процедура(путь: "answer.md", коммит: args[2], объект: args[3], вклад: "Ответ")
                try шаг(.завершитьПроцесс("question", "Ответ сохранён", запись))
                guard модель.процессорныйСлот == "demo" else { throw Отказ.некорректныйСнимок }
                try шаг(.завершитьКоманду("demo", запуск, "Возврат подтверждён"))
                print(запуск.uuidString)
            } else if args[1] == "verify", args.count == 5,
                      модель.поколение == 9, задача.результаты.count == 1,
                      задача.результаты[0].запуск.uuidString == args[2],
                      задача.результаты[0].свидетельство == "Возврат подтверждён" {
                let ожидаемая = Процедура(путь: "answer.md", коммит: args[3], объект: args[4], вклад: "Ответ")
                guard let диалог = модель.процессы.first(where: { $0.блок.номерПроцесса == "question" }),
                      диалог.состояние == .завершён, диалог.процедура == ожидаемая,
                      диалог.результаты.count == 1, диалог.результаты[0].свидетельство == "Ответ дан" else {
                    print("FUM ANSWER MISMATCH")
                    exit(1)
                }
                do {
                    try шаг(.завершитьКоманду("demo", задача.результаты[0].запуск, "Дубль"))
                } catch Отказ.невернаяКоманда { return }
                throw Отказ.некорректныйСнимок
            } else { throw Отказ.некорректныйСнимок }
        }
        try история.write(to: журнал, options: .atomic)
        try JSONEncoder().encode(модель).write(to: файл, options: .atomic)
    }
}
