# =============================================================================
# OpenPiton - Configuracao de Waveform para 2 Nucleos (2x1)
# Arquivo: wave.tcl
#
# Hierarquia esperada (verificar no Object Browser apos elaboracao):
#
#   manycore_top                         <- TB top (manycore_top.v)
#   └─ dut                               <- instancia de system (system.v)
#      └─ chip                           <- instancia de chip (chip.v)
#         ├─ tile_x0_y0                  <- Nucleo 0 (tile 0 em x=0,y=0)
#         │  ├─ sparc_core0  ou  sparc   <- nucleo SPARC (sparc.v)
#         │  │  ├─ ifu                   <- Instruction Fetch Unit
#         │  │  ├─ exu                   <- Execution Unit
#         │  │  └─ lsu                   <- Load/Store Unit
#         │  └─ l15_wrap                 <- L1.5 cache
#         └─ tile_x1_y0                  <- Nucleo 1 (tile 1 em x=1,y=0)
#
# ATENCAO: Os nomes de instancias sao gerados pelo PyHP e podem variar.
#   Se algum sinal nao aparecer:
#   1. No Vivado: View > Objects ou Scope
#   2. Navegue ate o modulo desejado
#   3. Arraste os sinais para a janela Waveform
#   4. Ajuste os caminhos abaixo conforme o que voce vir na hierarquia
#
# Para recarregar este arquivo: source wave.tcl
# =============================================================================

# Remove todas as ondas existentes
remove_wave -of [get_waves *] -quiet

# =============================================================================
# GRUPO 1: Clocks e Resets
# =============================================================================
create_wave_config
add_wave_group "Clocks_Resets"

# Clocks do testbench
add_wave -into Clocks_Resets -radix hex /manycore_top/core_ref_clk
add_wave -into Clocks_Resets -radix hex /manycore_top/io_clk
add_wave -into Clocks_Resets -radix hex /manycore_top/sys_rst_n

# Clock e reset no nivel do chip (verificar nome da instancia)
add_wave -into Clocks_Resets -radix hex /manycore_top/dut/core_ref_clk
add_wave -into Clocks_Resets -radix hex /manycore_top/dut/sys_rst_n

# =============================================================================
# GRUPO 2: Nucleo 0 - Pipeline SPARC (Tile x=0, y=0)
# =============================================================================
add_wave_group "Nucleo_0_Pipeline"

# IFU - Instruction Fetch Unit
# pc_s: PC no estagio S (fetch)
add_wave -into Nucleo_0_Pipeline -radix hex /manycore_top/dut/chip/tile_x0_y0/sparc_core0/ifu/fdp/pc_s
# Instrucao buscada
add_wave -into Nucleo_0_Pipeline -radix hex /manycore_top/dut/chip/tile_x0_y0/sparc_core0/ifu/fdp/inst_s
# IFU valida buscando instrucao
add_wave -into Nucleo_0_Pipeline -radix bin /manycore_top/dut/chip/tile_x0_y0/sparc_core0/ifu/fcl/ifu_fetch_s
# Fetch stall
add_wave -into Nucleo_0_Pipeline -radix bin /manycore_top/dut/chip/tile_x0_y0/sparc_core0/ifu/fcl/stall_s1

# EXU - Execution Unit
# Resultado da ALU
add_wave -into Nucleo_0_Pipeline -radix hex /manycore_top/dut/chip/tile_x0_y0/sparc_core0/exu/alu/byp_alu_rcc_e

# LSU - Load/Store Unit
# Endereco de memoria
add_wave -into Nucleo_0_Pipeline -radix hex /manycore_top/dut/chip/tile_x0_y0/sparc_core0/lsu/lsu/lsu_exu_dfill_vld_w
# Load/Store valid
add_wave -into Nucleo_0_Pipeline -radix bin /manycore_top/dut/chip/tile_x0_y0/sparc_core0/lsu/lsu/lsu_inst_vld_w

# =============================================================================
# GRUPO 3: Nucleo 0 - Cache L15 (L1.5)
# =============================================================================
add_wave_group "Nucleo_0_L15"

