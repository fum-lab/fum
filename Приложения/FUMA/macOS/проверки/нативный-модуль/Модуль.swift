import FUMStructuringOperatorMemory

#if НЕСОВМЕСТИМЫЙ
@_cdecl("fuma_module_evaluate_v2")
#else
@_cdecl("fuma_module_evaluate_v1")
#endif
public func вычислить(
    _ вход: UnsafePointer<UInt8>?, _ длина: UInt32,
    _ выход: UnsafeMutablePointer<UInt8>?, _ ёмкость: UInt32
) -> UInt64 {
    let отказВызова = UInt64(2) << 32
    guard let вход, let выход, (1...262_144).contains(длина), ёмкость == 1_048_576 else {
        return отказВызова
    }

    #if НЕВЕРНАЯ_ДЛИНА
    return UInt64(ёмкость) + 1
    #else
    let байты = UnsafeBufferPointer(start: вход, count: Int(длина))
    let текст = String(decoding: байты, as: UTF8.self)
    guard текст.utf8.elementsEqual(байты) else { return отказВызова }

    func записать(_ ответ: String, статус: UInt64) -> UInt64 {
        let байтыОтвета = ответ.utf8
        guard !байтыОтвета.isEmpty, байтыОтвета.count <= ёмкость else { return отказВызова }
        for (индекс, байт) in байтыОтвета.enumerated() {
            выход[индекс] = байт
        }
        return статус << 32 | UInt64(байтыОтвета.count)
    }

    do {
        return записать(try выполнитьГраф(текст), статус: 0)
    } catch let ошибка as ОшибкаИсполнения {
        return записать(ошибка.код, статус: 1)
    } catch {
        return отказВызова
    }
    #endif
}
