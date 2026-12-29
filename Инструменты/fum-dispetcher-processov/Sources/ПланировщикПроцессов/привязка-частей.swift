import Darwin
import Foundation
import FUMStructuringOperatorMemory

// Граф и развёртка входят в пакет, потому что история может открываться вне checkout.
enum ЧастьЖурнала {
    enum Действие: String, Decodable { case принять, дописать, сменить, отказ }

    private static let граф = Result<ОпределениеОператора, any Error> {
        func ресурс(_ имя: String) throws -> Data {
            guard let url = Bundle.module.url(forResource: имя, withExtension: "fuma")
            else { throw Отказ.недопустимыйФайл }
            return try Data(contentsOf: url)
        }
        let имя = "продолжить-журнал"
        let сборка = try ОпределениеОператора.разобрать(ресурс("развернуть-правило"))
        return try ОпределениеОператора.разобрать(
            ОпределениеОператора.развернутьПравило(имя, ресурс(имя), сборка))
    }

    static func шаг(_ операция: String, поколение: UInt64, начало: UInt64, хвост: String,
                    ссылка: String, занято: Int, длина: Int, писатель: Bool) throws -> Действие {
        let поля: [Any] = [операция, поколение, начало, хвост, ссылка, занято, длина,
                           ИсторияДиспетчера.пределБайтов, писатель]
        let вход = try JSONSerialization.data(withJSONObject: поля)
        let ответ = try AutomationExecutor.выполнить(граф.get(), вход: .текст(String(decoding: вход, as: UTF8.self)))
        guard case .текст(let json) = ответ.результат else { throw Отказ.некорректныйСнимок }
        let шаги = try JSONDecoder().decode([Действие].self, from: Data(json.utf8))
        guard шаги.count == 1 else { throw Отказ.некорректныйСнимок }
        return шаги[0]
    }

    // Устанавливаем готовый файл одним переименованием в том же каталоге.
    // RENAME_EXCL исключает перезапись закрытой части даже после сбоя.
    static func опубликовать(_ байты: Data, в каталог: URL, имя: String, заменить: Bool) throws {
        let цель = каталог.appendingPathComponent(имя).path
        let путь = каталог.appendingPathComponent(".часть-" + UUID().uuidString).path
        let fd = open(путь, O_CREAT | O_EXCL | O_WRONLY | O_CLOEXEC | O_NOFOLLOW, 0o600)
        guard fd >= 0 else { throw Отказ.недопустимыйФайл }
        defer { _ = unlink(путь) }
        let файл = FileHandle(fileDescriptor: fd, closeOnDealloc: true)
        try файл.write(contentsOf: байты)
        try файл.synchronize()
        try файл.close()
        let папка = open(каталог.path, O_RDONLY | O_DIRECTORY | O_CLOEXEC | O_NOFOLLOW)
        guard папка >= 0 else { throw Отказ.недопустимыйФайл }
        defer { _ = close(папка) }
        if renamex_np(путь, цель, заменить ? 0 : UInt32(RENAME_EXCL)) != 0 {
            guard !заменить, errno == EEXIST else { throw Отказ.недопустимыйФайл }
            // Вызывающий код перечитывает существующую часть под блокировкой.
        }
        guard fsync(папка) == 0 else { throw Отказ.недопустимыйФайл }
    }
}
