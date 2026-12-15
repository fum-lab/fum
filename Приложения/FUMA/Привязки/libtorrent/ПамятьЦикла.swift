import CGit2
import Darwin
import CryptoKit
import Foundation

// Репозиторий принадлежит диску цикла. Вызывается под его блокировкой.
enum ПамятьЦикла {
    enum Отказ: Error { case библиотека, история }
    static let ветка = "refs/heads/fumos"

    static func проверить(_ код: Int32) throws {
        guard код == 0 else { throw Отказ.библиотека }
    }

    private static func создать(_ данные: Data, по адресу: URL) throws {
        let черновик = адресу.deletingLastPathComponent().appendingPathComponent(".цикл-\(UUID().uuidString)")
        let fd = open(черновик.path, O_WRONLY | O_CREAT | O_EXCL | O_CLOEXEC | O_NOFOLLOW, 0o600)
        guard fd >= 0 else { throw Отказ.история }
        var опубликован = false
        defer { if !опубликован { unlink(черновик.path) } }
        let файл = FileHandle(fileDescriptor: fd, closeOnDealloc: true)
        try файл.write(contentsOf: данные)
        try файл.synchronize()
        try файл.close()
        guard renamex_np(черновик.path, адресу.path, UInt32(RENAME_EXCL)) == 0 else { throw Отказ.история }
        опубликован = true
    }

    static func сохранить(_ данные: Data, исполнитель: isolated ЦиклВыпуска, в путь: URL, после предыдущая: Data?, версии: [String], создатьДиск: URL? = nil) throws -> Bool {
        dispatchPrecondition(condition: .notOnQueue(.main))
        func хеш(_ байты: Data) -> String {
            SHA256.hash(data: байты).map { String(format: "%02x", $0) }.joined()
        }
        let новый = хеш(данные)
        guard версии.count == 3, let диск = версии.firstIndex(of: новый) else { throw Отказ.история }
        var снимокИстории: Data?
        var история = 0
        guard git_libgit2_init() > 0 else { throw Отказ.библиотека }
        defer { git_libgit2_shutdown() }
        var база, родитель, дерево, сборка: OpaquePointer?
        var автор: UnsafeMutablePointer<git_signature>?
        defer {
            git_signature_free(автор)
            git_treebuilder_free(сборка)
            git_tree_free(дерево)
            git_commit_free(родитель)
            git_repository_free(база)
        }
        let существует = FileManager.default.fileExists(atPath: путь.path)
        if существует {
            guard try путь.resourceValues(forKeys: [.isSymbolicLinkKey]).isSymbolicLink != true else { throw Отказ.история }
            try проверить(git_repository_open_bare(&база, путь.path))
        }
        var вершина = git_oid()
        let чтение = существует ? git_reference_name_to_id(&вершина, база, ветка) : GIT_ENOTFOUND.rawValue
        if чтение == 0 {
            try проверить(git_commit_lookup(&родитель, база, &вершина))
            try проверить(git_commit_tree(&дерево, родитель))
            guard git_tree_entrycount(дерево) == 1,
                  let запись = git_tree_entry_byname(дерево, "cycle.raw") else { throw Отказ.история }
            var блок: OpaquePointer?
            try проверить(git_blob_lookup(&блок, база, git_tree_entry_id(запись)))
            defer { git_blob_free(блок) }
            guard git_blob_rawsize(блок) == данные.count, let байты = git_blob_rawcontent(блок) else { throw Отказ.история }
            let было = Data(bytes: байты, count: данные.count)
            guard let позиция = версии.firstIndex(of: хеш(было)) else { throw Отказ.история }
            снимокИстории = было
            история = позиция + 1
            if let предыдущая, было != предыдущая && было != данные { throw Отказ.история }
        } else if существует {
            guard чтение == GIT_ENOTFOUND.rawValue, предыдущая == nil else { throw Отказ.история }
            var ссылки = git_strarray()
            try проверить(git_reference_list(&ссылки, база))
            defer { git_strarray_dispose(&ссылки) }
            var голова: OpaquePointer?
            try проверить(git_reference_lookup(&голова, база, "HEAD"))
            defer { git_reference_free(голова) }
            guard ссылки.count == 0, let цель = git_reference_symbolic_target(голова),
                  String(cString: цель) == ветка else { throw Отказ.история }
        }
        let действие = согласованиеДиска[история * 4 + (создатьДиск == nil ? диск + 1 : 0)]
        switch действие {
        case 1: return false
        case 2:
            guard предыдущая == nil else { throw Отказ.история }
            if let создатьДиск {
                guard диск == 0 else { throw Отказ.история }
                try создать(данные, по: создатьДиск)
            }
            if !существует {
                try проверить(git_repository_init(&база, путь.path, 1))
                try проверить(git_repository_set_head(база, ветка))
            }
        case 3: break
        case 4:
            guard let создатьДиск, let снимокИстории, предыдущая == nil else { throw Отказ.история }
            try создать(снимокИстории, по: создатьДиск)
            return true
        default: throw Отказ.история
        }
        var объект = git_oid(), корень = git_oid(), коммит = git_oid()
        try данные.withUnsafeBytes { буфер in
            try проверить(git_blob_create_from_buffer(&объект, база, буфер.baseAddress, буфер.count))
        }
        try проверить(git_treebuilder_new(&сборка, база, nil))
        try проверить(git_treebuilder_insert(nil, сборка, "cycle.raw", &объект, GIT_FILEMODE_BLOB))
        try проверить(git_treebuilder_write(&корень, сборка))
        var снимок: OpaquePointer?
        try проверить(git_tree_lookup(&снимок, база, &корень))
        defer { git_tree_free(снимок) }
        try проверить(git_signature_now(&автор, "FUMOS", "fumos@localhost"))
        let число = родитель == nil ? 0 : 1
        try проверить(git_commit_create(&коммит, база, ветка, автор, автор, nil,
            "FUMOS SHA-256 " + новый, снимок, число, &родитель))
        try проверить(git_reference_name_to_id(&вершина, база, ветка))
        guard git_oid_equal(&вершина, &коммит) == 1 else { throw Отказ.история }
        return действие == 3 && предыдущая == nil
    }
}
