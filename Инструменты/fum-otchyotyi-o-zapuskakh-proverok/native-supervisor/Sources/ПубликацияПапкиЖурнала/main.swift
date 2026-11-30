#if canImport(Darwin)
import Darwin
import FUMProcessProtocol
import СистемныеВызовы

private func номерДескриптора(_ строка: String) -> Int32? {
    guard let номер = Int32(строка), номер > STDERR_FILENO, String(номер) == строка else {
        return nil
    }
    return номер
}

private func дескрипторЖурнала(_ номер: Int32) -> Bool {
    var путь = [UInt8](repeating: 0, count: Int(MAXPATHLEN))
    let код = путь.withUnsafeMutableBytes { буфер in
        fum_fcntl_getpath(номер, буфер.baseAddress)
    }
    guard код == 0, let конец = путь.firstIndex(of: 0) else {
        return false
    }
    return путь[..<конец].split(separator: 47).last?.elementsEqual("Журнал".utf8) == true
}

private func выполнить(_ аргументы: [String]) -> Int32 {
    guard аргументы.count == 6, аргументы[1] == "fum.journal-directory-publication.1",
          let родитель = номерДескриптора(аргументы[2]),
          let стадия = номерДескриптора(аргументы[3]),
          родитель != стадия,
          let шаблонИмени = try? Regex(#"[0-9]{4}-[0-9]{2}-[0-9]{2}_[0-9]{2}-[0-9]{2}-[0-9]{2}_MSK_[^/]+"#),
          аргументы[5].wholeMatch(of: шаблонИмени) != nil
    else {
        return 64
    }

    guard дескрипторЖурнала(родитель) else {
        return 65
    }

    do {
        try опубликоватьПапкуЖурнала(родитель: родитель, стадия: стадия,
                                    временноеИмя: аргументы[4], итоговоеИмя: аргументы[5])
        return 0
    } catch ОшибкаПубликацииПапкиЖурнала.цельУжеСуществует {
        return 73
    } catch ОшибкаПубликацииПапкиЖурнала.исходНеПодтверждён {
        return 75
    } catch is ОшибкаПубликацииПапкиЖурнала {
        return 65
    } catch {
        return 75
    }
}

exit(выполнить(CommandLine.arguments))
#else
import Glibc
exit(69)
#endif
