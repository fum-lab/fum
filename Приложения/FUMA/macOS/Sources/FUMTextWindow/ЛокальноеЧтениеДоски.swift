import Darwin
import Foundation
import Network

/// Включается владельцем окна. Сокет доступен только из приватного каталога пользователя.
@MainActor
final class ЛокальноеЧтениеДоски {
    let путь: String
    private let слушатель: NWListener
    private let чтение: ОтладочныйMCPРедактора
    private var соединение: NWConnection?
    private var ожидающийЗапрос: Data?
    private var началоНс: UInt64 = 0

    init(сеанс: СеансОкнаТекста) throws {
        let каталог = "/private/tmp/fuma-board-\(geteuid())"
        if mkdir(каталог, 0o700) != 0 && errno != EEXIST {
            throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO)
        }
        var свойства = stat()
        guard lstat(каталог, &свойства) == 0,
              свойства.st_mode & S_IFMT == S_IFDIR,
              свойства.st_uid == geteuid(), свойства.st_mode & 0o777 == 0o700
        else { throw POSIXError(.EACCES) }
        путь = каталог + "/\(getpid()).sock"
        let параметры = NWParameters.tcp
        параметры.requiredLocalEndpoint = .unix(path: путь)
        слушатель = try NWListener(using: параметры)
        чтение = ОтладочныйMCPРедактора(сеанс: сеанс)
        слушатель.newConnectionHandler = { [weak self] новое in
            Task { @MainActor [weak self] in
                guard let self, соединение == nil else { новое.cancel(); return }
                соединение = новое
                началоНс = DispatchTime.now().uptimeNanoseconds
                новое.start(queue: .main)
                принять(новое, накоплено: Data())
                Task { @MainActor [weak self] in
                    try? await Task.sleep(for: .seconds(5))
                    guard let self, соединение === новое else { return }
                    if let ожидающийЗапрос {
                        ответить(новое, запрос: ожидающийЗапрос)
                    } else {
                        закрыть(новое)
                    }
                }
            }
        }
        чтение.приИзмененииДоски { [weak self] in
            guard let self, let канал = соединение, let запрос = ожидающийЗапрос else { return }
            ответить(канал, запрос: запрос)
        }
        слушатель.start(queue: .main)
    }

    func остановить() {
        слушатель.cancel()
        соединение?.cancel()
        соединение = nil
        ожидающийЗапрос = nil
        чтение.остановитьЛентуДоски()
    }

    private func принять(_ канал: NWConnection, накоплено: Data) {
        канал.receive(minimumIncompleteLength: 1, maximumLength: 4096) { [weak self] байты, _, конец, ошибка in
            Task { @MainActor [weak self] in
                guard let self, соединение === канал else { return }
                let данные = накоплено + (байты ?? Data())
                guard ошибка == nil, данные.count <= 4096 else { закрыть(канал); return }
                if let граница = данные.firstIndex(of: 10) {
                    let строка = Data(данные[..<граница])
                    if let запрос = ожидающийЗапрос {
                        guard строка == Data(#"{"cancel":true}"#.utf8) else { закрыть(канал); return }
                        ответить(канал, запрос: запрос, отмена: true)
                    } else {
                        ответить(канал, запрос: строка)
                        if ожидающийЗапрос != nil, !конец {
                            let остаток = Data(данные.dropFirst(граница + 1))
                            if остаток == Data(##"{"cancel":true}"##.utf8) + Data([10]),
                               let запрос = ожидающийЗапрос {
                                ответить(канал, запрос: запрос, отмена: true)
                            } else {
                                принять(канал, накоплено: остаток)
                            }
                        }
                    }
                } else if !конец {
                    принять(канал, накоплено: данные)
                } else if ожидающийЗапрос == nil {
                    закрыть(канал)
                }
            }
        }
    }

    private func ответить(_ канал: NWConnection, запрос: Data, отмена: Bool = false) {
        let ответ: Data
        do {
            let прошлоНс = Int64(clamping: DispatchTime.now().uptimeNanoseconds - началоНс)
            guard let результат = try чтение.прочитатьДоску(запрос, прошлоНс: прошлоНс, отмена: отмена) else {
                ожидающийЗапрос = запрос
                return
            }
            ответ = результат
        } catch {
            ответ = Data(#"{"error":"invalid-read-request"}"#.utf8)
        }
        ожидающийЗапрос = nil
        канал.send(content: ответ + Data([10]), completion: .contentProcessed { [weak self] _ in
            Task { @MainActor in self?.закрыть(канал) }
        })
    }

    private func закрыть(_ канал: NWConnection) {
        guard соединение === канал else { return }
        соединение = nil
        ожидающийЗапрос = nil
        канал.cancel()
    }
}