# Requisicao do processador para L15
add_wave -into Nucleo_0_L15 -radix bin /manycore_top/dut/chip/tile_x0_y0/l15_wrap/transducer/pcx_req_squash_d1
# L15 -> NoC1 (requisicoes de miss)
add_wave -into Nucleo_0_L15 -radix bin /manycore_top/dut/chip/tile_x0_y0/l15_wrap/l15/noc1_buf_val
add_wave -into Nucleo_0_L15 -radix hex /manycore_top/dut/chip/tile_x0_y0/l15_wrap/l15/noc1_buf_data
# NoC2 -> L15 (resposta do L2)
add_wave -into Nucleo_0_L15 -radix bin /manycore_top/dut/chip/tile_x0_y0/l15_wrap/l15/noc2_valid
add_wave -into Nucleo_0_L15 -radix hex /manycore_top/dut/chip/tile_x0_y0/l15_wrap/l15/noc2_data

# =============================================================================
# GRUPO 4: Nucleo 1 - Pipeline SPARC (Tile x=1, y=0)
# =============================================================================
add_wave_group "Nucleo_1_Pipeline"

add_wave -into Nucleo_1_Pipeline -radix hex /manycore_top/dut/chip/tile_x1_y0/sparc_core0/ifu/fdp/pc_s
add_wave -into Nucleo_1_Pipeline -radix hex /manycore_top/dut/chip/tile_x1_y0/sparc_core0/ifu/fdp/inst_s
add_wave -into Nucleo_1_Pipeline -radix bin /manycore_top/dut/chip/tile_x1_y0/sparc_core0/ifu/fcl/ifu_fetch_s
add_wave -into Nucleo_1_Pipeline -radix bin /manycore_top/dut/chip/tile_x1_y0/sparc_core0/ifu/fcl/stall_s1
add_wave -into Nucleo_1_Pipeline -radix hex /manycore_top/dut/chip/tile_x1_y0/sparc_core0/exu/alu/byp_alu_rcc_e
add_wave -into Nucleo_1_Pipeline -radix bin /manycore_top/dut/chip/tile_x1_y0/sparc_core0/lsu/lsu/lsu_inst_vld_w

# =============================================================================
# GRUPO 5: Nucleo 1 - Cache L15
# =============================================================================
add_wave_group "Nucleo_1_L15"

add_wave -into Nucleo_1_L15 -radix bin /manycore_top/dut/chip/tile_x1_y0/l15_wrap/l15/noc1_buf_val
add_wave -into Nucleo_1_L15 -radix hex /manycore_top/dut/chip/tile_x1_y0/l15_wrap/l15/noc1_buf_data
add_wave -into Nucleo_1_L15 -radix bin /manycore_top/dut/chip/tile_x1_y0/l15_wrap/l15/noc2_valid
add_wave -into Nucleo_1_L15 -radix hex /manycore_top/dut/chip/tile_x1_y0/l15_wrap/l15/noc2_data

# =============================================================================
# GRUPO 6: NoC entre os 2 nucleos
# Redes de interconexao: NoC1 (req), NoC2 (resp), NoC3 (ack/writeback)
# =============================================================================
add_wave_group "NoC_Inter_Tiles"

# NoC1: Tile0 -> Tile1 (requisicoes de coerencia)
add_wave -into NoC_Inter_Tiles -radix bin /manycore_top/dut/chip/tile_x0_y0/dynamic_node_top_wrap/dyn/noc1_in_val
add_wave -into NoC_Inter_Tiles -radix hex /manycore_top/dut/chip/tile_x0_y0/dynamic_node_top_wrap/dyn/noc1_in_data
add_wave -into NoC_Inter_Tiles -radix bin /manycore_top/dut/chip/tile_x0_y0/dynamic_node_top_wrap/dyn/noc1_in_rdy

# NoC1: Tile1 -> Tile0
add_wave -into NoC_Inter_Tiles -radix bin /manycore_top/dut/chip/tile_x1_y0/dynamic_node_top_wrap/dyn/noc1_in_val
add_wave -into NoC_Inter_Tiles -radix hex /manycore_top/dut/chip/tile_x1_y0/dynamic_node_top_wrap/dyn/noc1_in_data
add_wave -into NoC_Inter_Tiles -radix bin /manycore_top/dut/chip/tile_x1_y0/dynamic_node_top_wrap/dyn/noc1_in_rdy

