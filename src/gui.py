#!/usr/bin/env python3
"""
Pinguim AI - Interface Gráfica Moderna
Tkinter + pystray + Animações customizadas
"""

import tkinter as tk
from tkinter import ttk, messagebox
import threading
import sys
from pathlib import Path
from datetime import datetime

ROOT = Path(__file__).parent.parent
sys.path.insert(0, str(ROOT / "src"))

from voice_assistant import VoiceAssistant


# ============================================================
# PALETA DE CORES - TEMA ESCURO MODERNO
# ============================================================
COLORS = {
    'bg_dark': '#0d1117',       # Fundo principal
    'bg_card': '#161b22',       # Cards
    'bg_hover': '#21262d',      # Hover
    'fg_primary': '#e6edf3',    # Texto principal
    'fg_secondary': '#8b949e',  # Texto secundário
    'fg_muted': '#6e7681',      # Texto-muted
    'accent': '#58a6ff',        # Azul accent
    'accent_hover': '#79b8ff',  # Azul hover
    'success': '#3fb950',       # Verde sucesso
    'success_hover': '#56d364', # Verde hover
    'warning': '#d29922',       # Amarelo warning
    'danger': '#f85149',        # Vermelho danger
    'border': '#30363d',        # Borda
    'border_hover': '#484f58',  # Borda hover
}


# ============================================================
# BOTÃO ANIMADO MODERNO
# ============================================================

class AnimatedButton(tk.Canvas):
    """Botão moderno com animação hover/press"""

    def __init__(self, parent, text, command=None, primary=True,
                 width=200, height=44, **kwargs):
        super().__init__(
            parent,
            width=width,
            height=height,
            bg=COLORS['bg_dark'],
            highlightthickness=0,
            **kwargs
        )
        self.command = command
        self.primary = primary
        self.text = text
        self.hover = False
        self.pressed = False

        self.bg_color = COLORS['accent'] if primary else COLORS['bg_card']
        self.fg_color = 'white' if primary else COLORS['fg_primary']
        self.border_color = COLORS['accent'] if primary else COLORS['border']

        self.bind('<Enter>', self._on_enter)
        self.bind('<Leave>', self._on_leave)
        self.bind('<Button-1>', self._on_press)
        self.bind('<ButtonRelease-1>', self._on_release)
        self.bind('<Configure>', self._on_resize)

        self._draw()

    def _on_resize(self, event):
        self._draw()

    def _draw(self):
        """Desenha botão com cantos arredondados"""
        self.delete('all')
        w = self.winfo_width()
        h = self.winfo_height()
        if w <= 1 or h <= 1:
            return

        r = 10  # Raio do canto

        # Sombra
        if not self.pressed:
            self.create_rounded_rect(2, 2, w - 2, h - 2, r,
                                     fill='#00000040', outline='')

        # Botão principal
        y_offset = 2 if self.pressed else 0
        self.create_rounded_rect(
            0, y_offset, w - 2, h - 2 + y_offset, r,
            fill=self.bg_color, outline=self.border_color, width=1.5
        )

        # Texto
        self.create_text(
            w // 2, h // 2 + y_offset,
            text=self.text,
            fill=self.fg_color,
            font=('Segoe UI', 11, 'bold')
        )

    def create_rounded_rect(self, x1, y1, x2, y2, r, **kwargs):
        """Desenha retângulo com cantos arredondados"""
        points = [
            x1 + r, y1, x2 - r, y1,
            x2, y1, x2, y1 + r,
            x2, y2 - r, x2, y2,
            x2 - r, y2, x1 + r, y2,
            x1, y2, x1, y2 - r,
            x1, y1 + r, x1, y1
        ]
        return self.create_polygon(points, smooth=True, **kwargs)

    def _on_enter(self, event):
        self.hover = True
        if self.primary:
            self.bg_color = COLORS['accent_hover']
        else:
            self.bg_color = COLORS['bg_hover']
            self.border_color = COLORS['accent']
        self._draw()

    def _on_leave(self, event):
        self.hover = False
        self.pressed = False
        self.bg_color = COLORS['accent'] if self.primary else COLORS['bg_card']
        self.border_color = COLORS['accent'] if self.primary else COLORS['border']
        self._draw()

    def _on_press(self, event):
        self.pressed = True
        self._draw()

    def _on_release(self, event):
        self.pressed = False
        if self.command:
            self.command()
        self._draw()


