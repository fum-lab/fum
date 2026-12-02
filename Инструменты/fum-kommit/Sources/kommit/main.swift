import Darwin
import Foundation
import chteniyemodelikhoda

private let glavnayaVetka = "refs/heads/fum-lab/fum/master"

enum Oshibka: Error {
    case argumentyi, git, sostoyaniye
}

struct Repozitorij {
    let korenj: String

    func git(_ argumentyi: String..., avtorstvo: [String: String] = [:]) throws -> Data {
        let process = Process()
        let vyvod = Pipe()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/git")
        process.arguments = ["-C", korenj, "-c", "core.hooksPath=/dev/null"] + argumentyi
        let sreda = [
            "PATH": "/usr/bin:/bin", "LC_ALL": "C", "GIT_TERMINAL_PROMPT": "0",
            "GIT_OPTIONAL_LOCKS": "0", "GIT_NO_LAZY_FETCH": "1", "GIT_NO_REPLACE_OBJECTS": "1",
            "GIT_CONFIG_NOSYSTEM": "1", "GIT_CONFIG_GLOBAL": "/dev/null", "GIT_ATTR_NOSYSTEM": "1",
        ]
        process.environment = sreda.merging(avtorstvo) { _, novoye in novoye }
        process.standardInput = FileHandle.nullDevice
        process.standardOutput = vyvod
        process.standardError = FileHandle.nullDevice
        try process.run()
        let bajtyi = vyvod.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()
        guard process.terminationStatus == 0 else { throw Oshibka.git }
        return bajtyi
    }

    func stroka(_ dannyye: Data) throws -> String {
        guard let stroka = String(data: dannyye, encoding: .utf8), stroka.last == "\n"
        else { throw Oshibka.git }
        return String(stroka.dropLast())
    }

    func snimok(puti: [String]) throws -> Snimok {
        guard try stroka(git("rev-parse", "--show-toplevel")) == korenj else {
            throw Oshibka.sostoyaniye
        }
        let vetka = try stroka(git("symbolic-ref", "HEAD"))
        guard vetka == glavnayaVetka || vetka.hasPrefix("refs/heads/codex/")
        else { throw Oshibka.sostoyaniye }
        for marker in ["MERGE_HEAD", "CHERRY_PICK_HEAD", "REVERT_HEAD", "rebase-merge", "rebase-apply", "sequencer"] {
            let sutj = try stroka(git("rev-parse", "--path-format=absolute", "--git-path", marker))
            if FileManager.default.fileExists(atPath: sutj) { throw Oshibka.sostoyaniye }
        }
        let baza = try stroka(git("rev-parse", "--verify", "HEAD"))
        let derevo = try stroka(git("write-tree"))
        let izmeneniya = try git("diff-tree", "-r", "--no-renames", "--name-only", "-z", baza, derevo)
        let sostav = izmeneniya.split(separator: 0).map { Data($0) }
        guard !sostav.isEmpty, Set(sostav) == Set(puti.map { Data($0.utf8) }),
              sostav.count == puti.count else { throw Oshibka.sostoyaniye }
        _ = try git("diff-tree", "-r", "--check", baza, derevo)
        return Snimok(vetka: vetka, baza: baza, derevo: derevo)
    }

