// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Darwin
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бb0858f30fe048ebf35fda376_0() {
        часть0()
        часть48()
    }

    private mutating func часть0() {
        добавить("Darwin.inpcb64_list_entry.init()", "inpcb64_list_entry", "{ inpcb64_list_entry() } as @Sendable () -> inpcb64_list_entry", { inpcb64_list_entry() } as @Sendable () -> inpcb64_list_entry)
        добавить("Darwin.inpcb64_list_entry.init(le_next:UInt64,le_prev:UInt64)", "inpcb64_list_entry", "{ inpcb64_list_entry(le_next: $0, le_prev: $1) } as @Sendable (UInt64, UInt64) -> inpcb64_list_entry", { inpcb64_list_entry(le_next: $0, le_prev: $1) } as @Sendable (UInt64, UInt64) -> inpcb64_list_entry)
        добавить("Darwin.inpcb64_list_entry.le_next(inpcb64_list_entry)", "UInt64", "{ $0.le_next } as @Sendable (inpcb64_list_entry) -> UInt64", { $0.le_next } as @Sendable (inpcb64_list_entry) -> UInt64)
        добавить("Darwin.inpcb64_list_entry.le_prev(inpcb64_list_entry)", "UInt64", "{ $0.le_prev } as @Sendable (inpcb64_list_entry) -> UInt64", { $0.le_prev } as @Sendable (inpcb64_list_entry) -> UInt64)
        добавить("Darwin.xinpcb64.init()", "xinpcb64", "{ xinpcb64() } as @Sendable () -> xinpcb64", { xinpcb64() } as @Sendable () -> xinpcb64)
        добавить("Darwin.xinpcb64.inp_flags(xinpcb64)", "Int32", "{ $0.inp_flags } as @Sendable (xinpcb64) -> Int32", { $0.inp_flags } as @Sendable (xinpcb64) -> Int32)
        добавить("Darwin.xinpcb64.inp_flow(xinpcb64)", "UInt32", "{ $0.inp_flow } as @Sendable (xinpcb64) -> UInt32", { $0.inp_flow } as @Sendable (xinpcb64) -> UInt32)
        добавить("Darwin.xinpcb64.inp_list(xinpcb64)", "inpcb64_list_entry", "{ $0.inp_list } as @Sendable (xinpcb64) -> inpcb64_list_entry", { $0.inp_list } as @Sendable (xinpcb64) -> inpcb64_list_entry)
        добавить("Darwin.xinpcb64.inp_pcbinfo(xinpcb64)", "UInt64", "{ $0.inp_pcbinfo } as @Sendable (xinpcb64) -> UInt64", { $0.inp_pcbinfo } as @Sendable (xinpcb64) -> UInt64)
        добавить("Darwin.xinpcb64.inp_phd(xinpcb64)", "UInt64", "{ $0.inp_phd } as @Sendable (xinpcb64) -> UInt64", { $0.inp_phd } as @Sendable (xinpcb64) -> UInt64)
        добавить("Darwin.xinpcb64.inp_portlist(xinpcb64)", "inpcb64_list_entry", "{ $0.inp_portlist } as @Sendable (xinpcb64) -> inpcb64_list_entry", { $0.inp_portlist } as @Sendable (xinpcb64) -> inpcb64_list_entry)
        добавить("Darwin.xinpcb64.inp_ppcb(xinpcb64)", "UInt64", "{ $0.inp_ppcb } as @Sendable (xinpcb64) -> UInt64", { $0.inp_ppcb } as @Sendable (xinpcb64) -> UInt64)
        добавить("Darwin.xinpcb64.xi_inpp(xinpcb64)", "UInt64", "{ $0.xi_inpp } as @Sendable (xinpcb64) -> UInt64", { $0.xi_inpp } as @Sendable (xinpcb64) -> UInt64)
        добавить("Darwin.xinpcb64.xi_len(xinpcb64)", "UInt64", "{ $0.xi_len } as @Sendable (xinpcb64) -> UInt64", { $0.xi_len } as @Sendable (xinpcb64) -> UInt64)
        добавить("Darwin.xinpcb64.xi_socket(xinpcb64)", "xsocket64", "{ $0.xi_socket } as @Sendable (xinpcb64) -> xsocket64", { $0.xi_socket } as @Sendable (xinpcb64) -> xsocket64)
        добавить("Darwin.xsocket64.init()", "xsocket64", "{ xsocket64() } as @Sendable () -> xsocket64", { xsocket64() } as @Sendable () -> xsocket64)
        добавить("Darwin.xsocket64.so_incqlen(xsocket64)", "Int16", "{ $0.so_incqlen } as @Sendable (xsocket64) -> Int16", { $0.so_incqlen } as @Sendable (xsocket64) -> Int16)
        добавить("Darwin.xsocket64.so_linger(xsocket64)", "Int16", "{ $0.so_linger } as @Sendable (xsocket64) -> Int16", { $0.so_linger } as @Sendable (xsocket64) -> Int16)
        добавить("Darwin.xsocket64.so_oobmark(xsocket64)", "UInt32", "{ $0.so_oobmark } as @Sendable (xsocket64) -> UInt32", { $0.so_oobmark } as @Sendable (xsocket64) -> UInt32)
        добавить("Darwin.xsocket64.so_options(xsocket64)", "Int16", "{ $0.so_options } as @Sendable (xsocket64) -> Int16", { $0.so_options } as @Sendable (xsocket64) -> Int16)
        добавить("Darwin.xsocket64.so_pcb(xsocket64)", "UInt64", "{ $0.so_pcb } as @Sendable (xsocket64) -> UInt64", { $0.so_pcb } as @Sendable (xsocket64) -> UInt64)
        добавить("Darwin.xsocket64.so_qlen(xsocket64)", "Int16", "{ $0.so_qlen } as @Sendable (xsocket64) -> Int16", { $0.so_qlen } as @Sendable (xsocket64) -> Int16)
        добавить("Darwin.xsocket64.so_qlimit(xsocket64)", "Int16", "{ $0.so_qlimit } as @Sendable (xsocket64) -> Int16", { $0.so_qlimit } as @Sendable (xsocket64) -> Int16)
        добавить("Darwin.xsocket64.so_rcv(xsocket64)", "xsockbuf", "{ $0.so_rcv } as @Sendable (xsocket64) -> xsockbuf", { $0.so_rcv } as @Sendable (xsocket64) -> xsockbuf)
        добавить("Darwin.xsocket64.so_snd(xsocket64)", "xsockbuf", "{ $0.so_snd } as @Sendable (xsocket64) -> xsockbuf", { $0.so_snd } as @Sendable (xsocket64) -> xsockbuf)
        добавить("Darwin.xsocket64.so_state(xsocket64)", "Int16", "{ $0.so_state } as @Sendable (xsocket64) -> Int16", { $0.so_state } as @Sendable (xsocket64) -> Int16)
        добавить("Darwin.xsocket64.so_timeo(xsocket64)", "Int16", "{ $0.so_timeo } as @Sendable (xsocket64) -> Int16", { $0.so_timeo } as @Sendable (xsocket64) -> Int16)
        добавить("Darwin.xsocket64.so_type(xsocket64)", "Int16", "{ $0.so_type } as @Sendable (xsocket64) -> Int16", { $0.so_type } as @Sendable (xsocket64) -> Int16)
        добавить("Darwin.xsocket64.xso_family(xsocket64)", "Int32", "{ $0.xso_family } as @Sendable (xsocket64) -> Int32", { $0.xso_family } as @Sendable (xsocket64) -> Int32)
        добавить("Darwin.xsocket64.xso_len(xsocket64)", "UInt32", "{ $0.xso_len } as @Sendable (xsocket64) -> UInt32", { $0.xso_len } as @Sendable (xsocket64) -> UInt32)
        добавить("Darwin.xsocket64.xso_protocol(xsocket64)", "Int32", "{ $0.xso_protocol } as @Sendable (xsocket64) -> Int32", { $0.xso_protocol } as @Sendable (xsocket64) -> Int32)
        добавить("Darwin.xsocket64.xso_so(xsocket64)", "UInt64", "{ $0.xso_so } as @Sendable (xsocket64) -> UInt64", { $0.xso_so } as @Sendable (xsocket64) -> UInt64)
        добавить("Darwin.xtcpcb64.init()", "xtcpcb64", "{ xtcpcb64() } as @Sendable () -> xtcpcb64", { xtcpcb64() } as @Sendable () -> xtcpcb64)
        добавить("Darwin.xtcpcb64.max_sndwnd(xtcpcb64)", "UInt32", "{ $0.max_sndwnd } as @Sendable (xtcpcb64) -> UInt32", { $0.max_sndwnd } as @Sendable (xtcpcb64) -> UInt32)
        добавить("Darwin.xtcpcb64.rcv_wnd(xtcpcb64)", "UInt32", "{ $0.rcv_wnd } as @Sendable (xtcpcb64) -> UInt32", { $0.rcv_wnd } as @Sendable (xtcpcb64) -> UInt32)
        добавить("Darwin.xtcpcb64.snd_cwnd(xtcpcb64)", "UInt32", "{ $0.snd_cwnd } as @Sendable (xtcpcb64) -> UInt32", { $0.snd_cwnd } as @Sendable (xtcpcb64) -> UInt32)
        добавить("Darwin.xtcpcb64.snd_cwnd_prev(xtcpcb64)", "UInt32", "{ $0.snd_cwnd_prev } as @Sendable (xtcpcb64) -> UInt32", { $0.snd_cwnd_prev } as @Sendable (xtcpcb64) -> UInt32)
        добавить("Darwin.xtcpcb64.snd_ssthresh(xtcpcb64)", "UInt32", "{ $0.snd_ssthresh } as @Sendable (xtcpcb64) -> UInt32", { $0.snd_ssthresh } as @Sendable (xtcpcb64) -> UInt32)
        добавить("Darwin.xtcpcb64.snd_ssthresh_prev(xtcpcb64)", "UInt32", "{ $0.snd_ssthresh_prev } as @Sendable (xtcpcb64) -> UInt32", { $0.snd_ssthresh_prev } as @Sendable (xtcpcb64) -> UInt32)
        добавить("Darwin.xtcpcb64.snd_wnd(xtcpcb64)", "UInt32", "{ $0.snd_wnd } as @Sendable (xtcpcb64) -> UInt32", { $0.snd_wnd } as @Sendable (xtcpcb64) -> UInt32)
        добавить("Darwin.xtcpcb64.t_badrxtwin(xtcpcb64)", "UInt32", "{ $0.t_badrxtwin } as @Sendable (xtcpcb64) -> UInt32", { $0.t_badrxtwin } as @Sendable (xtcpcb64) -> UInt32)
        добавить("Darwin.xtcpcb64.t_dupacks(xtcpcb64)", "Int32", "{ $0.t_dupacks } as @Sendable (xtcpcb64) -> Int32", { $0.t_dupacks } as @Sendable (xtcpcb64) -> Int32)
        добавить("Darwin.xtcpcb64.t_force(xtcpcb64)", "Int32", "{ $0.t_force } as @Sendable (xtcpcb64) -> Int32", { $0.t_force } as @Sendable (xtcpcb64) -> Int32)
        добавить("Darwin.xtcpcb64.t_iobc(xtcpcb64)", "CChar", "{ $0.t_iobc } as @Sendable (xtcpcb64) -> CChar", { $0.t_iobc } as @Sendable (xtcpcb64) -> CChar)
        добавить("Darwin.xtcpcb64.t_oobflags(xtcpcb64)", "CChar", "{ $0.t_oobflags } as @Sendable (xtcpcb64) -> CChar", { $0.t_oobflags } as @Sendable (xtcpcb64) -> CChar)
        добавить("Darwin.xtcpcb64.t_rcvtime(xtcpcb64)", "UInt32", "{ $0.t_rcvtime } as @Sendable (xtcpcb64) -> UInt32", { $0.t_rcvtime } as @Sendable (xtcpcb64) -> UInt32)
        добавить("Darwin.xtcpcb64.t_rtttime(xtcpcb64)", "Int32", "{ $0.t_rtttime } as @Sendable (xtcpcb64) -> Int32", { $0.t_rtttime } as @Sendable (xtcpcb64) -> Int32)
        добавить("Darwin.xtcpcb64.t_rttupdated(xtcpcb64)", "UInt32", "{ $0.t_rttupdated } as @Sendable (xtcpcb64) -> UInt32", { $0.t_rttupdated } as @Sendable (xtcpcb64) -> UInt32)
    }

    private mutating func часть48() {
        добавить("Darwin.xtcpcb64.t_rttvar(xtcpcb64)", "Int32", "{ $0.t_rttvar } as @Sendable (xtcpcb64) -> Int32", { $0.t_rttvar } as @Sendable (xtcpcb64) -> Int32)
        добавить("Darwin.xtcpcb64.t_rxtcur(xtcpcb64)", "Int32", "{ $0.t_rxtcur } as @Sendable (xtcpcb64) -> Int32", { $0.t_rxtcur } as @Sendable (xtcpcb64) -> Int32)
        добавить("Darwin.xtcpcb64.t_rxtshift(xtcpcb64)", "Int32", "{ $0.t_rxtshift } as @Sendable (xtcpcb64) -> Int32", { $0.t_rxtshift } as @Sendable (xtcpcb64) -> Int32)
        добавить("Darwin.xtcpcb64.t_segq(xtcpcb64)", "UInt64", "{ $0.t_segq } as @Sendable (xtcpcb64) -> UInt64", { $0.t_segq } as @Sendable (xtcpcb64) -> UInt64)
        добавить("Darwin.xtcpcb64.t_softerror(xtcpcb64)", "Int32", "{ $0.t_softerror } as @Sendable (xtcpcb64) -> Int32", { $0.t_softerror } as @Sendable (xtcpcb64) -> Int32)
        добавить("Darwin.xtcpcb64.t_srtt(xtcpcb64)", "Int32", "{ $0.t_srtt } as @Sendable (xtcpcb64) -> Int32", { $0.t_srtt } as @Sendable (xtcpcb64) -> Int32)
        добавить("Darwin.xtcpcb64.t_starttime(xtcpcb64)", "UInt32", "{ $0.t_starttime } as @Sendable (xtcpcb64) -> UInt32", { $0.t_starttime } as @Sendable (xtcpcb64) -> UInt32)
        добавить("Darwin.xtcpcb64.t_state(xtcpcb64)", "Int32", "{ $0.t_state } as @Sendable (xtcpcb64) -> Int32", { $0.t_state } as @Sendable (xtcpcb64) -> Int32)
        добавить("Darwin.xtcpcb64.ts_recent(xtcpcb64)", "UInt32", "{ $0.ts_recent } as @Sendable (xtcpcb64) -> UInt32", { $0.ts_recent } as @Sendable (xtcpcb64) -> UInt32)
        добавить("Darwin.xtcpcb64.ts_recent_age(xtcpcb64)", "UInt32", "{ $0.ts_recent_age } as @Sendable (xtcpcb64) -> UInt32", { $0.ts_recent_age } as @Sendable (xtcpcb64) -> UInt32)
        добавить("Darwin.xtcpcb64.xt_inpcb(xtcpcb64)", "xinpcb64", "{ $0.xt_inpcb } as @Sendable (xtcpcb64) -> xinpcb64", { $0.xt_inpcb } as @Sendable (xtcpcb64) -> xinpcb64)
        добавить("Darwin.xtcpcb64.xt_len(xtcpcb64)", "UInt32", "{ $0.xt_len } as @Sendable (xtcpcb64) -> UInt32", { $0.xt_len } as @Sendable (xtcpcb64) -> UInt32)
    }
}
#endif
