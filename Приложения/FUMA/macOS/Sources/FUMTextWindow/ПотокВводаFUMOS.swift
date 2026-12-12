import Foundation

/// Один клиент последовательно отправляет запросы выделенному Unix-процессу.
actor ПотокВводаFUMOS {
    enum Отказ: Error {
        case недоступен, неверныйЗапрос, неверныйОтвет
    }

    private static let размерДиска = 4096
    private let процесс: Process
    private let вход: FileHandle
    private let выход: FileHandle
    private var открыт = true

    init(исполнитель: URL) throws {
        let вход = Pipe()
        let выход = Pipe()
        let процесс = Process()
        процесс.executableURL = исполнитель
        процесс.arguments = ["--stream"]
        процесс.standardInput = вход
        процесс.standardOutput = выход
        try процесс.run()
        self.процесс = процесс
        self.вход = вход.fileHandleForWriting
        self.выход = выход.fileHandleForReading
    }

    deinit {
        try? вход.close()
        try? выход.close()
    }

    func повторить(_ диск: Data) throws -> Data? {
        guard открыт else { throw Отказ.недоступен }
        guard диск.count == Self.размерДиска else { throw Отказ.неверныйЗапрос }
        do {
            try вход.write(contentsOf: диск)
            switch try прочитать(1).first {
            case 0:
                let результат = try прочитать(Self.размерДиска)
                guard результат.prefix(1024) == диск.prefix(1024) else { throw Отказ.неверныйОтвет }
                return результат
            case 1, 2:
                return nil
            default:
                throw Отказ.неверныйОтвет
            }
        } catch {
            закрыть()
            throw error
        }
    }

    func закрыть() {
        guard открыт else { return }
        открыт = false
        try? вход.close()
        try? выход.close()
    }

    private func прочитать(_ длина: Int) throws -> Data {
        var байты = Data()
        while байты.count < длина {
            guard let порция = try выход.read(upToCount: длина - байты.count), !порция.isEmpty
            else { throw Отказ.неверныйОтвет }
            байты.append(порция)
        }
        return байты
    }
}
