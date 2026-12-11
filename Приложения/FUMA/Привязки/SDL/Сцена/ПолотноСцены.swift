import CSDL3
import FUMStructuringOperatorMemory
import Foundation

@MainActor
final class ПолотноСценыSDL {
    struct ОтказSDL: Error {
        let сообщение: String
        init() { сообщение = String(cString: SDL_GetError()) }
        init(сообщение: String) { self.сообщение = сообщение }
    }

    private let окно: OpaquePointer
    private let рендерер: OpaquePointer
    private let определение: ОпределениеОператора
    private let адрес: String
    private(set) var редакция = 0

    init(окно: OpaquePointer, рендерер: OpaquePointer, граф: Data, адрес: String) throws {
        self.окно = окно
        self.рендерер = рендерер
        self.адрес = адрес
        определение = try ОпределениеОператора.разобрать(граф)
    }

    private func размер() throws -> (ширина: Int32, высота: Int32) {
        var ширина: Int32 = 0
        var высота: Int32 = 0
        guard SDL_GetCurrentRenderOutputSize(рендерер, &ширина, &высота), ширина > 0, высота > 0
        else { throw ОтказSDL() }
        return (ширина, высота)
    }

    func принять(_ событие: SDL_Event) throws -> Bool {
        guard событие.type == SDL_EVENT_MOUSE_BUTTON_UP.rawValue,
              событие.button.windowID == SDL_GetWindowID(окно), событие.button.button == SDL_BUTTON_LEFT
        else { return false }
        let (ширина, высота) = try размер()
        var событие = событие
        guard SDL_ConvertEventToRenderCoordinates(рендерер, &событие) else { throw ОтказSDL() }
        let x = Double(событие.button.x) / Double(ширина)
        let y = Double(событие.button.y) / Double(высота)
        guard ГеометрияКнопкиСцены.содержит(x: x, y: y) else { return false }
        let нажатие = НажатиеКнопкиСцены(адресЭлемента: адрес, адресНажатия: адрес,
            редакцияСцены: редакция, редакцияНажатия: редакция, поверхностьДоступна: 1)
        let следующая = try ПереходКнопкиСцены.вычислить(нажатие, определение: определение)
        guard следующая >= 0 else { return false }
        редакция = следующая
        return true
    }

    func нарисовать(текст: String, подпись: String, изображение: UnsafeMutablePointer<SDL_Texture>) throws {
        let (ширина, высота) = try размер()
        let w = Float(ширина)
        let h = Float(высота)
        let слой = ГеометрияКнопкиСцены.слойПоВысоте
        var областьИзображения = SDL_FRect(x: 0, y: h * Float(слой.lowerBound), w: w,
            h: h * Float(слой.upperBound - слой.lowerBound))
        let x = ГеометрияКнопкиСцены.поШирине
        let y = ГеометрияКнопкиСцены.поВысоте
        var кнопка = SDL_FRect(x: w * Float(x.lowerBound), y: h * Float(y.lowerBound),
            w: w * Float(x.upperBound - x.lowerBound), h: h * Float(y.upperBound - y.lowerBound))
        let цвет = ЦветКнопкиСцены(редакция: редакция)
        guard SDL_SetRenderDrawColor(рендерер, 255, 255, 255, 255), SDL_RenderClear(рендерер),
              SDL_RenderTexture(рендерер, изображение, nil, &областьИзображения),
              SDL_SetRenderDrawColor(рендерер, цвет.красный, цвет.зелёный, цвет.синий, 255), SDL_RenderFillRect(рендерер, &кнопка),
              SDL_SetRenderDrawColor(рендерер, 0, 0, 0, 255), SDL_RenderDebugText(рендерер, 8, 8, текст),
              SDL_SetRenderDrawColor(рендерер, 255, 255, 255, 255),
              SDL_RenderDebugText(рендерер, кнопка.x + 8, кнопка.y + 8, подпись)
        else { throw ОтказSDL() }
    }

    func предъявить() throws {
        guard SDL_RenderPresent(рендерер) else { throw ОтказSDL() }
    }
}
