# =============================================================================
# OpenPiton - Script de Simulacao Vivado para 2 Nucleos (2x1)  [Windows]
# Arquivo: run.tcl
#
# Como usar (no Vivado TCL Console):
#   source {C:/Users/rafae/Documents/openpiton/openpiton/vivado_sim_2core/run.tcl}
#
# Pre-requisitos:
#   - Python 3 instalado e no PATH do Windows
#   - Vivado 2018.2 ou superior
#
# O script detecta e executa o preprocessing PyHP automaticamente.
# Nao e necessario WSL ou Linux.
# =============================================================================

set SCRIPT_DIR [file dirname [file normalize [info script]]]

# --- 1. Carrega configuracoes ---
source [file join $SCRIPT_DIR config.tcl]

# =============================================================================
# Proc: encontra o executavel Python no Windows
# =============================================================================
proc find_python {} {
    foreach py_name {python python3 py} {
        if {![catch {exec $py_name --version} ver]} {
            puts "INFO: Python encontrado: $py_name ($ver)"
            return $py_name
        }
    }
    error "Python nao encontrado no PATH.\nInstale Python 3 em https://www.python.org e marque 'Add Python to PATH'."
}

# =============================================================================
# Proc: executa PyHP preprocessing de um arquivo .pyv -> .v/.h
# =============================================================================
proc run_pyhp {python_cmd pyhp_script in_file out_file} {
    # Normaliza caminhos para o sistema operacional atual
    set in_file  [file nativename $in_file]
    set out_file [file nativename $out_file]
    set pyhp_script [file nativename $pyhp_script]

    puts "INFO: Preprocessando [file tail $in_file] ..."

    if {[catch {set conteudo [exec $python_cmd $pyhp_script $in_file]} err]} {
        error "Erro no PyHP ao processar $in_file:\n$err"
    }

    # Garante que o diretorio de saida existe
    file mkdir [file dirname $out_file]

    # Escreve resultado (usa encoding UTF-8 para compatibilidade)
    set fd [open $out_file w]
    fconfigure $fd -encoding utf-8
    puts $fd $conteudo
    close $fd

    puts "INFO: Gerado: $out_file"
}

# =============================================================================
# Proc: executa todo o preprocessing necessario para NUM_TILES tiles
# =============================================================================
proc run_all_preprocessing {python_cmd pyhp_script dv_root num_tiles x_tiles y_tiles} {
    # Configura variaveis de ambiente que pyhp.py le via os.environ
    set ::env(PITON_NUM_TILES) $num_tiles
    set ::env(PITON_X_TILES)   $x_tiles
    set ::env(PITON_Y_TILES)   $y_tiles
    set ::env(PITON_ROOT)      [file dirname $dv_root]

    set arquivos_pyv [list \
        [list "$dv_root/design/include/define.h.pyv"              \
              "$dv_root/design/include/define.h"]                  \
        [list "$dv_root/design/chip/rtl/chip.v.pyv"               \
              "$dv_root/design/chip/rtl/chip.v"]                   \
        [list "$dv_root/verif/env/manycore/manycore_top.v.pyv"    \
              "$dv_root/verif/env/manycore/manycore_top.v"]        \
    ]

    foreach par $arquivos_pyv {
        set in  [lindex $par 0]
        set out [lindex $par 1]
        if {![file exists $in]} {
            error "Arquivo PyHP nao encontrado: $in"
        }
        run_pyhp $python_cmd $pyhp_script $in $out
    }

    # define.tmp.h: 136 arquivos do design fazem `include "define.tmp.h"
    # No fluxo sims normal este arquivo e gerado no MODEL_DIR com o mesmo
    # conteudo de define.h. Precisamos copia-lo para o diretorio de includes.
    set define_h     "$dv_root/design/include/define.h"
    set define_tmp_h "$dv_root/design/include/define.tmp.h"
    puts "INFO: Gerando define.tmp.h ..."
    file copy -force $define_h $define_tmp_h
    puts "INFO: Gerado: $define_tmp_h"

    puts "INFO: Preprocessing concluido para $num_tiles nucleo(s)."
}

# --- 2. Preprocessing PyHP ---
set PYHP_SCRIPT [file join $DV_ROOT tools bin pyhp.py]

# Verifica se os arquivos gerados ja existem (evita re-processar)
set PREPROC_REQUIRED [list \
    [file join $DV_ROOT design include define.h]             \
    [file join $DV_ROOT design include define.tmp.h]         \
    [file join $DV_ROOT design chip rtl chip.v]              \
    [file join $DV_ROOT verif env manycore manycore_top.v]   \
]

set precisa_preprocessar 0
foreach f $PREPROC_REQUIRED {
    if {![file exists $f]} {
        set precisa_preprocessar 1
        break
    }
}

if {$precisa_preprocessar} {
    puts "INFO: Arquivos PyHP nao encontrados. Iniciando preprocessing automatico ..."

    if {![file exists $PYHP_SCRIPT]} {
        error "pyhp.py nao encontrado em: $PYHP_SCRIPT\nVerifique se PITON_ROOT esta correto: $PITON_ROOT"
    }

    set python_cmd [find_python]
    run_all_preprocessing $python_cmd $PYHP_SCRIPT $DV_ROOT $NUM_TILES $X_TILES $Y_TILES
} else {
    puts "INFO: Arquivos PyHP ja existem - pulando preprocessing."
    puts "INFO: Para forciar reprocessamento: delete os arquivos .h e .v gerados e re-execute."
}

