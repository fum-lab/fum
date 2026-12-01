import Foundation
import XCTest
#if canImport(Metal)
import Metal
#endif

import FUMStructuringOperatorMemory

final class ПроверкиМеталлаFUMA: XCTestCase {
  private func кореньФикстур() throws -> URL {
    let указатель = try XCTUnwrap(getenv("ФУМА_КОРЕНЬ_ФИКСТУР_ГРАФА"), "Передайте корень открытых фикстур графа")
    let путь = String(cString: указатель)
    return try XCTUnwrap(
      путь.hasPrefix("/") ? URL(fileURLWithPath: путь, isDirectory: true) : nil,
      "Нужен абсолютный путь к корню фикстур графа")
  }

#if canImport(Metal)
  func test_ЦветFUMAСовпадаетСBGRAКадрамиMetal() throws {
    guard let устройство = MTLCreateSystemDefaultDevice() else {
      throw XCTSkip("Нужен доступный GPU Metal")
    }
    let очередь = try XCTUnwrap(устройство.makeCommandQueue())
    let корень = try кореньФикстур()
    let пакеты = корень.appendingPathComponent("fuma/packages")
    let компиляторЦвета = try ОпределениеОператора.разобрать(
      Data(contentsOf: пакеты.appendingPathComponent("metal-cvet/определение.json")))
    let планировщикКадра = try ОпределениеОператора.разобрать(
      Data(contentsOf: пакеты.appendingPathComponent("okno-metal/определение.json")))

    enum ОшибкаПроверки: Error {
      case результатНеТекст
    }
    func вычислить(_ оператор: ОпределениеОператора, _ вход: String) throws -> [String: Any] {
      let наблюдение = try AutomationExecutor.выполнить(оператор, вход: .текст(вход))
      guard case .текст(let json) = наблюдение.результат else {
        throw ОшибкаПроверки.результатНеТекст
      }
      return try XCTUnwrap(JSONSerialization.jsonObject(with: Data(json.utf8)) as? [String: Any])
    }

    let кадры: [(ширина: Int, высота: Int, цвет: [UInt8])] = [
      (63, 3, [17, 90, 203, 129]),
      (65, 2, [224, 11, 78, 57]),
      (640, 480, [254, 1, 2, 255]),
      (800, 600, [254, 1, 2, 255]),
      (400, 300, [254, 1, 2, 255]),
    ]
    for (номер, кадр) in кадры.enumerated() {
      let редакция = номер + 1
      let бюджет = кадр.ширина * кадр.высота * 4
      func решение(предел: Int) throws -> [String: Any] {
        let запрос = """
          {"ожидаемое":{"окно":"окно Metal","поколение":1,"редакция":\(редакция)},
          "сигнал":{"окно":"окно Metal","поколение":1,"редакция":\(редакция),
          "ширинаПикселей":\(кадр.ширина),"высотаПикселей":\(кадр.высота)},
          "числоПоверхностей":1,"пределБайтов":\(предел)}
          """
        let план = try вычислить(планировщикКадра, запрос)
        XCTAssertEqual(план["привязкаПринята"] as? Bool, true)
        return try XCTUnwrap(план["решение"] as? [String: Any])
      }
      let отклонённый = try решение(предел: бюджет - 1)
      guard отклонённый["статус"] as? String == "отказать-по-памяти",
            отклонённый["байтовКВыделению"] as? Int == 0 else {
        XCTFail("FUMA должна отклонить кадр при нехватке одного байта")
        return
      }
      let допуск = try решение(предел: бюджет)
      let ширина = try XCTUnwrap(допуск["ширинаПикселей"] as? Int)
      let высота = try XCTUnwrap(допуск["высотаПикселей"] as? Int)
      guard допуск["статус"] as? String == "готово-к-выделению",
            ширина == кадр.ширина, высота == кадр.высота,
            допуск["байтНаПиксель"] as? Int == 4,
            допуск["байтовКВыделению"] as? Int == бюджет else {
        XCTFail("FUMA не подтвердила размеры и объём поверхности")
        return
      }
      let выравниваниеСтроки = 256
      let шагСтроки = (ширина * 4 + выравниваниеСтроки - 1) / выравниваниеСтроки * выравниваниеСтроки
      let байтовКадра = шагСтроки * высота
      let описаниеТекстуры = MTLTextureDescriptor.texture2DDescriptor(
        pixelFormat: .bgra8Unorm, width: ширина, height: высота, mipmapped: false)
      описаниеТекстуры.storageMode = .private
      описаниеТекстуры.usage = .renderTarget
      let текстура = try XCTUnwrap(устройство.makeTexture(descriptor: описаниеТекстуры))
      let копия = try XCTUnwrap(устройство.makeBuffer(length: байтовКадра, options: .storageModeShared))
      let цвет = кадр.цвет
      let вход = """
        {"схема":"fum.программа-кадра.1","версия":1,"узел":"сплошной-цвет",
        "цвет":{"красный":\(цвет[0]),"зелёный":\(цвет[1]),"синий":\(цвет[2]),"альфа":\(цвет[3])}}
        """
      let результат = try вычислить(компиляторЦвета, вход)
      let исходник = try XCTUnwrap(результат["исходник"] as? String)
      let имяВершинной = try XCTUnwrap(результат["вершиннаяФункция"] as? String)
      let имяФрагментной = try XCTUnwrap(результат["фрагментнаяФункция"] as? String)
      let числоВершин = try XCTUnwrap(результат["числоВершин"] as? Int)
      XCTAssertEqual(числоВершин, 3)
      let библиотека = try устройство.makeLibrary(source: исходник, options: nil)
      let описаниеКонвейера = MTLRenderPipelineDescriptor()
      описаниеКонвейера.vertexFunction = try XCTUnwrap(библиотека.makeFunction(name: имяВершинной))
      описаниеКонвейера.fragmentFunction = try XCTUnwrap(библиотека.makeFunction(name: имяФрагментной))
      описаниеКонвейера.colorAttachments[0].pixelFormat = текстура.pixelFormat
      let конвейер = try устройство.makeRenderPipelineState(descriptor: описаниеКонвейера)

      let проход = MTLRenderPassDescriptor()
      проход.colorAttachments[0].texture = текстура
      проход.colorAttachments[0].loadAction = .clear
      проход.colorAttachments[0].storeAction = .store
      проход.colorAttachments[0].clearColor = MTLClearColorMake(0, 0, 0, 0)
      let команды = try XCTUnwrap(очередь.makeCommandBuffer())
      let рисование = try XCTUnwrap(команды.makeRenderCommandEncoder(descriptor: проход))
      рисование.setRenderPipelineState(конвейер)
      рисование.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: числоВершин)
      рисование.endEncoding()

      let перенос = try XCTUnwrap(команды.makeBlitCommandEncoder())
      перенос.copy(
        from: текстура, sourceSlice: 0, sourceLevel: 0,
        sourceOrigin: MTLOrigin(x: 0, y: 0, z: 0),
        sourceSize: MTLSize(width: ширина, height: высота, depth: 1),
        to: копия, destinationOffset: 0,
        destinationBytesPerRow: шагСтроки, destinationBytesPerImage: байтовКадра)
      перенос.endEncoding()

      let завершение = DispatchSemaphore(value: 0)
      команды.addCompletedHandler { _ in завершение.signal() }
      команды.commit()
      guard завершение.wait(timeout: .now() + .seconds(5)) == .success else {
        XCTFail("Metal не завершил команды за пять секунд")
        return
      }
      guard команды.status == .completed else {
        XCTFail("Команды Metal завершились ошибкой: \(String(describing: команды.error))")
        return
      }

      let байты = UnsafeRawBufferPointer(start: копия.contents(), count: байтовКадра)
      let ожидаемыйBGRA = [цвет[2], цвет[1], цвет[0], цвет[3]]
      for строка in 0..<высота {
        for столбец in 0..<ширина {
          let начало = строка * шагСтроки + столбец * 4
          guard байты[начало..<(начало + 4)].elementsEqual(ожидаемыйBGRA) else {
            XCTFail("Неверный пиксель: \(столбец), \(строка) в \(ширина)×\(высота)")
            return
          }
        }
      }
    }
  }
#endif

}
