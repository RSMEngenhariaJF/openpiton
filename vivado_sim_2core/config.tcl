# =============================================================================
# OpenPiton - Configuracao de Simulacao para 2 Nucleos (2x1)  [Windows]
# Arquivo: config.tcl
# Uso: source este arquivo antes de run.tcl
#
# Caminhos usam barras normais (/) - o Vivado no Windows aceita os dois formatos.
# =============================================================================

# --- Topologia de tiles ---
set X_TILES     2
set Y_TILES     1
set NUM_TILES   [expr {$X_TILES * $Y_TILES}]

# --- Raiz do projeto ---
# O Vivado no Windows aceita caminhos com / ou \
# Pode ser sobrescrito: set ::env(PITON_ROOT) "C:/caminho/para/openpiton"
if {[info exists ::env(PITON_ROOT)]} {
    set PITON_ROOT [file normalize $::env(PITON_ROOT)]
} else {
    # Auto-detecta: este script esta em openpiton/vivado_sim_2core/
    # PITON_ROOT = openpiton/  (um nivel acima)
    set PITON_ROOT [file normalize [file join [file dirname [file normalize [info script]]] ".."]]
}

# Usa sempre barras normais internamente (compativel com Vivado no Windows)
set PITON_ROOT [string map {\\ /} $PITON_ROOT]
set DV_ROOT    "$PITON_ROOT/piton"
set MODEL_DIR  "$PITON_ROOT/build/sim_2core"

# --- Configuracoes do projeto Vivado ---
set PROJECT_NAME "openpiton_2core"
set PROJECT_DIR  "$MODEL_DIR/vivado_project"
set SIM_TOP      "manycore_top"
set SIM_RUNTIME  "2000us"

# --- Defines Verilog ---
# Formato Vivado: lista de strings "NOME" ou "NOME=VALOR"
set ALL_VERILOG_DEFINES [join [list \
    "PITON_NUM_TILES=$NUM_TILES"  \
    "PITON_X_TILES=$X_TILES"     \
    "PITON_Y_TILES=$Y_TILES"     \
    "PITON_NO_JTAG"              \
    "PITON_FPGA_SYNTH"           \
    "PITON_PROTO"                \
    "NO_SCAN"                    \
    "FPGA_SYN"                   \
    "PITON_CLKS_SIM"             \
    "PITON_NO_CHIP_BRIDGE"       \
    "PITONSYS_NO_MC"             \
    "PITONSYS_IOCTRL"            \
] " "]

# --- Diretorios de include ---
set ALL_INC_DIRS [list \
    "$DV_ROOT/design/include"                        \
    "$DV_ROOT/design/chipset/include"                \
    "$DV_ROOT/verif/env/manycore"                    \
]

# --- Arquivos de cabecalho (global includes) ---
# ATENCAO: define.h e gerado pelo PyHP a partir de define.h.pyv
# Execute run.tcl que aciona o preprocessamento automaticamente.
set ALL_INC_FILES [list \
    "$DV_ROOT/design/include/define.h"              \
    "$DV_ROOT/design/include/piton_system.vh"       \
    "$DV_ROOT/design/include/dmbr_define.v"         \
    "$DV_ROOT/design/include/l15.h"                 \
    "$DV_ROOT/design/include/l2.h"                  \
    "$DV_ROOT/design/include/network_define.v"      \
    "$DV_ROOT/design/include/jtag.vh"               \
    "$DV_ROOT/design/include/ifu.h"                 \
    "$DV_ROOT/design/include/lsu.h"                 \
    "$DV_ROOT/design/chipset/include/chipset_define.vh" \
]

