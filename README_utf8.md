# ?? Pinguim AI - Assistente de Voz Offline

<div align="center">

![Pinguim AI](assets/penguin.ico)

**Um assistente de voz 100% offline, gratuito e que roda no seu computador**

[![Python](https://img.shields.io/badge/Python-3.10+-blue.svg)](https://python.org)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/Platform-Windows%20%7C%20Linux%20%7C%20macOS-lightgrey.svg)]()
[![Ollama](https://img.shields.io/badge/Powered%20by-Ollama-orange.svg)](https://ollama.com)

</div>

---

## ?? O que ‚ o Pinguim AI?

O **Pinguim AI** ‚ um assistente de voz que roda **completamente no seu computador** - sem nuvem, sem conta, sem mensalidade. Ele entende sua voz, responde falando e executa tarefas.

### ? Funcionalidades Atuais

| Funcionalidade | Descri‡Æo |
|----------------|-----------|
| ?? **Wake Word** | Diga "Ei pinguim" para ativar |
| ??? **Resposta por Voz** | Usa Windows TTS (voz Maria PT-BR) |
| ?? **IA Local** | Roda Llama/Qwen via Ollama (offline) |
| ?? **Hora e Data** | "Que horas sÆo?", "Que dia ‚ hoje?" |
| ?? **Abrir Apps** | Chrome, Calculadora, Bloco de Notas, Terminal |
| ?? **Pesquisa Web** | "Pesquisa python tutorial" |
| ?? **Conversa Livre** | Pergunte qualquer coisa para a IA local |

---

## ?? Instala‡Æo R pida (1 clique)

### Windows
1. Baixe [`PinguimAI_Instalador.ps1`](PinguimAI_Instalador.ps1)
2. **BotÆo direito**  **"Executar com PowerShell"**
3. Aguarde (baixar  Ollama, modelo IA ~3GB, dependˆncias)
4. Pronto! Öcone ?? na µrea de Trabalho e Menu Iniciar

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

## ?? Como Usar

1. **Abra** o Pinguim AI (¡cone ?? na µrea de Trabalho)
2. Clique em **"?? Testar"**  ouve "Ol ! Eu sou o Pinguim AI"
3. Clique em **"? Iniciar"**
4. **Diga**: `"Ei pinguim"`  ouve um *ding*
5. **Comande**:
   - `"Que horas sÆo?"`
   - `"Que dia ‚ hoje?"`
   - `"Abre Chrome"`
   - `"Abre calculadora"`
   - `"Pesquisa python tutorial"`
   - `"Me diga uma piada"`
   - `"Como faz bolo de chocolate?"`

---

## ??? Arquitetura

```
pinguim-ai/
ÃÄÄ run.py                 # Entry point
ÃÄÄ requirements.txt       # Dependˆncias Python
ÃÄÄ src/
³   ÃÄÄ voice_assistant.py # Core: STT + TTS + LLM + Comandos
³   ÀÄÄ gui.py             # Interface Tkinter + System Tray
ÃÄÄ assets/
³   ÀÄÄ penguin.ico        # Öcone do pinguim
ÃÄÄ models/
³   ÀÄÄ vosk-model-pt/     # Modelo STT (baixado auto)
ÀÄÄ assets/
    ÀÄÄ penguin.ico        # Öcone do pinguim
```

### Tecnologias
| Componente | Tecnologia |
|------------|------------|
| **STT (Voz  Texto)** | Vosk (offline, PT-BR) |
| **TTS (Texto  Voz)** | pyttsx3 (Windows SAPI / voz Maria) |
| **LLM** | Ollama (qwen3.5:4b / llama3.2) |
| **GUI** | Tkinter + pystray (System Tray) |
| **µudio** | sounddevice + pyttsx3 |

---

## ?? Requisitos

| Item | M¡nimo |
|------|--------|
| **Python** | 3.10+ |
| **RAM** | 8 GB (para modelo 4B) |
| **Disco** | 5 GB livres |
| **SO** | Windows 10/11, Linux, macOS |
| **Microfone** | Qualquer um |

---

## ?? Configura‡Æo

| Op‡Æo | PadrÆo | Descri‡Æo |
|-------|--------|-----------|
| Wake Word | `ei pinguim` | Palavra de ativa‡Æo |
| Modelo LLM | `qwen3.5:4b` | Modelo Ollama |
| Voz TTS | `Microsoft Maria` | Voz PT-BR nativa |

> **Dica:** Modelos menores para PCs mais fracos:
> - `ollama pull qwen2:0.5b` (350 MB, r pido)
> - `ollama pull phi3:mini` (2.3 GB, bom equil¡brio)

---

## ??? Roadmap - Pr¢ximas Atualiza‡äes

Veja [ROADMAP.md](ROADMAP.md) para detalhes completos.

### ?? v1.1 - Mem¢ria e Contexto
- [ ] **Mem¢ria de conversas** - Guarda hist¢rico e "conhece" o usu rio
- [ ] **Perfil do usu rio** - Nome, preferˆncias, rotinas
- [ ] **Contexto cont¡nuo** - Lembra o que foi dito antes

### ?? v1.2 - Informa‡äes éteis
- [ ] **Data/Hora avan‡ada** - Fuso hor rio, calend rio, timers
- [ ] **Leitura de emails** - IMAP/Gmail/Outlook (offline via IMAP)
- [ ] **Not¡cias** - RSS/NewsAPI resumidas por voz
- [ ] **Clima** - PrevisÆo por voz

### ?? v1.3 - Interface Melhorada
- [ ] **Tema escuro/claro** autom tico
- [ ] **Visualizador de onda de voz** em tempo real
- [ ] **Anima‡äes do pinguim** (olhos, bico, expressäes)
- [ ] **Modo compacto** (barra fina no topo)

### ?? v1.4 - µudio Avan‡ado
- [ ] **Piper TTS** (voz neural offline, melhor qualidade)
- [ ] **Controle de volume por app** ("abaixa o Chrome")
- [ ] **Detec‡Æo de silˆncio** inteligente
- [ ] **M£ltiplos wake words** ("Ei pinguim", "Oi pinguim")

### ?? v1.5 - Integra‡äes
- [ ] **Home Assistant** - Casa inteligente por voz
- [ ] **Spotify/YouTube Music** - Controle de m£sica
- [ ] **WhatsApp/Telegram** - Enviar mensagens por voz
- [ ] **Calend rio Google/Outlook** - Agendar compromissos

### ?? v2.0 - IA Avan‡ada
- [ ] **RAG local** - Documentos pessoais como base de conhecimento
- [ ] **Agentes aut“nomos** - Tarefas complexas multi-passo
- [ ] **Plugin system** - Comunidade cria skills
- [ ] **Sync entre dispositivos** (opcional, criptografado)

---

## ?? Contribuindo

```bash
# 1. Fork o reposit¢rio
# 2. Crie branch: git checkout -b feature/nova-funcionalidade
# 3. Commit: git commit -m "feat: adiciona X"
# 3. Push: git push origin feature/nova-funcionalidade
# 4. Abra Pull Request
```

### Ideias para contribuir
- ?? Novos temas de interface
- ?? Tradu‡äes (inglˆs, espanhol, etc)
- ?? Novas integra‡äes (Home Assistant, Spotify, etc)
- ?? Corre‡Æo de bugs
- ?? Documenta‡Æo

---

## ? FAQ

**P: Precisa de internet?**
> R: S¢ na primeira instala‡Æo (baixar Ollama e modelo). Depois roda 100% offline.

**P: Funciona no Linux/macOS?**
> R: Sim! O c¢digo ‚ multiplataforma. TTS usa `pyttsx3` (usa `espeak` no Linux, `nsss` no macOS).

**P: Qual modelo LLM usar?**
> R: `qwen3.5:4b` ‚ o padrÆo (bom equil¡brio). Para PCs fracos: `qwen2:0.5b` ou `phi3:mini`.

**P: Como melhorar precisÆo da voz?**
> R: Microfone pr¢ximo, ambiente silencioso. Vosk small PT tem ~90% precisÆo.

**P: D  para usar outra voz?**
> R: Sim! Em Configura‡äes  Modelo Ollama, troque para `phi3:mini`, `llama3.2:3b`, etc.

---

## ?? Licen‡a

MIT License - Use, modifique, distribua livremente.

---

## ?? Cr‚ditos

| Projeto | Licen‡a | Uso |
|---------|---------|-----|
| [Vosk](https://github.com/alphacep/vosk-api) | Apache 2.0 | STT offline |
| [Ollama](https://ollama.com) | MIT | LLM local |
| [pyttsx3](https://github.com/nateshmbhat/pyttsx3) | MIT | TTS |
| [pystray](https://github.com/moses-palmer/pystray) | MIT | System Tray |
| [Pillow](https://python-pillow.org) | HPND | Imagens |

---

## ?? Suporte

- ?? **Bugs**: [Abra uma Issue](../../issues)
- ?? **Ideias**: [Discussions](../../discussions)
- ?? **Email**: pinguim-ai@exemplo.com

---

<div align="center">

**Feito com ?? para quem quer IA privada, gratuita e no controle do usu rio**

? **Deixe uma estrela se gostou!** ?

</div>
