import Darwin

enum ЗапретСети {
    enum Отказ: Error { case сетьДоступна }

    static func проверить() throws {
        let дескриптор = socket(AF_INET, SOCK_STREAM, 0)
        if дескриптор < 0 {
            guard errno == EPERM || errno == EACCES else { throw Отказ.сетьДоступна }
            return
        }
        defer { close(дескриптор) }
        var адрес = sockaddr_in()
        адрес.sin_len = UInt8(MemoryLayout<sockaddr_in>.size)
        адрес.sin_family = sa_family_t(AF_INET)
        адрес.sin_port = UInt16(1).bigEndian
        адрес.sin_addr.s_addr = UInt32(INADDR_LOOPBACK).bigEndian
        let результат = withUnsafePointer(to: &адрес) { указатель in
            указатель.withMemoryRebound(to: sockaddr.self, capacity: 1) {
                connect(дескриптор, $0, socklen_t(MemoryLayout<sockaddr_in>.size))
            }
        }
        guard результат == -1, errno == EPERM || errno == EACCES else { throw Отказ.сетьДоступна }
    }
}
