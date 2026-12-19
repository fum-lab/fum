import Foundation

// Тестовый транспорт передаёт снимки между процессами через отдельный Git.
@main
struct Перенос {
    // Переносимый тестовый журнал без платформенного слоя хранения.
    struct Вызов: Codable {
        let поколение: UInt64
        let вызов: СистемныйВызов
    }

    static func main() throws {
        let args = CommandLine.arguments
        var модель = Планировщик(политика: .очередь)
        let журнал = URL(fileURLWithPath: "calls.jsonl")
        var история = Data()
        func шаг(_ вызов: СистемныйВызов) throws {
            let запись = Вызов(поколение: модель.поколение, вызов: вызов)
            модель = try модель.применить(вызов, поколение: запись.поколение)
            история.append(try JSONEncoder().encode(запись))
            история.append(10)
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
                guard история.last == 10 else { throw Отказ.некорректныйСнимок }
                for строка in история.dropLast().split(separator: 10, omittingEmptySubsequences: false) {
                    let запись = try JSONDecoder().decode(Вызов.self, from: Data(строка))
                    модель = try модель.воспроизвести(запись.вызов, поколение: запись.поколение)
                }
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
