// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import EditLine
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бae66b27465bcdee77f0def6b_0() {
        часть0()
        часть48()
    }

    private mutating func часть0() {
        добавить("EditLine.CC_ARGHACK() get", "Int32", "{ EditLine.CC_ARGHACK } as @Sendable () -> Int32", { EditLine.CC_ARGHACK } as @Sendable () -> Int32)
        добавить("EditLine.CC_CURSOR() get", "Int32", "{ EditLine.CC_CURSOR } as @Sendable () -> Int32", { EditLine.CC_CURSOR } as @Sendable () -> Int32)
        добавить("EditLine.CC_EOF() get", "Int32", "{ EditLine.CC_EOF } as @Sendable () -> Int32", { EditLine.CC_EOF } as @Sendable () -> Int32)
        добавить("EditLine.CC_ERROR() get", "Int32", "{ EditLine.CC_ERROR } as @Sendable () -> Int32", { EditLine.CC_ERROR } as @Sendable () -> Int32)
        добавить("EditLine.CC_FATAL() get", "Int32", "{ EditLine.CC_FATAL } as @Sendable () -> Int32", { EditLine.CC_FATAL } as @Sendable () -> Int32)
        добавить("EditLine.CC_NEWLINE() get", "Int32", "{ EditLine.CC_NEWLINE } as @Sendable () -> Int32", { EditLine.CC_NEWLINE } as @Sendable () -> Int32)
        добавить("EditLine.CC_NORM() get", "Int32", "{ EditLine.CC_NORM } as @Sendable () -> Int32", { EditLine.CC_NORM } as @Sendable () -> Int32)
        добавить("EditLine.CC_REDISPLAY() get", "Int32", "{ EditLine.CC_REDISPLAY } as @Sendable () -> Int32", { EditLine.CC_REDISPLAY } as @Sendable () -> Int32)
        добавить("EditLine.CC_REFRESH() get", "Int32", "{ EditLine.CC_REFRESH } as @Sendable () -> Int32", { EditLine.CC_REFRESH } as @Sendable () -> Int32)
        добавить("EditLine.CC_REFRESH_BEEP() get", "Int32", "{ EditLine.CC_REFRESH_BEEP } as @Sendable () -> Int32", { EditLine.CC_REFRESH_BEEP } as @Sendable () -> Int32)
        добавить("EditLine.EL_ADDFN() get", "Int32", "{ EditLine.EL_ADDFN } as @Sendable () -> Int32", { EditLine.EL_ADDFN } as @Sendable () -> Int32)
        добавить("EditLine.EL_BIND() get", "Int32", "{ EditLine.EL_BIND } as @Sendable () -> Int32", { EditLine.EL_BIND } as @Sendable () -> Int32)
        добавить("EditLine.EL_CLIENTDATA() get", "Int32", "{ EditLine.EL_CLIENTDATA } as @Sendable () -> Int32", { EditLine.EL_CLIENTDATA } as @Sendable () -> Int32)
        добавить("EditLine.EL_ECHOTC() get", "Int32", "{ EditLine.EL_ECHOTC } as @Sendable () -> Int32", { EditLine.EL_ECHOTC } as @Sendable () -> Int32)
        добавить("EditLine.EL_EDITMODE() get", "Int32", "{ EditLine.EL_EDITMODE } as @Sendable () -> Int32", { EditLine.EL_EDITMODE } as @Sendable () -> Int32)
        добавить("EditLine.EL_EDITOR() get", "Int32", "{ EditLine.EL_EDITOR } as @Sendable () -> Int32", { EditLine.EL_EDITOR } as @Sendable () -> Int32)
        добавить("EditLine.EL_GETCFN() get", "Int32", "{ EditLine.EL_GETCFN } as @Sendable () -> Int32", { EditLine.EL_GETCFN } as @Sendable () -> Int32)
        добавить("EditLine.EL_GETFP() get", "Int32", "{ EditLine.EL_GETFP } as @Sendable () -> Int32", { EditLine.EL_GETFP } as @Sendable () -> Int32)
        добавить("EditLine.EL_GETTC() get", "Int32", "{ EditLine.EL_GETTC } as @Sendable () -> Int32", { EditLine.EL_GETTC } as @Sendable () -> Int32)
        добавить("EditLine.EL_HIST() get", "Int32", "{ EditLine.EL_HIST } as @Sendable () -> Int32", { EditLine.EL_HIST } as @Sendable () -> Int32)
        добавить("EditLine.EL_PREP_TERM() get", "Int32", "{ EditLine.EL_PREP_TERM } as @Sendable () -> Int32", { EditLine.EL_PREP_TERM } as @Sendable () -> Int32)
        добавить("EditLine.EL_PROMPT() get", "Int32", "{ EditLine.EL_PROMPT } as @Sendable () -> Int32", { EditLine.EL_PROMPT } as @Sendable () -> Int32)
        добавить("EditLine.EL_PROMPT_ESC() get", "Int32", "{ EditLine.EL_PROMPT_ESC } as @Sendable () -> Int32", { EditLine.EL_PROMPT_ESC } as @Sendable () -> Int32)
        добавить("EditLine.EL_REFRESH() get", "Int32", "{ EditLine.EL_REFRESH } as @Sendable () -> Int32", { EditLine.EL_REFRESH } as @Sendable () -> Int32)
        добавить("EditLine.EL_RESIZE() get", "Int32", "{ EditLine.EL_RESIZE } as @Sendable () -> Int32", { EditLine.EL_RESIZE } as @Sendable () -> Int32)
        добавить("EditLine.EL_RPROMPT() get", "Int32", "{ EditLine.EL_RPROMPT } as @Sendable () -> Int32", { EditLine.EL_RPROMPT } as @Sendable () -> Int32)
        добавить("EditLine.EL_RPROMPT_ESC() get", "Int32", "{ EditLine.EL_RPROMPT_ESC } as @Sendable () -> Int32", { EditLine.EL_RPROMPT_ESC } as @Sendable () -> Int32)
        добавить("EditLine.EL_SETFP() get", "Int32", "{ EditLine.EL_SETFP } as @Sendable () -> Int32", { EditLine.EL_SETFP } as @Sendable () -> Int32)
        добавить("EditLine.EL_SETTC() get", "Int32", "{ EditLine.EL_SETTC } as @Sendable () -> Int32", { EditLine.EL_SETTC } as @Sendable () -> Int32)
        добавить("EditLine.EL_SETTY() get", "Int32", "{ EditLine.EL_SETTY } as @Sendable () -> Int32", { EditLine.EL_SETTY } as @Sendable () -> Int32)
        добавить("EditLine.EL_SIGNAL() get", "Int32", "{ EditLine.EL_SIGNAL } as @Sendable () -> Int32", { EditLine.EL_SIGNAL } as @Sendable () -> Int32)
        добавить("EditLine.EL_TELLTC() get", "Int32", "{ EditLine.EL_TELLTC } as @Sendable () -> Int32", { EditLine.EL_TELLTC } as @Sendable () -> Int32)
        добавить("EditLine.EL_TERMINAL() get", "Int32", "{ EditLine.EL_TERMINAL } as @Sendable () -> Int32", { EditLine.EL_TERMINAL } as @Sendable () -> Int32)
        добавить("EditLine.EL_UNBUFFERED() get", "Int32", "{ EditLine.EL_UNBUFFERED } as @Sendable () -> Int32", { EditLine.EL_UNBUFFERED } as @Sendable () -> Int32)
        добавить("EditLine.H_ADD() get", "Int32", "{ EditLine.H_ADD } as @Sendable () -> Int32", { EditLine.H_ADD } as @Sendable () -> Int32)
        добавить("EditLine.H_APPEND() get", "Int32", "{ EditLine.H_APPEND } as @Sendable () -> Int32", { EditLine.H_APPEND } as @Sendable () -> Int32)
        добавить("EditLine.H_CLEAR() get", "Int32", "{ EditLine.H_CLEAR } as @Sendable () -> Int32", { EditLine.H_CLEAR } as @Sendable () -> Int32)
        добавить("EditLine.H_CURR() get", "Int32", "{ EditLine.H_CURR } as @Sendable () -> Int32", { EditLine.H_CURR } as @Sendable () -> Int32)
        добавить("EditLine.H_DEL() get", "Int32", "{ EditLine.H_DEL } as @Sendable () -> Int32", { EditLine.H_DEL } as @Sendable () -> Int32)
        добавить("EditLine.H_DELDATA() get", "Int32", "{ EditLine.H_DELDATA } as @Sendable () -> Int32", { EditLine.H_DELDATA } as @Sendable () -> Int32)
        добавить("EditLine.H_END() get", "Int32", "{ EditLine.H_END } as @Sendable () -> Int32", { EditLine.H_END } as @Sendable () -> Int32)
        добавить("EditLine.H_ENTER() get", "Int32", "{ EditLine.H_ENTER } as @Sendable () -> Int32", { EditLine.H_ENTER } as @Sendable () -> Int32)
        добавить("EditLine.H_FIRST() get", "Int32", "{ EditLine.H_FIRST } as @Sendable () -> Int32", { EditLine.H_FIRST } as @Sendable () -> Int32)
        добавить("EditLine.H_FUNC() get", "Int32", "{ EditLine.H_FUNC } as @Sendable () -> Int32", { EditLine.H_FUNC } as @Sendable () -> Int32)
        добавить("EditLine.H_GETSIZE() get", "Int32", "{ EditLine.H_GETSIZE } as @Sendable () -> Int32", { EditLine.H_GETSIZE } as @Sendable () -> Int32)
        добавить("EditLine.H_GETUNIQUE() get", "Int32", "{ EditLine.H_GETUNIQUE } as @Sendable () -> Int32", { EditLine.H_GETUNIQUE } as @Sendable () -> Int32)
        добавить("EditLine.H_LAST() get", "Int32", "{ EditLine.H_LAST } as @Sendable () -> Int32", { EditLine.H_LAST } as @Sendable () -> Int32)
        добавить("EditLine.H_LOAD() get", "Int32", "{ EditLine.H_LOAD } as @Sendable () -> Int32", { EditLine.H_LOAD } as @Sendable () -> Int32)
    }

    private mutating func часть48() {
        добавить("EditLine.H_NEXT() get", "Int32", "{ EditLine.H_NEXT } as @Sendable () -> Int32", { EditLine.H_NEXT } as @Sendable () -> Int32)
        добавить("EditLine.H_NEXT_EVDATA() get", "Int32", "{ EditLine.H_NEXT_EVDATA } as @Sendable () -> Int32", { EditLine.H_NEXT_EVDATA } as @Sendable () -> Int32)
        добавить("EditLine.H_NEXT_EVENT() get", "Int32", "{ EditLine.H_NEXT_EVENT } as @Sendable () -> Int32", { EditLine.H_NEXT_EVENT } as @Sendable () -> Int32)
        добавить("EditLine.H_NEXT_STR() get", "Int32", "{ EditLine.H_NEXT_STR } as @Sendable () -> Int32", { EditLine.H_NEXT_STR } as @Sendable () -> Int32)
        добавить("EditLine.H_PREV() get", "Int32", "{ EditLine.H_PREV } as @Sendable () -> Int32", { EditLine.H_PREV } as @Sendable () -> Int32)
        добавить("EditLine.H_PREV_EVENT() get", "Int32", "{ EditLine.H_PREV_EVENT } as @Sendable () -> Int32", { EditLine.H_PREV_EVENT } as @Sendable () -> Int32)
        добавить("EditLine.H_PREV_STR() get", "Int32", "{ EditLine.H_PREV_STR } as @Sendable () -> Int32", { EditLine.H_PREV_STR } as @Sendable () -> Int32)
        добавить("EditLine.H_REPLACE() get", "Int32", "{ EditLine.H_REPLACE } as @Sendable () -> Int32", { EditLine.H_REPLACE } as @Sendable () -> Int32)
        добавить("EditLine.H_SAVE() get", "Int32", "{ EditLine.H_SAVE } as @Sendable () -> Int32", { EditLine.H_SAVE } as @Sendable () -> Int32)
        добавить("EditLine.H_SET() get", "Int32", "{ EditLine.H_SET } as @Sendable () -> Int32", { EditLine.H_SET } as @Sendable () -> Int32)
        добавить("EditLine.H_SETSIZE() get", "Int32", "{ EditLine.H_SETSIZE } as @Sendable () -> Int32", { EditLine.H_SETSIZE } as @Sendable () -> Int32)
        добавить("EditLine.H_SETUNIQUE() get", "Int32", "{ EditLine.H_SETUNIQUE } as @Sendable () -> Int32", { EditLine.H_SETUNIQUE } as @Sendable () -> Int32)
        добавить("EditLine.HistEvent.init()", "HistEvent", "{ HistEvent() } as @MainActor @Sendable () -> HistEvent", { HistEvent() } as @MainActor @Sendable () -> HistEvent, главныйАктор: true)
        добавить("EditLine.HistEvent.num(HistEvent)", "Int32", "{ $0.num } as @MainActor @Sendable (HistEvent) -> Int32", { $0.num } as @MainActor @Sendable (HistEvent) -> Int32, главныйАктор: true)
        добавить("EditLine.LIBEDIT_MAJOR() get", "Int32", "{ EditLine.LIBEDIT_MAJOR } as @Sendable () -> Int32", { EditLine.LIBEDIT_MAJOR } as @Sendable () -> Int32)
        добавить("EditLine.LIBEDIT_MINOR() get", "Int32", "{ EditLine.LIBEDIT_MINOR } as @Sendable () -> Int32", { EditLine.LIBEDIT_MINOR } as @Sendable () -> Int32)
        добавить("EditLine.histeventW.init()", "histeventW", "{ histeventW() } as @MainActor @Sendable () -> histeventW", { histeventW() } as @MainActor @Sendable () -> histeventW, главныйАктор: true)
        добавить("EditLine.histeventW.num(histeventW)", "Int32", "{ $0.num } as @MainActor @Sendable (histeventW) -> Int32", { $0.num } as @MainActor @Sendable (histeventW) -> Int32, главныйАктор: true)
        добавить("EditLine.lineinfo.init()", "lineinfo", "{ lineinfo() } as @MainActor @Sendable () -> lineinfo", { lineinfo() } as @MainActor @Sendable () -> lineinfo, главныйАктор: true)
        добавить("EditLine.lineinfow.init()", "lineinfow", "{ lineinfow() } as @MainActor @Sendable () -> lineinfow", { lineinfow() } as @MainActor @Sendable () -> lineinfow, главныйАктор: true)
    }
}
#endif
