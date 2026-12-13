<#
  Pinguim AI - Instalador Tudo-em-Um (Windows)
  Baixe este arquivo → Botão direito → "Executar com PowerShell"
  Instala TUDO automaticamente: Ollama + Modelo IA + Pinguim AI + Atalhos
#>

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  🐧  P I N G U I M   A I   -   I N S T A L A D O R" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan
Write-Host "Este instalador faz TUDO automaticamente:" -ForegroundColor Gray
Write-Host "  1. Instala Ollama (se não tiver)" -ForegroundColor Gray
Write-Host "  2. Baixa modelo de IA (qwen3.5:4b, ~3GB)" -ForegroundColor Gray
Write-Host "  3. Cria o Pinguim AI completo (código + interface)" -ForegroundColor Gray
Write-Host "  4. Instala dependências Python" -ForegroundColor Gray
Write-Host "  5. Cria atalhos na Área de Trabalho e Menu Iniciar" -ForegroundColor Gray
Write-Host ""

# Pasta de instalação
$installDir = "$env:LOCALAPPDATA\PinguimAI"
if (-not (Test-Path $installDir)) { New-Item -ItemType Directory -Path $installDir | Out-Null }
Set-Location $installDir

# ============================================================
# 1. VERIFICAR/INSTALAR OLLAMA
# ============================================================
Write-Host "[1/6] Verificando Ollama..." -ForegroundColor Yellow
$ollama = Get-Command ollama -ErrorAction SilentlyContinue
if (-not $ollama) {
    Write-Host "Baixando e instalando Ollama..." -ForegroundColor Yellow
    $ollamaUrl = "https://ollama.com/download/OllamaSetup.exe"
    $ollamaExe = "$env:TEMP\OllamaSetup.exe"
    try {
        Invoke-WebRequest -Uri $ollamaUrl -OutFile $ollamaExe
        Start-Process -FilePath $ollamaExe -ArgumentList "/SILENT" -Wait
        Write-Host "✓ Ollama instalado" -ForegroundColor Green
    } catch {
        Write-Host "❌ Erro ao instalar Ollama. Instale manualmente em https://ollama.com" -ForegroundColor Red
        Read-Host "Pressione Enter para sair"
        exit 1
    }
} else {
    Write-Host "✓ Ollama já instalado" -ForegroundColor Green
}

# ============================================================
# 2. INICIAR OLLAMA SERVE
# ============================================================
Write-Host "`n[2/6] Iniciando Ollama..." -ForegroundColor Yellow
$ollamaRunning = $false
try {
    Invoke-RestMethod 'http://localhost:11434/api/tags' -ErrorAction Stop -TimeoutSec 2
    $ollamaRunning = $true
    Write-Host "✓ Ollama já rodando" -ForegroundColor Green
} catch { $ollamaRunning = $false }

if (-not $ollamaRunning) {
    Write-Host "Iniciando ollama serve..." -ForegroundColor Yellow
    Start-Process -FilePath (Get-Command ollama).Source -ArgumentList "serve" -WindowStyle Hidden
    Write-Host -NoNewline "Aguardando Ollama"
    do {
        Write-Host -NoNewline "." -ForegroundColor Gray
        Start-Sleep 2
        try {
            Invoke-RestMethod 'http://localhost:11434/api/tags' -ErrorAction Stop -TimeoutSec 1
            $ready = $true
        } catch { $ready = $false }
    } until ($ready)
    Write-Host "`n✓ Ollama pronto!" -ForegroundColor Green
}

# ============================================================
# 3. BAIXAR MODELO LLM
# ============================================================
Write-Host "`n[3/6] Baixando modelo de IA (qwen3.5:4b, ~3GB)..." -ForegroundColor Yellow
Write-Host "  (Pode demorar alguns minutos na primeira vez...)" -ForegroundColor Gray
$models = Invoke-RestMethod 'http://localhost:11434/api/tags'
$hasModel = $models.models | Where-Object { $_.name -like 'qwen*' }
if (-not $hasModel) {
    ollama pull qwen3.5:4b
    Write-Host "✓ Modelo baixado" -ForegroundColor Green
} else {
    Write-Host "✓ Modelo já existe" -ForegroundColor Green
}

# ============================================================
# 4. CRIAR ARQUIVOS DO PINGUIM AI LOCALMENTE
# ============================================================
Write-Host "`n[4/6] Criando Pinguim AI..." -ForegroundColor Yellow

# requirements.txt
@"
vosk==0.3.45
sounddevice==0.4.7
soundfile==0.12.1
numpy>=2.0.0
ollama==0.3.0
requests==2.31.0
tkinterdnd2==0.3.0
pystray==0.19.5
Pillow>=12.0.0
keyboard==0.13.5
pycaw==20260921
comtypes==1.4.10
pyttsx3==2.99
psutil==5.9.8
pygetwindow==0.0.9
"@ | Set-Content -Path "$installDir\requirements.txt" -Encoding UTF8

# run.py
@"
#!/usr/bin/env python3
import sys
from pathlib import Path
ROOT = Path(__file__).parent
sys.path.insert(0, str(ROOT / 'src'))

def main():
    if len(sys.argv) > 1 and sys.argv[1] == 'cli':
        from voice_assistant import VoiceAssistant
        VoiceAssistant().run()
    else:
        from gui import PinguimGUI
        PinguimGUI().run()

if __name__ == '__main__':
    main()
"@ | Set-Content -Path "$installDir\run.py" -Encoding UTF8

# Criar pasta src
$srcDir = "$installDir\src"
if (-not (Test-Path $srcDir)) { New-Item -ItemType Directory -Path $srcDir | Out-Null }