    func ustanovitjAvtorstvo(_ snimok: Snimok) throws -> [String: String] {
        let polya: [String]
        if snimok.vetka == glavnayaVetka {
            let dannyye = try stroka(git("show", "-s", "--format=%an%x00%ae%x00%cn%x00%ce", snimok.baza))
            let podtverzhdyonnyye = dannyye.components(separatedBy: "\0")
            guard podtverzhdyonnyye.count == 4,
                  podtverzhdyonnyye[0] == "FUM Codex" ||
                    (podtverzhdyonnyye[0].hasPrefix("FUM Codex [") && podtverzhdyonnyye[0].hasSuffix("]"))
            else { throw Oshibka.sostoyaniye }
            polya = ["FUM Codex", podtverzhdyonnyye[1], podtverzhdyonnyye[2], podtverzhdyonnyye[3]]
        } else {
            let imya = try stroka(git("config", "--local", "--get", "user.name"))
            let pochta = try stroka(git("config", "--local", "--get", "user.email"))
            polya = [imya, pochta, imya, pochta]
        }
        guard polya.allSatisfy({
            !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
                $0.rangeOfCharacter(from: .controlCharacters) == nil
        }) else { throw Oshibka.sostoyaniye }
        return Dictionary(uniqueKeysWithValues: zip(
            ["GIT_AUTHOR_NAME", "GIT_AUTHOR_EMAIL", "GIT_COMMITTER_NAME", "GIT_COMMITTER_EMAIL"], polya
        ))
    }
}

struct Snimok: Equatable {
    let vetka: String
    let baza: String
    let derevo: String
}

func vypolnitj() throws {
    let argumentyi = CommandLine.arguments
    guard argumentyi.count >= 4, argumentyi[2].hasPrefix("/") else { throw Oshibka.argumentyi }
    let repo = Repozitorij(korenj: argumentyi[2])
    if argumentyi[1] == "plan" {
        let plan = try repo.snimok(puti: Array(argumentyi.dropFirst(3)))
        print(plan.vetka)
        print(plan.baza)
        print(plan.derevo)
        return
    }

    let sModelju = argumentyi[1] == "kommit-s-modelju"
    let nachaloPutej = sModelju ? 10 : 7
    guard sModelju || argumentyi[1] == "kommit", argumentyi.count > nachaloPutej,
          !argumentyi[6].trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    else { throw Oshibka.argumentyi }
    let kontekst: (putj: String, zadacha: UUID, khod: UUID)?
    if sModelju {
        guard argumentyi[3] == glavnayaVetka, argumentyi[7].hasPrefix("/"),
              let zadacha = UUID(uuidString: argumentyi[8]), let khod = UUID(uuidString: argumentyi[9])
        else { throw Oshibka.argumentyi }
        kontekst = (argumentyi[7], zadacha, khod)
    } else {
        kontekst = nil
    }
    let puti = Array(argumentyi.dropFirst(nachaloPutej))
    let tekuschij = try repo.snimok(puti: puti)
    let ozhidayemyij = Snimok(vetka: argumentyi[3], baza: argumentyi[4], derevo: argumentyi[5])
    guard tekuschij == ozhidayemyij else { throw Oshibka.sostoyaniye }

    var avtorstvo = try repo.ustanovitjAvtorstvo(tekuschij)
    if let kontekst,
       let modelj = try? ModeljKhoda.prochitatj(putj: kontekst.putj, zadacha: kontekst.zadacha, khod: kontekst.khod) {
        avtorstvo["GIT_AUTHOR_NAME"] = "FUM Codex [\(modelj)]"
    }
    let kommit = try repo.stroka(repo.git(
        "-c", "commit.gpgsign=false", "commit-tree", tekuschij.derevo,
        "-p", tekuschij.baza, "-m", argumentyi[6], avtorstvo: avtorstvo
    ))
    guard try repo.snimok(puti: puti) == tekuschij else { throw Oshibka.sostoyaniye }
    _ = try repo.git("update-ref", "-m", "fum-kommit", tekuschij.vetka, kommit, tekuschij.baza)
    print(kommit)
}

do {
    try vypolnitj()
} catch {
    let podskazka = """
    Otkaz fum-kommit.
    plan <korenj> <puti...>
    kommit <korenj> <vetka> <baza> <derevo> <soobscheniye> <puti...>
    kommit-s-modelju <korenj> <vetka> <baza> <derevo> <soobscheniye> <JSONL> <UUID-zadachi> <UUID-khoda> <puti...>
    """
    FileHandle.standardError.write(Data(podskazka.utf8))
    exit(1)
}
