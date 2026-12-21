import Foundation
import ПланировщикПроцессов

extension Repozitorij {
    func фоновыйСеанс(_ ref: String, основа: String, назначение: НазначениеGit) throws -> UUID {
        let имя = String(ref.split(separator: "/").last ?? "")
        guard назначение.репозиторий == "fum-lab/fum",
              ref == "refs/heads/fum-lab/fum/" + имя,
              имя.wholeMatch(of: /[a-z0-9][a-z0-9-]{0,99}/) != nil
        else { throw Oshibka.sostoyaniye }
        let версия = try stroka(git("rev-parse", "--verify", "refs/heads/fum-lab/fum/master"))
        func файл(_ путь: String) throws -> Data {
            try git("cat-file", "blob", версия + ":корень/фон-" + имя + "/" + путь)
        }
        guard try stroka(файл("основа.txt")) == основа else { throw Oshibka.sostoyaniye }
        let начало = try JSONDecoder().decode(Планировщик.self, from: файл("начало.json"))
        let план = try ИсторияДиспетчера(начало: начало, переходы: файл("переходы.jsonl")).снимок
        guard план.процессорныйСлот == имя, план.процессы.count == 1,
              let процесс = план.процессы.first, процесс.блок.номерПроцесса == имя,
              процесс.начатаяКоманда != nil,
              let сеанс = план.последовательныйСеанс, сеанс.ветка == ref
        else { throw Oshibka.sostoyaniye }
        return сеанс.чат
    }
}
