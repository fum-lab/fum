import Foundation

@main enum ЯдроГрафаFUMA {
    static func main() {
        do {
            let пути = CommandLine.arguments.dropFirst()
            guard пути.count == 2, let программа = пути.first, let вход = пути.last else {
                throw ОшибкаИсполнения("параметры", "Нужны пути определения и входного JSON")
            }
            let определение = try ОпределениеОператора.разобрать(КонечныйВвод.определение(программа))
            let поток = try FileHandle(forReadingFrom: URL(fileURLWithPath: вход))
            defer { try? поток.close() }
            let пределы = ПределыИсполнения()
            let байты = try КонечныйВвод.прочитать(поток, предел: пределы.байтовВхода)
            guard let текст = String(data: байты, encoding: .utf8) else {
                throw ОшибкаИсполнения("тип-входа", "Текстовый вход должен быть строгим UTF-8")
            }
            let результат = try определение.выполнитьСамостоятельныйГраф(текст, пределы: пределы)
            print(результат)
        } catch let ошибка as ОшибкаИсполнения {
            if let данные = try? каноническиеДанные(ошибка) {
                FileHandle.standardError.write(данные + Data("\n".utf8))
            }
            exit(1)
        } catch {
            FileHandle.standardError.write(Data("Сбой ввода-вывода ядра.\n".utf8))
            exit(2)
        }
    }
}
