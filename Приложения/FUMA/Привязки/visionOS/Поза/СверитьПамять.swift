import Foundation

@main
struct СверитьПамять {
    static func main() throws {
        let аргументы = CommandLine.arguments
        let каталог = URL(filePath: аргументы[2])
        switch аргументы[1] {
        case "запись":
            let определение = try Data(contentsOf: URL(filePath: аргументы[3]))
            let данные = try String(contentsOf: URL(filePath: аргументы[4]), encoding: .utf8)
            let входы = данные.split(separator: "\n").map(String.init)
            let слой = try ПамятьПозыСцены(каталог: каталог, определение: определение)
            try подать(входы[0], в: слой, принято: true)
            precondition(слой.преобразованиеУстройства == [0,1,0,0,-1,0,0,0,0,0,1,0,2,3,-4,1])
            try подать(входы[1], в: слой, принято: true)
            precondition(слой.преобразованиеУстройства == nil)
            try подать(входы[2], в: слой, принято: true)
            precondition(слой.наблюдение?.поколениеНачала == 2)
            try подать(входы[0], в: слой, принято: false)
            try подать(входы[2], в: слой, принято: false)
            let поздний = входы[0].replacingOccurrences(of: "\"поколениеНачала\":1", with: "\"поколениеНачала\":2")
            try подать(поздний, в: слой, принято: false)
            let староеНачало = входы[0].replacingOccurrences(of: "\"времяСекунды\":1.25", with: "\"времяСекунды\":4")
            try подать(староеНачало, в: слой, принято: false)
            let чужойСеанс = староеНачало.replacingOccurrences(of: "fixture-1", with: "fixture-2")
                .replacingOccurrences(of: "\"поколениеНачала\":1", with: "\"поколениеНачала\":2")
            try подать(чужойСеанс, в: слой, принято: false)
            precondition(слой.наблюдение?.качество == .отсутствует && слой.преобразованиеУстройства == nil)
            print("Запись: 3 принятых, 5 отклонённых")
        case "повтор":
            var качество: [НаблюдениеПозы.Качество] = []
            var поколения: [UInt64] = []
            var матрицы: [[Float]?] = []
            try ПамятьПозыСцены.повторить(каталог: каталог) { поза, матрица in
                качество.append(поза.качество)
                поколения.append(поза.поколениеНачала)
                матрицы.append(матрица)
            }
            precondition(качество == [.отслеживается, .потеряно, .отсутствует])
            precondition(поколения == [1, 1, 2])
            precondition(матрицы == [[0,1,0,0,-1,0,0,0,0,0,1,0,2,3,-4,1], nil, nil])
            print("Повтор: 3 позы из памяти")
        default:
            preconditionFailure("Ожидается запись или повтор")
        }
    }

    private static func подать(_ вход: String, в слой: ПамятьПозыСцены, принято: Bool) throws {
        let решение = try слой.принять(Data(вход.utf8))
        precondition(решение == принято)
    }
}
