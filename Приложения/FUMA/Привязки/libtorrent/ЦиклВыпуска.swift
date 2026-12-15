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
        func отпечаток(_ файл: URL) throws -> String {
            let свойства = try файлы.attributesOfItem(atPath: файл.path)
            guard свойства[.type] as? FileAttributeType == .typeRegular,
                  свойства[.referenceCount] as? Int == 1,
                  свойства[.size] as? Int == 1048576 else { throw Отказ.диск }
            return SHA256.hash(data: try Data(contentsOf: файл)).map { String(format: "%02x", $0) }.joined()
        }
        if !файлы.fileExists(atPath: диск.path) {
            guard try отпечаток(начало) == версии[0] else { throw Отказ.комплект }
            try файлы.copyItem(at: начало, to: диск)
        }
        let до = try отпечаток(диск)
        guard let индекс = версии.firstIndex(of: до) else { throw Отказ.диск }
        try await Машина.выполнить(["--проверить-arm64", образ.path, диск.path, "--запись"])
        let после = try отпечаток(диск)
        guard после == версии[min(индекс + 1, версии.count - 1)] else { throw Отказ.результат }
        print("FUMA:CYCLE:\(до):\(после)")
    }
}
