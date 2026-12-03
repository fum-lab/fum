// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import Hypervisor
@MainActor func часть10263(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_cache_type_t.init(rawValue:UInt32)", { hv_cache_type_t(rawValue: $0) } as @Sendable (UInt32) -> hv_cache_type_t)
    } else {
        try обработать("Hypervisor.hv_cache_type_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_cache_type_t.rawValue(hv_cache_type_t)", { $0.rawValue } as @Sendable (hv_cache_type_t) -> UInt32)
    } else {
        try обработать("Hypervisor.hv_cache_type_t.rawValue(hv_cache_type_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть10266(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_exit_reason_t.init(rawValue:UInt32)", { hv_exit_reason_t(rawValue: $0) } as @Sendable (UInt32) -> hv_exit_reason_t)
    } else {
        try обработать("Hypervisor.hv_exit_reason_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_exit_reason_t.rawValue(hv_exit_reason_t)", { $0.rawValue } as @Sendable (hv_exit_reason_t) -> UInt32)
    } else {
        try обработать("Hypervisor.hv_exit_reason_t.rawValue(hv_exit_reason_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть10269(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_feature_reg_t.init(rawValue:UInt32)", { hv_feature_reg_t(rawValue: $0) } as @Sendable (UInt32) -> hv_feature_reg_t)
    } else {
        try обработать("Hypervisor.hv_feature_reg_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_feature_reg_t.rawValue(hv_feature_reg_t)", { $0.rawValue } as @Sendable (hv_feature_reg_t) -> UInt32)
    } else {
        try обработать("Hypervisor.hv_feature_reg_t.rawValue(hv_feature_reg_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть10272(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_gic_distributor_reg_t.init(rawValue:UInt16)", { hv_gic_distributor_reg_t(rawValue: $0) } as @Sendable (UInt16) -> hv_gic_distributor_reg_t)
    } else {
        try обработать("Hypervisor.hv_gic_distributor_reg_t.init(rawValue:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_gic_distributor_reg_t.rawValue(hv_gic_distributor_reg_t)", { $0.rawValue } as @Sendable (hv_gic_distributor_reg_t) -> UInt16)
    } else {
        try обработать("Hypervisor.hv_gic_distributor_reg_t.rawValue(hv_gic_distributor_reg_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть10275(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_gic_icc_reg_t.init(rawValue:UInt16)", { hv_gic_icc_reg_t(rawValue: $0) } as @Sendable (UInt16) -> hv_gic_icc_reg_t)
    } else {
        try обработать("Hypervisor.hv_gic_icc_reg_t.init(rawValue:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_gic_icc_reg_t.rawValue(hv_gic_icc_reg_t)", { $0.rawValue } as @Sendable (hv_gic_icc_reg_t) -> UInt16)
    } else {
        try обработать("Hypervisor.hv_gic_icc_reg_t.rawValue(hv_gic_icc_reg_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть10278(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_gic_ich_reg_t.init(rawValue:UInt16)", { hv_gic_ich_reg_t(rawValue: $0) } as @Sendable (UInt16) -> hv_gic_ich_reg_t)
    } else {
        try обработать("Hypervisor.hv_gic_ich_reg_t.init(rawValue:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_gic_ich_reg_t.rawValue(hv_gic_ich_reg_t)", { $0.rawValue } as @Sendable (hv_gic_ich_reg_t) -> UInt16)
    } else {
        try обработать("Hypervisor.hv_gic_ich_reg_t.rawValue(hv_gic_ich_reg_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть10281(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_gic_icv_reg_t.init(rawValue:UInt16)", { hv_gic_icv_reg_t(rawValue: $0) } as @Sendable (UInt16) -> hv_gic_icv_reg_t)
    } else {
        try обработать("Hypervisor.hv_gic_icv_reg_t.init(rawValue:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_gic_icv_reg_t.rawValue(hv_gic_icv_reg_t)", { $0.rawValue } as @Sendable (hv_gic_icv_reg_t) -> UInt16)
    } else {
        try обработать("Hypervisor.hv_gic_icv_reg_t.rawValue(hv_gic_icv_reg_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть10284(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_gic_intid_t.init(rawValue:UInt16)", { hv_gic_intid_t(rawValue: $0) } as @Sendable (UInt16) -> hv_gic_intid_t)
    } else {
        try обработать("Hypervisor.hv_gic_intid_t.init(rawValue:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_gic_intid_t.rawValue(hv_gic_intid_t)", { $0.rawValue } as @Sendable (hv_gic_intid_t) -> UInt16)
    } else {
        try обработать("Hypervisor.hv_gic_intid_t.rawValue(hv_gic_intid_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть10287(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_gic_msi_reg_t.init(rawValue:UInt16)", { hv_gic_msi_reg_t(rawValue: $0) } as @Sendable (UInt16) -> hv_gic_msi_reg_t)
    } else {
        try обработать("Hypervisor.hv_gic_msi_reg_t.init(rawValue:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_gic_msi_reg_t.rawValue(hv_gic_msi_reg_t)", { $0.rawValue } as @Sendable (hv_gic_msi_reg_t) -> UInt16)
    } else {
        try обработать("Hypervisor.hv_gic_msi_reg_t.rawValue(hv_gic_msi_reg_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть10290(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_gic_redistributor_reg_t.init(rawValue:UInt32)", { hv_gic_redistributor_reg_t(rawValue: $0) } as @Sendable (UInt32) -> hv_gic_redistributor_reg_t)
    } else {
        try обработать("Hypervisor.hv_gic_redistributor_reg_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_gic_redistributor_reg_t.rawValue(hv_gic_redistributor_reg_t)", { $0.rawValue } as @Sendable (hv_gic_redistributor_reg_t) -> UInt32)
    } else {
        try обработать("Hypervisor.hv_gic_redistributor_reg_t.rawValue(hv_gic_redistributor_reg_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть10293(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_interrupt_type_t.init(rawValue:UInt32)", { hv_interrupt_type_t(rawValue: $0) } as @Sendable (UInt32) -> hv_interrupt_type_t)
    } else {
        try обработать("Hypervisor.hv_interrupt_type_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_interrupt_type_t.rawValue(hv_interrupt_type_t)", { $0.rawValue } as @Sendable (hv_interrupt_type_t) -> UInt32)
    } else {
        try обработать("Hypervisor.hv_interrupt_type_t.rawValue(hv_interrupt_type_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть10296(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_ipa_granule_t.init(rawValue:UInt32)", { hv_ipa_granule_t(rawValue: $0) } as @Sendable (UInt32) -> hv_ipa_granule_t)
    } else {
        try обработать("Hypervisor.hv_ipa_granule_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_ipa_granule_t.rawValue(hv_ipa_granule_t)", { $0.rawValue } as @Sendable (hv_ipa_granule_t) -> UInt32)
    } else {
        try обработать("Hypervisor.hv_ipa_granule_t.rawValue(hv_ipa_granule_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть10299(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_reg_t.init(rawValue:UInt32)", { hv_reg_t(rawValue: $0) } as @Sendable (UInt32) -> hv_reg_t)
    } else {
        try обработать("Hypervisor.hv_reg_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_reg_t.rawValue(hv_reg_t)", { $0.rawValue } as @Sendable (hv_reg_t) -> UInt32)
    } else {
        try обработать("Hypervisor.hv_reg_t.rawValue(hv_reg_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть10302(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_simd_fp_reg_t.init(rawValue:UInt32)", { hv_simd_fp_reg_t(rawValue: $0) } as @Sendable (UInt32) -> hv_simd_fp_reg_t)
    } else {
        try обработать("Hypervisor.hv_simd_fp_reg_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_simd_fp_reg_t.rawValue(hv_simd_fp_reg_t)", { $0.rawValue } as @Sendable (hv_simd_fp_reg_t) -> UInt32)
    } else {
        try обработать("Hypervisor.hv_simd_fp_reg_t.rawValue(hv_simd_fp_reg_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть10305(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_sme_p_reg_t.init(rawValue:UInt32)", { hv_sme_p_reg_t(rawValue: $0) } as @Sendable (UInt32) -> hv_sme_p_reg_t)
    } else {
        try обработать("Hypervisor.hv_sme_p_reg_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_sme_p_reg_t.rawValue(hv_sme_p_reg_t)", { $0.rawValue } as @Sendable (hv_sme_p_reg_t) -> UInt32)
    } else {
        try обработать("Hypervisor.hv_sme_p_reg_t.rawValue(hv_sme_p_reg_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть10308(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_sme_z_reg_t.init(rawValue:UInt32)", { hv_sme_z_reg_t(rawValue: $0) } as @Sendable (UInt32) -> hv_sme_z_reg_t)
    } else {
        try обработать("Hypervisor.hv_sme_z_reg_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_sme_z_reg_t.rawValue(hv_sme_z_reg_t)", { $0.rawValue } as @Sendable (hv_sme_z_reg_t) -> UInt32)
    } else {
        try обработать("Hypervisor.hv_sme_z_reg_t.rawValue(hv_sme_z_reg_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть10311(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_sys_reg_t.init(rawValue:UInt16)", { hv_sys_reg_t(rawValue: $0) } as @Sendable (UInt16) -> hv_sys_reg_t)
    } else {
        try обработать("Hypervisor.hv_sys_reg_t.init(rawValue:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_sys_reg_t.rawValue(hv_sys_reg_t)", { $0.rawValue } as @Sendable (hv_sys_reg_t) -> UInt16)
    } else {
        try обработать("Hypervisor.hv_sys_reg_t.rawValue(hv_sys_reg_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть10314(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_tlbi_op_t.init(rawValue:UInt16)", { hv_tlbi_op_t(rawValue: $0) } as @Sendable (UInt16) -> hv_tlbi_op_t)
    } else {
        try обработать("Hypervisor.hv_tlbi_op_t.init(rawValue:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Hypervisor.hv_tlbi_op_t.rawValue(hv_tlbi_op_t)", { $0.rawValue } as @Sendable (hv_tlbi_op_t) -> UInt16)
    } else {
        try обработать("Hypervisor.hv_tlbi_op_t.rawValue(hv_tlbi_op_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
