import Darwin
import Foundation
import CryptoKit

struct CustodyError: Error, CustomStringConvertible {
    let description: String
}

func reject(_ path: String, _ reason: String) throws -> Never {
    throw CustodyError(description: "\(path): \(reason)")
}

func verifyACL(_ path: String) throws {
    errno = 0
    guard let acl = acl_get_link_np(path, ACL_TYPE_EXTENDED) else {
        let code = errno
        if code == ENOENT { return }
        try reject(path, "ACL lookup failed (\(code))")
    }
    defer { acl_free(UnsafeMutableRawPointer(acl)) }
    var item: acl_entry_t?
    errno = 0
    let result = acl_get_entry(acl, ACL_FIRST_ENTRY.rawValue, &item)
    if result == 0 && item != nil { try reject(path, "extended ACL present") }
    guard result == -1, errno == EINVAL else { try reject(path, "ACL enumeration failed") }
}

func verifyCustody(_ pathname: String, executable: Bool) throws {
    guard pathname.hasPrefix("/"), pathname != "/" else {
        try reject(pathname, "absolute non-root path required")
    }
    let parts = pathname.dropFirst().split(separator: "/", omittingEmptySubsequences: false)
    guard parts.allSatisfy({ !$0.isEmpty && $0 != "." && $0 != ".." }) else {
        try reject(pathname, "noncanonical path")
    }
    var prefixes = ["/"]
    for part in parts {
        let parent = prefixes[prefixes.count - 1]
        prefixes.append(parent == "/" ? "/\(part)" : "\(parent)/\(part)")
    }
    for (index, path) in prefixes.enumerated() {
        var info = stat()
        guard lstat(path, &info) == 0 else { try reject(path, "lstat failed (\(errno))") }
        let kind = info.st_mode & mode_t(S_IFMT)
        let finalExecutable = executable && index == prefixes.count - 1
        guard kind == mode_t(finalExecutable ? S_IFREG : S_IFDIR) else {
            try reject(path, "unexpected file type")
        }
        guard info.st_uid == 0, info.st_mode & 0o022 == 0 else {
            try reject(path, "path is not root-owned and protected from group and other writes")
        }
        if finalExecutable {
            guard info.st_nlink == 1, info.st_mode & 0o111 != 0,
                  info.st_mode & 0o6000 == 0 else {
                try reject(path, "unexpected executable mode or link count")
            }
        }
        try verifyACL(path)
    }
}

func fileSeal(_ info: stat) -> [UInt64] {
    [
        UInt64(bitPattern: Int64(info.st_dev)), info.st_ino, UInt64(info.st_mode), UInt64(info.st_uid),
        UInt64(info.st_nlink), UInt64(bitPattern: info.st_size),
        UInt64(bitPattern: Int64(info.st_mtimespec.tv_sec)), UInt64(info.st_mtimespec.tv_nsec),
        UInt64(bitPattern: Int64(info.st_ctimespec.tv_sec)), UInt64(info.st_ctimespec.tv_nsec)
    ]
}

func verifyExecutable(_ path: String, expectedSHA: String) throws {
    guard expectedSHA.utf8.count == 64, expectedSHA.utf8.allSatisfy({
        (48...57).contains($0) || (97...102).contains($0)
    }) else { try reject(path, "invalid SHA-256") }
    try verifyCustody(path, executable: true)
    let fd = open(path, O_RDONLY | O_NOFOLLOW | O_NONBLOCK | O_CLOEXEC)
    guard fd >= 0 else { try reject(path, "open failed") }
    let stream = FileHandle(fileDescriptor: fd, closeOnDealloc: true)
    defer { try? stream.close() }
    var before = stat()
    guard fstat(fd, &before) == 0, before.st_size > 0,
          before.st_mode & mode_t(S_IFMT) == mode_t(S_IFREG) else {
        try reject(path, "invalid executable descriptor")
    }
    var left = before.st_size
    var digest = SHA256()
    while left > 0 {
        guard let data = try stream.read(upToCount: Int(min(65_536, left))), !data.isEmpty else {
            try reject(path, "truncated executable")
        }
        digest.update(data: data)
        left -= Int64(data.count)
    }
    guard try stream.read(upToCount: 1)?.isEmpty != false else {
        try reject(path, "executable grew")
    }
    var after = stat()
    var named = stat()
    guard fstat(fd, &after) == 0, lstat(path, &named) == 0,
          fileSeal(before) == fileSeal(after), fileSeal(after) == fileSeal(named),
          digest.finalize().map({ String(format: "%02x", $0) }).joined() == expectedSHA else {
        try reject(path, "publisher changed or digest differs")
    }
    try verifyCustody(path, executable: true)
}