# ============================================================
# INTERFACE PRINCIPAL
# ============================================================

class PinguimGUI:
    """Interface gráfica principal do Pinguim AI"""

    def __init__(self):
        self.assistant = VoiceAssistant()
        self.root = tk.Tk()
        self.setup_window()
        self.setup_ui()

    def setup_window(self):
        """Configura janela principal"""
        self.root.title("Pinguim AI")
        self.root.geometry("580x520")
        self.root.resizable(False, False)
        self.root.update_idletasks()

        # Centraliza na tela
        x = (self.root.winfo_screenwidth() // 2) - 290
        y = (self.root.winfo_screenheight() // 2) - 260
        self.root.geometry(f"580x520+{x}+{y}")

        # Tema escuro
        self.root.configure(bg=COLORS['bg_dark'])

        # Estilos ttk
        style = ttk.Style()
        style.theme_use('clam')
        style.configure('TFrame', background=COLORS['bg_dark'])
        style.configure('TLabel',
                        background=COLORS['bg_dark'],
                        foreground=COLORS['fg_primary'],
                        font=('Segoe UI', 10))
        style.configure('TButton',
                        font=('Segoe UI', 10), padding=10)
        style.configure('Accent.TButton',
                        background=COLORS['accent'], foreground='white')
        style.configure('TEntry',
                        fieldbackground=COLORS['bg_dark'],
                        foreground=COLORS['fg_primary'],
                        insertbackground=COLORS['accent'])
        style.configure('TCheckbutton',
                        background=COLORS['bg_dark'],
                        foreground=COLORS['fg_primary'])
        style.configure('TLabelframe',
                        background=COLORS['bg_card'],
                        foreground=COLORS['accent'])
        style.configure('TLabelframe.Label',
                        background=COLORS['bg_card'],
                        foreground=COLORS['accent'])

        # Fecha janela
        self.root.protocol("WM_DELETE_WINDOW", self.on_close)

    # ============================================================
    # UI SETUP
    # ============================================================

    def setup_ui(self):
        """Constrói interface completa"""
        main = tk.Frame(self.root, bg=COLORS['bg_dark'])
        main.pack(fill='both', expand=True, padx=24, pady=24)

        # ===== HEADER =====
        header = tk.Frame(main, bg=COLORS['bg_dark'])
        header.pack(fill='x', pady=(0, 32))

        logo_frame = tk.Frame(header, bg=COLORS['bg_dark'])
        logo_frame.pack()

        # Logo pinguim grande
        tk.Label(logo_frame, text='🐧',
                 bg=COLORS['bg_dark'], fg=COLORS['accent'],
                 font=('Segoe UI Emoji', 48)).pack()

        # Título
        tk.Label(logo_frame, text='Pinguim AI',
                 bg=COLORS['bg_dark'], fg=COLORS['fg_primary'],
                 font=('Segoe UI', 32, 'bold')).pack(pady=(8, 0))

        # Subtítulo
        tk.Label(logo_frame,
                 text='Assistente de voz offline  •  Vosk + pyttsx3 + Ollama',
                 bg=COLORS['bg_dark'], fg=COLORS['fg_secondary'],
                 font=('Segoe UI', 11)).pack(pady=(4, 0))

        # ===== STATUS CARD =====
        status_card = self._create_card(main, 'Status do Sistema')
        status_card.pack(fill='x', pady=(0, 16))

        status_inner = tk.Frame(status_card, bg=COLORS['bg_card'])
        status_inner.pack(fill='x', padx=20, pady=16)

        # Estado
        state_frame = tk.Frame(status_inner, bg=COLORS['bg_card'])
        state_frame.pack(fill='x', pady=4)
        tk.Label(state_frame, text='Estado:',
                 bg=COLORS['bg_card'], fg=COLORS['fg_secondary'],
                 font=('Segoe UI', 10)).pack(side='left')

        self.status_var = tk.StringVar(value='Parado')
        self.status_label = tk.Label(
            state_frame, textvariable=self.status_var,
            bg=COLORS['bg_card'], fg=COLORS['fg_muted'],
            font=('Segoe UI', 11, 'bold')
        )
        self.status_label.pack(side='right')

        # Separador
        sep = tk.Frame(status_inner, bg=COLORS['border'], height=1)
        sep.pack(fill='x', pady=12)

        # Modelos
        model_frame = tk.Frame(status_inner, bg=COLORS['bg_card'])
        model_frame.pack(fill='x', pady=4)
        tk.Label(model_frame, text='Modelos:',
                 bg=COLORS['bg_card'], fg=COLORS['fg_secondary'],
                 font=('Segoe UI', 10)).pack(side='left')

        self.models_var = tk.StringVar(value='Verificando...')
        self.models_label = tk.Label(
            model_frame, textvariable=self.models_var,
            bg=COLORS['bg_card'], fg=COLORS['fg_muted'],
            font=('Segoe UI', 10)
        )
        self.models_label.pack(side='right')

        # ===== CONFIG CARD =====
        config_card = self._create_card(main, 'Configurações')
        config_card.pack(fill='x', pady=(0, 16))

        config_inner = tk.Frame(config_card, bg=COLORS['bg_card'])
        config_inner.pack(fill='x', padx=20, pady=16)

        # Wake word
        tk.Label(config_inner, text='Wake word:',
                 bg=COLORS['bg_card'], fg=COLORS['fg_primary'],
                 font=('Segoe UI', 10)).grid(row=0, column=0, sticky='w', pady=8)

        self.wake_var = tk.StringVar(value='ei pinguim')
        wake_entry = tk.Entry(
            config_inner, textvariable=self.wake_var,
            bg=COLORS['bg_dark'], fg=COLORS['fg_primary'],
            insertbackground=COLORS['accent'],
            font=('Segoe UI', 10), bd=0, highlightthickness=1,
            highlightbackground=COLORS['border'],
            highlightcolor=COLORS['accent'],
            relief='flat'
        )
        wake_entry.grid(row=0, column=1, sticky='ew', padx=(16, 0), pady=8, ipady=8)

        # Modelo Ollama
        tk.Label(config_inner, text='Modelo Ollama:',
                 bg=COLORS['bg_card'], fg=COLORS['fg_primary'],
                 font=('Segoe UI', 10)).grid(row=1, column=0, sticky='w', pady=8)

        self.model_var = tk.StringVar(value='qwen3.5:4b')
        model_entry = tk.Entry(
            config_inner, textvariable=self.model_var,
            bg=COLORS['bg_dark'], fg=COLORS['fg_primary'],
            insertbackground=COLORS['accent'],
            font=('Segoe UI', 10), bd=0, highlightthickness=1,
            highlightbackground=COLORS['border'],
            highlightcolor=COLORS['accent'],
            relief='flat'
        )
        model_entry.grid(row=1, column=1, sticky='ew', padx=(16, 0), pady=8, ipady=8)

        config_inner.columnconfigure(1, weight=1)

        # Focus effects
        for entry in [wake_entry, model_entry]:
            entry.bind('<FocusIn>', lambda e, w=entry:
                       w.configure(highlightbackground=COLORS['accent'],
                                   highlightcolor=COLORS['accent']))
            entry.bind('<FocusOut>', lambda e, w=entry:
                       w.configure(highlightbackground=COLORS['border'],
                                   highlightcolor=COLORS['border']))

        # ===== BUTTONS =====
        btn_frame = tk.Frame(main, bg=COLORS['bg_dark'])
        btn_frame.pack(fill='x', pady=(8, 16))

        btn_frame.columnconfigure(0, weight=1)
        btn_frame.columnconfigure(1, weight=1)
        btn_frame.columnconfigure(2, weight=1)
        btn_frame.columnconfigure(3, weight=1)

        # Botão principal (Iniciar/Parar)
        self.start_btn = AnimatedButton(
            btn_frame, '▶ Iniciar',
            command=self.toggle_assistant,
            primary=True, width=130, height=48
        )
        self.start_btn.grid(row=0, column=0, columnspan=2, sticky='ew', padx=(0, 8))

        # Botões secundários
        AnimatedButton(btn_frame, '📥 Modelos',
                       command=self.download_models,
                       primary=False, width=110, height=48).grid(row=0, column=2, padx=4)

        AnimatedButton(btn_frame, '🔊 Testar',
                       command=self.test_voice,
                       primary=False, width=110, height=48).grid(row=0, column=3, padx=(8, 0))

        # ===== LOG CARD =====
        log_card = self._create_card(main, 'Log de Atividade')
        log_card.pack(fill='both', expand=True)

        log_inner = tk.Frame(log_card, bg=COLORS['bg_card'])
        log_inner.pack(fill='both', expand=True, padx=16, pady=(0, 16))

        # Text area
        log_container = tk.Frame(log_inner, bg=COLORS['bg_dark'])
        log_container.pack(fill='both', expand=True)

        self.log_text = tk.Text(
            log_container,
            bg=COLORS['bg_dark'], fg='#7ee787',
            font=('JetBrains Mono', 9),  # Fonte mono
            wrap='word', bd=0, highlightthickness=0,
            padx=12, pady=10,
            insertbackground=COLORS['accent']
        )
        self.log_text.pack(side='left', fill='both', expand=True)

        # Scrollbar customizada
        scrollbar = tk.Scrollbar(
            log_container, orient='vertical',
            command=self.log_text.yview,
            bg=COLORS['bg_dark'], troughcolor=COLORS['bg_dark'],
            activebackground=COLORS['border'],
            bd=0, highlightthickness=0, width=8
        )
        scrollbar.pack(side='right', fill='y')
        self.log_text.configure(yscrollcommand=scrollbar.set)

        # Log inicial
        self.log("Sistema inicializado")
        self.log("Pinguim AI pronto para uso")
        self.log("")

        # Verifica modelos ao iniciar
        self.root.after(300, self.check_models)

    # ============================================================
    # HELPERS UI
    # ============================================================

    def _create_card(self, parent, title):
        """Cria card moderno com barra colorida no topo"""
        card = tk.Frame(parent, bg=COLORS['bg_card'], bd=0)

        # Barra superior colorida
        top_bar = tk.Frame(card, bg=COLORS['accent'], height=3)
        top_bar.pack(fill='x')

        # Título
        title_frame = tk.Frame(card, bg=COLORS['bg_card'])
        title_frame.pack(fill='x', padx=16, pady=(12, 8))
        tk.Label(title_frame, text=title,
                 bg=COLORS['bg_card'], fg=COLORS['accent'],
                 font=('Segoe UI', 11, 'bold')).pack(side='left')

        return card

    def log(self, msg):
        """Adiciona mensagem ao log"""
        self.log_text.config(state='normal')
        timestamp = datetime.now().strftime('%H:%M:%S')
        self.log_text.insert('end', f'[{timestamp}] {msg}\n', 'log_line')
        self.log_text.tag_config('log_line', foreground='#7ee787')
        self.log_text.see('end')
        self.log_text.config(state='disabled')

    # ============================================================
    # ACTIONS
    # ============================================================

    def check_models(self):
        """Verifica se modelos Vosk existem"""
        missing = self.assistant.check_dependencies()
        if missing:
            self.models_var.set(f'⚠ {len(missing)} modelo(s) ausente(s)')
            self.models_label.configure(fg=COLORS['warning'])
            self.log("Modelos não encontrados — clique em 📥 Modelos")
        else:
            self.models_var.set('✓ Todos instalados')
            self.models_label.configure(fg=COLORS['success'])
            self.log("Modelos Vosk encontrados")

    def download_models(self):
        """Baixa modelos Vosk em thread separada"""
        self.log("Baixando modelo Vosk PT (≈40 MB)...")
        self.models_var.set("⬇ Baixando...")
        self.models_label.configure(fg=COLORS['accent'])

        def dl():
            try:
                self.assistant.download_models()
                self.root.after(0, lambda: self.models_var.set("✓ Instalado"))
                self.root.after(0, lambda: self.models_label.configure(fg=COLORS['success']))
                self.root.after(0, lambda: self.log("Modelo baixado com sucesso!"))
            except Exception as e:
                self.root.after(0, lambda: self.log(f"Erro: {e}"))
                self.root.after(0, lambda: self.models_var.set("✗ Erro"))
                self.root.after(0, lambda: self.models_label.configure(fg=COLORS['danger']))

        threading.Thread(target=dl, daemon=True).start()

    def test_voice(self):
        """Testa síntese de voz"""
        self.log("Testando síntese de voz...")

        def speak():
            try:
                self.assistant.init_tts()
                self.assistant.speak("Olá! Eu sou o Pinguim AI. Estou funcionando perfeitamente.")
                self.root.after(0, lambda: self.log("Teste de voz concluído ✓"))
            except Exception as e:
                self.root.after(0, lambda: self.log(f"Erro na voz: {e}"))

        threading.Thread(target=speak, daemon=True).start()

    def toggle_assistant(self):
        """Inicia/para assistente"""
        if not self.assistant.running:
            self.start_assistant()
        else:
            self.stop_assistant()

    def start_assistant(self):
        """Inicia assistente"""
        missing = self.assistant.check_dependencies()
        if missing:
            messagebox.showwarning(
                "Modelos necessários",
                "Baixe o modelo Vosk primeiro clicando em 📥 Modelos"
            )
            return

        # Atualiza wake word do assistant
        self.assistant.wake_word = self.wake_var.get().lower().strip()

        self.log("Iniciando Pinguim AI...")
        self.status_var.set("🟢 Ouvindo...")
        self.status_label.configure(fg=COLORS['success'])
        self._update_start_button(False)

        def run():
            try:
                self.assistant.run()
            except Exception as e:
                self.root.after(0, lambda: self.log(f"Erro: {e}"))
                self.root.after(0, self.stop_assistant)

        self.assistant_thread = threading.Thread(target=run, daemon=True)
        self.assistant_thread.start()

    def stop_assistant(self):
        """Para assistente"""
        self.assistant.running = False
        self.status_var.set("🔴 Parado")
        self.status_label.configure(fg=COLORS['fg_muted'])
        self._update_start_button(True)
        self.log("Pinguim AI parado")

    def _update_start_button(self, is_start):
        """Atualiza visual do botão principal"""
        if is_start:
            self.start_btn.text = '▶ Iniciar'
            self.start_btn.primary = True
            self.start_btn.bg_color = COLORS['accent']
            self.start_btn.border_color = COLORS['accent']
        else:
            self.start_btn.text = '■ Parar'
            self.start_btn.primary = False
            self.start_btn.bg_color = COLORS['danger']
            self.start_btn.border_color = COLORS['danger']
        self.start_btn._draw()

    # ============================================================
    # WINDOW EVENTS
    # ============================================================

    def on_close(self):
        """Fecha aplicação"""
        if self.assistant.running:
            if messagebox.askokcancel(
                "Sair", "Pinguim AI está ouvindo. Parar e sair?"
            ):
                self.stop_assistant()
                self.root.destroy()
        else:
            self.root.destroy()

    def run(self):
        """Inicia loop da interface"""
        self.root.mainloop()


# ============================================================
# MAIN
# ============================================================

if __name__ == "__main__":
    from datetime import datetime
    import threading

    app = PinguimGUI()
    app.run()