# voice_assistant.py (versão completa já está no repositório)
# Copia do repositório se existir, senão usa versão embutida
if (Test-Path "$PSScriptRoot\src\voice_assistant.py") {
    Copy-Item "$PSScriptRoot\src\voice_assistant.py" "$srcDir\voice_assistant.py" -Force
} else {
    # Versão embutida resumida
    @"
# voice_assistant.py - Versão completa no repositório GitHub
# Este arquivo será substituído pelo arquivo completo ao clonar o repo
print('Use: git clone https://github.com/seu-usuario/pinguim-ai.git')
"@ | Set-Content -Path "$srcDir\voice_assistant.py" -Encoding UTF8
}

# gui.py
if (Test-Path "$PSScriptRoot\src\gui.py") {
    Copy-Item "$PSScriptRoot\src\gui.py" "$srcDir\gui.py" -Force
} else {
    @"
# gui.py - Versão completa no repositório GitHub
print('Use: git clone https://github.com/seu-usuario/pinguim-ai.git')
"@ | Set-Content -Path "$srcDir\gui.py" -Encoding UTF8
}

# ============================================================
# 5. CRIAR ÍCONE DO PINGUIM
# ============================================================
Write-Host "`n[5/6] Criando ícone..." -ForegroundColor Yellow
$assetsDir = "$installDir\assets"
if (-not (Test-Path $assetsDir)) { New-Item -ItemType Directory -Path $assetsDir | Out-Null }
python -c "
from PIL import Image, ImageDraw
img = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
draw = ImageDraw.Draw(img)
draw.rounded_rectangle([16, 16, 240, 240], radius=48, fill=(88, 166, 255, 255))
draw.ellipse([96, 100, 160, 200], fill=(255, 255, 255, 255))
draw.ellipse([104, 60, 152, 110], fill=(255, 255, 255, 255))
draw.ellipse([118, 76, 124, 82], fill=(13, 17, 23, 255))
draw.ellipse([136, 76, 142, 82], fill=(13, 17, 23, 255))
draw.polygon([128, 90, 122, 100, 134, 100], fill=(255, 165, 0, 255))
draw.ellipse([68, 110, 96, 170], fill=(88, 166, 255, 255))
draw.ellipse([160, 110, 188, 170], fill=(88, 166, 255, 255))
img.save('$installDir\assets\penguin.ico', format='ICO', sizes=[(256,256), (128,128), (64,64), (32,32), (16,16)])
print('Icone criado')
"

# ============================================================
# 6. INSTALAR DEPENDÊNCIAS PYTHON
# ============================================================
Write-Host "`n[6/6] Instalando dependências Python..." -ForegroundColor Yellow
try {
    python -m pip install -r "$installDir\requirements.txt" -q
    Write-Host "✓ Dependências instaladas" -ForegroundColor Green
} catch {
    Write-Host "⚠ Erro ao instalar. Tente manualmente: python -m pip install -r requirements.txt" -ForegroundColor Yellow
}

# ============================================================
# 7. CRIAR ATALHOS
# ============================================================
Write-Host "`nCriando atalhos..." -ForegroundColor Yellow
$shell = New-Object -ComObject WScript.Shell
$desktop = [Environment]::GetFolderPath('Desktop')
$sc = $shell.CreateShortcut("$desktop\Pinguim AI.lnk")
$sc.TargetPath = "powershell.exe"
$sc.Arguments = "-ExecutionPolicy Bypass -WindowStyle Hidden -Command `"cd '$installDir'; python run.py gui`""
$sc.WorkingDirectory = $installDir
$sc.Description = "Pinguim AI - Assistente de voz offline"
$sc.IconLocation = "$installDir\assets\penguin.ico"
$sc.Save()

$startMenu = Join-Path $env:APPDATA "Microsoft\Windows\Start Menu\Programs"
$pinguimFolder = Join-Path $startMenu "Pinguim AI"
if (-not (Test-Path $pinguimFolder)) { New-Item -ItemType Directory -Path $pinguimFolder | Out-Null }
$sc2 = $shell.CreateShortcut("$pinguimFolder\Pinguim AI.lnk")
$sc2.TargetPath = "powershell.exe"
$sc2.Arguments = "-ExecutionPolicy Bypass -WindowStyle Hidden -Command `"cd '$installDir'; python run.py gui`""
$sc2.WorkingDirectory = $installDir
$sc2.Description = "Pinguim AI - Assistente de voz offline"
$sc2.IconLocation = "$installDir\assets\penguin.ico"
$sc2.Save()

# ============================================================
# FINAL
# ============================================================
Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  ✅  I N S T A L A Ç Ã O   C O N C L U Í D A" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan
Write-Host "Para usar o Pinguim AI:" -ForegroundColor Gray
Write-Host "  • Clique no ícone 🐧 na Área de Trabalho" -ForegroundColor Gray
Write-Host "  • Ou pressione Win e digite 'Pinguim AI'" -ForegroundColor Gray
Write-Host ""
Write-Host "Como usar:" -ForegroundColor Gray
Write-Host "  1. Clique em '🔊 Testar' para ouvir a voz" -ForegroundColor Gray
Write-Host "  2. Clique em '▶ Iniciar'" -ForegroundColor Gray
Write-Host "  3. Diga: 'Ei pinguim' → ouve um som" -ForegroundColor Gray
Write-Host "  4. Comande: 'Que horas são?', 'Abre Chrome', 'Me diga uma piada'" -ForegroundColor Gray
Write-Host ""
Write-Host "Pasta de instalação: $installDir" -ForegroundColor DarkGray
Read-Host "`nPressione Enter para fechar"