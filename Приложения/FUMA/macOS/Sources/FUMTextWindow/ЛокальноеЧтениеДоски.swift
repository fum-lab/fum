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
                новое.start(queue: .main)
                принять(новое, накоплено: Data())
                Task { @MainActor [weak self] in
                    try? await Task.sleep(for: .seconds(5))
                    self?.закрыть(новое)
                }
            }
        }
        слушатель.start(queue: .main)
    }

    func остановить() {
        слушатель.cancel()
        соединение?.cancel()
        соединение = nil
        чтение.остановитьЛентуДоски()
    }

    private func принять(_ канал: NWConnection, накоплено: Data) {
        канал.receive(minimumIncompleteLength: 1, maximumLength: 4096) { [weak self] байты, _, конец, ошибка in
            Task { @MainActor [weak self] in
                guard let self, соединение === канал else { return }
                let данные = накоплено + (байты ?? Data())
                guard ошибка == nil, данные.count <= 4096 else { закрыть(канал); return }
                if данные.last == 10 {
                    let ответ = (try? чтение.прочитатьДоску(Data(данные.dropLast())))
                        ?? Data(#"{"error":"invalid-read-request"}"#.utf8)
                    канал.send(content: ответ + Data([10]), completion: .contentProcessed { [weak self] _ in
                        Task { @MainActor in self?.закрыть(канал) }
                    })
                } else if конец {
                    закрыть(канал)
                } else {
                    принять(канал, накоплено: данные)
                }
            }
        }
    }

    private func закрыть(_ канал: NWConnection) {
        guard соединение === канал else { return }
        соединение = nil
        канал.cancel()
    }
}
