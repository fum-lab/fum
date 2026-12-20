import Foundation

package struct БлокУправленияПроцессом: Codable, Equatable {
    package struct Команда: Codable, Equatable {
        package enum Исполнитель: String, Codable { case агент, человек, программа }

        package let исполнитель: Исполнитель
        package let инструкция: String
        package let программа: Программа?
    }

    package struct Программа: Codable, Equatable {
        package let ссылка: String
        package let версия: String
        package let аргументы: [String]
        package let входы: [String]
        package let выходы: [String]
        package let пределСекунд: Int
    }

    package enum Вид: String, Codable { case задача, обработчикПрерывания }

    package let схема: Int
    package let номерПроцесса: String
    package let ревизия: Int
    package let вид: Вид
    package let цель: String
    package let критерийПриёмки: String
    package let команды: [Команда]

    func проверить() throws {
        guard схема == 1, ревизия > 0, !номерПроцесса.isEmpty, номерПроцесса.utf8.count <= 100,
              номерПроцесса.utf8.allSatisfy({ (45...46).contains($0) || (48...57).contains($0) ||
                  (65...90).contains($0) || (97...122).contains($0) || $0 == 95 }),
              !цель.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              !критерийПриёмки.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              !команды.isEmpty else { throw Отказ.некорректныйПроцесс }
        for команда in команды {
            guard !команда.инструкция.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                  (команда.исполнитель == .программа) == (команда.программа != nil),
                  вид != .обработчикПрерывания || команда.исполнитель == .человек
            else { throw Отказ.некорректныйПроцесс }
            if let программа = команда.программа {
                guard !программа.ссылка.isEmpty, !программа.версия.isEmpty, программа.пределСекунд > 0
                else { throw Отказ.некорректныйПроцесс }
            }
        }
    }
}

package struct Процесс: Codable, Equatable {
    package enum Состояние: String, Codable {
        case готов, исполняется, ожидает, приостановлен, отложена, завершён, отменён
    }

    package struct Квитанция: Codable, Equatable {
        package let запуск: UUID
        package let свидетельство: String
    }

    package var блок: БлокУправленияПроцессом
    package var состояние: Состояние = .готов
    package var зависимости: [String] = []
    package var былЗапущен = false
    package var счётчикКоманд = 0
    package var контекст: String?
    package var назначение: НазначениеКарточки?
    package var сеансКарточки: СеансКарточки?
    package var причинаОтложения: String?
    package var начатаяКоманда: UUID?
    package var ожидаетКритерия: Bool?
    package var результаты: [Квитанция] = []
    package var разборНезавершённыхКоманд: [Квитанция] = []
    package var процедура: Процедура?
    package var итог: String?
}

package enum Политика: String, Codable { case очередь, стек }

package enum Отказ: String, Error {
    case неСогласованКритерий = "Критерий цели ещё не согласован. Продолжайте работу по отдельным карточкам."
    case нужныРешенияДиалога = "В разделе «Решения по обращениям» укажите для каждой непустой строки запроса номер, карточку@ревизию и пояснение"
    case потерянОстаток = "Частично покрытый шаг требует действующей задачи для каждого остатка"
    case нуженГрафДиалога = "Проверьте раздел «Граф задач», число пунктов и ревизии карточек"
    case нужнаПроцедура
    case нуженАрхивДиалога = "Сначала сохраните в Git запрос и отчёт диалога с ответом, выводами и номером обработчика"
    case нужнаИнтеграция = "Укажите встроено <потребитель> или граница <PID открытой задачи>, со следующей строки проверку или остаток"
    case некорректныйПроцесс, невернаяКоманда, нетПроцесса, процессУжеСуществует
    case занятПроцессорныйСлот, нетГотовогоПроцесса, циклЗависимостей, устаревшееПоколение
    case конфликтСнимка = "Состояние файлов или индекса расходится со снимком карточки"
    case незавершённаяКоманда, некорректныйСнимок, занято, недопустимыйФайл, превышенПредел
}
