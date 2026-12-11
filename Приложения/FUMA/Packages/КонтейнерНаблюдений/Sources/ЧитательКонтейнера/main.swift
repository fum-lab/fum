import КонтейнерНаблюдений
import Foundation
#if os(Linux)
import Glibc
#else
import Darwin
#endif

struct Перечень: Encodable {
    let схема = "fum.перечень-контейнера.1"
    let неполный_хвост: Bool
    let записи: [Квитанция]
}

do {
    let аргументы = Array(CommandLine.arguments.dropFirst())
    guard (аргументы.count == 3 && аргументы[0] == "извлечь") ||
          (аргументы.count == 2 && аргументы[0] == "перечень") ||
          (аргументы.count == 3 && аргументы[0] == "копия" && аргументы[2].hasPrefix("/")) ||
          (аргументы.count == 4 && аргументы[0] == "рост") else {
        throw ОшибкаКонтейнера.небезопасныйПуть
    }
    guard аргументы[1].hasPrefix("/") else {
        throw ОшибкаКонтейнера.небезопасныйПуть
    }
    let читатель = try Сегмент(кореньДанных: URL(fileURLWithPath: аргументы[1]), запись: false)
    defer { читатель.закрыть() }
    let данные: Data
    if аргументы[0] == "перечень" {
        данные = try JSONEncoder().encode(Перечень(неполный_хвост: читатель.естьХвост, записи: читатель.записи))
        guard данные.count <= 67_108_864 else { throw ОшибкаКонтейнера.небезопасныйПуть }
    } else if аргументы[0] == "рост" {
        let кодировщик = JSONEncoder()
        кодировщик.outputFormatting = [.sortedKeys, .prettyPrinted]
        данные = try кодировщик.encode(читатель.рост(от: аргументы[2], до: аргументы[3]))
    } else if аргументы[0] == "копия" {
        let цель = URL(fileURLWithPath: аргументы[2], isDirectory: true)
        данные = try JSONEncoder().encode(читатель.скопироватьПодтверждённое(в: цель))
    } else {
        данные = try читатель.извлечь(аргументы[2])
    }
    try FileHandle.standardOutput.write(contentsOf: данные)
} catch {
    try? FileHandle.standardError.write(contentsOf: Data("Читатель: \(error)\n".utf8))
    exit(1)
}
