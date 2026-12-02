// @generated метки.swift --библиотеки | Правьте Приложения/FUMA/Привязки/библиотеки.json.
extension КаталогAPI {
    mutating func подключитьБиблиотеки() {
        #if FUMA_LIBGIT2
        подключитьGit()
        #endif
        #if FUMA_TDLIB
        подключитьTD()
        #endif
        #if FUMA_LIBTORRENT
        подключитьTorrent()
        #endif
        #if FUMA_CTLINE
        подключитьCTLine()
        #endif
    }
}
