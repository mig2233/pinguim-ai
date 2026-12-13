#!/usr/bin/env python3
"""
Pinguim AI - Core Voice Assistant
STT (Vosk) + TTS (pyttsx3) + LLM (Ollama) + Commands
"""

import os
import sys
import json
import threading
import queue
import time
import subprocess
import webbrowser
from pathlib import Path
from datetime import datetime

ROOT = Path(__file__).parent.parent
sys.path.insert(0, str(ROOT / "src"))


class VoiceAssistant:
    """Assistente de voz principal"""

    def __init__(self):
        self.running = False
        self.wake_word = "ei pinguim"
        self.audio_queue = queue.Queue()
        self.command_queue = queue.Queue()

        # Paths
        self.models_dir = ROOT / "models"
        self.vosk_model_path = self.models_dir / "vosk-model-pt"

        # Components
        self.vosk_model = None
        self.recognizer = None
        self.tts_engine = None
        self.ollama_client = None
        self.stream = None

    # ============================================================
    # DEPENDENCY CHECK & MODEL DOWNLOAD
    # ============================================================

    def check_dependencies(self):
        """Verifica se modelos necessários existem"""
        missing = []
        if not self.vosk_model_path.exists():
            missing.append(f"Vosk model: {self.vosk_model_path}")
        return missing

    def download_models(self):
        """Baixa modelos necessários (Vosk PT-BR)"""
        import urllib.request
        import zipfile

        self.models_dir.mkdir(exist_ok=True)

        if not self.vosk_model_path.exists():
            print("Baixando modelo Vosk PT (≈40 MB)...")
            url = "https://alphacephei.com/vosk/models/vosk-model-small-pt-0.3.zip"
            zip_path = self.models_dir / "vosk-pt.zip"

            try:
                urllib.request.urlretrieve(url, zip_path)
                with zipfile.ZipFile(zip_path, 'r') as z:
                    z.extractall(self.models_dir)

                # Renomeia pasta extraída
                for d in self.models_dir.iterdir():
                    if d.is_dir() and "vosk-model" in d.name and "pt" in d.name:
                        d.rename(self.vosk_model_path)
                        break

                zip_path.unlink()
                print("✓ Modelo Vosk baixado")
            except Exception as e:
                print(f"Erro ao baixar modelo: {e}")
                raise

    # ============================================================
    # COMPONENT INITIALIZATION
    # ============================================================

    def init_vosk(self):
        """Inicializa Vosk STT"""
        from vosk import Model, KaldiRecognizer
        import sounddevice as sd

        self.vosk_model = Model(str(self.vosk_model_path))
        self.recognizer = KaldiRecognizer(self.vosk_model, 16000)

        def audio_callback(indata, frames, time_info, status):
            if status:
                print(f"Audio status: {status}")
            self.audio_queue.put(bytes(indata))

        self.stream = sd.RawInputStream(
            samplerate=16000,
            blocksize=8000,
            dtype='int16',
            channels=1,
            callback=audio_callback
        )
        return self.stream

    def init_tts(self):
        """Inicializa TTS (pyttsx3 - Windows SAPI / voz Maria PT-BR)"""
        import pyttsx3

        self.tts_engine = pyttsx3.init()
        voices = self.tts_engine.getProperty('voices')

        # Procura voz PT-BR
        for v in voices:
            name_lower = v.name.lower()
            id_lower = v.id.lower()
            if any(x in name_lower for x in ['portuguese', 'brazil', 'pt']) or 'pt' in id_lower:
                self.tts_engine.setProperty('voice', v.id)
                print(f"Voz selecionada: {v.name}")
                break

        self.tts_engine.setProperty('rate', 180)
        self.tts_engine.setProperty('volume', 0.9)

    def init_ollama(self):
        """Inicializa cliente Ollama"""
        import ollama
        self.ollama_client = ollama.Client(host='http://localhost:11434')

    # ============================================================
    # SPEAK & AUDIO
    # ============================================================

    def speak(self, text):
        """Fala texto usando TTS"""
        if not self.tts_engine:
            self.init_tts()

        print(f"🐧 Pinguim: {text}")
        self.tts_engine.say(text)
        self.tts_engine.runAndWait()

    def play_chime(self):
        """Som de ativação (ding)"""
        import sounddevice as sd
        import numpy as np

        sample_rate = 44100
        duration = 0.1
        t = np.linspace(0, duration, int(sample_rate * duration))
        wave = np.sin(2 * np.pi * 800 * t) * 0.3
        wave = (wave * 32767).astype(np.int16)
        sd.play(wave, sample_rate)
        sd.wait()

    # ============================================================
    # WAKE WORD DETECTION
    # ============================================================

    def listen_wake_word(self):
        """Escuta wake word continuamente em thread separada"""
        stream = self.init_vosk()

        with stream:
            print(f"🎙️ Ouvindo wake word: '{self.wake_word}'...")
            while self.running:
                data = self.audio_queue.get()
                if self.recognizer.AcceptWaveform(data):
                    result = json.loads(self.recognizer.Result())
                    text = result.get('text', '').lower()
                    if self.wake_word in text:
                        print("✨ Wake word detectado!")
                        self.command_queue.put("wake")
                        self.play_chime()

    # ============================================================
    # COMMAND PROCESSING
    # ============================================================

    def process_command(self):
        """Processa comando de voz após wake word"""
        if not self.recognizer:
            return

        print("🎧 Ouvindo comando...")
        start = time.time()
        command_text = ""

        with self.stream:
            while time.time() - start < 5 and self.running:
                data = self.audio_queue.get()
                if self.recognizer.AcceptWaveform(data):
                    result = json.loads(self.recognizer.Result())
                    command_text = result.get('text', '')
                    break

        if command_text:
            print(f"📝 Comando: {command_text}")
            self.execute_command(command_text)

    def execute_command(self, text):
        """Executa comando reconhecido"""
        text = text.lower()

        # Hora/Data
        if any(w in text for w in ['hora', 'horas', 'que horas']):
            now = datetime.now().strftime("%H:%M")
            self.speak(f"São {now}")

        elif any(w in text for w in ['data', 'hoje', 'dia']):
            today = datetime.now().strftime("%d de %B de %Y")
            self.speak(f"Hoje é {today}")

        # Abrir apps
        elif 'abre' in text or 'abrir' in text:
            apps = {
                'chrome': 'chrome.exe',
                'navegador': 'chrome.exe',
                'bloco de notas': 'notepad.exe',
                'calculadora': 'calc.exe',
                'explorador': 'explorer.exe',
                'terminal': 'cmd.exe',
                'powershell': 'powershell.exe',
            }
            for name, cmd in apps.items():
                if name in text:
                    self.speak(f"Abrindo {name}")
                    try:
                        subprocess.Popen(cmd)
                    except Exception:
                        self.speak(f"Não consegui abrir {name}")
                    return

        # Pesquisa web
        elif any(w in text for w in ['pesquisa', 'procura', 'busca', 'google']):
            query = text
            for w in ['pesquisa', 'procura', 'busca', 'google', 'por']:
                query = query.replace(w, '')
            query = query.strip()
            if query:
                self.speak(f"Pesquisando {query}")
                webbrowser.open(f"https://www.google.com/search?q={query}")

        # IA Local (Ollama)
        elif any(w in text for w in ['pergunta', 'responde', 'me diga', 'o que', 'como', 'por que', 'explique']):
            self.ask_ollama(text)

        # Fallback: tenta IA para qualquer coisa
        else:
            self.ask_ollama(text)

    def ask_ollama(self, prompt):
        """Pergunta para LLM local via Ollama"""
        if not self.ollama_client:
            try:
                self.init_ollama()
            except Exception:
                self.speak("Ollama não está rodando. Inicie com: ollama serve")
                return

        try:
            self.speak("Pensando...")
            response = self.ollama_client.chat(
                model='qwen3.5:4b',
                messages=[{'role': 'user', 'content': prompt}],
                stream=False
            )
            answer = response['message']['content']
            # Resposta curta para voz
            short = answer[:300] + ("..." if len(answer) > 300 else "")
            self.speak(short)
        except Exception as e:
            self.speak(f"Erro no Ollama: {e}. Verifique se 'ollama serve' está rodando.")

    # ============================================================
    # MAIN LOOP
    # ============================================================

    def run(self):
        """Loop principal do assistente"""
        self.running = True

        # Verifica dependências
        missing = self.check_dependencies()
        if missing:
            print("Modelos faltando:")
            for m in missing:
                print(f"  - {m}")
            print("\nBaixando modelos...")
            self.download_models()

        # Inicializa componentes
        print("🔧 Inicializando componentes...")
        self.init_tts()
        self.speak("Pinguim AI iniciado. Diga Ei pinguim para ativar.")

        # Thread de wake word
        wake_thread = threading.Thread(target=self.listen_wake_word, daemon=True)
        wake_thread.start()

        # Banner
        print("\n" + "=" * 50)
        print("🐧 PINGUIM AI RODANDO!")
        print("=" * 50)
        print(f"Wake word: '{self.wake_word}'")
        print("Comandos:")
        print("  - Ei pinguim, que horas são?")
        print("  - Ei pinguim, abre Chrome")
        print("  - Ei pinguim, me diga uma piada")
        print("  - Ei pinguim, como faz bolo?")
        print("\nCtrl+C para sair.")
        print("=" * 50)

        # Loop principal
        try:
            while self.running:
                try:
                    trigger = self.command_queue.get(timeout=0.5)
                    if trigger == "wake":
                        self.process_command()
                except queue.Empty:
                    pass
        except KeyboardInterrupt:
            print("\n👋 Encerrando...")
        finally:
            self.running = False
            if self.stream:
                self.stream.close()


# ============================================================
# SYSTEM TRAY ICON
# ============================================================

def create_tray_icon(assistant):
    """Cria ícone no system tray"""
    import pystray
    from PIL import Image, ImageDraw

    # Cria ícone simples do pinguim
    img = Image.new('RGBA', (64, 64), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    draw.ellipse([8, 8, 56, 56], fill=(0, 180, 90, 255))  # Fundo verde
    draw.ellipse([20, 20, 44, 44], fill=(255, 255, 255, 255))  # Barriga branca

    def on_quit(icon, item):
        assistant.running = False
        icon.stop()

    def on_speak(icon, item):
        assistant.speak("Olá! Eu sou o Pinguim AI. Estou funcionando.")

    menu = pystray.Menu(
        pystray.MenuItem("🔊 Testar voz", on_speak),
        pystray.MenuItem("❌ Sair", on_quit)
    )

    return pystray.Icon("pinguim_ai", img, "Pinguim AI", menu)


if __name__ == "__main__":
    import threading

    assistant = VoiceAssistant()

    # System tray em thread separada
    tray_thread = threading.Thread(
        target=lambda: create_tray_icon(assistant).run(),
        daemon=True
    )
    tray_thread.start()

    # Loop principal
    assistant.run()