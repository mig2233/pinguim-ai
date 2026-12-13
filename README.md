# 🐧 Pinguim AI - Assistente de Voz Offline

<div align="center">

![Pinguim AI](assets/penguin.ico)

**Um assistente de voz 100% offline, gratuito e que roda no seu computador**

[![Python](https://img.shields.io/badge/Python-3.10+-blue.svg)](https://python.org)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/Platform-Windows%20%7C%20Linux%20%7C%20macOS-lightgrey.svg)]()
[![Ollama](https://img.shields.io/badge/Powered%20by-Ollama-orange.svg)](https://ollama.com)

</div>

---

## 🎯 O que é o Pinguim AI?

O **Pinguim AI** é um assistente de voz que roda **completamente no seu computador** — sem nuvem, sem conta, sem mensalidade. Ele entende sua voz, responde falando e executa tarefas.

### ✨ Funcionalidades Atuais

| Funcionalidade | Descrição |
|----------------|-----------|
| 🎤 **Wake Word** | Diga "Ei pinguim" para ativar |
| 🗣️ **Resposta por Voz** | Usa Windows TTS (voz Maria PT-BR) |
| 🧠 **IA Local** | Roda Llama/Qwen via Ollama (offline) |
| 🕐 **Hora e Data** | "Que horas são?", "Que dia é hoje?" |
| 🌐 **Abrir Apps** | Chrome, Calculadora, Bloco de Notas, Terminal |
| 🔍 **Pesquisa Web** | "Pesquisa python tutorial" |
| 🤖 **Conversa Livre** | Pergunte qualquer coisa para a IA local |

---

## 🚀 Instalação Rápida (1 clique)

### Windows
1. Baixe [`PinguimAI_Instalador.ps1`](PinguimAI_Instalador.ps1)
2. **Botão direito** → **"Executar com PowerShell"**
3. Aguarde (baixará Ollama, modelo IA ~3GB, dependências)
4. Pronto! Ícone 🐧 na Área de Trabalho e Menu Iniciar

### Manual (Windows/Linux/macOS)
```bash
# 1. Instale Ollama
# Windows: winget install Ollama.Ollama
# Linux/macOS: curl -fsSL https://ollama.com/install.sh | sh

# 2. Inicie Ollama
ollama serve

# 3. Baixe modelo (em outro terminal)
ollama pull qwen3.5:4b

# 4. Clone e rode
git clone https://github.com/seu-usuario/pinguim-ai.git
cd pinguim-ai
pip install -r requirements.txt
python run.py gui
```

---

## 🎤 Como Usar

1. **Abra** o Pinguim AI (ícone 🐧 na Área de Trabalho)
2. Clique em **"🔊 Testar"** → ouve "Olá! Eu sou o Pinguim AI"
3. Clique em **"▶ Iniciar"**
4. **Diga**: `"Ei pinguim"` → ouve um *ding*
5. **Comande**:
   - `"Que horas são?"`
   - `"Que dia é hoje?"`
   - `"Abre Chrome"`
   - `"Abre calculadora"`
   - `"Pesquisa python tutorial"`
   - `"Me diga uma piada"`
   - `"Como faz bolo de chocolate?"`

---

## 🏗️ Arquitetura

```
pinguim-ai/
├── run.py                 # Entry point
├── requirements.txt       # Dependências Python
├── src/
│   ├── voice_assistant.py # Core: STT + TTS + LLM + Comandos
│   └── gui.py             # Interface Tkinter + System Tray
├── assets/
│   └── penguin.ico        # Ícone do pinguim
├── models/
│   └── vosk-model-pt/     # Modelo STT (baixado auto)
└── assets/
    └── penguin.ico        # Ícone do pinguim
```

### Tecnologias
| Componente | Tecnologia |
|------------|------------|
| **STT (Voz → Texto)** | Vosk (offline, PT-BR) |
| **TTS (Texto → Voz)** | pyttsx3 (Windows SAPI / voz Maria) |
| **LLM** | Ollama (qwen3.5:4b / llama3.2) |
| **GUI** | Tkinter + pystray (System Tray) |
| **Áudio** | sounddevice + pyttsx3 |

---

## 📋 Requisitos

| Item | Mínimo |
|------|--------|
| **Python** | 3.10+ |
| **RAM** | 8 GB (para modelo 4B) |
| **Disco** | 5 GB livres |
| **SO** | Windows 10/11, Linux, macOS |
| **Microfone** | Qualquer um |

---

## 🔧 Configuração

| Opção | Padrão | Descrição |
|-------|--------|-----------|
| Wake Word | `ei pinguim` | Palavra de ativação |
| Modelo LLM | `qwen3.5:4b` | Modelo Ollama |
| Voz TTS | `Microsoft Maria` | Voz PT-BR nativa |

> **Dica:** Modelos menores para PCs mais fracos:
> - `ollama pull qwen2:0.5b` (350 MB, rápido)
> - `ollama pull phi3:mini` (2.3 GB, bom equilíbrio)

---

## 🗺️ Roadmap - Próximas Atualizações

Veja [ROADMAP.md](ROADMAP.md) para detalhes completos.

### 🎯 v1.1 - Memória e Contexto
- [ ] **Memória de conversas** - Guarda histórico e "conhece" o usuário
- [ ] **Perfil do usuário** - Nome, preferências, rotinas
- [ ] **Contexto contínuo** - Lembra o que foi dito antes

### 📅 v1.2 - Informações Úteis
- [ ] **Data/Hora avançada** - Fuso horário, calendário, timers
- [ ] **Leitura de emails** - IMAP/Gmail/Outlook (offline via IMAP)
- [ ] **Notícias** - RSS/NewsAPI resumidas por voz
- [ ] **Clima** - Previsão por voz

### 🎨 v1.3 - Interface Melhorada
- [ ] **Tema escuro/claro** automático
- [ ] **Visualizador de onda de voz** em tempo real
- [ ] **Animações do pinguim** (olhos, bico, expressões)
- [ ] **Modo compacto** (barra fina no topo)

### 🔊 v1.4 - Áudio Avançado
- [ ] **Piper TTS** (voz neural offline, melhor qualidade)
- [ ] **Controle de volume por app** ("abaixa o Chrome")
- [ ] **Detecção de silêncio** inteligente
- [ ] **Múltiplos wake words** ("Ei pinguim", "Oi pinguim")

### 🔌 v1.5 - Integrações
- [ ] **Home Assistant** - Casa inteligente por voz
- [ ] **Spotify/YouTube Music** - Controle de música
- [ ] **WhatsApp/Telegram** - Enviar mensagens por voz
- [ ] **Calendário Google/Outlook** - Agendar compromissos

### 🧠 v2.0 - IA Avançada
- [ ] **RAG local** - Documentos pessoais como base de conhecimento
- [ ] **Agentes autônomos** - Tarefas complexas multi-passo
- [ ] **Plugin system** - Comunidade cria skills
- [ ] **Sync entre dispositivos** (opcional, criptografado)

---

## 🤝 Contribuindo

```bash
# 1. Fork o repositório
# 2. Crie branch: git checkout -b feature/nova-funcionalidade
# 3. Commit: git commit -m "feat: adiciona X"
# 3. Push: git push origin feature/nova-funcionalidade
# 4. Abra Pull Request
```

### Ideias para contribuir
- 🎨 Novos temas de interface
- 🌍 Traduções (inglês, espanhol, etc)
- 🔌 Novas integrações (Home Assistant, Spotify, etc)
- 🐛 Correção de bugs
- 📝 Documentação

---

## ❓ FAQ

**P: Precisa de internet?**
> R: Só na primeira instalação (baixar Ollama e modelo). Depois roda 100% offline.

**P: Funciona no Linux/macOS?**
> R: Sim! O código é multiplataforma. TTS usa `pyttsx3` (usa `espeak` no Linux, `nsss` no macOS).

**P: Qual modelo LLM usar?**
> R: `qwen3.5:4b` é o padrão (bom equilíbrio). Para PCs fracos: `qwen2:0.5b` ou `phi3:mini`.

**P: Como melhorar precisão da voz?**
> R: Microfone próximo, ambiente silencioso. Vosk small PT tem ~90% precisão.

**P: Dá para usar outra voz?**
> R: Sim! Em Configurações → Modelo Ollama, troque para `phi3:mini`, `llama3.2:3b`, etc.

---

## 📄 Licença

MIT License - Use, modifique, distribua livremente.

---

## 🙏 Créditos

| Projeto | Licença | Uso |
|---------|---------|-----|
| [Vosk](https://github.com/alphacep/vosk-api) | Apache 2.0 | STT offline |
| [Ollama](https://ollama.com) | MIT | LLM local |
| [pyttsx3](https://github.com/nateshmbhat/pyttsx3) | MIT | TTS |
| [pystray](https://github.com/moses-palmer/pystray) | MIT | System Tray |
| [Pillow](https://python-pillow.org) | HPND | Imagens |

---

## 📞 Suporte

- 🐛 **Bugs**: [Abra uma Issue](../../issues)
- 💡 **Ideias**: [Discussions](../../discussions)
- 📧 **Email**: pinguim-ai@exemplo.com

---

<div align="center">

**Feito com ❤️ para quem quer IA privada, gratuita e no controle do usuário**

⭐ **Deixe uma estrela se gostou!** ⭐

</div>