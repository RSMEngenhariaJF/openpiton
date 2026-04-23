@echo off
REM ============================================================================
REM OpenPiton - Preprocessing PyHP para 2 Nucleos (Windows)
REM
REM Use este script se quiser rodar o preprocessing ANTES de abrir o Vivado.
REM O run.tcl tambem faz isso automaticamente - este .bat e opcional.
REM
REM Como usar:
REM   1. Abra o Prompt de Comando (cmd) ou PowerShell nesta pasta
REM   2. Execute: preprocess.bat
REM ============================================================================

REM --- Configuracao de tiles ---
set PITON_NUM_TILES=2
set PITON_X_TILES=2
set PITON_Y_TILES=1

REM --- Detecta PITON_ROOT automaticamente (pasta pai deste script) ---
set SCRIPT_DIR=%~dp0
for %%i in ("%SCRIPT_DIR%..") do set PITON_ROOT=%%~fi
set DV_ROOT=%PITON_ROOT%\piton
set PYHP=%DV_ROOT%\tools\bin\pyhp.py

echo.
echo ============================================================
echo  OpenPiton PyHP Preprocessing (Windows)
echo  PITON_ROOT : %PITON_ROOT%
echo  Tiles      : %PITON_NUM_TILES% (%PITON_X_TILES%x%PITON_Y_TILES%)
echo ============================================================
echo.

REM --- Verifica Python ---
python --version >nul 2>&1
if errorlevel 1 (
    py --version >nul 2>&1
    if errorlevel 1 (
        echo ERRO: Python nao encontrado no PATH.
        echo Instale Python 3 em https://www.python.org e marque "Add Python to PATH".
        pause
        exit /b 1
    ) else (
        set PYTHON=py
    )
) else (
    set PYTHON=python
)
echo INFO: Usando Python: %PYTHON%

REM --- Verifica pyhp.py ---
if not exist "%PYHP%" (
    echo ERRO: pyhp.py nao encontrado em: %PYHP%
    echo Verifique se PITON_ROOT esta correto.
    pause
    exit /b 1
)

REM --- Preprocessing: define.h ---
echo INFO: Gerando define.h ...
%PYTHON% "%PYHP%" "%DV_ROOT%\design\include\define.h.pyv" > "%DV_ROOT%\design\include\define.h"
if errorlevel 1 (
    echo ERRO: Falha ao gerar define.h
    pause
    exit /b 1
)
echo INFO: OK - define.h

REM --- Preprocessing: chip.v ---
echo INFO: Gerando chip.v ...
%PYTHON% "%PYHP%" "%DV_ROOT%\design\chip\rtl\chip.v.pyv" > "%DV_ROOT%\design\chip\rtl\chip.v"
if errorlevel 1 (
    echo ERRO: Falha ao gerar chip.v
    pause
    exit /b 1
)
echo INFO: OK - chip.v

REM --- Preprocessing: manycore_top.v ---
echo INFO: Gerando manycore_top.v ...
%PYTHON% "%PYHP%" "%DV_ROOT%\verif\env\manycore\manycore_top.v.pyv" > "%DV_ROOT%\verif\env\manycore\manycore_top.v"
if errorlevel 1 (
    echo ERRO: Falha ao gerar manycore_top.v
    pause
    exit /b 1
)
echo INFO: OK - manycore_top.v

REM --- define.tmp.h: 136 arquivos do design fazem `include "define.tmp.h" ---
REM --- Copia define.h gerado como define.tmp.h no mesmo diretorio de includes ---
echo INFO: Gerando define.tmp.h ...
copy /Y "%DV_ROOT%\design\include\define.h" "%DV_ROOT%\design\include\define.tmp.h" >nul
if errorlevel 1 (
    echo ERRO: Falha ao gerar define.tmp.h
    pause
    exit /b 1
)
echo INFO: OK - define.tmp.h

echo.
echo ============================================================
echo  Preprocessing concluido com sucesso!
echo  Agora abra o Vivado e execute no TCL Console:
echo    source {%SCRIPT_DIR%run.tcl}
echo ============================================================
echo.
pause
