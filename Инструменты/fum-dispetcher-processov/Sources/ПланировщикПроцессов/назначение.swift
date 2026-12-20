import Foundation

package struct ИсполнительКарточек: Codable, Equatable {
    package let имя: String
    package let ветка: String
    package let карточки: [String]?

    package init(имя: String, ветка: String, карточки: [String]? = nil) {
        self.имя = имя
        self.ветка = ветка
        self.карточки = карточки
    }

    func допускает(_ номер: String) -> Bool {
        карточки?.contains(номер) ?? true
    }

    func проверить(требуетсяCodex: Bool = true) throws {
        if let карточки {
            guard Set(карточки).count == карточки.count,
                  карточки.allSatisfy({ !$0.isEmpty && $0.utf8.count <= 100 &&
                      $0.range(of: #"^[A-Za-z0-9._-]+$"#, options: .regularExpression) != nil })
            else { throw Отказ.невернаяКоманда }
        }
        let части = ветка.split(separator: "/", omittingEmptySubsequences: false)
        let допустимыеЧасти = части.allSatisfy {
            !$0.isEmpty && !$0.hasPrefix(".") && !$0.hasSuffix(".") && !$0.hasSuffix(".lock")
                && !$0.contains("..") && $0.utf8.allSatisfy {
                    (45...46).contains($0) || (48...57).contains($0) || (65...90).contains($0)
                        || (97...122).contains($0) || $0 == 95
                }
        }
        guard !имя.isEmpty, имя.utf8.count <= 100,
              имя.range(of: #"^[A-Za-z0-9][A-Za-z0-9._-]*$"#, options: .regularExpression) != nil,
              ветка.hasPrefix("refs/heads/"), ветка.utf8.count <= 240, допустимыеЧасти,
              (!требуетсяCodex || части.dropFirst(2).dropLast().contains("codex"))
        else { throw Отказ.невернаяКоманда }
    }
}

package struct РеестрУниверсальныхИсполнителей: Codable, Equatable {
    package let префиксВеток: String
    package let исполнители: [String]

    func проверить() throws {
        let части = префиксВеток.split(separator: "/", omittingEmptySubsequences: false)
        guard части.count == 6, части[4] == "codex", части[5].isEmpty,
              префиксВеток.utf8.count <= 140, !исполнители.isEmpty, исполнители.count <= 128,
              Set(исполнители).count == исполнители.count
        else { throw Отказ.невернаяКоманда }
        for имя in исполнители {
            try ИсполнительКарточек(имя: имя, ветка: префиксВеток + "probe").проверить()
        }
    }

    func назначить(имя: String, карточка: String) throws -> ИсполнительКарточек {
        let исполнитель = ИсполнительКарточек(имя: имя, ветка: префиксВеток + карточка)
        try исполнитель.проверить()
        return исполнитель
    }
}

package struct СеансCodex: Codable, Equatable {
    package let ветка: String
    package let чат: UUID

    package init(ветка: String, чат: UUID) {
        self.ветка = ветка
        self.чат = чат
    }

    func проверить(карточка: String) throws {
        let части = ветка.split(separator: "/", omittingEmptySubsequences: false)
        guard части.count == 6, части[4] == "codex", части[5] == карточка
        else { throw Отказ.невернаяКоманда }
        try ИсполнительКарточек(имя: "card", ветка: ветка).проверить()
    }
}

package typealias СеансКарточки = СеансCodex

package struct ПривязкаСеансаКарточки: Codable {
    package let карточка: String
    package let сеанс: СеансКарточки
}

package struct НазначениеКарточки: Codable, Equatable {
    package let исполнитель: ИсполнительКарточек
    package let поколение: UInt64
    package var сдача: String?
}

package enum ДействиеНазначения: Codable {
    case начать(UUID)
    case завершить(UUID, String)
    case эффектаНеБыло(UUID, String)
    case сдать(String)
}

package struct РаботаИсполнителя: Encodable {
    package struct Карточка: Encodable {
        package enum Этап: String, Encodable {
            case готоваКоманда
            case проверитьИсход
            case ожидаетКритерия
            case готоваКСдаче
            case ожидаетПриёмки
        }

        package let номер: String
        package let ревизия: Int
        package let цель: String
        package let критерийПриёмки: String
        package let поколениеНазначения: UInt64?
        package let номерКоманды: Int
        package let этап: Этап
        package let команда: БлокУправленияПроцессом.Команда?
        package let запуск: UUID?
        package let сдача: String?
        package let сеанс: СеансКарточки?
        package let контекст: String?
    }

    package let поколение: UInt64
    package let карточка: Карточка?
    package let доступныеПереключения: [String]?

    package let целиБезКритерия: [String]?

    init(поколение: UInt64, карточка: Карточка?, доступныеПереключения: [String]? = nil,
         целиБезКритерия: [String]? = nil) {
        self.целиБезКритерия = целиБезКритерия
        self.поколение = поколение
        self.карточка = карточка
        self.доступныеПереключения = доступныеПереключения
    }
}

package extension Планировщик {
    func работа(исполнитель: String, ветка: String, чат: UUID? = nil) throws -> РаботаИсполнителя {
        guard let процесс = процессы.first(where: {
            $0.состояние == .исполняется && $0.назначение?.исполнитель.имя == исполнитель
        }), let назначение = процесс.назначение else {
            return .init(поколение: поколение, карточка: nil)
        }
        guard назначение.исполнитель.ветка == ветка, процесс.сеансКарточки?.чат == чат
        else { throw Отказ.невернаяКоманда }
        return описатьРаботу(процесс, назначение: назначение, сеанс: процесс.сеансКарточки, контекст: nil)
    }

    func работаСеанса(_ сеанс: СеансКарточки) throws -> РаботаИсполнителя {
        guard проверяютсяСеансы,
              последовательныйСеанс.map({ $0 == сеанс }) ?? true
        else { throw Отказ.невернаяКоманда }
        // Отдельному исполнителю не раскрываем другие карточки планировщика.
        let ожидания = последовательныйСеанс == сеанс
            ? процессы.filter { $0.ожидаетКритерия == true }.map { $0.блок.номерПроцесса }
            : []
        let цели = ожидания.isEmpty ? nil : ожидания
        guard let текущий = процессорныйСлот else {
            return .init(поколение: поколение, карточка: nil, целиБезКритерия: цели)
        }
        guard try сеансТекущегоПроцесса() == сеанс,
              let процесс = процессы.first(where: { $0.блок.номерПроцесса == текущий })
        else { throw Отказ.невернаяКоманда }
        let работа = описатьРаботу(процесс, назначение: nil, сеанс: сеанс, контекст: процесс.контекст)
        return .init(поколение: поколение, карточка: работа.карточка,
                     доступныеПереключения: доступныеПереключения(), целиБезКритерия: цели)
    }

    private func описатьРаботу(
        _ процесс: Процесс, назначение: НазначениеКарточки?, сеанс: СеансКарточки?, контекст: String?
    ) -> РаботаИсполнителя {
        let индекс = процесс.счётчикКоманд
        let команда = процесс.блок.команды.indices.contains(индекс) ? процесс.блок.команды[индекс] : nil
        let этап: РаботаИсполнителя.Карточка.Этап
        if назначение?.сдача != nil {
            этап = .ожидаетПриёмки
        } else if процесс.ожидаетКритерия == true {
            этап = .ожидаетКритерия
        } else if процесс.начатаяКоманда != nil {
            этап = .проверитьИсход
        } else {
            этап = команда == nil ? .готоваКСдаче : .готоваКоманда
        }
        return .init(поколение: поколение, карточка: .init(
            номер: процесс.блок.номерПроцесса, ревизия: процесс.блок.ревизия,
            цель: процесс.блок.цель, критерийПриёмки: процесс.блок.критерийПриёмки,
            поколениеНазначения: назначение?.поколение, номерКоманды: индекс,
            этап: этап, команда: команда, запуск: процесс.начатаяКоманда, сдача: назначение?.сдача,
            сеанс: сеанс, контекст: контекст))
    }
}
