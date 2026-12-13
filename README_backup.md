# ÐY?õ Pinguim AI - Assistente de Voz Offline

<div align="center">

![Pinguim AI](assets/penguin.ico)

**Um assistente de voz 100% offline, gratuito e que roda no seu computador**

[![Python](https://img.shields.io/badge/Python-3.10+-blue.svg)](https://python.org)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/Platform-Windows%20%7C%20Linux%20%7C%20macOS-lightgrey.svg)]()
[![Ollama](https://img.shields.io/badge/Powered%20by-Ollama-orange.svg)](https://ollama.com)

</div>

---

## ÐYZî O que Ç¸ o Pinguim AI?

O **Pinguim AI** Ç¸ um assistente de voz que roda **completamente no seu computador** ƒ?" sem nuvem, sem conta, sem mensalidade. Ele entende sua voz, responde falando e executa tarefas.

### ƒoù Funcionalidades Atuais

| Funcionalidade | DescriÇõÇœo |
|----------------|-----------|
| ÐYZÏ **Wake Word** | Diga "Ei pinguim" para ativar |
| ÐY-œ‹÷? **Resposta por Voz** | Usa Windows TTS (voz Maria PT-BR) |
| ÐYõÿ **IA Local** | Roda Llama/Qwen via Ollama (offline) |
| ÐY? **Hora e Data** | "Que horas sÇœo?", "Que dia Ç¸ hoje?" |
| ÐYO? **Abrir Apps** | Chrome, Calculadora, Bloco de Notas, Terminal |
| ÐY"? **Pesquisa Web** | "Pesquisa python tutorial" |
| ÐYÏ- **Conversa Livre** | Pergunte qualquer coisa para a IA local |

---

## ÐYs? InstalaÇõÇœo RÇ­pida (1 clique)

### Windows
1. Baixe [`PinguimAI_Instalador.ps1`](PinguimAI_Instalador.ps1)
2. **BotÇœo direito** ƒÅ' **"Executar com PowerShell"**
3. Aguarde (baixarÇ­ Ollama, modelo IA ~3GB, dependÇ¦ncias)
4. Pronto! Ç?cone ÐY?õ na Ç?rea de Trabalho e Menu Iniciar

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

## ÐYZÏ Como Usar

1. **Abra** o Pinguim AI (Çðcone ÐY?õ na Ç?rea de Trabalho)
2. Clique em **"ÐY"S Testar"** ƒÅ' ouve "OlÇ­! Eu sou o Pinguim AI"
3. Clique em **"ƒ-ô Iniciar"**
4. **Diga**: `"Ei pinguim"` ƒÅ' ouve um *ding*
5. **Comande**:
   - `"Que horas sÇœo?"`
   - `"Que dia Ç¸ hoje?"`
   - `"Abre Chrome"`
   - `"Abre calculadora"`
   - `"Pesquisa python tutorial"`
   - `"Me diga uma piada"`
   - `"Como faz bolo de chocolate?"`

---

## ÐY?-‹÷? Arquitetura

```
pinguim-ai/
ƒ"oƒ"?ƒ"? run.py                 # Entry point
ƒ"oƒ"?ƒ"? requirements.txt       # DependÇ¦ncias Python
ƒ"oƒ"?ƒ"? src/
ƒ"'   ƒ"oƒ"?ƒ"? voice_assistant.py # Core: STT + TTS + LLM + Comandos
ƒ"'   ƒ""ƒ"?ƒ"? gui.py             # Interface Tkinter + System Tray
ƒ"oƒ"?ƒ"? assets/
ƒ"'   ƒ""ƒ"?ƒ"? penguin.ico        # Ç?cone do pinguim
ƒ"oƒ"?ƒ"? models/
ƒ"'   ƒ""ƒ"?ƒ"? vosk-model-pt/     # Modelo STT (baixado auto)
ƒ""ƒ"?ƒ"? assets/
    ƒ""ƒ"?ƒ"? penguin.ico        # Ç?cone do pinguim
```

### Tecnologias
| Componente | Tecnologia |
|------------|------------|
| **STT (Voz ƒÅ' Texto)** | Vosk (offline, PT-BR) |
| **TTS (Texto ƒÅ' Voz)** | pyttsx3 (Windows SAPI / voz Maria) |
| **LLM** | Ollama (qwen3.5:4b / llama3.2) |
| **GUI** | Tkinter + pystray (System Tray) |
| **Ç?udio** | sounddevice + pyttsx3 |

---

## ÐY"< Requisitos

| Item | MÇðnimo |
|------|--------|
| **Python** | 3.10+ |
| **RAM** | 8 GB (para modelo 4B) |
| **Disco** | 5 GB livres |
| **SO** | Windows 10/11, Linux, macOS |
| **Microfone** | Qualquer um |

---

## ÐY"õ ConfiguraÇõÇœo

| OpÇõÇœo | PadrÇœo | DescriÇõÇœo |
|-------|--------|-----------|
| Wake Word | `ei pinguim` | Palavra de ativaÇõÇœo |
| Modelo LLM | `qwen3.5:4b` | Modelo Ollama |
| Voz TTS | `Microsoft Maria` | Voz PT-BR nativa |

> **Dica:** Modelos menores para PCs mais fracos:
> - `ollama pull qwen2:0.5b` (350 MB, rÇ­pido)
> - `ollama pull phi3:mini` (2.3 GB, bom equilÇðbrio)

---

## ÐY-§‹÷? Roadmap - PrÇüximas AtualizaÇõÇæes

Veja [ROADMAP.md](ROADMAP.md) para detalhes completos.

### ÐYZî v1.1 - MemÇüria e Contexto
- [ ] **MemÇüria de conversas** - Guarda histÇürico e "conhece" o usuÇ­rio
- [ ] **Perfil do usuÇ­rio** - Nome, preferÇ¦ncias, rotinas
- [ ] **Contexto contÇðnuo** - Lembra o que foi dito antes

### ÐY". v1.2 - InformaÇõÇæes Çsteis
- [ ] **Data/Hora avanÇõada** - Fuso horÇ­rio, calendÇ­rio, timers
- [ ] **Leitura de emails** - IMAP/Gmail/Outlook (offline via IMAP)
- [ ] **NotÇðcias** - RSS/NewsAPI resumidas por voz
- [ ] **Clima** - PrevisÇœo por voz

### ÐYZù v1.3 - Interface Melhorada
- [ ] **Tema escuro/claro** automÇ­tico
- [ ] **Visualizador de onda de voz** em tempo real
- [ ] **AnimaÇõÇæes do pinguim** (olhos, bico, expressÇæes)
- [ ] **Modo compacto** (barra fina no topo)

### ÐY"S v1.4 - Ç?udio AvanÇõado
- [ ] **Piper TTS** (voz neural offline, melhor qualidade)
- [ ] **Controle de volume por app** ("abaixa o Chrome")
- [ ] **DetecÇõÇœo de silÇ¦ncio** inteligente
- [ ] **MÇ§ltiplos wake words** ("Ei pinguim", "Oi pinguim")

### ÐY"O v1.5 - IntegraÇõÇæes
- [ ] **Home Assistant** - Casa inteligente por voz
- [ ] **Spotify/YouTube Music** - Controle de mÇ§sica
- [ ] **WhatsApp/Telegram** - Enviar mensagens por voz
- [ ] **CalendÇ­rio Google/Outlook** - Agendar compromissos

### ÐYõÿ v2.0 - IA AvanÇõada
- [ ] **RAG local** - Documentos pessoais como base de conhecimento
- [ ] **Agentes autÇïnomos** - Tarefas complexas multi-passo
- [ ] **Plugin system** - Comunidade cria skills
- [ ] **Sync entre dispositivos** (opcional, criptografado)

---

## ÐYÏ? Contribuindo

```bash
# 1. Fork o repositÇürio
# 2. Crie branch: git checkout -b feature/nova-funcionalidade
# 3. Commit: git commit -m "feat: adiciona X"
# 3. Push: git push origin feature/nova-funcionalidade
# 4. Abra Pull Request
```

### Ideias para contribuir
- ÐYZù Novos temas de interface
- ÐYO? TraduÇõÇæes (inglÇ¦s, espanhol, etc)
- ÐY"O Novas integraÇõÇæes (Home Assistant, Spotify, etc)
- ÐY?> CorreÇõÇœo de bugs
- ÐY"? DocumentaÇõÇœo

---

## ƒ?" FAQ

**P: Precisa de internet?**
> R: SÇü na primeira instalaÇõÇœo (baixar Ollama e modelo). Depois roda 100% offline.

**P: Funciona no Linux/macOS?**
> R: Sim! O cÇüdigo Ç¸ multiplataforma. TTS usa `pyttsx3` (usa `espeak` no Linux, `nsss` no macOS).

**P: Qual modelo LLM usar?**
> R: `qwen3.5:4b` Ç¸ o padrÇœo (bom equilÇðbrio). Para PCs fracos: `qwen2:0.5b` ou `phi3:mini`.

**P: Como melhorar precisÇœo da voz?**
> R: Microfone prÇüximo, ambiente silencioso. Vosk small PT tem ~90% precisÇœo.

**P: DÇ­ para usar outra voz?**
> R: Sim! Em ConfiguraÇõÇæes ƒÅ' Modelo Ollama, troque para `phi3:mini`, `llama3.2:3b`, etc.

---

## ÐY"" LicenÇõa

MIT License - Use, modifique, distribua livremente.

---

## ÐYT? CrÇ¸ditos

| Projeto | LicenÇõa | Uso |
|---------|---------|-----|
| [Vosk](https://github.com/alphacep/vosk-api) | Apache 2.0 | STT offline |
| [Ollama](https://ollama.com) | MIT | LLM local |
| [pyttsx3](https://github.com/nateshmbhat/pyttsx3) | MIT | TTS |
| [pystray](https://github.com/moses-palmer/pystray) | MIT | System Tray |
| [Pillow](https://python-pillow.org) | HPND | Imagens |

---

## ÐY"z Suporte

- ÐY?> **Bugs**: [Abra uma Issue](../../issues)
- ÐY'­ **Ideias**: [Discussions](../../discussions)
- ÐY"õ **Email**: pinguim-ai@exemplo.com

---

<div align="center">

**Feito com ƒ?Ï‹÷? para quem quer IA privada, gratuita e no controle do usuÇ­rio**

ƒð? **Deixe uma estrela se gostou!** ƒð?

</div>
