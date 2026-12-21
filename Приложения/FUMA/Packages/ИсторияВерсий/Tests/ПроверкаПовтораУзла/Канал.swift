import Darwin
import Foundation
import КонтейнерНаблюдений
import FUMStructuringOperatorMemory
import ИсторияВерсий

func продолжениеКанала(_ каталог: URL, _ аргументы: [String]) throws {
    let папка = URL(fileURLWithPath: аргументы[3])
    let пакеты = URL(fileURLWithPath: аргументы[4])
    guard let субъект = UUID(uuidString: аргументы[5]), let ссылка = Data(base64Encoded: аргументы[6]) else {
        throw CocoaError(.fileReadCorruptFile)
    }
    let версия = try JSONDecoder().decode(СсылкаНаВерсиюFUMA.self, from: ссылка)
    func данные(_ имя: String) throws -> Data { try Data(contentsOf: пакеты.appendingPathComponent(имя)) }
    func программа(_ имя: String) throws -> ОпределениеОператора { try .разобрать(данные(имя)) }
    let ввод = try ВводРедактораFUMA(
        ввод: ВводТекстаFUMA(назначение: программа("раскладка-клавиатуры/определение.json"),
            переход: программа("текстовый-буфер/переход.json")),
        маршрут: программа("текстовый-буфер/маршрут-клавиши.json"),
        поиск: программа("текстовый-буфер/поиск-leap.json"),
        команды: ТаблицаКлавишFUMA(данные("раскладка-клавиатуры/команды-leap.json")))
    let исходный = ПамятьРедактораFUMA(текст: .init(номер: 0, текст: "", начало: 0, конец: 0))
    let история = try ХранилищеВерсийFUMA(программа: программа("история-версий/переход.json"),
        основание: СнимокТекстовогоРедактораFUMA(исходный), профиль: "текстовый-буфер.1", каталог: каталог)
    let редактор = РедакторСИсториейFUMA(ввод: ввод, история: история)
    if аргументы[2] == "--резерв-канала" {
        let после = аргументы[7] == "после-резерва"
        let обрыв = аргументы[7] == "обрыв-резерва"
        let операции = ФайловыеОперации(запись: { fd, буфер in
            if обрыв {
                guard let байты = буфер.baseAddress, Darwin.write(fd, байты, 1) == 1 else { exit(73) }
                Darwin.raise(SIGKILL)
                exit(70)
            }
            if !после { Darwin.raise(SIGKILL); exit(70) }
            return try ФайловыеОперации.системные.запись(fd, буфер)
        }, синхронизация: ФайловыеОперации.системные.синхронизация)
        let журнал = try редактор.открытьВнимание(субъект, операции: операции)
        try журнал.сохранитьГраницу(в: папка.appendingPathComponent("квитанции"))
        _ = try журнал.каналНаДиске(папка, создать: true, версии: версия, маска: 2,
            диапазон: 80..<82, граф: данные("внимание/отобрать.fuma"))
        if после { Darwin.raise(SIGKILL) }
        exit(70)
    }
    guard let чек = Data(base64Encoded: аргументы[7]) else { throw CocoaError(.fileReadCorruptFile) }
    let пара = try JSONDecoder().decode(ИсторияВниманияFUMA.КаналВвода.Пара.self, from: чек)
    let журнал = try редактор.открытьВнимание(субъект)
    let другая = папка.appendingPathComponent("конфликт-\(UUID())")
    try FileManager.default.createDirectory(at: другая, withIntermediateDirectories: false)
    defer { try? FileManager.default.removeItem(at: другая) }
    do {
        _ = try журнал.каналНаДиске(другая, создать: true, версии: версия, маска: 1,
            диапазон: 81..<83, граф: данные("внимание/отобрать.fuma"))
        exit(71)
    } catch ОтказИстории.неверныйВход {}
    guard try FileManager.default.contentsOfDirectory(atPath: другая.path).isEmpty else { exit(72) }
    let фаза = аргументы.count == 9 ? аргументы[8] : "обычно"
    let операции = ФайловыеОперации(запись: { fd, буфер in
        if фаза == "до" { Darwin.raise(SIGKILL); exit(70) }
        if фаза == "нет-места" { throw ОшибкаКонтейнера.система(ENOSPC) }
        return try ФайловыеОперации.системные.запись(fd, буфер)
    }, синхронизация: ФайловыеОперации.системные.синхронизация)
    let канал = try журнал.каналНаДиске(папка, создать: false, версии: версия, маска: 2,
        диапазон: 80..<82, граф: данные("внимание/отобрать.fuma"), ожидается: пара.канал, операции: операции)
    try канал.проверить(пара, редактор: редактор)
    guard канал.записи.count == 1, канал.записи.first?.результат == редактор.ссылкаНаВерсию,
          try редактор.перейти(.отменить) == .отменено, редактор.ссылкаНаВерсию == версия else {
        throw CocoaError(.fileReadCorruptFile)
    }
    _ = try редактор.принять(.init(номер: редактор.память.текст.номер + 1, клавиша: 6, фаза: .вниз, модификаторы: 0),
        раскладка: ТаблицаКлавишFUMA(данные("раскладка-клавиатуры/латиница.json")), наблюдение: канал)
    if фаза == "нет-места" {
        guard канал.состояние == .сбойЗаписи, канал.записи.count == 1, редактор.память.текст.текст == "ac"
        else { throw CocoaError(.fileWriteUnknown) }
        return
    }
    guard канал.записи.last?.адрес == 81 else { throw CocoaError(.fileWriteUnknown) }
    if фаза == "после" { Darwin.raise(SIGKILL); exit(70) }
}
