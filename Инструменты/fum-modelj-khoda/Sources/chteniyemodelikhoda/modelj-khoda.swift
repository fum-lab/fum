import Darwin
import Foundation

package enum ModeljKhoda {
    static let predelZagolovka = 64 * 1024
    static let predelKhvosta = 1024 * 1024

    package struct Atributy {
        package let modelj: String
        package let usiliye: String?
        package let imyaAvtora: String

        fileprivate init?(modelj: String, usiliye: String?, режимы: [String] = []) {
            guard let имя = try? ИмяАвтора.сформировать(modelj, usiliye, режимы) else { return nil }
            self.modelj = modelj
            self.usiliye = usiliye
            self.imyaAvtora = имя
        }
    }

    private struct Поля {
        let modelj: String
        var usiliye: String?
        var режимы: [String]
    }

    private struct Zapisj: Decodable {
        let tip: String
        enum CodingKeys: String, CodingKey { case tip = "type" }
    }

    private struct Metadannyye: Decodable {
        struct Soderzhaniye: Decodable { let id: UUID }
        let soderzhaniye: Soderzhaniye
        enum CodingKeys: String, CodingKey { case soderzhaniye = "payload" }
    }

    private struct Kontekst: Decodable {
        struct Soderzhaniye: Decodable {
            let idKhoda: UUID?
            let modelj: String?
            let usiliye: String?
            let режимы: [String]

            enum CodingKeys: String, CodingKey {
                case idKhoda = "turn_id"
                case modelj = "model"
                case usiliye = "effort"
                case режим = "service_tier"
                case serviceTier
            }

            init(from dekoder: any Decoder) throws {
                let polya = try dekoder.container(keyedBy: CodingKeys.self)
                idKhoda = try polya.decodeIfPresent(UUID.self, forKey: .idKhoda)
                modelj = try? polya.decodeIfPresent(String.self, forKey: .modelj)
                usiliye = try? polya.decodeIfPresent(String.self, forKey: .usiliye)
                режимы = [CodingKeys.режим, .serviceTier].filter { polya.contains($0) }.map {
                    (try? polya.decode(String.self, forKey: $0)) ?? ""
                }
            }
        }
        let soderzhaniye: Soderzhaniye
        enum CodingKeys: String, CodingKey { case soderzhaniye = "payload" }
    }

    package static func prochitatj(putj: String, zadacha: UUID, khod: UUID,
                                  сейчас: Date? = Date(),
                                  diagnostika: (String) -> Void = { _ in }) throws -> Atributy? {
        guard putj.hasPrefix("/"), !putj.utf8.contains(0) else { return nil }
        let deskriptor = open(putj, O_RDONLY | O_CLOEXEC | O_NOFOLLOW | O_NONBLOCK)
        guard deskriptor >= 0 else { diagnostika("file-unavailable"); return nil }
        let fajl = FileHandle(fileDescriptor: deskriptor, closeOnDealloc: true)
        defer { try? fajl.close() }

        var nachaljnoye = stat()
        guard fstat(deskriptor, &nachaljnoye) == 0, nachaljnoye.st_mode & S_IFMT == S_IFREG,
              nachaljnoye.st_uid == getuid(), nachaljnoye.st_size > 0 else {
            diagnostika("file-invalid")
            return nil
        }

        let метка = nachaljnoye.st_mtimespec
        let изменение = Double(метка.tv_sec) + Double(метка.tv_nsec) / 1_000_000_000
        if let сейчас {
            let возраст = сейчас.timeIntervalSince1970 - изменение
            guard (0...300).contains(возраст) else {
                diagnostika(возраст < 0 ? "file-in-future" : "file-stale")
                return nil
            }
        }
        let u = khod.uuid
        if u.6 >> 4 == 7, u.8 >> 6 == 2 {
            let мс = [u.0, u.1, u.2, u.3, u.4, u.5].reduce(UInt64(0)) { ($0 << 8) | UInt64($1) }
            guard изменение >= Double(мс) / 1000 else {
                diagnostika("file-predates-turn")
                return nil
            }
        }
        let dekoder = JSONDecoder()
        let razmer = UInt64(nachaljnoye.st_size)
        let razmerZagolovka = min(Int(clamping: razmer), predelZagolovka)
        guard let zagolovok = try fajl.read(upToCount: razmerZagolovka),
              let perevodStroki = zagolovok.firstIndex(of: 10) else {
            diagnostika("header-incomplete")
            return nil
        }
        let pervayaStroka = Data(zagolovok[..<perevodStroki])
        guard try dekoder.decode(Zapisj.self, from: pervayaStroka).tip == "session_meta",
              try dekoder.decode(Metadannyye.self, from: pervayaStroka).soderzhaniye.id == zadacha else {
            diagnostika("thread-mismatch")
            return nil
        }

        func прочитатьХвост(от nachalo: UInt64, до конец: UInt64) throws -> (сформирован: Bool, атрибуты: Поля?) {
            let dlina = Int(конец - nachalo)
            try fajl.seek(toOffset: nachalo)
            guard let khvost = try fajl.read(upToCount: dlina), khvost.count == dlina,
                  khvost.last == 10 else { diagnostika("tail-incomplete"); return (false, nil) }

            let stroki = khvost.split(separator: 10, omittingEmptySubsequences: false)
            var atributy: Поля?
            for stroka in stroki.dropLast() {
                if stroka.isEmpty { continue }
                let bajtyi = Data(stroka)
                let zapisj = try dekoder.decode(Zapisj.self, from: bajtyi)
                if zapisj.tip == "session_meta" && (nachalo != 0 || stroka.startIndex != khvost.startIndex) {
                    return (false, nil)
                }
                guard zapisj.tip == "turn_context" else { continue }
                let kontekst = try dekoder.decode(Kontekst.self, from: bajtyi).soderzhaniye
                guard kontekst.idKhoda == khod else { continue }
                guard let modelj = kontekst.modelj, dopustimyjIdentifikator(modelj) else { return (false, nil) }
                let usiliye = kontekst.usiliye.flatMap { dopustimyjIdentifikator($0) ? $0 : nil }
                if let predyduschie = atributy {
                    guard predyduschie.modelj == modelj else { return (false, nil) }
                    if predyduschie.usiliye != usiliye { atributy?.usiliye = nil }
                    atributy?.режимы.append(contentsOf: kontekst.режимы)
                } else {
                    atributy = Поля(modelj: modelj, usiliye: usiliye, режимы: kontekst.режимы)
                }
            }
            return (true, atributy)
        }

        // Ищем границы полных строк с конца. Длинная запись остаётся
        // в файле до обнаружения её начала и читается целиком один раз.
        var конец = razmer
        var курсор = конец
        var atributy: Поля?
        while курсор > 0 {
            let первый = курсор == razmer
            let окно = razmer - курсор == UInt64(predelKhvosta) ? 3 * predelKhvosta : predelKhvosta
            let длина = min(Int(clamping: курсор), окно)
            курсор -= UInt64(длина)
            try fajl.seek(toOffset: курсор)
            guard let блок = try fajl.read(upToCount: длина), блок.count == длина,
                  !первый || блок.last == 10 else {
                diagnostika("tail-incomplete")
                return nil
            }
            let начало: UInt64
            if курсор == 0 {
                начало = 0
            } else if let граница = блок.firstIndex(of: 10) {
                начало = курсор + UInt64(граница + 1)
            } else {
                continue
            }
            if начало == конец { continue }
            let ответ = try прочитатьХвост(от: начало, до: конец)
            guard ответ.сформирован else { return nil }
            if let найдено = ответ.атрибуты {
                atributy = найдено
                break
            }
            конец = начало
        }

        guard var поля = atributy else { diagnostika("turn-context-unavailable-in-tail"); return nil }
        if сейчас != nil {
            поля.режимы += РежимХода.изЖурнала(путь: putj, задача: zadacha, ход: khod, модель: поля.modelj)
        }
        var konechnoye = stat()
        guard fstat(deskriptor, &konechnoye) == 0, nachaljnoye.st_size == konechnoye.st_size,
              nachaljnoye.st_mtimespec.tv_sec == konechnoye.st_mtimespec.tv_sec,
              nachaljnoye.st_mtimespec.tv_nsec == konechnoye.st_mtimespec.tv_nsec,
              nachaljnoye.st_ctimespec.tv_sec == konechnoye.st_ctimespec.tv_sec,
              nachaljnoye.st_ctimespec.tv_nsec == konechnoye.st_ctimespec.tv_nsec else {
            diagnostika("file-changed")
            return nil
        }
        let результат = Atributy(modelj: поля.modelj, usiliye: поля.usiliye, режимы: поля.режимы)
        if результат == nil { diagnostika("author-format-unavailable") }
        return результат
    }

    package static func изМетаданных(модель: String, усилие: String) -> Atributy? {
        guard dopustimyjIdentifikator(модель), dopustimyjIdentifikator(усилие) else { return nil }
        return Atributy(modelj: модель, usiliye: усилие)
    }

    private static func dopustimyjIdentifikator(_ znacheniye: String) -> Bool {
        let bajtyi = znacheniye.utf8
        return znacheniye.lowercased() != "unknown" && (1...128).contains(bajtyi.count) && bajtyi.allSatisfy {
            (48...57).contains($0) || (65...90).contains($0) || (97...122).contains($0)
                || $0 == 45 || $0 == 46 || $0 == 95
        }
    }
}
