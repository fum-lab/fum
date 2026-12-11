import FUMStructuringOperatorMemory
import UIKit

@MainActor
final class СеансСценыUIKit {
    private let определение: ОпределениеОператора
    private let адрес: String
    private let текст: String
    private let изображение: UIImage
    private let подписьКнопки: String
    private(set) var редакция = 0

    lazy private(set) var полотно = ПолотноСценыUIKit { [weak self] адрес, редакция in
        guard let self else { return false }
        return (try? нажать(адрес: адрес, редакцияНажатия: редакция)) == true
    }

    init(граф: Data, адрес: String, текст: String, изображение: UIImage, подписьКнопки: String) throws {
        определение = try ОпределениеОператора.разобрать(граф)
        self.адрес = адрес
        self.текст = текст
        self.изображение = изображение
        self.подписьКнопки = подписьКнопки
        предъявить()
    }

    @discardableResult
    func нажать(адрес: String, редакцияНажатия: Int) throws -> Bool {
        let вход = НажатиеКнопкиСцены(адресЭлемента: self.адрес, адресНажатия: адрес,
            редакцияСцены: редакция, редакцияНажатия: редакцияНажатия,
            поверхностьДоступна: полотно.window != nil && !полотно.isHidden && полотно.alpha > 0 ? 1 : 0)
        let следующая = try ПереходКнопкиСцены.вычислить(вход, определение: определение)
        guard следующая >= 0 else { return false }
        редакция = следующая
        предъявить()
        return true
    }

    private func предъявить() {
        let цвет = ЦветКнопкиСцены(редакция: редакция)
        let кнопка = UIColor(red: CGFloat(цвет.красный) / 255, green: CGFloat(цвет.зелёный) / 255,
            blue: CGFloat(цвет.синий) / 255, alpha: 1)
        полотно.предъявить(.init(адрес: адрес, редакция: редакция, текст: текст,
            изображение: изображение, подписьКнопки: подписьКнопки,
            цветКнопки: кнопка))
    }
}