# --- 3. Cria diretorio de saida ---
file mkdir $MODEL_DIR
file mkdir $PROJECT_DIR

# --- 4. Cria projeto Vivado ---
puts "INFO: Criando projeto $PROJECT_NAME em $PROJECT_DIR ..."
create_project -force $PROJECT_NAME $PROJECT_DIR -part xc7vx485tffg1761-2

# --- 5. Configura propriedades do projeto ---
set proj [get_projects $PROJECT_NAME]
set_property "default_lib"        "xil_defaultlib" $proj
set_property "simulator_language" "Mixed"          $proj
set_property "target_language"    "Verilog"        $proj
set_property "target_simulator"   "XSim"           $proj

# --- 6. Adiciona arquivos de include (headers globais) ---
puts "INFO: Adicionando headers globais ..."
set inc_ok {}
foreach f $ALL_INC_FILES {
    if {[file exists $f]} {
        lappend inc_ok [file nativename $f]
    } else {
        puts "AVISO: Header nao encontrado: $f"
    }
}
if {[llength $inc_ok] > 0} {
    add_files -norecurse -fileset [get_filesets sources_1] $inc_ok
    foreach f $inc_ok {
        set fobj [get_files -of_objects [get_filesets sources_1] $f]
        set_property "file_type"         "Verilog Header" $fobj
        set_property "is_global_include" "1"              $fobj
        set_property "library"           "xil_defaultlib" $fobj
    }
}

# --- 7. Adiciona arquivos RTL do design ---
puts "INFO: Adicionando fontes RTL ..."
set rtl_ok {}
foreach f $ALL_RTL_FILES {
    if {[file exists $f]} {
        lappend rtl_ok [file nativename $f]
    } else {
        puts "AVISO: Arquivo RTL nao encontrado: $f"
    }
}
if {[llength $rtl_ok] > 0} {
    add_files -norecurse -fileset [get_filesets sources_1] $rtl_ok
    foreach f $rtl_ok {
        set fobj [get_files -of_objects [get_filesets sources_1] $f]
        set_property "file_type" "Verilog"        $fobj
        set_property "library"   "xil_defaultlib" $fobj
    }
}

# --- 8. Adiciona arquivos do testbench ---
puts "INFO: Adicionando testbench ..."
set tb_ok {}
foreach f $ALL_TB_FILES {
    if {[file exists $f]} {
        lappend tb_ok [file nativename $f]
    } else {
        puts "AVISO: Arquivo de testbench nao encontrado: $f"
    }
}
if {[llength $tb_ok] > 0} {
    add_files -norecurse -fileset [get_filesets sim_1] $tb_ok
    foreach f $tb_ok {
        set fobj [get_files -of_objects [get_filesets sim_1] $f]
        set_property "file_type" "Verilog"        $fobj
        set_property "library"   "xil_defaultlib" $fobj
    }
}

# --- 9. Configura fileset de simulacao (sim_1) ---
puts "INFO: Configurando fileset de simulacao ..."
set sim_fs [get_filesets sim_1]

# Converte caminhos de include para formato nativo Windows
set inc_dirs_native {}
foreach d $ALL_INC_DIRS {
    lappend inc_dirs_native [file nativename $d]
}

set_property "top"              $SIM_TOP              $sim_fs
set_property "include_dirs"     $inc_dirs_native      $sim_fs
set_property "verilog_define"   $ALL_VERILOG_DEFINES  $sim_fs

# Configuracoes do XSim
set_property "xsim.simulate.runtime"         $SIM_RUNTIME  $sim_fs
set_property "xsim.simulate.log_all_signals" "true"        $sim_fs
set_property "xsim.simulate.wdb"             [file nativename "$MODEL_DIR/${PROJECT_NAME}.wdb"] $sim_fs

# Configura fontes do design (sources_1)
set src_fs [get_filesets sources_1]
set_property "top"            $SIM_TOP             $src_fs
set_property "include_dirs"   $inc_dirs_native     $src_fs
set_property "verilog_define" $ALL_VERILOG_DEFINES $src_fs

# --- 10. Lanca simulacao ---
puts "INFO: Lancando simulacao (elaboracao + simulacao) ..."
puts "INFO: Top: $SIM_TOP | Runtime: $SIM_RUNTIME"
puts "INFO: Defines: $ALL_VERILOG_DEFINES"
puts ""

launch_simulation -simset sim_1 -mode behavioral

# --- 11. Carrega configuracao de waveform ---
set wave_tcl [file join $SCRIPT_DIR wave.tcl]
if {[file exists $wave_tcl]} {
    puts "INFO: Carregando wave.tcl ..."
    source $wave_tcl
} else {
    puts "AVISO: wave.tcl nao encontrado. Adicionando todos os sinais ..."
    add_wave -r /
}

# --- 12. Executa simulacao ---
puts "INFO: Executando simulacao por $SIM_RUNTIME ..."
run $SIM_RUNTIME

puts ""
puts "INFO: ====================================================="
puts "INFO: Simulacao concluida."
puts "INFO: WDB salvo em: $MODEL_DIR\\${PROJECT_NAME}.wdb"
puts "INFO: Para re-executar: restart ; run $SIM_RUNTIME"
puts "INFO: Para forciar novo preprocessing: delete define.h, chip.v,"
puts "INFO:   manycore_top.v e re-execute run.tcl"
puts "INFO: ====================================================="