func inheritedDirectory(_ value: String) throws -> stat {
    guard let fd = Int32(value), fd > 2, String(fd) == value else {
        try reject(value, "invalid descriptor")
    }
    var info = stat()
    let flags = fcntl(fd, F_GETFD)
    guard flags >= 0, flags & FD_CLOEXEC == 0, fstat(fd, &info) == 0,
          info.st_mode & mode_t(S_IFMT) == mode_t(S_IFDIR) else {
        try reject(value, "expected inherited directory descriptor")
    }
    return info
}

func replaceWithPublisher(_ path: String, arguments strings: [String],
                          inheritedFDs: [Int32]) throws -> Never {
    var attrs: posix_spawnattr_t?
    var actions: posix_spawn_file_actions_t?
    let attrStatus = posix_spawnattr_init(&attrs)
    guard attrStatus == 0 else { try reject(path, "spawn attributes (\(attrStatus))") }
    defer { posix_spawnattr_destroy(&attrs) }
    let actionStatus = posix_spawn_file_actions_init(&actions)
    guard actionStatus == 0 else { try reject(path, "spawn actions (\(actionStatus))") }
    defer { posix_spawn_file_actions_destroy(&actions) }

    let flags = Int16(POSIX_SPAWN_SETEXEC | POSIX_SPAWN_CLOEXEC_DEFAULT)
    guard posix_spawnattr_setflags(&attrs, flags) == 0 else {
        try reject(path, "cannot restrict descriptor inheritance")
    }
    for fd in inheritedFDs {
        let status = posix_spawn_file_actions_addinherit_np(&actions, fd)
        guard status == 0 else { try reject(path, "cannot inherit descriptor \(fd) (\(status))") }
    }

    var arguments: [UnsafeMutablePointer<CChar>?] = strings.map { strdup($0) }
    defer { for pointer in arguments { free(pointer) } }
    guard !arguments.contains(where: { $0 == nil }) else { try reject(path, "allocation failed") }
    arguments.append(nil)
    let environment: [UnsafeMutablePointer<CChar>?] = [nil]
    var pid: pid_t = 0
    let result = posix_spawn(&pid, path, &actions, &attrs, arguments, environment)
    try reject(path, "publisher replacement failed (\(result))")
}

func launch(_ arguments: [String]) throws {
    guard arguments.count >= 3,
          (arguments[0] == "--check" && arguments.count == 3)
          || (arguments[0] == "--publish" && arguments.count == 7) else {
        try reject("arguments", "expected exact publication command")
    }
    let publisher = arguments[1]
    guard URL(fileURLWithPath: publisher).lastPathComponent.utf8.elementsEqual("фум-публикация-папки-журнала".utf8)
    else { try reject(publisher, "unexpected publisher name") }
    if arguments[0] == "--check" {
        try verifyExecutable(publisher, expectedSHA: arguments[2])
        return
    }
    let parent = try inheritedDirectory(arguments[3])
    let stage = try inheritedDirectory(arguments[4])
    guard parent.st_dev != stage.st_dev || parent.st_ino != stage.st_ino,
          arguments.suffix(2).allSatisfy({ !$0.isEmpty && $0 != "." && $0 != ".." && !$0.contains("/") }) else {
        try reject(publisher, "ambiguous publication arguments")
    }
    try verifyExecutable(publisher, expectedSHA: arguments[2])
    let forwarded = Array(arguments.dropFirst(3))
    guard let parentFD = Int32(forwarded[0]), let stageFD = Int32(forwarded[1]) else {
        try reject(publisher, "invalid directory descriptors")
    }
    try replaceWithPublisher(
        publisher, arguments: [publisher, "fum.journal-directory-publication.1"] + forwarded,
        inheritedFDs: [0, 1, 2, parentFD, stageFD])
}

do {
    try launch(Array(CommandLine.arguments.dropFirst()))
} catch {
    FileHandle.standardError.write(Data("\(error)\n".utf8))
    exit(78)
}