# --- Arquivos RTL do design (nucleo SPARC) ---
# ATENCAO: chip.v e gerado pelo PyHP a partir de chip.v.pyv
set ALL_RTL_FILES [list \
    "$DV_ROOT/design/rtl/system.v"                              \
    "$DV_ROOT/design/common/rtl/bram_sdp_wrapper.v"            \
    "$DV_ROOT/design/common/rtl/bram_1rw_wrapper.v"            \
    "$DV_ROOT/design/common/rtl/bram_1r1w_wrapper.v"           \
    "$DV_ROOT/design/common/rtl/synchronizer.v"                \
    "$DV_ROOT/design/chip/rtl/OCI.v"                           \
    "$DV_ROOT/design/chip/rtl/chip.v"                          \
    "$DV_ROOT/design/chip/pll/rtl/pll_top.v"                  \
    "$DV_ROOT/design/chip/pll/rtl/clk_mux.v"                  \
    "$DV_ROOT/design/chip/pll/rtl/clk_se_to_diff.v"           \
    "$DV_ROOT/design/chip/jtag/rtl/jtag.v"                    \
    "$DV_ROOT/design/chip/jtag/rtl/jtag_interface_tap.v"      \
    "$DV_ROOT/design/chip/jtag/rtl/jtag_ucb_transmitter.v"    \
    "$DV_ROOT/design/chip/jtag/rtl/jtag_ucb_receiver.v"       \
    "$DV_ROOT/design/chip/jtag/rtl/jtag_interface.v"          \
    "$DV_ROOT/design/chip/jtag/rtl/jtag_ctap.v"               \
    "$DV_ROOT/design/chip/chip_bridge/rtl/chip_bridge.v"      \
    "$DV_ROOT/design/chip/chip_bridge/rtl/chip_bridge_send_32.v" \
    "$DV_ROOT/design/chip/chip_bridge/rtl/chip_bridge_rcv_32.v"  \
    "$DV_ROOT/design/chip/chip_bridge/rtl/sync_fifo.v"        \
    "$DV_ROOT/design/chip/chip_bridge/rtl/chip_net_chooser_32.v" \
    "$DV_ROOT/design/chip/tile/dmbr/rtl/dmbr.v"               \
    "$DV_ROOT/design/chip/tile/rtl/tile.v"                    \
    "$DV_ROOT/design/chip/tile/rtl/config_regs.v"             \
    "$DV_ROOT/design/chip/tile/rtl/cpx_arbitrator.v"          \
    "$DV_ROOT/design/chip/tile/rtl/ccx_l15_transducer.v"      \
    "$DV_ROOT/design/chip/tile/rtl/pico_l15_transducer.v"     \
    "$DV_ROOT/design/chip/tile/l2/rtl/l2.v"                   \
    "$DV_ROOT/design/chip/tile/l2/rtl/l2_priority_encoder.v"  \
    "$DV_ROOT/design/chip/tile/l2/rtl/l2_data_pgen.v"         \
    "$DV_ROOT/design/chip/tile/l2/rtl/l2_data_ecc.v"          \
    "$DV_ROOT/design/chip/tile/l2/rtl/l2_smc.v"               \
    "$DV_ROOT/design/chip/tile/l2/rtl/l2_pipe2_dpath.v"       \
    "$DV_ROOT/design/chip/tile/l2/rtl/l2_pipe2_ctrl.v"        \
    "$DV_ROOT/design/chip/tile/l2/rtl/l2_pipe2_buf_in.v"      \
    "$DV_ROOT/design/chip/tile/l2/rtl/l2_pipe1_dpath.v"       \
    "$DV_ROOT/design/chip/tile/l2/rtl/l2_pipe1_ctrl.v"        \
    "$DV_ROOT/design/chip/tile/l2/rtl/l2_pipe1_buf_out.v"     \
    "$DV_ROOT/design/chip/tile/l2/rtl/l2_pipe1_buf_in.v"      \
    "$DV_ROOT/design/chip/tile/l2/rtl/l2_mshr_decoder.v"      \
    "$DV_ROOT/design/chip/tile/l2/rtl/l2_mshr.v"              \
    "$DV_ROOT/design/chip/tile/l2/rtl/l2_encoder.v"           \
    "$DV_ROOT/design/chip/tile/l2/rtl/l2_decoder.v"           \
    "$DV_ROOT/design/chip/tile/l2/rtl/l2_broadcast_counter.v" \
    "$DV_ROOT/design/chip/tile/l2/rtl/l2_smc_wrap.v"          \
    "$DV_ROOT/design/chip/tile/l2/rtl/l2_pipe2.v"             \
    "$DV_ROOT/design/chip/tile/l2/rtl/l2_pipe1.v"             \
    "$DV_ROOT/design/chip/tile/l2/rtl/l2_mshr_wrap.v"         \
    "$DV_ROOT/design/chip/tile/l2/rtl/l2_config_regs.v"       \
    "$DV_ROOT/design/chip/tile/l2/rtl/l2_broadcast_counter_wrap.v" \
    "$DV_ROOT/design/chip/tile/l2/rtl/l2_tag_wrap.v"          \
    "$DV_ROOT/design/chip/tile/l2/rtl/l2_state_wrap.v"        \
    "$DV_ROOT/design/chip/tile/l2/rtl/l2_dir_wrap.v"          \
    "$DV_ROOT/design/chip/tile/l2/rtl/l2_data_wrap.v"         \
    "$DV_ROOT/design/chip/tile/l2/rtl/l2_tag.v"               \
    "$DV_ROOT/design/chip/tile/l2/rtl/l2_state.v"             \
    "$DV_ROOT/design/chip/tile/l2/rtl/l2_dir.v"               \
    "$DV_ROOT/design/chip/tile/l2/rtl/l2_data.v"              \
    "$DV_ROOT/design/chip/tile/l2/rtl/l2_amo_alu.v"           \
    "$DV_ROOT/design/chip/tile/l2/rtl/sram_wrappers/sram_l2_tag.v"   \
    "$DV_ROOT/design/chip/tile/l2/rtl/sram_wrappers/sram_l2_state.v" \
    "$DV_ROOT/design/chip/tile/l2/rtl/sram_wrappers/sram_l2_dir.v"   \
    "$DV_ROOT/design/chip/tile/l2/rtl/sram_wrappers/sram_l2_data.v"  \
    "$DV_ROOT/design/chip/tile/l15/rtl/l15_wrap.v"            \
    "$DV_ROOT/design/chip/tile/l15/rtl/l15.v"                 \
    "$DV_ROOT/design/chip/tile/l15/rtl/rf_l15_wmt.v"          \
    "$DV_ROOT/design/chip/tile/l15/rtl/rf_l15_lruarray.v"     \
    "$DV_ROOT/design/chip/tile/l15/rtl/rf_l15_mesi.v"         \
    "$DV_ROOT/design/chip/tile/l15/rtl/rf_l15_lrsc_flag.v"    \
    "$DV_ROOT/design/chip/tile/l15/rtl/l15_pipeline.v"        \
    "$DV_ROOT/design/chip/tile/l15/rtl/l15_mshr.v"            \
    "$DV_ROOT/design/chip/tile/l15/rtl/l15_csm.v"             \
    "$DV_ROOT/design/chip/tile/l15/rtl/l15_picoencoder.v"     \
    "$DV_ROOT/design/chip/tile/l15/rtl/l15_cpxencoder.v"      \
    "$DV_ROOT/design/chip/tile/l15/rtl/noc3encoder.v"         \
    "$DV_ROOT/design/chip/tile/l15/rtl/noc3buffer.v"          \
    "$DV_ROOT/design/chip/tile/l15/rtl/noc2decoder.v"         \
    "$DV_ROOT/design/chip/tile/l15/rtl/noc1encoder.v"         \
    "$DV_ROOT/design/chip/tile/l15/rtl/noc1buffer.v"          \
    "$DV_ROOT/design/chip/tile/l15/rtl/simplenocbuffer.v"     \
    "$DV_ROOT/design/chip/tile/l15/rtl/pico_decoder.v"        \
    "$DV_ROOT/design/chip/tile/l15/rtl/pcx_decoder.v"         \
    "$DV_ROOT/design/chip/tile/l15/rtl/pcx_buffer.v"          \
    "$DV_ROOT/design/chip/tile/l15/rtl/l15_priority_encoder.v" \
    "$DV_ROOT/design/chip/tile/l15/rtl/l15_home_encoder.v"    \
    "$DV_ROOT/design/chip/tile/l15/rtl/l15_hmc.v"             \
    "$DV_ROOT/design/chip/tile/l15/rtl/sram_wrappers/sram_l15_tag.v"  \
    "$DV_ROOT/design/chip/tile/l15/rtl/sram_wrappers/sram_l15_hmt.v"  \
    "$DV_ROOT/design/chip/tile/l15/rtl/sram_wrappers/sram_l15_data.v" \
    "$DV_ROOT/design/chip/tile/dynamic_node/rtl/dynamic_node_top_wrap.v"          \
    "$DV_ROOT/design/chip/tile/dynamic_node/rtl/dynamic_node_top.v"               \
    "$DV_ROOT/design/chip/tile/dynamic_node/dynamic/rtl/dynamic_output_datapath.v" \
    "$DV_ROOT/design/chip/tile/dynamic_node/dynamic/rtl/dynamic_output_control.v"  \
    "$DV_ROOT/design/chip/tile/dynamic_node/dynamic/rtl/dynamic_input_control.v"   \
    "$DV_ROOT/design/chip/tile/dynamic_node/dynamic/rtl/dynamic_output_top.v"      \
    "$DV_ROOT/design/chip/tile/dynamic_node/dynamic/rtl/dynamic_input_top_4.v"     \
    "$DV_ROOT/design/chip/tile/dynamic_node/dynamic/rtl/dynamic_input_top_16.v"    \
    "$DV_ROOT/design/chip/tile/dynamic_node/dynamic/rtl/dynamic_input_route_request_calc.v" \
    "$DV_ROOT/design/chip/tile/dynamic_node/components/rtl/one_of_five.v"          \
    "$DV_ROOT/design/chip/tile/dynamic_node/components/rtl/one_of_eight.v"         \
    "$DV_ROOT/design/chip/tile/dynamic_node/components/rtl/net_dff.v"              \
    "$DV_ROOT/design/chip/tile/dynamic_node/components/rtl/flip_bus.v"             \
    "$DV_ROOT/design/chip/tile/dynamic_node/components/rtl/bus_compare_equal.v"    \
    "$DV_ROOT/design/chip/tile/dynamic_node/common/rtl/space_avail_top.v"          \
    "$DV_ROOT/design/chip/tile/dynamic_node/common/rtl/network_input_blk_multi_out.v" \
    "$DV_ROOT/design/chip/tile/dynamic_node/rtl/dynamic_node_top_wrap_para.v"      \
    "$DV_ROOT/design/chip/tile/dynamic_node/rtl/dynamic_node_top_para.v"           \
    "$DV_ROOT/design/chip/tile/dynamic_node/dynamic/rtl/dynamic_output_datapath_para.v" \
    "$DV_ROOT/design/chip/tile/dynamic_node/dynamic/rtl/dynamic_output_control_para.v"  \
    "$DV_ROOT/design/chip/tile/dynamic_node/dynamic/rtl/dynamic_input_control_para.v"   \
    "$DV_ROOT/design/chip/tile/dynamic_node/dynamic/rtl/dynamic_output_top_para.v"      \
    "$DV_ROOT/design/chip/tile/dynamic_node/dynamic/rtl/dynamic_input_top_4_para.v"     \
    "$DV_ROOT/design/chip/tile/dynamic_node/dynamic/rtl/dynamic_input_top_16_para.v"    \
    "$DV_ROOT/design/chip/tile/dynamic_node/dynamic/rtl/dynamic_input_route_request_calc_para.v" \
    "$DV_ROOT/design/chip/tile/dynamic_node/components/rtl/one_of_n.v"             \
    "$DV_ROOT/design/chip/tile/dynamic_node/components/rtl/one_of_n_plus_3.v"      \
    "$DV_ROOT/design/chip/tile/fpu/rtl/fpu_arb_wrap.v"        \
    "$DV_ROOT/design/chip/tile/fpu/rtl/fpu.v"                 \
    "$DV_ROOT/design/chip/tile/fpu/rtl/fpu_arb.v"             \
    "$DV_ROOT/design/chip/tile/fpu/rtl/fpu_buf.v"             \
    "$DV_ROOT/design/chip/tile/fpu/rtl/fpu_out.v"             \
    "$DV_ROOT/design/chip/tile/fpu/rtl/fpu_mul.v"             \
    "$DV_ROOT/design/chip/tile/fpu/rtl/fpu_in.v"              \
    "$DV_ROOT/design/chip/tile/fpu/rtl/fpu_div.v"             \
    "$DV_ROOT/design/chip/tile/fpu/rtl/fpu_add.v"             \
    "$DV_ROOT/design/chip/tile/fpu/rtl/fpu_in2_gt_in1_frac.v" \
    "$DV_ROOT/design/chip/tile/fpu/rtl/fpu_denorm_frac.v"     \
    "$DV_ROOT/design/chip/tile/fpu/rtl/fpu_cnt_lead0_64b.v"   \
    "$DV_ROOT/design/chip/tile/fpu/rtl/fpu_cnt_lead0_53b.v"   \
    "$DV_ROOT/design/chip/tile/fpu/rtl/fpu_rptr_min_global.v" \
    "$DV_ROOT/design/chip/tile/fpu/rtl/fpu_rptr_macros.v"     \
    "$DV_ROOT/design/chip/tile/fpu/rtl/fpu_out_dp.v"          \
    "$DV_ROOT/design/chip/tile/fpu/rtl/fpu_out_ctl.v"         \
    "$DV_ROOT/design/chip/tile/fpu/rtl/fpu_mul_frac_dp.v"     \
    "$DV_ROOT/design/chip/tile/fpu/rtl/fpu_mul_exp_dp.v"      \
    "$DV_ROOT/design/chip/tile/fpu/rtl/fpu_mul_ctl.v"         \
    "$DV_ROOT/design/chip/tile/fpu/rtl/fpu_in_dp.v"           \
    "$DV_ROOT/design/chip/tile/fpu/rtl/fpu_in_ctl.v"          \
    "$DV_ROOT/design/chip/tile/fpu/rtl/fpu_div_frac_dp.v"     \
    "$DV_ROOT/design/chip/tile/fpu/rtl/fpu_div_exp_dp.v"      \
    "$DV_ROOT/design/chip/tile/fpu/rtl/fpu_div_ctl.v"         \
    "$DV_ROOT/design/chip/tile/fpu/rtl/fpu_add_frac_dp.v"     \
    "$DV_ROOT/design/chip/tile/fpu/rtl/fpu_add_exp_dp.v"      \
    "$DV_ROOT/design/chip/tile/fpu/rtl/fpu_add_ctl.v"         \
    "$DV_ROOT/design/chip/tile/fpu/rtl/fpu_rptr_groups.v"     \
    "$DV_ROOT/design/chip/tile/fpu/rtl/fpu_in2_gt_in1_3to1.v" \
    "$DV_ROOT/design/chip/tile/fpu/rtl/fpu_in2_gt_in1_3b.v"   \
    "$DV_ROOT/design/chip/tile/fpu/rtl/fpu_in2_gt_in1_2b.v"   \
    "$DV_ROOT/design/chip/tile/fpu/rtl/fpu_denorm_3to1.v"     \
    "$DV_ROOT/design/chip/tile/fpu/rtl/fpu_denorm_3b.v"       \
    "$DV_ROOT/design/chip/tile/fpu/rtl/fpu_cnt_lead0_lvl4.v"  \
    "$DV_ROOT/design/chip/tile/fpu/rtl/fpu_cnt_lead0_lvl3.v"  \
    "$DV_ROOT/design/chip/tile/fpu/rtl/fpu_cnt_lead0_lvl2.v"  \
    "$DV_ROOT/design/chip/tile/fpu/rtl/fpu_cnt_lead0_lvl1.v"  \
    "$DV_ROOT/design/chip/tile/rtap/rtl/rtap.v"               \
    "$DV_ROOT/design/chip/tile/rtap/rtl/rtap_ucb_transmitter.v" \
    "$DV_ROOT/design/chip/tile/rtap/rtl/rtap_ucb_receiver.v"  \
    "$DV_ROOT/design/chip/tile/common/rtl/swrvr_clib.v"       \
    "$DV_ROOT/design/chip/tile/common/rtl/swrvr_dlib.v"       \
    "$DV_ROOT/design/chip/tile/common/rtl/u1.beh.v"           \
    "$DV_ROOT/design/chip/tile/common/rtl/m1.beh.v"           \
    "$DV_ROOT/design/chip/tile/common/rtl/mul64.v"            \
    "$DV_ROOT/design/chip/tile/common/rtl/ucb_bus_out.v"      \
    "$DV_ROOT/design/chip/tile/common/rtl/ucb_bus_in.v"       \
    "$DV_ROOT/design/chip/tile/common/rtl/valrdy_to_credit.v" \
    "$DV_ROOT/design/chip/tile/common/rtl/credit_to_valrdy.v" \
    "$DV_ROOT/design/chip/tile/common/rtl/flat_id_to_xy.v"    \
    "$DV_ROOT/design/chip/tile/common/rtl/xy_to_flat_id.v"    \
    "$DV_ROOT/design/chip/tile/common/rtl/clk_gating_latch.v" \
    "$DV_ROOT/design/chip/tile/common/rtl/test_stub_scan.v"   \
    "$DV_ROOT/design/chip/tile/common/rtl/synchronizer_asr.v" \
    "$DV_ROOT/design/chip/tile/common/rtl/synchronizer_asr_dup.v" \
    "$DV_ROOT/design/chip/tile/common/srams/rtl/bw_r_rf16x160.v"  \
    "$DV_ROOT/design/chip/tile/common/rtl/ucb_flow_2buf.v"    \
    "$DV_ROOT/design/chip/tile/common/rtl/sync_pulse_synchronizer.v" \
    "$DV_ROOT/design/chip/tile/common/rtl/dbl_buf.v"          \
    "$DV_ROOT/design/chip/tile/common/rtl/ucb_flow_spi.v"     \
    "$DV_ROOT/design/chip/tile/common/rtl/test_stub_bist.v"   \
    "$DV_ROOT/design/chip/tile/common/rtl/ucb_flow_jbi.v"     \
    "$DV_ROOT/design/chip/tile/common/rtl/ucb_noflow.v"       \
    "$DV_ROOT/design/chip/tile/common/rtl/cluster_header.v"   \
    "$DV_ROOT/design/chip/tile/common/rtl/cluster_header_ctu.v" \
    "$DV_ROOT/design/chip/tile/sparc/rtl/sparc.v"             \
    "$DV_ROOT/design/chip/tile/sparc/rtl/sparc_core.v"        \
    "$DV_ROOT/design/chip/tile/sparc/rtl/cpx_spc_rpt.v"       \
    "$DV_ROOT/design/chip/tile/sparc/rtl/cpx_spc_buf.v"       \
    "$DV_ROOT/design/chip/tile/sparc/rtl/cfg_asi.v"           \
    "$DV_ROOT/design/chip/tile/sparc/exu/rtl/sparc_exu_wrap.v"  \
    "$DV_ROOT/design/chip/tile/sparc/exu/rtl/sparc_exu.v"     \
    "$DV_ROOT/design/chip/tile/sparc/exu/rtl/sparc_exu_shft.v" \
    "$DV_ROOT/design/chip/tile/sparc/exu/rtl/sparc_exu_rml.v" \
    "$DV_ROOT/design/chip/tile/sparc/exu/rtl/sparc_exu_ecl.v" \
    "$DV_ROOT/design/chip/tile/sparc/exu/rtl/sparc_exu_ecc.v" \
    "$DV_ROOT/design/chip/tile/sparc/exu/rtl/sparc_exu_div.v" \
    "$DV_ROOT/design/chip/tile/sparc/exu/rtl/sparc_exu_byp.v" \
    "$DV_ROOT/design/chip/tile/sparc/exu/rtl/sparc_exu_alu.v" \
    "$DV_ROOT/design/chip/tile/sparc/exu/rtl/sparc_exu_rml_inc3.v" \
    "$DV_ROOT/design/chip/tile/sparc/exu/rtl/sparc_exu_rml_cwp.v"  \
    "$DV_ROOT/design/chip/tile/sparc/exu/rtl/sparc_exu_reg.v"      \
    "$DV_ROOT/design/chip/tile/sparc/exu/rtl/sparc_exu_ecl_wb.v"   \
    "$DV_ROOT/design/chip/tile/sparc/exu/rtl/sparc_exu_ecl_mdqctl.v" \
    "$DV_ROOT/design/chip/tile/sparc/exu/rtl/sparc_exu_ecl_eccctl.v" \
    "$DV_ROOT/design/chip/tile/sparc/exu/rtl/sparc_exu_ecl_divcntl.v" \
    "$DV_ROOT/design/chip/tile/sparc/exu/rtl/sparc_exu_eclccr.v"    \
    "$DV_ROOT/design/chip/tile/sparc/exu/rtl/sparc_exu_eclbyplog_rs1.v" \
    "$DV_ROOT/design/chip/tile/sparc/exu/rtl/sparc_exu_eclbyplog.v" \
    "$DV_ROOT/design/chip/tile/sparc/exu/rtl/sparc_exu_ecc_dec.v"   \
    "$DV_ROOT/design/chip/tile/sparc/exu/rtl/sparc_exu_div_yreg.v"  \
    "$DV_ROOT/design/chip/tile/sparc/exu/rtl/sparc_exu_div_32eql.v" \
    "$DV_ROOT/design/chip/tile/sparc/exu/rtl/sparc_exu_byp_eccgen.v" \
    "$DV_ROOT/design/chip/tile/sparc/exu/rtl/sparc_exu_alu_16eql.v" \
    "$DV_ROOT/design/chip/tile/sparc/exu/rtl/sparc_exu_aluzcmp64.v" \
    "$DV_ROOT/design/chip/tile/sparc/exu/rtl/sparc_exu_alulogic.v"  \
    "$DV_ROOT/design/chip/tile/sparc/exu/rtl/sparc_exu_aluaddsub.v" \
    "$DV_ROOT/design/chip/tile/sparc/exu/rtl/sparc_exu_rndrob.v"    \
    "$DV_ROOT/design/chip/tile/sparc/exu/rtl/sparc_exu_ecl_cnt6.v"  \
    "$DV_ROOT/design/chip/tile/sparc/exu/rtl/sparc_exu_eclcomp7.v"  \
    "$DV_ROOT/design/chip/tile/sparc/exu/rtl/sparc_exu_aluspr.v"    \
    "$DV_ROOT/design/chip/tile/sparc/exu/rtl/sparc_exu_aluor32.v"   \
    "$DV_ROOT/design/chip/tile/sparc/exu/rtl/sparc_exu_aluadder64.v" \
    "$DV_ROOT/design/chip/tile/sparc/exu/bw_r_irf/rtl/bw_r_irf_wrap.v" \
    "$DV_ROOT/design/chip/tile/sparc/exu/bw_r_irf/rtl/bw_r_irf.v"  \
    "$DV_ROOT/design/chip/tile/sparc/exu/bw_r_irf/bw_r_irf_register8/rtl/bw_r_irf_register8.v" \
    "$DV_ROOT/design/chip/tile/sparc/exu/bw_r_irf/bw_r_irf_register16/rtl/bw_r_irf_register16.v" \
    "$DV_ROOT/design/chip/tile/sparc/exu/bw_r_irf/common/rtl/bw_r_irf_register.v" \
    "$DV_ROOT/design/chip/tile/sparc/ffu/rtl/sparc_ffu_nospu_wrap.v" \
    "$DV_ROOT/design/chip/tile/sparc/ffu/rtl/sparc_ffu.v"      \
    "$DV_ROOT/design/chip/tile/sparc/ffu/rtl/sparc_ffu_vis.v"  \
    "$DV_ROOT/design/chip/tile/sparc/ffu/rtl/sparc_ffu_dp.v"   \
    "$DV_ROOT/design/chip/tile/sparc/ffu/rtl/sparc_ffu_ctl.v"  \
    "$DV_ROOT/design/chip/tile/sparc/ffu/rtl/sparc_ffu_part_add32.v" \
    "$DV_ROOT/design/chip/tile/sparc/ffu/rtl/sparc_ffu_ctl_visctl.v" \
    "$DV_ROOT/design/chip/tile/sparc/ifu/rtl/sparc_ifu_nospu_wrap.v" \
    "$DV_ROOT/design/chip/tile/sparc/ifu/rtl/sparc_ifu.v"      \
    "$DV_ROOT/design/chip/tile/sparc/ifu/rtl/sparc_ifu_wseldp.v" \
    "$DV_ROOT/design/chip/tile/sparc/ifu/rtl/sparc_ifu_swl.v"  \
    "$DV_ROOT/design/chip/tile/sparc/ifu/rtl/sparc_ifu_sscan.v" \
    "$DV_ROOT/design/chip/tile/sparc/ifu/rtl/sparc_ifu_invctl.v" \
    "$DV_ROOT/design/chip/tile/sparc/ifu/rtl/sparc_ifu_imd.v"  \
    "$DV_ROOT/design/chip/tile/sparc/ifu/rtl/sparc_ifu_ifqdp.v" \
    "$DV_ROOT/design/chip/tile/sparc/ifu/rtl/sparc_ifu_ifqctl.v" \
    "$DV_ROOT/design/chip/tile/sparc/ifu/rtl/sparc_ifu_fdp.v"  \
    "$DV_ROOT/design/chip/tile/sparc/ifu/rtl/sparc_ifu_fcl.v"  \
    "$DV_ROOT/design/chip/tile/sparc/ifu/rtl/sparc_ifu_errdp.v" \
    "$DV_ROOT/design/chip/tile/sparc/ifu/rtl/sparc_ifu_errctl.v" \
    "$DV_ROOT/design/chip/tile/sparc/ifu/rtl/sparc_ifu_dec.v"  \
    "$DV_ROOT/design/chip/tile/sparc/ifu/rtl/sparc_ifu_dcl.v"  \
    "$DV_ROOT/design/chip/tile/sparc/ifu/rtl/sparc_ifu_thrfsm.v" \
    "$DV_ROOT/design/chip/tile/sparc/ifu/rtl/sparc_ifu_thrcmpl.v" \
    "$DV_ROOT/design/chip/tile/sparc/ifu/rtl/sparc_ifu_swpla.v" \
    "$DV_ROOT/design/chip/tile/sparc/ifu/rtl/sparc_ifu_rndrob.v" \
    "$DV_ROOT/design/chip/tile/sparc/ifu/rtl/sparc_ifu_par34.v" \
    "$DV_ROOT/design/chip/tile/sparc/ifu/rtl/sparc_ifu_par32.v" \
    "$DV_ROOT/design/chip/tile/sparc/ifu/rtl/sparc_ifu_par16.v" \
    "$DV_ROOT/design/chip/tile/sparc/ifu/rtl/sparc_ifu_milfsm.v" \
    "$DV_ROOT/design/chip/tile/sparc/ifu/rtl/sparc_ifu_lru4.v" \
    "$DV_ROOT/design/chip/tile/sparc/ifu/rtl/sparc_ifu_lfsr5.v" \
    "$DV_ROOT/design/chip/tile/sparc/ifu/rtl/sparc_ifu_incr46.v" \
    "$DV_ROOT/design/chip/tile/sparc/ifu/rtl/sparc_ifu_esl.v"  \
    "$DV_ROOT/design/chip/tile/sparc/ifu/rtl/sparc_ifu_ctr5.v" \
    "$DV_ROOT/design/chip/tile/sparc/ifu/rtl/sparc_ifu_cmp35.v" \
    "$DV_ROOT/design/chip/tile/sparc/ifu/rtl/sparc_ifu_esl_stsm.v"    \
    "$DV_ROOT/design/chip/tile/sparc/ifu/rtl/sparc_ifu_esl_shiftreg.v" \
    "$DV_ROOT/design/chip/tile/sparc/ifu/rtl/sparc_ifu_esl_rtsm.v"    \
    "$DV_ROOT/design/chip/tile/sparc/ifu/rtl/sparc_ifu_esl_lfsr.v"    \
    "$DV_ROOT/design/chip/tile/sparc/ifu/rtl/sparc_ifu_esl_htsm.v"    \
    "$DV_ROOT/design/chip/tile/sparc/ifu/rtl/sparc_ifu_esl_counter.v" \
    "$DV_ROOT/design/chip/tile/sparc/ifu/rtl/sparc_ifu_esl_fsm.v"     \
    "$DV_ROOT/design/chip/tile/sparc/lsu/rtl/lsu_nospu_wrap.v" \
    "$DV_ROOT/design/chip/tile/sparc/lsu/rtl/lsu.v"            \
    "$DV_ROOT/design/chip/tile/sparc/lsu/rtl/lsu_tlbdp.v"      \
    "$DV_ROOT/design/chip/tile/sparc/lsu/rtl/lsu_tagdp.v"      \
    "$DV_ROOT/design/chip/tile/sparc/lsu/rtl/lsu_stb_rwdp.v"   \
    "$DV_ROOT/design/chip/tile/sparc/lsu/rtl/lsu_stb_rwctl.v"  \
    "$DV_ROOT/design/chip/tile/sparc/lsu/rtl/lsu_stb_ctldp.v"  \
    "$DV_ROOT/design/chip/tile/sparc/lsu/rtl/lsu_stb_ctl.v"    \
    "$DV_ROOT/design/chip/tile/sparc/lsu/rtl/lsu_qdp2.v"       \
    "$DV_ROOT/design/chip/tile/sparc/lsu/rtl/lsu_qdp1.v"       \
    "$DV_ROOT/design/chip/tile/sparc/lsu/rtl/lsu_qctl2.v"      \
    "$DV_ROOT/design/chip/tile/sparc/lsu/rtl/lsu_qctl1.v"      \
    "$DV_ROOT/design/chip/tile/sparc/lsu/rtl/lsu_excpctl.v"    \
    "$DV_ROOT/design/chip/tile/sparc/lsu/rtl/lsu_dctldp.v"     \
    "$DV_ROOT/design/chip/tile/sparc/lsu/rtl/lsu_dctl.v"       \
    "$DV_ROOT/design/chip/tile/sparc/lsu/rtl/lsu_dcdp.v"       \
    "$DV_ROOT/design/chip/tile/sparc/lsu/rtl/lsu_rrobin_picker2.v" \
    "$DV_ROOT/design/chip/tile/sparc/lsu/rtl/lsu_pcx_qmon.v"   \
    "$DV_ROOT/design/chip/tile/sparc/lsu/rtl/lsu_dc_parity_gen.v" \
    "$DV_ROOT/design/chip/tile/sparc/lsu/rtl/lsu_dcache_lfsr.v" \
    "$DV_ROOT/design/chip/tile/sparc/lsu/rtl/lsu_asi_decode.v" \
    "$DV_ROOT/design/chip/tile/sparc/mul/rtl/sparc_mul_top_nospu_wrap.v" \
    "$DV_ROOT/design/chip/tile/sparc/mul/rtl/sparc_mul_top.v"  \
    "$DV_ROOT/design/chip/tile/sparc/mul/rtl/sparc_mul_dp.v"   \
    "$DV_ROOT/design/chip/tile/sparc/mul/rtl/sparc_mul_cntl.v" \
    "$DV_ROOT/design/chip/tile/sparc/tlu/rtl/tlu_nospu_wrap.v" \
    "$DV_ROOT/design/chip/tile/sparc/tlu/rtl/tlu.v"            \
    "$DV_ROOT/design/chip/tile/sparc/tlu/rtl/tlu_tdp.v"        \
    "$DV_ROOT/design/chip/tile/sparc/tlu/rtl/tlu_tcl.v"        \
    "$DV_ROOT/design/chip/tile/sparc/tlu/rtl/tlu_pib.v"        \
    "$DV_ROOT/design/chip/tile/sparc/tlu/rtl/tlu_mmu_dp.v"     \
    "$DV_ROOT/design/chip/tile/sparc/tlu/rtl/tlu_mmu_ctl.v"    \
    "$DV_ROOT/design/chip/tile/sparc/tlu/rtl/tlu_misctl.v"     \
    "$DV_ROOT/design/chip/tile/sparc/tlu/rtl/tlu_incr64.v"     \
    "$DV_ROOT/design/chip/tile/sparc/tlu/rtl/tlu_hyperv.v"     \
    "$DV_ROOT/design/chip/tile/sparc/tlu/rtl/sparc_tlu_intdp.v" \
    "$DV_ROOT/design/chip/tile/sparc/tlu/rtl/sparc_tlu_intctl.v" \
    "$DV_ROOT/design/chip/tile/sparc/tlu/rtl/tlu_rrobin_picker.v" \
    "$DV_ROOT/design/chip/tile/sparc/tlu/rtl/tlu_prencoder16.v" \
    "$DV_ROOT/design/chip/tile/sparc/tlu/rtl/tlu_addern_32.v"  \
    "$DV_ROOT/design/chip/tile/sparc/tlu/rtl/sparc_tlu_zcmp64.v" \
    "$DV_ROOT/design/chip/tile/sparc/tlu/rtl/sparc_tlu_penc64.v" \
    "$DV_ROOT/design/chip/tile/sparc/tlu/rtl/sparc_tlu_dec64.v" \
    "$DV_ROOT/design/chip/tile/sparc/srams/rtl/bw_r_dtlb.v"    \
    "$DV_ROOT/design/chip/tile/sparc/srams/rtl/bw_r_itlb.v"    \
    "$DV_ROOT/design/chip/tile/sparc/srams/rtl/bw_r_ict.v"     \
    "$DV_ROOT/design/chip/tile/sparc/srams/rtl/bw_r_icd.v"     \
    "$DV_ROOT/design/chip/tile/sparc/srams/rtl/bw_r_dct.v"     \
    "$DV_ROOT/design/chip/tile/sparc/srams/rtl/bw_r_dcd.v"     \
    "$DV_ROOT/design/chip/tile/sparc/srams/rtl/bw_r_scm.v"     \
    "$DV_ROOT/design/chip/tile/sparc/srams/rtl/bw_r_frf.v"     \
    "$DV_ROOT/design/chip/tile/sparc/srams/rtl/bw_r_rf32x80.v" \
    "$DV_ROOT/design/chip/tile/sparc/srams/rtl/bw_r_rf32x152b.v" \
    "$DV_ROOT/design/chip/tile/sparc/srams/rtl/sram_l1d_val.v" \
    "$DV_ROOT/design/chip/tile/sparc/srams/rtl/sram_l1i_val.v" \
    "$DV_ROOT/design/chip/tile/sparc/srams/rtl/sram_wrappers/sram_1rw_128x78.v" \
    "$DV_ROOT/design/chip/tile/sparc/srams/rtl/sram_wrappers/sram_l1d_data.v"   \
    "$DV_ROOT/design/chip/tile/sparc/srams/rtl/sram_wrappers/sram_l1d_tag.v"    \
    "$DV_ROOT/design/chip/tile/sparc/srams/rtl/sram_wrappers/sram_l1i_data.v"   \
    "$DV_ROOT/design/chip/tile/sparc/srams/rtl/sram_wrappers/sram_l1i_tag.v"    \
]

# --- Arquivos do testbench ---
# manycore_top.v e gerado pelo PyHP a partir de manycore_top.v.pyv
set ALL_TB_FILES [list \
    "$DV_ROOT/verif/env/manycore/manycore_top.v"  \
    "$DV_ROOT/verif/env/manycore/fake_pll.v"      \
    "$DV_ROOT/verif/env/manycore/fake_uart.v"     \
]

puts "INFO: config.tcl carregado - $NUM_TILES nucleo(s) \[$X_TILES x $Y_TILES\]"
puts "INFO: PITON_ROOT = $PITON_ROOT"
puts "INFO: DV_ROOT    = $DV_ROOT"
