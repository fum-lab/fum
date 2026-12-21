import Foundation
#if canImport(CGit2)
internal import CGit2
#endif

struct СбойСборки {
    private let корень: String
    private let ссылка: String
    private let oid: String

    init(_ repo: Repozitorij, _ ветка: String, _ oid: String) {
        корень = repo.korenj
        ссылка = "refs/fum/build-failed/" + oid + "/" + ветка
        self.oid = oid
    }

    func есть() throws -> Bool { try выполнить(запись: false) }
    func записать() throws { _ = try выполнить(запись: true) }

    private func выполнить(запись: Bool) throws -> Bool {
        #if canImport(CGit2)
        let отказ = ОшибкаОбновленияРедактора("Не удалось проверить отметку libgit2 для \(oid).")
        guard git_libgit2_init() > 0 else { throw отказ }
        defer { git_libgit2_shutdown() }
        var repo: OpaquePointer?
        guard git_repository_open(&repo, корень) == 0 else { throw отказ }
        defer { git_repository_free(repo) }
        var цель = git_oid()
        guard oid.utf8.count == 40, git_oid_fromstr(&цель, oid) == 0 else { throw отказ }
        if запись {
            var ref: OpaquePointer?
            guard git_reference_create(&ref, repo, ссылка, &цель, 0, "FUMA build failed") == 0 else { throw отказ }
            git_reference_free(ref)
        }
        var результат = git_oid()
        let код = git_reference_name_to_id(&результат, repo, ссылка)
        if !запись && код == GIT_ENOTFOUND.rawValue { return false }
        guard код == 0, git_oid_equal(&результат, &цель) == 1 else { throw отказ }
        return true
        #else
        throw ОшибкаОбновленияРедактора("Для отметок FUMA пересоберите fum-kommit с SDK libgit2.")
        #endif
    }
}
