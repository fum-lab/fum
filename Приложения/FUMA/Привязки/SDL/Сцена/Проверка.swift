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
        let аргументы = CommandLine.arguments
        let видимоеОкно = аргументы.last == "--окно"
        guard аргументы.count == (видимоеОкно ? 3 : 2), SDL_Init(SDL_INIT_VIDEO)
        else { throw ПолотноСценыSDL.ОтказSDL() }
        defer { SDL_Quit() }
        let флаги: SDL_WindowFlags = видимоеОкно ? 0 : FUM_SDL_WINDOW_HIDDEN
        guard let окно = SDL_CreateWindow("FUMA", 400, 800, флаги)
        else { throw ПолотноСценыSDL.ОтказSDL() }
        defer { SDL_DestroyWindow(окно) }
        if видимоеОкно {
            let невидимо = FUM_SDL_WINDOW_HIDDEN | FUM_SDL_WINDOW_OCCLUDED
            let предел = ContinuousClock.now.advanced(by: .seconds(3))
            while true {
                SDL_PumpEvents()
                if SDL_GetWindowFlags(окно) & невидимо == 0 { break }
                guard ContinuousClock.now < предел else {
                    throw ПолотноСценыSDL.ОтказSDL(сообщение: "SDL не подтвердил видимое окно")
                }
                SDL_Delay(50)
            }
        }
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
        let каталогСнимков = ProcessInfo.processInfo.environment["FUMA_SCENE_SNAPSHOT_DIR"]
        func сохранитьКадр(_ имя: String) throws {
            guard let каталогСнимков else { return }
            guard let снимок = SDL_RenderReadPixels(рендерер, nil)
            else { throw ПолотноСценыSDL.ОтказSDL() }
            defer { SDL_DestroySurface(снимок) }
            guard let rgba = SDL_ConvertSurface(снимок, SDL_PIXELFORMAT_RGBA32)
            else { throw ПолотноСценыSDL.ОтказSDL() }
            defer { SDL_DestroySurface(rgba) }
            let поверхность = rgba.pointee
            guard let пиксели = поверхность.pixels, поверхность.w == 400, поверхность.h == 800,
                  поверхность.pitch >= поверхность.w * 4
            else { throw ПолотноСценыSDL.ОтказSDL(сообщение: "Ожидается кадр 400 × 800 RGBA") }
            let длинаСтроки = Int(поверхность.w) * 4
            var байты = Data()
            байты.reserveCapacity(длинаСтроки * Int(поверхность.h))
            for строка in 0..<Int(поверхность.h) {
                байты.append(пиксели.advanced(by: строка * Int(поверхность.pitch)).assumingMemoryBound(to: UInt8.self),
                    count: длинаСтроки)
            }
            let файл = URL(filePath: каталогСнимков, directoryHint: .isDirectory).appending(path: имя)
            try байты.write(to: файл, options: .withoutOverwriting)
        }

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
        try сохранитьКадр("до.rgba")
        let до = try пиксель(x: 200, y: 600)
        try полотно.предъявить()
        let внешнееНажатие = ProcessInfo.processInfo.environment["FUMA_SCENE_EXTERNAL_CLICK"] == "1"
        if внешнееНажатие {
            guard видимоеОкно else {
                throw ПолотноСценыSDL.ОтказSDL(сообщение: "Для внешнего нажатия требуется --окно")
            }
        } else {
            try отправитьНажатие(окно, x: 8, y: 8)
            try отправитьНажатие(окно, x: 200, y: 600, button: 3)
            try отправитьНажатие(окно, x: 200, y: 600)
        }
        var принято = 0
        var событие = SDL_Event()
        if внешнееНажатие {
            let начало = SDL_GetTicks()
            while принято == 0 && SDL_GetTicks() - начало < 15_000 {
                if SDL_WaitEventTimeout(&событие, 100), try полотно.принять(событие) { принято += 1 }
            }
            guard принято == 1 else {
                throw ПолотноСценыSDL.ОтказSDL(сообщение: "Оконная система не передала нажатие кнопки сцены")
            }
        } else {
            while SDL_PollEvent(&событие) {
                if try полотно.принять(событие) { принято += 1 }
            }
        }
        try полотно.нарисовать(текст: "FUMA", подпись: "Signal", изображение: изображение)
        try сохранитьКадр("после.rgba")
        let после = try пиксель(x: 200, y: 600)
        let фон = try пиксель(x: 8, y: 750)
        try полотно.предъявить()
        precondition(принято == 1 && полотно.редакция == 1)
        precondition(до == [16, 48, 96, 255] && после == [16, 144, 64, 255] && фон == [0, 0, 255, 255])
        let драйвер = SDL_GetCurrentVideoDriver().map { String(cString: $0) } ?? "неизвестно"
        print("SDL (\(драйвер)): одно событие, редакция 0 → 1, кнопка изменила цвет, фон совпал.")
    }
}
