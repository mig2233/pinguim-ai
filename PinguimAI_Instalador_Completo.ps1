<#
  Pinguim AI - Instalador Tudo-em-Um (sem depender de GitHub)
  Clique com botão direito > "Executar com PowerShell"
  Instala: Ollama + Modelo IA + Pinguim AI completo + Atalhos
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
try { Invoke-RestMethod 'http://localhost:11434/api/tags' -ErrorAction Stop -TimeoutSec 2; $ollamaRunning = $true; Write-Host "✓ Ollama já rodando" -ForegroundColor Green } catch { $ollamaRunning = $false }
if (-not $ollamaRunning) {
    Start-Process -FilePath (Get-Command ollama).Source -ArgumentList "serve" -WindowStyle Hidden
    Write-Host -NoNewline "Aguardando Ollama"
    do { Write-Host -NoNewline "." -ForegroundColor Gray; Start-Sleep 2; try { Invoke-RestMethod 'http://localhost:11434/api/tags' -ErrorAction Stop -TimeoutSec 1; $ready=$true } catch { $ready=$false } } until ($ready)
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

# voice_assistant.py
$voiceCode = @"
import os, sys, json, threading, queue, time, subprocess, webbrowser
from pathlib import Path
from datetime import datetime
ROOT = Path(__file__).parent.parent
sys.path.insert(0, str(ROOT / 'src'))

class VoiceAssistant:
    def __init__(self):
        self.running = False
        self.wake_word = 'ei pinguim'
        self.audio_queue = queue.Queue()
        self.command_queue = queue.Queue()
        self.models_dir = ROOT / 'models'
        self.vosk_model_path = self.models_dir / 'vosk-model-pt'
        self.vosk_model = None
        self.recognizer = None
        self.tts_engine = None
        self.ollama_client = None
        self.stream = None
    def check_dependencies(self):
        missing = []
        if not self.vosk_model_path.exists():
            missing.append(f'Vosk model: {self.vosk_model_path}')
        return missing
    def download_models(self):
        import urllib.request, zipfile
        self.models_dir.mkdir(exist_ok=True)
        if not self.vosk_model_path.exists():
            print('Baixando modelo Vosk PT (40 MB)...')
            url = 'https://alphacephei.com/vosk/models/vosk-model-small-pt-0.3.zip'
            zip_path = self.models_dir / 'vosk-pt.zip'
            urllib.request.urlretrieve(url, zip_path)
            with zipfile.ZipFile(zip_path, 'r') as z:
                z.extractall(self.models_dir)
            for d in self.models_dir.iterdir():
                if d.is_dir() and 'vosk-model' in d.name and 'pt' in d.name:
                    d.rename(self.vosk_model_path)
                    break
            zip_path.unlink()
    def init_vosk(self):
        from vosk import Model, KaldiRecognizer
        import sounddevice as sd
        self.vosk_model = Model(str(self.vosk_model_path))
        self.recognizer = KaldiRecognizer(self.vosk_model, 16000)
        def audio_callback(indata, frames, time_info, status):
            if status: print(f'Audio status: {status}')
            self.audio_queue.put(bytes(indata))
        self.stream = sd.RawInputStream(samplerate=16000, blocksize=8000, dtype='int16', channels=1, callback=audio_callback)
        return self.stream
    def init_tts(self):
        import pyttsx3
        self.tts_engine = pyttsx3.init()
        voices = self.tts_engine.getProperty('voices')
        for v in voices:
            if 'portuguese' in v.name.lower() or 'brazil' in v.name.lower() or 'pt' in v.id.lower():
                self.tts_engine.setProperty('voice', v.id); break
        self.tts_engine.setProperty('rate', 180)
        self.tts_engine.setProperty('volume', 0.9)
    def init_ollama(self):
        import ollama
        self.ollama_client = ollama.Client(host='http://localhost:11434')
    def speak(self, text):
        if not self.tts_engine: self.init_tts()
        print(f'Pinguim: {text}')
        self.tts_engine.say(text)
        self.tts_engine.runAndWait()
    def listen_wake_word(self):
        stream = self.init_vosk()
        with stream:
            print(f\"Ouvindo wake word: '{self.wake_word}'...\")
            while self.running:
                data = self.audio_queue.get()
                if self.recognizer.AcceptWaveform(data):
                    result = json.loads(self.recognizer.Result())
                    text = result.get('text', '').lower()
                    if self.wake_word in text:
                        print('Wake word detectado!')
                        self.command_queue.put('wake')
                        self.play_chime()
    def play_chime(self):
        import sounddevice as sd, numpy as np
        sample_rate = 44100; duration = 0.1
        t = np.linspace(0, duration, int(sample_rate * duration))
        wave = np.sin(2 * np.pi * 800 * t) * 0.3
        wave = (wave * 32767).astype(np.int16)
        sd.play(wave, sample_rate); sd.wait()
    def process_command(self):
        if not self.recognizer: return
        print('Ouvindo comando...')
        start = time.time(); command_text = ''
        with self.stream:
            while time.time() - start < 5 and self.running:
                data = self.audio_queue.get()
                if self.recognizer.AcceptWaveform(data):
                    result = json.loads(self.recognizer.Result())
                    command_text = result.get('text', ''); break
        if command_text:
            print(f'Comando: {command_text}')
            self.execute_command(command_text)
    def execute_command(self, text):
        text = text.lower()
        if any(w in text for w in ['hora', 'horas', 'que horas']):
            now = datetime.now().strftime('%H:%M')
            self.speak(f'São {now}')
        elif any(w in text for w in ['data', 'hoje', 'dia']):
            today = datetime.now().strftime('%d de %B de %Y')
            self.speak(f'Hoje é {today}')
        elif 'abre' in text or 'abrir' in text:
            apps = {'chrome': 'chrome.exe', 'navegador': 'chrome.exe', 'bloco de notas': 'notepad.exe', 'calculadora': 'calc.exe', 'explorador': 'explorer.exe', 'terminal': 'cmd.exe', 'powershell': 'powershell.exe'}
            for name, cmd in apps.items():
                if name in text:
                    self.speak(f'Abrindo {name}')
                    try: subprocess.Popen(cmd)
                    except: self.speak(f'Não consegui abrir {name}')
                    return
        elif any(w in text for w in ['pesquisa', 'procura', 'busca', 'google']):
            query = text
            for w in ['pesquisa', 'procura', 'busca', 'google', 'por']:
                query = query.replace(w, '')
            query = query.strip()
            if query:
                self.speak(f'Pesquisando {query}')
                webbrowser.open(f'https://www.google.com/search?q={query}')
        elif any(w in text for w in ['pergunta', 'responde', 'me diga', 'o que', 'como', 'por que', 'explique']):
            self.ask_ollama(text)
        else:
            self.ask_ollama(text)
    def ask_ollama(self, prompt):
        if not self.ollama_client:
            try: self.init_ollama()
            except: self.speak('Ollama não está rodando. Inicie com: ollama serve'); return
        try:
            self.speak('Pensando...')
            response = self.ollama_client.chat(model='qwen3.5:4b', messages=[{'role': 'user', 'content': prompt}], stream=False)
            answer = response['message']['content']
            short = answer[:300] + ('...' if len(answer) > 300 else '')
            self.speak(short)
        except Exception as e:
            self.speak(f'Erro no Ollama: {e}. Verifique se ollama serve está rodando.')
    def run(self):
        self.running = True
        missing = self.check_dependencies()
        if missing:
            print('Modelos faltando:')
            for m in missing: print(f'  - {m}')
            print('\nBaixando modelos...')
            self.download_models()
        print('Inicializando componentes...')
        self.init_tts()
        self.speak('Pinguim AI iniciado. Diga Ei pinguim para ativar.')
        wake_thread = threading.Thread(target=self.listen_wake_word, daemon=True)
        wake_thread.start()
        print('\n' + '='*50)
        print('PINGUIM AI RODANDO!')
        print('='*50)
        print(f'Wake word: \'{self.wake_word}\'')
        print('Comandos:')
        print('  - Ei pinguim, que horas são?')
        print('  - Ei pinguim, abre Chrome')
        print('  - Ei pinguim, me diga uma piada')
        print('  - Ei pinguim, como faz bolo?')
        print('\nCtrl+C para sair.')
        print('='*50)
        try:
            while self.running:
                try:
                    trigger = self.command_queue.get(timeout=0.5)
                    if trigger == 'wake': self.process_command()
                except queue.Empty: pass
        except KeyboardInterrupt:
            print('\nEncerrando...')
        finally:
            self.running = False
            if self.stream: self.stream.close()

def create_tray_icon(assistant):
    import pystray
    from PIL import Image, ImageDraw
    img = Image.new('RGBA', (64, 64), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    draw.ellipse([8, 8, 56, 56], fill=(0, 180, 90, 255))
    draw.ellipse([20, 20, 44, 44], fill=(255, 255, 255, 255))
    def on_quit(icon, item):
        assistant.running = False; icon.stop()
    def on_speak(icon, item):
        assistant.speak('Olá! Eu sou o Pinguim AI. Estou funcionando.')
    menu = pystray.Menu(pystray.MenuItem('Testar voz', on_speak), pystray.MenuItem('Sair', on_quit))
    return pystray.Icon('pinguim_ai', img, 'Pinguim AI', menu)

if __name__ == '__main__':
    import threading
    assistant = VoiceAssistant()
    tray_thread = threading.Thread(target=lambda: create_tray_icon(assistant).run(), daemon=True)
    tray_thread.start()
    assistant.run()
"@

Set-Content -Path "$srcDir\voice_assistant.py" -Value $voiceCode -Encoding UTF8

# gui.py
$guiCode = @"
import tkinter as tk
from tkinter import ttk, messagebox
import threading, sys
from pathlib import Path
from datetime import datetime
ROOT = Path(__file__).parent.parent
sys.path.insert(0, str(ROOT / 'src'))
from voice_assistant import VoiceAssistant

COLORS = {
    'bg_dark': '#0d1117', 'bg_card': '#161b22', 'bg_hover': '#21262d',
    'fg_primary': '#e6edf3', 'fg_secondary': '#8b949e', 'fg_muted': '#6e7681',
    'accent': '#58a6ff', 'accent_hover': '#79b8ff', 'success': '#3fb950',
    'success_hover': '#56d364', 'warning': '#d29922', 'danger': '#f85149',
    'border': '#30363d', 'border_hover': '#484f58',
}

class AnimatedButton(tk.Canvas):
    def __init__(self, parent, text, command=None, primary=True, width=200, height=44, **kwargs):
        super().__init__(parent, width=width, height=height, bg=COLORS['bg_dark'], highlightthickness=0, **kwargs)
        self.command = command; self.primary = primary; self.text = text
        self.hover = False; self.pressed = False
        self.bg_color = COLORS['accent'] if primary else COLORS['bg_card']
        self.fg_color = 'white' if primary else COLORS['fg_primary']
        self.border_color = COLORS['accent'] if primary else COLORS['border']
        self.bind('<Enter>', self._on_enter); self.bind('<Leave>', self._on_leave)
        self.bind('<Button-1>', self._on_press); self.bind('<ButtonRelease-1>', self._on_release)
        self.bind('<Configure>', self._on_resize); self._draw()
    def _on_resize(self, e): self._draw()
    def _draw(self):
        self.delete('all'); w = self.winfo_width(); h = self.winfo_height()
        if w <= 1 or h <= 1: return
        r = 10
        if not self.pressed:
            self.create_rounded_rect(2, 2, w-2, h-2, r, fill='#00000040', outline='')
        y_offset = 2 if self.pressed else 0
        self.create_rounded_rect(0, y_offset, w-2, h-2+y_offset, r, fill=self.bg_color, outline=self.border_color, width=1.5)
        self.create_text(w//2, h//2 + y_offset, text=self.text, fill=self.fg_color, font=('Segoe UI', 11, 'bold'))
    def create_rounded_rect(self, x1, y1, x2, y2, r, **kwargs):
        points = [x1+r, y1, x2-r, y1, x2, y1, x2, y1+r, x2, y2-r, x2, y2, x2-r, y2, x1+r, y2, x1, y2, x1, y2-r, x1, y1+r, x1, y1]
        return self.create_polygon(points, smooth=True, **kwargs)
    def _on_enter(self, e):
        self.hover = True
        if self.primary: self.bg_color = COLORS['accent_hover']
        else: self.bg_color = COLORS['bg_hover']; self.border_color = COLORS['accent']
        self._draw()
    def _on_leave(self, e):
        self.hover = False; self.pressed = False
        self.bg_color = COLORS['accent'] if self.primary else COLORS['bg_card']
        self.border_color = COLORS['accent'] if self.primary else COLORS['border']
        self._draw()
    def _on_press(self, e): self.pressed = True; self._draw()
    def _on_release(self, e):
        self.pressed = False
        if self.command: self.command()
        self._draw()

class PinguimGUI:
    def __init__(self):
        self.assistant = VoiceAssistant()
        self.root = tk.Tk()
        self.setup_window()
        self.setup_ui()
    def setup_window(self):
        self.root.title('Pinguim AI')
        self.root.geometry('580x520')
        self.root.resizable(False, False)
        self.root.update_idletasks()
        x = (self.root.winfo_screenwidth() // 2) - 290
        y = (self.root.winfo_screenheight() // 2) - 260
        self.root.geometry(f'580x520+{x}+{y}')
        self.root.configure(bg=COLORS['bg_dark'])
        style = ttk.Style(); style.theme_use('clam')
        style.configure('TFrame', background=COLORS['bg_dark'])
        style.configure('TLabel', background=COLORS['bg_dark'], foreground=COLORS['fg_primary'], font=('Segoe UI', 10))
        style.configure('TButton', font=('Segoe UI', 10), padding=10)
        style.configure('Accent.TButton', background=COLORS['accent'], foreground='white')
        style.configure('TEntry', fieldbackground=COLORS['bg_dark'], foreground=COLORS['fg_primary'])
        style.configure('TCheckbutton', background=COLORS['bg_dark'], foreground=COLORS['fg_primary'])
        style.configure('TLabelframe', background=COLORS['bg_card'], foreground=COLORS['accent'])
        style.configure('TLabelframe.Label', background=COLORS['bg_card'], foreground=COLORS['accent'])
        self.root.protocol('WM_DELETE_WINDOW', self.on_close)
    def setup_ui(self):
        main = tk.Frame(self.root, bg=COLORS['bg_dark'])
        main.pack(fill='both', expand=True, padx=24, pady=24)
        # Header
        header = tk.Frame(main, bg=COLORS['bg_dark'])
        header.pack(fill='x', pady=(0, 32))
        logo_frame = tk.Frame(header, bg=COLORS['bg_dark']); logo_frame.pack()
        tk.Label(logo_frame, text='🐧', bg=COLORS['bg_dark'], fg=COLORS['accent'], font=('Segoe UI Emoji', 48)).pack()
        tk.Label(logo_frame, text='Pinguim AI', bg=COLORS['bg_dark'], fg=COLORS['fg_primary'], font=('Segoe UI', 32, 'bold')).pack(pady=(8, 0))
        tk.Label(logo_frame, text='Assistente de voz offline  •  Vosk + pyttsx3 + Ollama', bg=COLORS['bg_dark'], fg=COLORS['fg_secondary'], font=('Segoe UI', 11)).pack(pady=(4, 0))
        # Status Card
        status_card = self._create_card(main, 'Status do Sistema')
        status_card.pack(fill='x', pady=(0, 16))
        status_inner = tk.Frame(status_card, bg=COLORS['bg_card']); status_inner.pack(fill='x', padx=20, pady=16)
        state_frame = tk.Frame(status_inner, bg=COLORS['bg_card']); state_frame.pack(fill='x', pady=4)
        tk.Label(state_frame, text='Estado:', bg=COLORS['bg_card'], fg=COLORS['fg_secondary'], font=('Segoe UI', 10)).pack(side='left')
        self.status_var = tk.StringVar(value='Parado')
        self.status_label = tk.Label(state_frame, textvariable=self.status_var, bg=COLORS['bg_card'], fg=COLORS['fg_muted'], font=('Segoe UI', 11, 'bold')); self.status_label.pack(side='right')
        sep = tk.Frame(status_inner, bg=COLORS['border'], height=1); sep.pack(fill='x', pady=12)
        model_frame = tk.Frame(status_inner, bg=COLORS['bg_card']); model_frame.pack(fill='x', pady=4)
        tk.Label(model_frame, text='Modelos:', bg=COLORS['bg_card'], fg=COLORS['fg_secondary'], font=('Segoe UI', 10)).pack(side='left')
        self.models_var = tk.StringVar(value='Verificando...')
        self.models_label = tk.Label(model_frame, textvariable=self.models_var, bg=COLORS['bg_card'], fg=COLORS['fg_muted'], font=('Segoe UI', 10)); self.models_label.pack(side='right')
        # Config Card
        config_card = self._create_card(main, 'Configurações')
        config_card.pack(fill='x', pady=(0, 16))
        config_inner = tk.Frame(config_card, bg=COLORS['bg_card']); config_inner.pack(fill='x', padx=20, pady=16)
        tk.Label(config_inner, text='Wake word:', bg=COLORS['bg_card'], fg=COLORS['fg_primary'], font=('Segoe UI', 10)).grid(row=0, column=0, sticky='w', pady=8)
        self.wake_var = tk.StringVar(value='ei pinguim')
        wake_entry = tk.Entry(config_inner, textvariable=self.wake_var, bg=COLORS['bg_dark'], fg=COLORS['fg_primary'], insertbackground=COLORS['accent'], font=('Segoe UI', 10), bd=0, highlightthickness=1, highlightbackground=COLORS['border'], highlightcolor=COLORS['accent'], relief='flat')
        wake_entry.grid(row=0, column=1, sticky='ew', padx=(16, 0), pady=8, ipady=8)
        tk.Label(config_inner, text='Modelo Ollama:', bg=COLORS['bg_card'], fg=COLORS['fg_primary'], font=('Segoe UI', 10)).grid(row=1, column=0, sticky='w', pady=8)
        self.model_var = tk.StringVar(value='qwen3.5:4b')
        model_entry = tk.Entry(config_inner, textvariable=self.model_var, bg=COLORS['bg_dark'], fg=COLORS['fg_primary'], insertbackground=COLORS['accent'], font=('Segoe UI', 10), bd=0, highlightthickness=1, highlightbackground=COLORS['border'], highlightcolor=COLORS['accent'], relief='flat')
        model_entry.grid(row=1, column=1, sticky='ew', padx=(16, 0), pady=8, ipady=8)
        config_inner.columnconfigure(1, weight=1)
        for entry in [wake_entry, model_entry]:
            entry.bind('<FocusIn>', lambda e, w=entry: w.configure(highlightbackground=COLORS['accent'], highlightcolor=COLORS['accent']))
            entry.bind('<FocusOut>', lambda e, w=entry: w.configure(highlightbackground=COLORS['border'], highlightcolor=COLORS['border']))
        # Buttons
        btn_frame = tk.Frame(main, bg=COLORS['bg_dark']); btn_frame.pack(fill='x', pady=(8, 16))
        btn_frame.columnconfigure(0, weight=1); btn_frame.columnconfigure(1, weight=1); btn_frame.columnconfigure(2, weight=1); btn_frame.columnconfigure(3, weight=1)
        self.start_btn = AnimatedButton(btn_frame, '▶ Iniciar', command=self.toggle_assistant, primary=True, width=130, height=48); self.start_btn.grid(row=0, column=0, columnspan=2, sticky='ew', padx=(0, 8))
        AnimatedButton(btn_frame, '📥 Modelos', command=self.download_models, primary=False, width=110, height=48).grid(row=0, column=2, padx=4)
        AnimatedButton(btn_frame, '🔊 Testar', command=self.test_voice, primary=False, width=110, height=48).grid(row=0, column=3, padx=(8, 0))
        # Log Card
        log_card = self._create_card(main, 'Log de Atividade')
        log_card.pack(fill='both', expand=True)
        log_inner = tk.Frame(log_card, bg=COLORS['bg_card']); log_inner.pack(fill='both', expand=True, padx=16, pady=(0, 16))
        log_container = tk.Frame(log_inner, bg=COLORS['bg_dark']); log_container.pack(fill='both', expand=True)
        self.log_text = tk.Text(log_container, bg=COLORS['bg_dark'], fg='#7ee787', font=('JetBrains Mono', 9), wrap='word', bd=0, highlightthickness=0, padx=12, pady=10, insertbackground=COLORS['accent']); self.log_text.pack(side='left', fill='both', expand=True)
        scrollbar = tk.Scrollbar(log_container, orient='vertical', command=self.log_text.yview, bg=COLORS['bg_dark'], troughcolor=COLORS['bg_dark'], activebackground=COLORS['border'], bd=0, highlightthickness=0, width=8); scrollbar.pack(side='right', fill='y')
        self.log_text.configure(yscrollcommand=scrollbar.set)
        self.log('Sistema inicializado'); self.log('Pinguim AI pronto para uso'); self.log('')
        self.root.after(300, self.check_models)
    def _create_card(self, parent, title):
        card = tk.Frame(parent, bg=COLORS['bg_card'], bd=0)
        top_bar = tk.Frame(card, bg=COLORS['accent'], height=3); top_bar.pack(fill='x')
        title_frame = tk.Frame(card, bg=COLORS['bg_card']); title_frame.pack(fill='x', padx=16, pady=(12, 8))
        tk.Label(title_frame, text=title, bg=COLORS['bg_card'], fg=COLORS['accent'], font=('Segoe UI', 11, 'bold')).pack(side='left')
        return card
    def log(self, msg):
        self.log_text.config(state='normal')
        timestamp = datetime.now().strftime('%H:%M:%S')
        self.log_text.insert('end', f'[{timestamp}] {msg}\n', 'log_line')
        self.log_text.tag_config('log_line', foreground='#7ee787')
        self.log_text.see('end'); self.log_text.config(state='disabled')
    def check_models(self):
        missing = self.assistant.check_dependencies()
        if missing:
            self.models_var.set(f'⚠ {len(missing)} modelo(s) ausente(s)'); self.models_label.configure(fg=COLORS['warning'])
            self.log('Modelos não encontrados — clique em 📥 Modelos')
        else:
            self.models_var.set('✓ Todos instalados'); self.models_label.configure(fg=COLORS['success'])
            self.log('Modelos Vosk encontrados')
    def download_models(self):
        self.log('Baixando modelo Vosk PT (≈40 MB)...'); self.models_var.set('⬇ Baixando...'); self.models_label.configure(fg=COLORS['accent'])
        def dl():
            try:
                self.assistant.download_models()
                self.root.after(0, lambda: self.models_var.set('✓ Instalado')); self.root.after(0, lambda: self.models_label.configure(fg=COLORS['success'])); self.root.after(0, lambda: self.log('Modelo baixado com sucesso!'))
            except Exception as e:
                self.root.after(0, lambda: self.log(f'Erro: {e}')); self.root.after(0, lambda: self.models_var.set('✗ Erro')); self.root.after(0, lambda: self.models_label.configure(fg=COLORS['danger']))
        threading.Thread(target=dl, daemon=True).start()
    def test_voice(self):
        self.log('Testando síntese de voz...')
        def speak():
            try: self.assistant.init_tts(); self.assistant.speak('Olá! Eu sou o Pinguim AI. Estou funcionando perfeitamente.'); self.root.after(0, lambda: self.log('Teste de voz concluído ✓'))
            except Exception as e: self.root.after(0, lambda: self.log(f'Erro na voz: {e}'))
        threading.Thread(target=speak, daemon=True).start()
    def toggle_assistant(self):
        if not self.assistant.running: self.start_assistant()
        else: self.stop_assistant()
    def start_assistant(self):
        missing = self.assistant.check_dependencies()
        if missing: messagebox.showwarning('Modelos necessários', 'Baixe o modelo Vosk primeiro clicando em 📥 Modelos'); return
        self.assistant.wake_word = self.wake_var.get().lower().strip()
        self.log('Iniciando Pinguim AI...'); self.status_var.set('🟢 Ouvindo...'); self.status_label.configure(fg=COLORS['success'])
        self.start_btn.text = '■ Parar'; self._update_start_button(False)
        def run():
            try: self.assistant.run()
            except Exception as e: self.root.after(0, lambda: self.log(f'Erro: {e}')); self.root.after(0, self.stop_assistant)
        self.assistant_thread = threading.Thread(target=run, daemon=True); self.assistant_thread.start()
    def stop_assistant(self):
        self.assistant.running = False; self.status_var.set('🔴 Parado'); self.status_label.configure(fg=COLORS['fg_muted']); self._update_start_button(True); self.log('Pinguim AI parado')
    def _update_start_button(self, is_start):
        if is_start: self.start_btn.text = '▶ Iniciar'; self.start_btn.primary = True; self.start_btn.bg_color = COLORS['accent']; self.start_btn.border_color = COLORS['accent']
        else: self.start_btn.text = '■ Parar'; self.start_btn.primary = False; self.start_btn.bg_color = COLORS['danger']; self.start_btn.border_color = COLORS['danger']
        self.start_btn._draw()
    def on_close(self):
        if self.assistant.running:
            if messagebox.askokcancel('Sair', 'Pinguim AI está ouvindo. Parar e sair?'): self.stop_assistant(); self.root.destroy()
        else: self.root.destroy()
    def run(self): self.root.mainloop()

if __name__ == '__main__':
    from datetime import datetime
    import threading
    app = PinguimGUI(); app.run()
"@

Set-Content -Path "$srcDir\gui.py" -Value $guiCode -Encoding UTF8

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