# 🗺️ Roadmap - Pinguim AI

> **Visão:** Criar o melhor assistente de voz offline, gratuito e que realmente "conhece" o usuário.

---

## 📅 Versões Planejadas

### 🎯 v1.0 - **Lançamento Inicial** ✅
*Status: Concluído*
- [x] Wake word "Ei pinguim"
- [x] STT offline (Vosk PT-BR)
- [x] TTS via Windows SAPI (voz Maria)
- [x] LLM local via Ollama (qwen3.5:4b)
- [x] Interface Tkinter + System Tray
- [x] Comandos: hora, data, abrir apps, pesquisa web, conversa livre
- [x] Instalador PowerShell autocontido

---

### 🧠 v1.1 - **Memória e Conhecimento do Usuário** 🎯 *Próximo*
*Meta: Q1 2025*

| Feature | Descrição | Prioridade |
|---------|-----------|------------|
| **Memória de conversas** | Salva histórico em SQLite local, criptografado | 🔴 Alta |
| **Perfil do usuário** | Nome, apelidos, preferências, rotinas | 🔴 Alta |
| **Contexto contínuo** | Lembra últimas 10 interações para referências | 🔴 Alta |
| **"O que eu disse ontem?"** | Recupera conversas por data | 🟡 Média |
| **Preferências aprendidas** | "Gosto de piadas curtas", "Prefiro Celsius" | 🟡 Média |

**Detalhes técnicos:**
- Banco SQLite local (`~/.pinguim/memory.db`) com criptografia AES-256
- Embeddings locais (sentence-transformers) para busca semântica no histórico
- API interna: `memory.save()`, `memory.recall()`, `memory.forget()`

---

### 📅 v1.2 - **Informações Úteis no Dia a Dia**
*Meta: Q1 2025*

| Feature | Descrição | Prioridade |
|---------|-----------|------------|
| **Data/Hora avançada** | "Que dia da semana dia 25?", "Quantos dias pro Natal?" | 🔴 Alta |
| **Timers e alarmes** | "Me acorda às 7", "Timer de 10 min" | 🔴 Alta |
| **Leitura de emails** | IMAP (Gmail, Outlook, Yahoo) - offline first | 🟡 Média |
| **Resumo de notícias** | RSS feeds + NewsAPI → resumo por voz | 🟡 Média |
| **Clima** | OpenWeatherMap → "Vai chover hoje?" | 🟡 Média |
| **Calendário** | Google/Outlook local → "O que tenho amanhã?" | 🟢 Baixa |

**Detalhes técnicos - Emails:**
```python
# src/integrations/email.py
class EmailReader:
    def __init__(self, imap_server, email, password):
        # Conexão IMAP com SSL
        # Busca não lidos, resumo por voz
        # Filtros: remetente, assunto, data
```

---

### 🎨 v1.3 - **Interface Moderna e Expressiva**
*Meta: Q2 2025*

| Feature | Descrição | Prioridade |
|---------|-----------|------------|
| **Temas** | Escuro/Claro/Auto (segue sistema) | 🔴 Alta |
| **Visualizador de áudio** | Onda de voz em tempo real (canvas) | 🟡 Média |
| **Pinguim animado** | Olhos piscam, bico mexe, expressões (feliz, pensando, confuso) | 🟡 Média |
| **Modo compacto** | Barra fina no topo (tipo Kobi) | 🟡 Média |
| **Notificações visuais** | Toast nativo Windows/Linux/macOS | 🟢 Baixa |

**Mockup do pinguim animado:**
```
Estado: Ouvindo      Estado: Pensando      Estado: Falando
   🐧                    🐧                   🐧
  (o.o)                 (-.-)                (o.o)
   > <                   > <                  > <
  /_\                   /_\                  /_\
```

---

### 🔊 v1.4 - **Áudio de Qualidade**
*Meta: Q2 2025*

| Feature | Descrição | Prioridade |
|---------|-----------|------------|
| **Piper TTS** | Voz neural offline (muito melhor que SAPI) | 🔴 Alta |
| **Volume por app** | "Abaixa o Chrome", "Spotify 50%" | 🟡 Média |
| **VAD inteligente** | Detecção de fim de fala sem timeout fixo | 🟡 Média |
| **Múltiplos wake words** | "Ei pinguim", "Oi pinguim", "Pinguim" | 🟢 Baixa |
| **Ditado contínuo** | Modo "escreve isso" para textos longos | 🟢 Baixa |

**Implementação Piper:**
```bash
# Modelo PT-BR de alta qualidade
piper-tts --model pt_BR-faber-medium.onnx
# Qualidade muito superior ao SAPI nativo
```

