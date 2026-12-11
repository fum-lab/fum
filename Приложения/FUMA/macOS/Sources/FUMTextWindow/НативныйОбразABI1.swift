import CryptoKit
import Darwin
import Foundation
import Security

struct НативныйОбразABI1 {
    enum Отказ: Error {
        case артефакт, подпись, интерфейс, загрузка, вызов
    }

    private typealias Вызов = @convention(c) (
        UnsafePointer<UInt8>?, UInt32, UnsafeMutablePointer<UInt8>?, UInt32
    ) -> UInt64

    let адрес: UnsafeMutableRawPointer
    private let вычислить: Вызов

    init(_ путь: URL, abi: Int, sha256: String, идентификатор: String) throws {
        guard abi == 1 else { throw Отказ.интерфейс }
        try Self.проверить(путь, sha256: sha256, идентификатор: идентификатор)
        guard let адрес = dlopen(путь.path, RTLD_NOW | RTLD_LOCAL | RTLD_FIRST) else { throw Отказ.загрузка }
        var сведения = Dl_info()
        guard let символ = dlsym(адрес, "fuma_module_evaluate_v1"),
              dladdr(символ, &сведения) != 0, let имя = сведения.dli_fname,
              URL(fileURLWithPath: String(cString: имя)).resolvingSymlinksInPath() == путь.standardizedFileURL
        else {
            dlclose(адрес)
            throw Отказ.интерфейс
        }
        self.адрес = адрес
        вычислить = unsafeBitCast(символ, to: Вызов.self)
    }

    func исполнить(_ вход: Data) throws -> (статус: UInt32, байты: Data) {
        guard (1...262_144).contains(вход.count) else { throw Отказ.вызов }
        var выход = Data(count: 1_048_576)
        let ёмкость = UInt32(выход.count)
        let слово = выход.withUnsafeMutableBytes { выходБайты in
            вход.withUnsafeBytes { входБайты in
                вычислить(входБайты.bindMemory(to: UInt8.self).baseAddress, UInt32(вход.count),
                    выходБайты.bindMemory(to: UInt8.self).baseAddress, ёмкость)
            }
        }
        let статус = UInt32(слово >> 32)
        let длина = Int(UInt32(truncatingIfNeeded: слово))
        guard статус <= 1, (1...выход.count).contains(длина) else { throw Отказ.вызов }
        return (статус, Data(выход.prefix(длина)))
    }

    static func проверить(_ путь: URL, sha256: String, идентификатор: String) throws {
        guard try отпечаток(прочитать(путь, предел: 32 * 1_048_576)) == sha256 else { throw Отказ.артефакт }
        try проверитьПодпись(путь, идентификатор: идентификатор)
    }

    static func прочитать(_ путь: URL, предел: Int) throws -> Data {
        guard путь.standardizedFileURL == путь.resolvingSymlinksInPath(),
              try путь.resourceValues(forKeys: [.isRegularFileKey]).isRegularFile == true
        else { throw Отказ.артефакт }
        let файл = try FileHandle(forReadingFrom: путь)
        defer { try? файл.close() }
        guard let байты = try файл.read(upToCount: предел + 1), !байты.isEmpty, байты.count <= предел
        else { throw Отказ.артефакт }
        return байты
    }

    static func проверитьПодпись(_ путь: URL, идентификатор: String? = nil) throws {
        let флаги = SecCSFlags(rawValue: идентификатор == nil
            ? UInt32(kSecCSCheckNestedCode) : UInt32(kSecCSCheckAllArchitectures))
        var код: SecStaticCode?
        var требование: SecRequirement?
        if let идентификатор {
            guard SecRequirementCreateWithString("identifier \"\(идентификатор)\"" as CFString,
                SecCSFlags(), &требование) == errSecSuccess else { throw Отказ.подпись }
        }
        guard SecStaticCodeCreateWithPath(путь as CFURL, SecCSFlags(), &код) == errSecSuccess, let код,
              SecStaticCodeCheckValidity(код, флаги, требование) == errSecSuccess
        else { throw Отказ.подпись }
    }

    static func отпечаток(_ данные: Data) -> String {
        SHA256.hash(data: данные).map { String(format: "%02x", $0) }.joined()
    }
}
