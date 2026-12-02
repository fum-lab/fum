// @generated таблица.sh | Правьте таблицу вызовов или сценарий генерации.
import Glibc
extension КаталогAPI {
    mutating func подключитьLinux() {
        добавить("Glibc.getpid()", "Int", "{ Int(Glibc.getpid()) } as @Sendable () -> Int", { Int(Glibc.getpid()) } as @Sendable () -> Int)
        добавить("Glibc.getppid()", "Int", "{ Int(Glibc.getppid()) } as @Sendable () -> Int", { Int(Glibc.getppid()) } as @Sendable () -> Int)
        добавить("Glibc.getuid()", "Int", "{ Int(Glibc.getuid()) } as @Sendable () -> Int", { Int(Glibc.getuid()) } as @Sendable () -> Int)
        добавить("Glibc.geteuid()", "Int", "{ Int(Glibc.geteuid()) } as @Sendable () -> Int", { Int(Glibc.geteuid()) } as @Sendable () -> Int)
        добавить("Glibc.getgid()", "Int", "{ Int(Glibc.getgid()) } as @Sendable () -> Int", { Int(Glibc.getgid()) } as @Sendable () -> Int)
        добавить("Glibc.getegid()", "Int", "{ Int(Glibc.getegid()) } as @Sendable () -> Int", { Int(Glibc.getegid()) } as @Sendable () -> Int)
    }
}
