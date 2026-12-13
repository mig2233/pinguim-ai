# 📥 Guia de Instalação - Pinguim AI

> **Tempo estimado:** 5-10 minutos (depende da velocidade de internet)

---

## 🪟 Windows (Recomendado)

### Opção 1: Instalador Automático (Mais Fácil) ⭐

1. Baixe [`PinguimAI_Instalador.ps1`](PinguimAI_Instalador.ps1)
2. **Botão direito no arquivo** → **"Executar com PowerShell"**
3. Se aparecer aviso do Windows: **"Mais informações"** → **"Executar assim mesmo"**
4. Aguarde... (baixa Ollama ~200MB, modelo IA ~3GB, dependências)
5. **Pronto!** Ícone 🐧 na Área de Trabalho e Menu Iniciar

> **Nota:** Se der erro de execução, abra PowerShell como Admin e rode:
> ```powershell
> Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
> ```

---

### Opção 2: Instalação Manual (Controle Total)

#### 1. Instalar Ollama
```powershell
# Via winget (recomendado)
winget install Ollama.Ollama

# OU baixe em: https://ollama.com/download
```

#### 2. Iniciar Ollama
```powershell
# Abra NOVO terminal e rode:
ollama serve
# Deixe este terminal aberto!
```

#### 3. Baixar Modelo de IA
```powershell
# Em OUTRO terminal (enquanto ollama serve roda):
ollama pull qwen3.5:4b
# Aguarde baixar ~3GB
```

#### 4. Clonar e Rodar Pinguim AI
```powershell
git clone https://github.com/seu-usuario/pinguim-ai.git
cd pinguim-ai
pip install -r requirements.txt
python run.py gui
```

---

## 🐧 Linux (Ubuntu/Debian/Fedora/Arch)

### 1. Dependências do Sistema
```bash
# Ubuntu/Debian
sudo apt update && sudo apt install -y python3 python3-pip python3-venv git portaudio19-dev

# Fedora
sudo dnf install python3 python3-pip git portaudio-devel

# Arch
sudo pacman -S python python-pip git portaudio
```

### 2. Instalar Ollama
```bash
curl -fsSL https://ollama.com/install.sh | sh
```

### 3. Iniciar Serviços
```bash
# Terminal 1:
ollama serve

# Terminal 2:
ollama pull qwen3.5:4b
```

### 4. Pinguim AI
```bash
git clone https://github.com/seu-usuario/pinguim-ai.git
cd pinguim-ai
python -m venv venv
source venv/bin/activate
pip install -r requirements.txt
python run.py gui
```

---

## 🍎 macOS

### 1. Homebrew (Recomendado)
```bash
# Instalar Homebrew se não tiver: https://brew.sh
brew install python git portaudio ollama
```

### 2. Ollama
```bash
ollama serve &
ollama pull qwen3.5:4b
```

### 3. Pinguim AI
```bash
git clone https://github.com/seu-usuario/pinguim-ai.git
cd pinguim-ai
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
python run.py gui
```

---

## 🐳 Docker (Opcional)

```dockerfile
# Dockerfile
FROM python:3.11-slim
RUN apt-get update && apt-get install -y portaudio19-dev git
WORKDIR /app
COPY requirements.txt .
RUN pip install -r requirements.txt
COPY . .
CMD ["python", "run.py", "gui"]
```

```bash
# Build
docker build -t pinguim-ai .

# Run (precisa acesso ao microfone e áudio)
docker run -it --device /dev/snd --ipc=host pinguim-ai
```

---

## ✅ Verificação Pós-Instalação

### 1. Abra o Pinguim AI
- Ícone 🐧 na Área de Trabalho → **Duplo clique**
- Ou: `python run.py gui`

### 2. Teste a Voz
1. Clique **"🔊 Testar"**
2. Deve ouvir: *"Olá! Eu sou o Pinguim AI. Estou funcionando perfeitamente."*

### 3. Ative o Assistente
1. Clique **"▶ Iniciar"**
2. Status muda para **"🟢 Ouvindo..."**

### 4. Teste Comandos
Diga claramente: **"Ei pinguim"** → ouve *ding*

Então tente:
- `"Que horas são?"`
- `"Que dia é hoje?"`
- `"Abre Chrome"`
- `"Me diga uma piada"`

---

## 🔧 Configurações Avançadas

### Mudar Wake Word
Na GUI → Campo "Wake word" → Ex: `"oi pinguim"` → Enter

### Mudar Modelo LLM
Na GUI → Campo "Modelo Ollama" → Exemplos:
| Modelo | Tamanho | Qualidade | Velocidade |
|--------|---------|-----------|------------|
| `qwen2:0.5b` | 350 MB | Boa | Muito Rápida |
| `phi3:mini` | 2.3 GB | Boa | Rápida |
| `llama3.2:3b` | 2 GB | Muito Boa | Rápida |
| `qwen3.5:4b` | 3 GB | Excelente | Normal |

```bash
# Para baixar outro modelo:
ollama pull phi3:mini
```

### Mudar Voz TTS
Edite `src/voice_assistant.py` → linha ~100:
```python
for v in voices:
    if 'portuguese' in v.name.lower() or 'brazil' in v.name.lower():
        self.tts_engine.setProperty('voice', v.id)
        break
# Mude para voz específica se quiser
```

---

## 🐛 Problemas Comuns

| Problema | Solução |
|----------|---------|
| **"Ollama não encontrado"** | Reinicie terminal após instalar Ollama |
| **"Modelo não encontrado"** | Rode `ollama pull qwen3.5:4b` |
| **Microfone não capta** | Configurações Windows → Privacidade → Microfone → Ative para Python |
| **Voz não sai** | Verifique volume do sistema / dispositivo de saída correto |
| **Erro `portaudio`** | `pip install pyaudio` ou instale `portaudio19-dev` (Linux) |
| **Janela não abre** | Rode no terminal nativo (CMD/PowerShell), não no Git Bash |

---

## 🗂️ Onde Ficam os Arquivos

| Item | Localização |
|------|-------------|
| **Instalação** | `%LOCALAPPDATA%\PinguimAI\` |
| **Modelo Vosk** | `%LOCALAPPDATA%\PinguimAI\models\vosk-model-pt\` |
| **Logs/Conversas** | `%LOCALAPPDATA%\PinguimAI\memory.db` (futuro) |
| **Config Ollama** | `%USERPROFILE%\.ollama\` |
| **Modelos Ollama** | `%USERPROFILE%\.ollama\models\` |

---

## 🔄 Atualizando

```bash
cd pasta-do-pinguim-ai
git pull
pip install -r requirements.txt --upgrade
# Modelos Ollama:
ollama pull qwen3.5:4b  # puxa versão mais nova
```

---

## 📞 Ainda com Problemas?

1. Verifique [Issues](../../issues) existentes
2. Abra nova [Issue](../../issues/new) com:
   - OS (Windows 10/11, Ubuntu 22.04, etc)
   - Python version (`python --version`)
   - Log completo do erro
   - O que já tentou

---

## 🎉 Pronto!

Se chegou aqui funcionando: **Parabéns!** 🎉

Agora é só dizer **"Ei pinguim"** e começar a usar seu assistente offline, privado e gratuito!

---

*Última atualização: Janeiro 2025*