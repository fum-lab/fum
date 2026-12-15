import CryptoKit
import Darwin
import Foundation

@MainActor
enum ЦиклВыпуска {
    enum Отказ: Error { case комплект, занят, диск, результат }

    static func шаг(каталог: URL) async throws {
        guard let образ = Bundle.main.url(forResource: "Цикл", withExtension: "Image"),
              let начало = Bundle.main.url(forResource: "Цикл", withExtension: "raw"),
              let список = Bundle.main.url(forResource: "Цикл", withExtension: "sha256")
        else { throw Отказ.комплект }
        let версии = try String(contentsOf: список, encoding: .utf8).split(separator: "\n").map(String.init)
        guard версии.count == 3, Set(версии).count == 3 else { throw Отказ.комплект }
        let файлы = FileManager.default
        try файлы.createDirectory(at: каталог, withIntermediateDirectories: true, attributes: [.posixPermissions: 0o700])
        let замок = open(каталог.appendingPathComponent("писатель").path,
                         O_CREAT | O_RDWR | O_EXLOCK | O_NONBLOCK | O_NOFOLLOW | O_CLOEXEC, 0o600)
        guard замок >= 0 else { throw Отказ.занят }
        defer { close(замок) }
        let диск = каталог.appendingPathComponent("цикл.raw")
        func снимок(_ файл: URL) throws -> (Data, String) {
            let свойства = try файлы.attributesOfItem(atPath: файл.path)
            guard свойства[.type] as? FileAttributeType == .typeRegular,
                  свойства[.referenceCount] as? Int == 1,
                  свойства[.size] as? Int == 1048576 else { throw Отказ.диск }
            let данные = try Data(contentsOf: файл)
            return (данные, SHA256.hash(data: данные).map { String(format: "%02x", $0) }.joined())
        }
        let отсутствует = !файлы.fileExists(atPath: диск.path)
        let память = каталог.appendingPathComponent("память.git")
        let (исходные, до) = try снимок(отсутствует ? начало : диск)
        if отсутствует && до != версии[0] { throw Отказ.комплект }
        guard let индекс = версии.firstIndex(of: до) else { throw Отказ.диск }
        if try ПамятьЦикла.сохранить(исходные, в: память, после: nil, версии: версии,
                                      создатьДиск: отсутствует ? диск : nil) {
            if отсутствует {
                let восстановлен = try снимок(диск).1
                guard версии.contains(восстановлен) else { throw Отказ.диск }
                print("FUMA:CYCLE:RESTORED:\(восстановлен)")
                return
            }
            print("FUMA:CYCLE:RECOVERED:\(до)")
            return
        }
        // Гость получает отдельный файл. Принятый диск остаётся доступным до проверки.
        let проба = каталог.appendingPathComponent(".гость-\(UUID().uuidString).raw")
        try файлы.copyItem(at: диск, to: проба)
        var опубликована = false
        defer { if !опубликована { unlink(проба.path) } }
        try await Машина.выполнить(["--проверить-arm64", образ.path, проба.path, "--запись"])
        let (результат, после) = try снимок(проба)
        let столбец = версии.firstIndex(of: после).map { $0 + 1 } ?? 0
        guard try снимок(диск).0 == исходные else { throw Отказ.диск }
        switch приёмДискаГостя[индекс * 4 + столбец] {
        case 1:
            let файл = try FileHandle(forWritingTo: проба)
            try файл.synchronize()
            try файл.close()
            guard rename(проба.path, диск.path) == 0 else { throw Отказ.диск }
            опубликована = true
        case 2:
            guard результат == исходные else { throw Отказ.результат }
        default:
            throw Отказ.результат
        }
        _ = try ПамятьЦикла.сохранить(результат, в: память, после: исходные, версии: версии)
        print("FUMA:CYCLE:\(до):\(после)")
    }
}
