# OpenPiton — Vivado Simulation Scripts (2-Core / 2x1)

Scripts TCL para simulação comportamental do processador **OpenPiton** (SPARC v9) com **2 núcleos** (grade 2×1) usando o simulador **Vivado XSim**.

> Baseado no projeto open-source [OpenPiton](https://github.com/PrincetonUniversity/openpiton) da Princeton University (ASPLOS 2016).

---

## Arquivos

| Arquivo | Descrição |
|---|---|
| `config.tcl` | Configuração centralizada: paths, defines, lista de arquivos RTL |
| `run.tcl` | Cria o projeto Vivado, faz preprocessing PyHP e lança a simulação |
| `wave.tcl` | Configura a janela de waveform com sinais agrupados por componente |
| `preprocess.bat` | Script Windows para preprocessing PyHP standalone (opcional) |

---

## Pré-requisitos

- **Vivado 2018.2** ou superior (com XSim)
- **Python 3** instalado e no PATH do Windows
- Repositório [OpenPiton](https://github.com/PrincetonUniversity/openpiton) clonado localmente

---

## Como usar

### Opção A — Direto pelo Vivado (recomendado)

Abra o Vivado e no **TCL Console** execute:

```tcl
source {C:/caminho/para/openpiton/vivado_sim_2core/run.tcl}
```

O script:
1. Detecta Python e executa o preprocessing PyHP automaticamente
2. Gera `define.h`, `define.tmp.h`, `chip.v` e `manycore_top.v`
3. Cria o projeto Vivado XSim com todos os arquivos RTL
4. Lança a simulação e carrega o waveform

### Opção B — Preprocessing manual (Windows)

Execute o batch antes de abrir o Vivado:

```bat
preprocess.bat
```

Depois, no Vivado TCL Console:

```tcl
source {C:/caminho/para/openpiton/vivado_sim_2core/run.tcl}
```

---

## Configuração de tiles

Para alterar o número de núcleos, edite `config.tcl`:

```tcl
set X_TILES  2   ;# colunas
set Y_TILES  1   ;# linhas
# Total de núcleos = X_TILES × Y_TILES
```

| Configuração | X_TILES | Y_TILES | Núcleos |
|---|---|---|---|
| 1 núcleo | 1 | 1 | 1 |
| **2 núcleos** | **2** | **1** | **2** |
| 4 núcleos | 2 | 2 | 4 |
| 16 núcleos | 4 | 4 | 16 |

---

## Estrutura do Waveform

O `wave.tcl` configura 8 grupos de sinais:

| Grupo | Conteúdo |
|---|---|
| `Clocks_Resets` | `core_ref_clk` (100 MHz), `io_clk` (350 MHz), `sys_rst_n` |
| `Nucleo_0_Pipeline` | PC, instrução, fetch valid, stall, ALU, LSU |
| `Nucleo_0_L15` | Requisições e respostas da cache L1.5 |
| `Nucleo_1_Pipeline` | Idem para o núcleo 1 |
| `Nucleo_1_L15` | Idem para o núcleo 1 |
| `NoC_Inter_Tiles` | NoC1 / NoC2 / NoC3 entre os dois tiles |
| `L2_Nucleo_0` | Pipeline L2, hits, MSHR do tile 0 |
| `L2_Nucleo_1` | Idem para tile 1 |

> **Nota:** Os nomes de instância são gerados pelo PyHP. Se sinais aparecerem em vermelho, use **View > Objects** no Vivado para navegar pela hierarquia real e ajuste os caminhos em `wave.tcl`.

---

## Licença

Os scripts TCL deste repositório são de uso livre.  
O projeto OpenPiton original está licenciado sob [BSD License](https://github.com/PrincetonUniversity/openpiton/blob/master/LICENSE).
