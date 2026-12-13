@echo off
chcp 65001 >nul
title 🐧 Pinguim AI Launcher

echo.
echo  ========================================
echo    🐧  P I N G U I M   A I   L A U N C H E R
echo  ========================================
echo.

cd /d "%~dp0"

echo [1/4] Verificando Ollama...
where ollama >nul 2>&1
if errorlevel 1 (
    echo ❌ Ollama não encontrado!
    echo    Instale com: winget install Ollama.Ollama
    pause
    exit /b 1
)
echo ✓ Ollama encontrado

echo.
echo [2/4] Iniciando Ollama (background)...
start /b ollama serve >nul 2>&1
echo ✓ Ollama iniciado

echo.
echo [3/4] Aguardando Ollama responder...
:wait_ollama
curl -s http://localhost:11434/api/tags >nul 2>&1
if errorlevel 1 (
    timeout /t 2 /nobreak >nul
    goto wait_ollama
)
echo ✓ Ollama pronto

echo.
echo [4/4] Verificando modelo...
curl -s http://localhost:11434/api/tags | findstr /i "qwen llama" >nul
if errorlevel 1 (
    echo Baixando modelo qwen3.5:4b...
    ollama pull qwen3.5:4b
) else (
    echo ✓ Modelo OK
)

echo.
echo 🚀 Iniciando Pinguim AI...
echo.
python run.py gui

echo.
echo Pinguim AI finalizado.
pause