# NoC2: respostas
add_wave -into NoC_Inter_Tiles -radix bin /manycore_top/dut/chip/tile_x0_y0/dynamic_node_top_wrap/dyn/noc2_in_val
add_wave -into NoC_Inter_Tiles -radix hex /manycore_top/dut/chip/tile_x0_y0/dynamic_node_top_wrap/dyn/noc2_in_data
add_wave -into NoC_Inter_Tiles -radix bin /manycore_top/dut/chip/tile_x1_y0/dynamic_node_top_wrap/dyn/noc2_in_val
add_wave -into NoC_Inter_Tiles -radix hex /manycore_top/dut/chip/tile_x1_y0/dynamic_node_top_wrap/dyn/noc2_in_data

# NoC3: writebacks/acks
add_wave -into NoC_Inter_Tiles -radix bin /manycore_top/dut/chip/tile_x0_y0/dynamic_node_top_wrap/dyn/noc3_in_val
add_wave -into NoC_Inter_Tiles -radix hex /manycore_top/dut/chip/tile_x0_y0/dynamic_node_top_wrap/dyn/noc3_in_data
add_wave -into NoC_Inter_Tiles -radix bin /manycore_top/dut/chip/tile_x1_y0/dynamic_node_top_wrap/dyn/noc3_in_val
add_wave -into NoC_Inter_Tiles -radix hex /manycore_top/dut/chip/tile_x1_y0/dynamic_node_top_wrap/dyn/noc3_in_data

# =============================================================================
# GRUPO 7: Cache L2 - Nucleo 0
# O L2 e distribuido: cada tile tem seu proprio L2
# =============================================================================
add_wave_group "L2_Nucleo_0"

# Pipeline 1 do L2 (acesso normal)
add_wave -into L2_Nucleo_0 -radix bin /manycore_top/dut/chip/tile_x0_y0/l2/pipe1/ctrl/l2_pipe1_valid_S1
add_wave -into L2_Nucleo_0 -radix hex /manycore_top/dut/chip/tile_x0_y0/l2/pipe1/dpath/addr_S1
add_wave -into L2_Nucleo_0 -radix bin /manycore_top/dut/chip/tile_x0_y0/l2/pipe1/ctrl/l2_tag_hit_S1

# Pipeline 2 do L2 (miss handling)
add_wave -into L2_Nucleo_0 -radix bin /manycore_top/dut/chip/tile_x0_y0/l2/pipe2/ctrl/l2_pipe2_valid_S1
add_wave -into L2_Nucleo_0 -radix hex /manycore_top/dut/chip/tile_x0_y0/l2/pipe2/dpath/addr_S1

# MSHR - Miss Status Holding Registers
add_wave -into L2_Nucleo_0 -radix hex /manycore_top/dut/chip/tile_x0_y0/l2/mshr_wrap/mshr/mshr_pending_S1

# =============================================================================
# GRUPO 8: Cache L2 - Nucleo 1
# =============================================================================
add_wave_group "L2_Nucleo_1"

add_wave -into L2_Nucleo_1 -radix bin /manycore_top/dut/chip/tile_x1_y0/l2/pipe1/ctrl/l2_pipe1_valid_S1
add_wave -into L2_Nucleo_1 -radix hex /manycore_top/dut/chip/tile_x1_y0/l2/pipe1/dpath/addr_S1
add_wave -into L2_Nucleo_1 -radix bin /manycore_top/dut/chip/tile_x1_y0/l2/pipe1/ctrl/l2_tag_hit_S1
add_wave -into L2_Nucleo_1 -radix bin /manycore_top/dut/chip/tile_x1_y0/l2/pipe2/ctrl/l2_pipe2_valid_S1
add_wave -into L2_Nucleo_1 -radix hex /manycore_top/dut/chip/tile_x1_y0/l2/mshr_wrap/mshr/mshr_pending_S1

# =============================================================================
# Ajusta escala de tempo e posiciona no inicio
# =============================================================================
set_property needs_save false [get_wave_configs]
wave zoom full

puts "INFO: wave.tcl carregado - [llength [get_waves *]] sinais adicionados"
puts ""
puts "NOTA: Se sinais aparecerem em vermelho (nao encontrados):"
puts "  1. Abra View > Objects e navegue pela hierarquia"
puts "  2. Verifique os nomes de instancia em chip.v (gerado pelo PyHP)"
puts "  3. Ajuste os caminhos em wave.tcl conforme necessario"
