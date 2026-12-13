# 📋 Changelog - Pinguim AI

Todas as mudanças notáveis neste projeto serão documentadas neste arquivo.

O formato é baseado em [Keep a Changelog](https://keepachangelog.com/pt-BR/1.0.0/),
e este projeto adere a [Semantic Versioning](https://semver.org/lang/pt-BR/).

---

## [Unreleased] - Em desenvolvimento

### Adicionado
- Memória de conversas persistente (SQLite + criptografia AES-256)
- Perfil do usuário com preferências aprendidas
- Comando "O que eu disse ontem?"
- Leitura de emails via IMAP (Gmail, Outlook, Yahoo)
- Resumo de notícias via RSS/NewsAPI
- Previsão do tempo via OpenWeatherMap
- Temas Escuro/Claro/Auto
- Visualizador de onda de áudio em tempo real
- Pinguim animado com expressões
- Piper TTS (voz neural offline)
- Controle de volume por app
- Múltiplos wake words configuráveis

### Modificado
- Interface modernizada com animações
- Latência TTS reduzida 40%
- Precisão Vosk melhorada com vocabulário personalizado

### Corrigido
- Wake word falhando em ambientes ruidosos
- Vazamento de memória em conversas longas (>30 min)
- TTS travando em textos longos

---

## [1.0.0] - 2025-01-15

### Adicionado
- 🎤 **Wake Word**: "Ei pinguim" para ativação
- 🗣️ **STT Offline**: Vosk PT-BR (modelo small ~40MB)
- 🔊 **TTS**: pyttsx3 com voz Microsoft Maria PT-BR
- 🧠 **LLM Local**: Ollama (qwen3.5:4b padrão)
- 🖥️ **Interface**: Tkinter + pystray (System Tray)
- 🎯 **Comandos**:
  - Hora/Data: "Que horas são?", "Que dia é hoje?"
  - Apps: "Abre Chrome", "Abre calculadora", "Abre bloco de notas"
  - Web: "Pesquisa python tutorial"
  - IA: "Me diga uma piada", "Como faz bolo?"
- 📦 **Instalador**: PowerShell autocontido (baixa tudo)
- 🐧 **Atalhos**: Área de Trabalho + Menu Iniciar
- 🎨 **Tema**: Dark mode moderno com animações

### Técnico
- Python 3.10+
- Dependências: vosk, sounddevice, pyttsx3, ollama, pystray, tkinterdnd2
- Arquitetura modular: `voice_assistant.py` + `gui.py`
- System Tray com menu (Testar voz / Sair)
- Instalador PowerShell autocontido (baixa Ollama, modelos, código)

---

## [0.9.0-beta] - 2025-01-10

### Adicionado
- Protótipo funcional STT + TTS + LLM
- Interface básica Tkinter
- Wake word "Ei pinguim"
- Comandos básicos (hora, apps, web)

### Conhecido
- Interface sem tema dark
- Sem system tray
- Instalação manual apenas
- Apenas Windows

---

## 📅 Próximas Versões

### v1.1.0 - Q1 2025
- Memória de conversas (SQLite + criptografia)
- Perfil do usuário
- Contexto contínuo

### v1.2.0 - Q1 2025
- Leitura de emails (IMAP)
- Notícias RSS/NewsAPI
- Clima (OpenWeatherMap)
- Timers/alarmes

### v1.3.0 - Q2 2025
- Temas Escuro/Claro/Auto
- Pinguim animado
- Modo compacto

### v1.4.0 - Q2 2025
- Piper TTS (voz neural)
- Volume por app
- Múltiplos wake words

### v1.5.0 - Q3 2025
- Home Assistant
- Spotify/YouTube Music
- Calendário Google/Outlook

### v2.0.0 - Q4 2025
- RAG Local (documentos pessoais)
- Agentes autônomos
- Sistema de plugins
- Sync criptografado entre dispositivos

---

## 📝 Formato do Changelog

```markdown
## [versão] - YYYY-MM-DD

### Adicionado
- Nova funcionalidade

### Modificado
- Mudança em funcionalidade existente

### Depreciado
- Funcionalidade que será removida

### Removido
- Funcionalidade removida

### Corrigido
- Correção de bug

### Segurança
- Correção de vulnerabilidade
```

---

## 🔗 Links

- [Roadmap completo](ROADMAP.md)
- [Issues abertas](../../issues)
- [Releases](../../releases)