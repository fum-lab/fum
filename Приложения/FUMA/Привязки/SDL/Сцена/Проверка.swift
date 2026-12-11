import CSDL3
import Foundation

@MainActor
private func отправитьНажатие(_ окно: OpaquePointer, x: Float, y: Float, button: UInt8 = 1) throws {
    var событие = SDL_Event()
    событие.button.type = SDL_EVENT_MOUSE_BUTTON_UP
    событие.button.windowID = SDL_GetWindowID(окно)
    событие.button.button = button
    событие.button.x = x
    событие.button.y = y
    guard SDL_PushEvent(&событие) else { throw ПолотноСценыSDL.ОтказSDL() }
}

@main
struct ПроверкаSDL {
    @MainActor static func main() throws {
        guard CommandLine.arguments.count == 2, SDL_Init(SDL_INIT_VIDEO)
        else { throw ПолотноСценыSDL.ОтказSDL() }
        defer { SDL_Quit() }
        guard let окно = SDL_CreateWindow("FUMA", 400, 800, FUM_SDL_WINDOW_HIDDEN)
        else { throw ПолотноСценыSDL.ОтказSDL() }
        defer { SDL_DestroyWindow(окно) }
        guard let рендерер = SDL_CreateRenderer(окно, "software"),
              let исходник = SDL_CreateSurface(1, 1, SDL_PIXELFORMAT_RGBA32)
        else { throw ПолотноСценыSDL.ОтказSDL() }
        defer { SDL_DestroySurface(исходник); SDL_DestroyRenderer(рендерер) }
        guard SDL_FillSurfaceRect(исходник, nil, SDL_MapSurfaceRGBA(исходник, 0, 0, 255, 255)),
              let изображение = SDL_CreateTextureFromSurface(рендерер, исходник)
        else { throw ПолотноСценыSDL.ОтказSDL() }
        defer { SDL_DestroyTexture(изображение) }
        let граф = try Data(contentsOf: URL(filePath: CommandLine.arguments[1]))
        let полотно = try ПолотноСценыSDL(окно: окно, рендерер: рендерер, граф: граф, адрес: "signal")
        func пиксель(x: Int32, y: Int32) throws -> [UInt8] {
            var область = SDL_Rect(x: x, y: y, w: 1, h: 1)
            guard let снимок = SDL_RenderReadPixels(рендерер, &область)
            else { throw ПолотноСценыSDL.ОтказSDL() }
            defer { SDL_DestroySurface(снимок) }
            var r: UInt8 = 0, g: UInt8 = 0, b: UInt8 = 0, a: UInt8 = 0
            guard SDL_ReadSurfacePixel(снимок, 0, 0, &r, &g, &b, &a)
            else { throw ПолотноСценыSDL.ОтказSDL() }
            return [r, g, b, a]
        }

        try полотно.нарисовать(текст: "FUMA", подпись: "Signal", изображение: изображение)
        let до = try пиксель(x: 200, y: 600)
        try полотно.предъявить()
        try отправитьНажатие(окно, x: 8, y: 8)
        try отправитьНажатие(окно, x: 200, y: 600, button: 3)
        try отправитьНажатие(окно, x: 200, y: 600)
        var принято = 0
        var событие = SDL_Event()
        while SDL_PollEvent(&событие) {
            if try полотно.принять(событие) { принято += 1 }
        }
        try полотно.нарисовать(текст: "FUMA", подпись: "Signal", изображение: изображение)
        let после = try пиксель(x: 200, y: 600)
        let фон = try пиксель(x: 8, y: 750)
        try полотно.предъявить()
        precondition(принято == 1 && полотно.редакция == 1)
        precondition(до == [16, 48, 96, 255] && после == [16, 144, 64, 255] && фон == [0, 0, 255, 255])
        print("SDL: одно событие, редакция 0 → 1, кнопка изменила цвет, фон совпал.")
    }
}
