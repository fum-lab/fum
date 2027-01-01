import Foundation
import FUMStructuringOperatorMemory

// Привязка LLVM, Apple Virtualization и файловых каналов читателя.
// Разметку образа задаёт связать-страницы-вызовов, приём следа — графы внимания.
enum ПакетСледов {
    static func страница(_ диск: Data, номер: Int, всего: Int) throws -> Data {
        guard диск.count % 4096 == 0, диск.count / 4096 == всего, номер >= 0, номер < всего
        else { throw Отказ("Нарушена граница страницы гостя") }
        let от = диск.startIndex + номер * 4096
        return диск.subdata(in: от..<(от + 4096))
    }

    static func сверить(_ план: Data, выпуск: Data, корень: URL, поОдному: Bool,
                        читать: (String) throws -> Data) throws {
        let фс = FileManager.default
        let каталог = фс.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try фс.createDirectory(at: каталог, withIntermediateDirectories: false, attributes: [.posixPermissions: 0o700])
        defer { try? фс.removeItem(at: каталог) }
        func файл(_ имя: String) -> URL { каталог.appendingPathComponent(имя) }
        let сборка = try ОпределениеОператора.разобрать(читать("типизация/развернуть-правило"))
        func правило(_ имя: String, _ пакет: String = "внимание") throws -> Data {
            try ОпределениеОператора.развернутьПравило(имя, читать(пакет + "/" + имя), сборка)
        }
        let связка = try ОпределениеОператора.разобрать(правило("связать-страницы-вызовов", "сверка-результата-теста"))
        let наблюдатель = try правило("граница-вызовов")
        let поток = try ПотокВызовов(.места, наблюдатель: наблюдатель)
        let приёмка = try ОпределениеОператора.разобрать(правило("сверить-квитанцию-мест"))
        let версияСверки = sha256Digest(try правило("сверить-места"))
        for имя in ["продолжить-вызовы", "граница-чтения-вызовов", "сверить-места"] {
            try правило(имя).write(to: файл(имя))
        }
        let среда = ProcessInfo.processInfo.environment
        let llvm = среда["FUMA_LLVM"] ?? "/opt/homebrew/opt/llvm/bin"
        let sdk = среда["ANDROID_HOME"] ?? фс.homeDirectoryForCurrentUser.path + "/Library/Android/sdk"
        let lld = среда["FUMA_LLD"] ?? (фс.isExecutableFile(atPath: llvm + "/ld.lld")
            ? llvm + "/ld.lld" : sdk + "/build-tools/36.0.0/lld")
        let vz = среда["FUMA_VZ"] ?? корень.path + "/.fum-sdk/голая-машина-arm64/vz"
        let проба = среда["FUMA_MESH_PROBE"] ?? корень.path + "/Прототипы/память-структурирующих-операторов/.build/release/FUMStructuringOperatorMemoryProbe"
        let arm = корень.appendingPathComponent("Приложения/FUMA/Симуляторы/ARM64").path
        guard let конструктор = Bundle.main.executableURL,
              let список = try ОпределениеОператора.фрагментыJSON(план)["cases"]
        else { throw Отказ("Нет конструктора или примеров для гостя") }
        let ряд = try ОпределениеОператора.фрагментыJSON(список.utf8)
        guard !ряд.isEmpty else { throw Отказ("Пустой пакет гостя") }
        try выпуск.write(to: файл("program"))
        let предел = поОдному ? 1 : 15 // 16-битный размер передачи VirtIO со статусом.
        for начало in stride(from: 0, to: ряд.count, by: предел) {
            let число = min(предел, ряд.count - начало)
            let размеры = try JSONEncoder().encode(Array(repeating: 4096, count: число))
            let ответ = try AutomationExecutor.выполнить(связка, вход: .текст(String(decoding: размеры, as: UTF8.self)))
            guard case .текст(let текст) = ответ.результат,
                  let код = try? JSONDecoder().decode(String.self, from: Data(текст.utf8)), !код.isEmpty
            else { throw Отказ("Нет связки страниц вызовов") }
            var диск = Data()
            var запуски = [String]()
            var ключи = [String]()
            var количества = [Int]()
            var объекты = [String]()
            for i in 0..<число {
                guard let пример = ряд[String(начало + i)],
                      let вход = try ОпределениеОператора.фрагментыJSON(пример.utf8)["вход"]
                else { throw Отказ("Нет входа гостя") }
                try Data("[\(пример)]".utf8).write(to: файл("case\(i)"))
                let история = файл("trace\(i)"), передачи = файл("ref\(i)")
                try Data().write(to: история)
                try Data().write(to: передачи)
                let канал = try FileHandle(forWritingTo: история)
                let эталон = try FileHandle(forWritingTo: передачи)
                defer { try? канал.close(); try? эталон.close() }
                let наблюдение = try поток.выполнить(выпуск, вход: .текст(вход), канал: канал, передачи: эталон,
                    назначение: .свёртка) { try КонечныйВвод.определение(путьПравилаОперандов($0)) }
                guard let вызовы = наблюдение.применения, наблюдение.пропущеноЗаписей == 0,
                      наблюдение.пропущеноПрименений == 0 else { throw Отказ("Неполная история хоста") }
                количества.append(вызовы.count)
                let шапка = try Data(contentsOf: история).prefix { $0 != 10 }
                guard let запуск = try ОпределениеОператора.фрагментыJSON(шапка)["запуск"]
                else { throw Отказ("Нет идентификатора истории") }
                let ключ = [try JSONDecoder().decode(String.self, from: Data(запуск.utf8)),
                            sha256Digest(выпуск), sha256Digest(наблюдатель),
                            sha256Digest(try Data(contentsOf: передачи)), "fum.вызовы.5"]
                let адрес = String(decoding: try JSONEncoder().encode(ключ), as: UTF8.self)
                ключи.append(адрес)
                try Data("[\(адрес),[true,0,0,[],false,false]]".utf8).write(to: файл("start\(i)"))
                let uuid = UUID().uuidString
                запуски.append(uuid)
                диск.append(contentsOf: ("FMS1" + uuid).utf8)
                диск.append(Data(count: 4096 - 40))
                let c = try выполнить("env", ["FUMA_CONSTRUCTOR=" + конструктор.path, "node",
                    arm + "/выпустить-граф-json-a64.mjs", файл("program").path, файл("case\(i)").path, "--поток-мест"])
                try c.write(to: файл("graph.c"))
                _ = try выполнить("bash", ["-ec", #"""
                    here=$1; kernel_dir=$1; llvm=$2
                    source "$here/граф-vz.sh.inc"
                    profile=("-Dfuma_check_graph_write=site_$3")
                    compile_graph
                    """#, "compile", arm, llvm, String(i)], каталог: каталог)
                let объект = "site_\(i).o"
                try фс.moveItem(at: файл("graph.o"), to: файл(объект))
                объекты.append(объект)
            }
            try Data(код.utf8).write(to: файл("graph.c"))
            try диск.write(to: файл("disk"))
            let компоновщик = [lld] + (URL(fileURLWithPath: lld).lastPathComponent == "lld" ? ["-flavor","gnu"] : [])
            _ = try выполнить("bash", ["-ec", #"""
                here=$1; kernel_dir=$1; llvm=$2
                source "$here/граф-vz.sh.inc"
                link=("${@:4}"); suite_objects=(site_*.o)
                compile_graph
                build places -DFUMA_VZ_STREAM -DFUMA_VZ_WRITE -DFUMA_VZ_STREAM_PAGES="$3"
                """#, "link", arm, llvm, String(число)] + компоновщик, каталог: каталог)
            let итог = try выполнить("timeout", ["-s", "KILL", "12", vz, "--проверить-arm64",
                файл("places.Image").path, файл("disk").path, "--запись"])
            guard итог == Data("FUMA:VZ:PSCI:OFF\n".utf8) else { throw Отказ("Нет завершения гостя") }
            let страницы = try Data(contentsOf: файл("disk"))
            for i in 0..<число {
                let блок = try страница(страницы, номер: i, всего: число)
                try блок.write(to: файл("page"))
                let история = try Data(contentsOf: файл("trace\(i)"))
                let квитанция = try выполнить("env", [проба, "восстановить-вызовы", файл("продолжить-вызовы").path,
                    файл("граница-чтения-вызовов").path, файл("start\(i)").path, файл("ref\(i)").path,
                    "--строки-эталона", "--поток-мест", файл("сверить-места").path, файл("page").path,
                    запуски[i], файл("case\(i)").path], история)
                let гость = [запуски[i], sha256Digest(try Data(contentsOf: файл("case\(i)"))),
                             sha256Digest(блок), версияСверки]
                let заказ = String(decoding: try JSONEncoder().encode(гость), as: UTF8.self)
                let данные = "[\(заказ),\(ключи[i]),\(история.count),\(количества[i]),\(String(decoding: квитанция, as: UTF8.self))]"
                let решение = try AutomationExecutor.выполнить(приёмка, вход: .текст(данные))
                guard case .текст("true") = решение.результат else {
                    throw Отказ("Не подтверждена квитанция гостя для примера \(начало + i + 1)")
                }
            }
            for объект in объекты { try фс.removeItem(at: файл(объект)) }
        }
    }
}
