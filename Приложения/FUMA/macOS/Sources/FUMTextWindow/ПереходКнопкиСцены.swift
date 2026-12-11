import Foundation
import FUMStructuringOperatorMemory

struct НажатиеКнопкиСцены: Codable {
    let адресЭлемента: String
    let адресНажатия: String
    let редакцияСцены: Int
    let редакцияНажатия: Int
    let поверхностьДоступна: Int
}

enum ПереходКнопкиСцены {
    private enum Отказ: Error { case типРезультата }
    static func вычислить(_ нажатие: НажатиеКнопкиСцены, определение: ОпределениеОператора) throws -> Int {
        let вход = String(decoding: try каноническиеДанные(нажатие), as: UTF8.self)
#if FUMA_SCENE_COMPILED
        let ответ = try выполнитьГраф(вход)
#else
        let результат = try AutomationExecutor.выполнить(определение, вход: .текст(вход)).результат
        guard case .текст(let ответ) = результат else { throw Отказ.типРезультата }
#endif
        return try JSONDecoder().decode(Int.self, from: Data(ответ.utf8))
    }
}