---

### 🔌 v1.5 - **Ecossistema e Integrações**
*Meta: Q3 2025*

| Integração | Comando de Exemplo | Status |
|------------|-------------------|--------|
| **Home Assistant** | "Acende a luz da sala" | 🟡 Planejado |
| **Spotify** | "Toca minha playlist rock" | 🟡 Planejado |
| **YouTube Music** | "Toca Legião Urbana" | 🟢 Futuro |
| **WhatsApp/Telegram** | "Manda pro João: chego em 10 min" | 🟢 Futuro |
| **Calendário Google** | "Agenda reunião amanhã 10h" | 🟡 Planejado |
| **Trello/Notion** | "Cria card: comprar leite" | 🟢 Futuro |

---

### 🧠 v2.0 - **IA Verdadeiramente Pessoal**
*Meta: Q4 2025*

| Feature | Descrição |
|---------|-----------|
| **RAG Local** | Seus PDFs, notas, docs como base de conhecimento |
| **Agentes Autônomos** | "Planeja minha viagem pro RJ" → busca voos, hotel, roteiro |
| **Sistema de Plugins** | Comunidade cria skills (pip install pinguim-skill-xyz) |
| **Sync Criptografado** | Sync opcional entre dispositivos (AES-256, chave do usuário) |
| **Modo Privacidade Total** | Zero telemetria, zero rede (exceto updates manuais) |

---

## 🛠️ Como Contribuir no Roadmap

### Sugerir nova feature
1. Abra [Issue](../../issues/new?template=feature_request.md)
2. Use label `roadmap`
3. Descreva: problema → solução → prioridade

### Votar em features
- Reaja com 👍 em Issues existentes
- Top 5 mais votadas entram no próximo sprint

### Implementar
```bash
# 1. Comente na issue: "Vou trabalhar nisso"
# 2. Fork → branch feature/nome
# 2. PR com testes
# 3. Code review → merge
```

---

## 📊 Priorização (Framework RICE)

| Feature | Reach | Impact | Confidence | Effort | Score |
|---------|-------|--------|------------|--------|-------|
| Memória conversas | 100% | 5 | 90% | 2 semanas | **225** |
| Piper TTS | 100% | 4 | 95% | 1 semana | **380** |
| Leitura emails | 60% | 4 | 80% | 3 semanas | **64** |
| Temas UI | 100% | 2 | 100% | 1 semana | **200** |
| Home Assistant | 30% | 5 | 70% | 2 semanas | **52.5** |

> **Fórmula:** (Reach × Impact × Confidence) / Effort

---

## 📅 Cronograma Visual

```
2025
Q1: ████████ v1.1 Memória + ████ v1.2 Email/Notícias/Clima
Q2: ████████ v1.3 UI/Animações + ████ v1.4 Piper TTS/Volume
Q3: ████████ v1.5 Integrações (HA, Spotify, Calendário)
Q4: ████████ v2.0 RAG Local + Agentes + Plugins + Sync
```

---

## 🏷️ Labels do GitHub

| Label | Cor | Uso |
|-------|-----|-----|
| `roadmap:v1.1` | 🔵 Azul | Próximo release |
| `roadmap:v1.2` | 🟢 Verde | Próximo |
| `roadmap:v1.3` | 🟣 Roxo | Interface |
| `roadmap:v1.4` | 🟠 Laranja | Áudio |
| `roadmap:v1.5` | 🔴 Vermelho | Integrações |
| `roadmap:v2.0` | ⚫ Preto | Grande marco |
| `good-first-issue` | 🟢 Verde | Para iniciantes |
| `help-wanted` | 🟡 Amarelo | Precisa ajuda |
| `breaking-change` | 🔴 Vermelho | API breaking |

---

## 📝 Changelog Template

```markdown
## [1.1.0] - 2025-01-15
### Adicionado
- Memória de conversas persistente (SQLite + criptografia)
- Perfil do usuário com preferências aprendidas
- Comando "O que eu disse ontem?"

### Melhorado
- Precisão do Vosk com vocabulário personalizado
- Latência TTS reduzida 40%

### Corrigido
- Wake word falhando em ambientes ruidosos
- Memória vazando em conversas longas
```

---

## 🔗 Links Úteis

- [Issues abertas](../../issues)
- [Projects (Kanban)](../../projects)
- [Discussions](../../discussions)
- [Wiki](../../wiki)

---

> **Dica:** Quer ver uma feature implementada mais rápido? Abra um PR! 🚀