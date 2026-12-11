import Foundation
import simd

@main
struct Сверить {
    static func main() throws {
        let путь = URL(fileURLWithPath: CommandLine.arguments[1])
        let строки = try String(contentsOf: путь, encoding: .utf8).split(separator: "\n")
        let декодер = JSONDecoder()
        let кодировщик = JSONEncoder()
        let наблюдения = try строки.map { try декодер.decode(НаблюдениеПозы.self, from: Data($0.utf8)) }
        precondition(наблюдения.map(\.качество) == [.отслеживается, .потеряно, .отсутствует])
        precondition(наблюдения.map(\.поколениеНачала) == [1, 1, 2])
        let поворотСПереносом = simd_float4x4(columns: (
            SIMD4(0, 1, 0, 0), SIMD4(-1, 0, 0, 0), SIMD4(0, 0, 1, 0), SIMD4(2, 3, -4, 1)))
        precondition(наблюдения[0] == НаблюдениеПозы(источник: .синтетический, сеанс: "fixture-1",
            поколениеНачала: 1, времяСекунды: 1.25, качество: .отслеживается, преобразование: поворотСПереносом))
        let повтор = try декодер.decode([НаблюдениеПозы].self, from: кодировщик.encode(наблюдения))
        precondition(повтор == наблюдения)
        let запись = String(строки[0])
        let подмены = [
            запись.replacingOccurrences(of: "\"схема\":1", with: "\"схема\":2"),
            запись.replacingOccurrences(of: ",2,3,-4,1]", with: ",2,3,-4]"),
            запись.replacingOccurrences(of: "отслеживается", with: "потеряно"),
            запись.replacingOccurrences(of: "1.25", with: "-1.25")
        ]
        for подмена in подмены {
            precondition(подмена != запись)
            precondition((try? декодер.decode(НаблюдениеПозы.self, from: Data(подмена.utf8))) == nil)
        }
        print("3 наблюдения, 4 отказа, повтор совпал")
    }
}
