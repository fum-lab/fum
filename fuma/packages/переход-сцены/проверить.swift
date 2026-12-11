import Foundation
import FUMStructuringOperatorMemory

let url = URL(filePath: CommandLine.arguments[1])
let definition = try ОпределениеОператора.разобрать(Data(contentsOf: url))
func execute(_ current: Int64, _ request: Int64, _ address: String = "toggle",
             _ surface: Int = 1) throws -> Int64? {
    let input: [String: Any] = ["адресЭлемента": "toggle", "адресНажатия": address,
        "редакцияСцены": current, "редакцияНажатия": request, "поверхностьДоступна": surface]
    let encoded = try JSONSerialization.data(withJSONObject: input)
    let execution = try AutomationExecutor.выполнить(definition, вход: .текст(String(decoding: encoded, as: UTF8.self)))
    guard case .текст(let output) = execution.результат else { fatalError("тип ответа") }
    let revision = try JSONDecoder().decode(Int64.self, from: Data(output.utf8))
    return revision == -1 ? nil : revision
}
let accepted = try execute(7, 7)
let duplicate = try execute(8, 7)
let wrongAddress = try execute(7, 7, "outside")
let unavailable = try execute(7, 7, "toggle", 0)
let negative = try execute(-1, -1)
let overflow = try execute(.max, .max)
let final = try execute(.max - 1, .max - 1)
guard accepted == 8, duplicate == nil, wrongAddress == nil, unavailable == nil,
      negative == nil, overflow == nil, final == .max else { fatalError("контракт перехода") }
print("7 проверок перехода сцены прошли")
