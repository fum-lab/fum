import Foundation

// Отдельный эталон только для положительных входов с исходными ASCII-байтами.
struct Проба: Decodable {
    let адрес: String
    let ожидание: [String: [Int]?]
}

let случаи = try JSONDecoder().decode([Проба].self, from: FileHandle.standardInput.readDataToEndOfFile())
var расхождения = 0
var пустыеПорты = 0
for случай in случаи {
    let текст = случай.адрес
    guard let части = URLComponents(string: текст, encodingInvalidCharacters: false),
          let строка = части.string, строка.utf8.elementsEqual(текст.utf8) else {
        print("Foundation не сохранил исходник", текст)
        расхождения += 1
        continue
    }
    let поля = ["схема": части.rangeOfScheme, "пользователь": части.rangeOfUser,
                "пароль": части.rangeOfPassword, "хост": части.rangeOfHost,
                "порт": части.rangeOfPort, "путь": части.rangeOfPath,
                "запрос": части.rangeOfQuery, "фрагмент": части.rangeOfFragment]
    for (имя, диапазон) in поля {
        let границы = диапазон.map { r in
            [r.lowerBound, r.upperBound].map { строка.utf8.distance(from: строка.utf8.startIndex, to: $0) }
        }
        if имя == "порт", let пара = случай.ожидание[имя] ?? nil, пара.count == 2,
           пара[0] == пара[1], границы == nil {
            пустыеПорты += 1
            continue
        }
        guard let ожидается = случай.ожидание[имя], ожидается == границы else {
            print("Расхождение", текст, имя, границы as Any)
            расхождения += 1
            continue
        }
    }
}
print("Foundation", случаи.count, "адресов, пустых портов без диапазона", пустыеПорты, "других расхождений", расхождения)
if случаи.isEmpty || расхождения != 0 { exit(1) }
