import Foundation
import FUMStructuringOperatorMemory

enum ИмяАвтора {
    private static let граф = Result<ОпределениеОператора, any Error> {
        func ресурс(_ имя: String) throws -> Data {
            guard let url = Bundle.module.url(forResource: имя, withExtension: "fuma")
            else { throw CocoaError(.fileNoSuchFile) }
            return try Data(contentsOf: url)
        }
        let имя = "имя-автора"
        let сборка = try ОпределениеОператора.разобрать(ресурс("развернуть-правило"))
        return try ОпределениеОператора.разобрать(
            ОпределениеОператора.развернутьПравило(имя, ресурс(имя), сборка))
    }

    static func сформировать(_ модель: String, _ усилие: String?, _ режимы: [String]) throws -> String {
        let вход = try JSONSerialization.data(withJSONObject: [модель, усилие ?? "", режимы] as [Any])
        let ответ = try AutomationExecutor.выполнить(граф.get(), вход: .текст(String(decoding: вход, as: UTF8.self)))
        guard case .текст(let json) = ответ.результат else { throw CocoaError(.fileReadCorruptFile) }
        return try JSONDecoder().decode(String.self, from: Data(json.utf8))
    }
}
