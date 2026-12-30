#if canImport(CryptoKit) && !FUM_EXTERNAL_SHA256
import CryptoKit
#endif
#if !FUM_TRANSFER
import Darwin
#endif
import Foundation

/// Начальный снимок и упорядоченные вызовы. Повтор меняет только модель диспетчера.
package struct ИсторияДиспетчера {
    static let пределБайтов = 4 * 1024 * 1024
    private struct Переход: Codable {
        let поколение: UInt64
        let предыдущий: String
        let вызов: СистемныйВызов
        let результат: String
    }

    package private(set) var снимок: Планировщик
    private var хвост: String
    private var вытеснения: [String: (UInt64, String)] = [:]

    private static func код<T: Encodable>(_ значение: T) throws -> Data {
        let кодировщик = JSONEncoder()
        кодировщик.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
        return try кодировщик.encode(значение)
    }

#if canImport(CryptoKit) && !FUM_EXTERNAL_SHA256
    private static func сумма(_ данные: Data) throws -> String {
        SHA256.hash(data: данные).map { String(format: "%02x", $0) }.joined()
    }
#endif

    private static func проверитьПубликацию(_ данные: Data) throws {
        let текст = String(decoding: данные, as: UTF8.self)
        // Foundation ищет совпадение в любой позиции. Для ответа да/нет
        // достаточно последнего знака непустого имени перед расширением.
        let запрет = #"(?i)(/Users/|/home/|/Volumes/|/private/|[^\s"]\.ovpn|-----BEGIN |Bearer\s+|(?:[0-9]+\.){3}[0-9]+|[?&](?:auth|token|key)=)"#
        guard текст.range(of: запрет, options: .regularExpression) == nil else {
            throw Отказ.недопустимыйФайл
        }
    }

    package init(начало: Планировщик, переходы: Data) throws {
        try начало.проверитьСнимок()
        let исходные = try Self.код(начало)
        try Self.проверитьПубликацию(исходные)
        снимок = начало
        хвост = try Self.сумма(исходные)
        try воспроизвести(переходы)
    }

    private mutating func воспроизвести(_ переходы: Data) throws {
        guard !переходы.isEmpty else { return }
        guard переходы.last == 10 else { throw Отказ.некорректныйСнимок }
        try Self.проверитьПубликацию(переходы)
        var ожидаемая = хвост
        for строка in переходы.dropLast().split(separator: 10, omittingEmptySubsequences: false) {
            let запись = try JSONDecoder().decode(Переход.self, from: строка)
            guard запись.предыдущий == хвост, try Self.код(запись) == строка else {
                throw Отказ.некорректныйСнимок
            }
            let активный = снимок.процессорныйСлот
            снимок = try снимок.воспроизвести(запись.вызов, поколение: запись.поколение)
            ожидаемая = запись.результат
            хвост = try Self.сумма(строка)
            if let активный, снимок.стекПрерываний.last == активный {
                вытеснения[активный] = (запись.поколение, хвост)
            }
        }
        try снимок.проверитьСнимок()
        guard try Self.сумма(Self.код(снимок)) == ожидаемая else { throw Отказ.некорректныйСнимок }
    }

#if SWIFT_PACKAGE
    // В обратном проходе держим только адреса. Данные сверяем при прямом чтении.
    package init(начало: Планировщик, переходы: Data, имена: () throws -> [String],
                 прочитатьЧасть: (String) throws -> Data) throws {
        try self.init(начало: начало, переходы: Data())
        if переходы.isEmpty {
            guard try !имена().contains(where: { $0.hasPrefix("переходы-") && $0.hasSuffix(".jsonl") })
            else { throw Отказ.некорректныйСнимок }
            return
        }
        func первая(_ данные: Data) throws -> Переход {
            guard данные.count <= Self.пределБайтов, данные.last == 10,
                  let конец = данные.firstIndex(of: 10) else { throw Отказ.некорректныйСнимок }
            return try JSONDecoder().decode(Переход.self, from: данные[..<конец])
        }
        var цепочка = [String]()
        var граница = try первая(переходы)
        while граница.предыдущий != хвост {
            let адрес = граница.предыдущий
            guard адрес.utf8.count == 64, адрес.utf8.allSatisfy({ (48...57).contains($0) || (97...102).contains($0) }),
                  граница.поколение > начало.поколение else { throw Отказ.некорректныйСнимок }
            let имя = "переходы-" + адрес + ".jsonl"
            let раньше = try первая(прочитатьЧасть(имя))
            guard раньше.поколение < граница.поколение else { throw Отказ.некорректныйСнимок }
            цепочка.append(имя)
            граница = раньше
        }
        for имя in цепочка.reversed() {
            let данные = try прочитатьЧасть(имя)
            try принять(данные, первая: первая(данные))
            guard имя == "переходы-" + хвост + ".jsonl" else { throw Отказ.некорректныйСнимок }
        }
        try принять(переходы, первая: первая(переходы))
    }

    private mutating func принять(_ данные: Data, первая: Переход) throws {
        guard try ЧастьЖурнала.шаг("читать", поколение: снимок.поколение, начало: первая.поколение,
            хвост: хвост, ссылка: первая.предыдущий, занято: 0, длина: данные.count, писатель: false) == .принять
        else { throw Отказ.некорректныйСнимок }
        try воспроизвести(данные)
    }
#endif

    package mutating func добавить(_ вызов: СистемныйВызов, поколение: UInt64) throws -> Data {
        let итог = try снимок.применить(вызов, поколение: поколение)
        try итог.проверитьСнимок()
        let байты = try Self.код(итог)
        guard байты.count <= Self.пределБайтов else { throw Отказ.превышенПредел }
        let запись = try Self.код(Переход(поколение: поколение, предыдущий: хвост,
                                         вызов: вызов, результат: Self.сумма(байты)))
        try Self.проверитьПубликацию(запись)
        хвост = try Self.сумма(запись)
        снимок = итог
        return запись + Data([10])
    }

#if !FUM_TRANSFER
    // Foundation на macOS может сокращать физический префикс /private/var до /var.
    private static func точныйПуть(_ адрес: URL, _ путь: String) -> Bool {
        if адрес.resolvingSymlinksInPath().path == путь { return true }
        guard let физический = realpath(путь, nil) else { return false }
        defer { free(физический) }
        return String(cString: физический) == путь
    }


    package static func выполнить(_ путь: String, запрос: (СистемныйВызов, UInt64)? = nil,
                                     кореньДиалога: String? = nil) throws -> Планировщик {
        let каталог = URL(fileURLWithPath: путь)
        guard путь.hasPrefix("/"), точныйПуть(каталог, путь) else {
            throw Отказ.недопустимыйФайл
        }
        func открыть(_ имя: String, _ режим: Int32) throws -> FileHandle {
            let fd = open(каталог.appendingPathComponent(имя).path, режим | O_NOFOLLOW | O_NONBLOCK | O_CLOEXEC)
            guard fd >= 0 else { throw Отказ.недопустимыйФайл }
            let файл = FileHandle(fileDescriptor: fd, closeOnDealloc: true)
            var сведения = stat()
            guard fstat(fd, &сведения) == 0, сведения.st_uid == getuid(),
                  сведения.st_mode & S_IFMT == S_IFREG, сведения.st_mode & 0o022 == 0,
                  сведения.st_nlink == 1 else { throw Отказ.недопустимыйФайл }
            return файл
        }
        // Имя активного журнала меняет inode. Первый замок переживает замену.
        let файл = try открыть("начало.json", O_RDONLY)
        defer { try? файл.close() }
        let замок = (запрос == nil ? LOCK_SH : LOCK_EX) | LOCK_NB
        guard flock(файл.fileDescriptor, замок) == 0 else { throw Отказ.занято }
        // Не ждём закрытия последнего дубликата дескриптора при запуске дочернего процесса.
        defer { _ = flock(файл.fileDescriptor, LOCK_UN) }
        let журнал = try открыть("переходы.jsonl", запрос == nil ? O_RDONLY : O_RDWR | O_APPEND)
        defer { try? журнал.close() }
        guard flock(журнал.fileDescriptor, замок) == 0 else { throw Отказ.занято }
        defer { _ = flock(журнал.fileDescriptor, LOCK_UN) }
        let начало = try JSONDecoder().decode(Планировщик.self, from: ХранилищеСнимка.прочитатьОграниченно(файл))
        let записи = try ХранилищеСнимка.прочитатьОграниченно(журнал)
#if SWIFT_PACKAGE
        func часть(_ имя: String) throws -> Data {
            let файл = try открыть(имя, O_RDONLY)
            defer { try? файл.close() }
            return try ХранилищеСнимка.прочитатьОграниченно(файл)
        }
        var история = try Self(начало: начало, переходы: записи,
            имена: { try FileManager.default.contentsOfDirectory(atPath: путь) }, прочитатьЧасть: часть)
        let адрес = история.хвост
#else
        var история = try Self(начало: начало, переходы: записи)
#endif
        if let (вызов, номер) = запрос {
            if let кореньДиалога { try история.снимок.проверитьАрхивДиалога(вызов, корень: кореньДиалога) }
            let прежний = история.снимок
            let переход = try история.добавить(вызов, поколение: номер)
            if каталог.lastPathComponent == "диспетчер", каталог.deletingLastPathComponent().lastPathComponent == "корень" {
                let карта = try открыть("разбор-шагов.md", O_RDONLY)
                defer { try? карта.close() }
                let данные = try ХранилищеСнимка.прочитатьОграниченно(карта)
                guard let текст = String(data: данные, encoding: .utf8) else { throw Отказ.недопустимыйФайл }
                try история.снимок.проверитьОстатки(текст)
                let корень = каталог.deletingLastPathComponent().deletingLastPathComponent()
                func прочитать(_ путь: String) throws -> Data {
                    let адрес = корень.appendingPathComponent(путь)
                    guard точныйПуть(адрес, адрес.path) else { throw Отказ.недопустимыйФайл }
                    let файл = try открыть("../../" + путь, O_RDONLY)
                    defer { try? файл.close() }
                    return try ХранилищеСнимка.прочитатьОграниченно(файл)
                }
                let имена = try FileManager.default.contentsOfDirectory(atPath: корень.appendingPathComponent("Требования").path)
                var карточки = [String: String]()
                for имя in имена where имя.hasSuffix(".md") && имя != "README.md" {
                    let байты = try прочитать("Требования/" + имя)
                    guard let текст = String(data: байты, encoding: .utf8) else { throw Отказ.недопустимыйФайл }
                    карточки[имя] = текст
                }
                try сверитьТребования(прочитать(путьРеестраТребований), карточки: карточки,
                                      покрытие: покрытыеТребования(история.снимок.процессы))
            }
#if SWIFT_PACKAGE
            let новая = try JSONDecoder().decode(Переход.self, from: переход)
            let шаг = try ЧастьЖурнала.шаг("писать", поколение: прежний.поколение, начало: новая.поколение,
                хвост: адрес, ссылка: новая.предыдущий, занято: записи.count, длина: переход.count,
                писатель: замок & LOCK_EX != 0)
            switch шаг {
            case .дописать: break
            case .сменить:
                let имя = "переходы-" + адрес + ".jsonl"
                try ЧастьЖурнала.опубликовать(записи, в: каталог, имя: имя, заменить: false)
                guard try часть(имя) == записи else { throw Отказ.некорректныйСнимок }
            default: throw Отказ.превышенПредел
            }
#else
            guard записи.count + переход.count <= Self.пределБайтов else { throw Отказ.превышенПредел }
#endif
            if let кореньДиалога, let цель = прежний.процессорныйСлот,
               прежний.процессы.first(where: { $0.блок.номерПроцесса == цель })?.начатаяКоманда == nil,
               let запуск = история.снимок.процессы.first(where: { $0.блок.номерПроцесса == цель })?.начатаяКоманда {
                try СнимокФайлов.начать(корень: кореньДиалога, карточка: цель, запуск: запуск)
            }
            var возврат = СнимокФайлов.Возврат()
            if let кореньДиалога, let цель = история.снимок.процессорныйСлот,
               прежний.стекПрерываний.contains(цель), let (шаг, отпечаток) = история.вытеснения[цель],
               let запуск = прежний.процессы.first(where: { $0.блок.номерПроцесса == цель })?.начатаяКоманда {
                возврат = try СнимокФайлов.передСменой(корень: кореньДиалога, запуск: запуск,
                    карточка: цель, поколение: шаг, переход: отпечаток, возврат: true)
            }
            if let кореньДиалога, let номерПроцесса = прежний.процессорныйСлот,
               история.снимок.стекПрерываний.last == номерПроцесса,
               let запуск = прежний.процессы.first(where: { $0.блок.номерПроцесса == номерПроцесса })?.начатаяКоманда {
                try СнимокФайлов.передСменой(корень: кореньДиалога, запуск: запуск,
                    карточка: номерПроцесса, поколение: номер, переход: история.хвост)
            }
            try возврат.выполнить()
#if SWIFT_PACKAGE
            if шаг == .сменить {
                try ЧастьЖурнала.опубликовать(переход, в: каталог, имя: "переходы.jsonl", заменить: true)
                return история.снимок
            }
#endif
            try журнал.write(contentsOf: переход)
            try журнал.synchronize()
        }
        return история.снимок
    }
#endif
}
