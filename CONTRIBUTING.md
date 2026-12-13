# 🤝 Guia de Contribuição - Pinguim AI

> Obrigado por querer contribuir! 🐧

---

## 🚀 Como Começar

### 1. Fork e Clone
```bash
# 1. Fork no GitHub (botão Fork no topo)
# 2. Clone seu fork
git clone https://github.com/SEU-USUARIO/pinguim-ai.git
cd pinguim-ai

# 3. Adicione upstream (repositório original)
git remote add upstream https://github.com/morluto/pinguim-ai.git
```

### 2. Ambiente de Desenvolvimento
```bash
# Crie venv
python -m venv venv
source venv/bin/activate  # Linux/macOS
# ou
venv\Scripts\activate     # Windows

# Instale dependências
pip install -r requirements.txt
pip install -r requirements-dev.txt  # se existir

# Instale pre-commit hooks
pip install pre-commit
pre-commit install
```

### 3. Rodar Testes
```bash
# Testes unitários
pytest tests/ -v

# Linting
ruff check src/
black --check src/

# Type checking
mypy src/
```

---

## 🌿 Fluxo de Branches

```
main (protegida)
  ↑
  │── feature/nova-funcionalidade
  │── fix/corrigir-bug
  │── docs/atualizar-readme
  │── refactor/melhorar-codigo
```

### Regras
- **main**: Só via PR aprovado
- **feature/***: Novas funcionalidades
- **fix/***: Correções de bugs
- **docs/***: Documentação
- **refactor/***: Refatoração sem mudança de comportamento
- **chore/***: Manutenção (deps, configs, etc)

---

## 📝 Commits - Convenção

Use **Conventional Commits**:

```
tipo(escopo): descrição curta

Corpo explicando o quê e porquê (opcional)

Fecha #123
```

### Tipos
| Tipo | Emoji | Uso |
|------|-------|-----|
| `feat` | ✨ | Nova funcionalidade |
| `fix` | 🐛 | Correção de bug |
| `docs` | 📝 | Documentação |
| `style` | 💄 | Formatação (sem lógica) |
| `refactor` | ♻️ | Refatoração |
| `perf` | ⚡ | Performance |
| `test` | ✅ | Testes |
| `chore` | 🔧 | Manutenção |
| `build` | 🏗️ | Build/CI |
| `ci` | 🤖 | CI/CD |

### Exemplos
```bash
feat(voice): adiciona suporte a múltiplos wake words

Permite configurar "Ei pinguim", "Oi pinguim", etc.
Usuário escolhe na GUI.

Fecha #42
```

```bash
fix(audio): corrige vazamento de memória no stream Vosk

Stream não era fechado ao parar assistente.
Causava vazamento em conversas longas (>30 min).

Fecha #15
```

---

## 🔀 Pull Requests

### Checklist antes de abrir PR
- [ ] Branch atualizada com `main` (`git rebase upstream/main`)
- [ ] Testes passam (`pytest`)
- [ ] Linting passa (`ruff`, `black`, `mypy`)
- [ ] Commits seguem convenção
- [ ] Documentação atualizada (se necessário)
- [ ] CHANGELOG.md atualizado (se feature/fix)

### Template de PR
```markdown
## 📋 Descrição
Breve descrição do que muda.

## 🔗 Issue Relacionada
Fecha #123

## 🧪 Como Testar
1. Passo 1
2. Passo 2
3. Resultado esperado

## 📸 Screenshots (se UI)
| Antes | Depois |
|-------|--------|
| ![antes](url) | ![depois](url) |

## ✅ Checklist
- [ ] Testes passam
- [ ] Linting OK
- [ ] Docs atualizadas
- [ ] Breaking changes documentadas
```

---

## 🏷️ Labels das Issues/PRs

| Label | Cor | Significado |
|-------|-----|-------------|
| `bug` | 🔴 | Bug confirmado |
| `feature` | 🟢 | Nova funcionalidade |
| `enhancement` | 🔵 | Melhoria |
| `docs` | 📝 | Documentação |
| `good-first-issue` | 🟢 | Bom para iniciantes |
| `help-wanted` | 🟡 | Precisa ajuda |
| `priority:high` | 🔴 | Urgente |
| `priority:low` | 🟢 | Quando possível |
| `breaking-change` | 🔴 | Quebra compatibilidade |
| `needs-review` | 🟡 | Aguardando review |
| `needs-test` | 🟡 | Precisa testes |

---

## 🧪 Testes

### Estrutura
```
tests/
├── unit/
│   ├── test_voice_assistant.py
│   ├── test_gui.py
│   └── test_integrations.py
├── integration/
│   └── test_full_flow.py
└── fixtures/
    └── audio_samples/
```

### Executar
```bash
# Todos
pytest

# Com coverage
pytest --cov=src --cov-report=html

# Só unitários
pytest tests/unit -v

# Com output detalhado
pytest -v --tb=short
```

### Escrevendo Testes
```python
# tests/unit/test_voice_assistant.py
import pytest
from src.voice_assistant import VoiceAssistant

class TestVoiceAssistant:
    def test_wake_word_detection(self):
        assistant = VoiceAssistant()
        assistant.wake_word = "ei pinguim"
        
        # Mock audio queue
        result = assistant.process_wake_word("ei pinguim, que horas são?")
        assert result == "wake"

    @pytest.mark.parametrize("command,expected", [
        ("que horas são", "time"),
        ("abre chrome", "app"),
        ("pesquisa python", "search"),
    ])
    def test_command_classification(self, command, expected):
        assistant = VoiceAssistant()
        assert assistant.classify_command(command) == expected
```

---

## 🎨 Code Style

### Python
- **Black** (formatação): `black src/ tests/`
- **Ruff** (linting): `ruff check src/`
- **MyPy** (tipos): `mypy src/`
- **isort** (imports): `isort src/`

### Configuração (pyproject.toml)
```toml
[tool.black]
line-length = 100
target-version = ['py310']

[tool.ruff]
line-length = 100
target-version = "py310"
select = ["E", "F", "I", "W", "UP", "B", "C4", "DTZ", "T20"]

[tool.mypy]
python_version = "3.10"
warn_return_any = true
warn_unused_configs = true
disallow_untyped_defs = true
```

---

## 🐛 Reportando Bugs

### Template
```markdown
## 🐛 Bug Report

### Descrição
Descreva o bug claramente.

### Passos para Reproduzir
1. Abra Pinguim AI
2. Clique em "Iniciar"
3. Diga "Ei pinguim"
4. Erro aparece

### Comportamento Esperado
Deveria ouvir "ding" e processar comando.

### Comportamento Atual
Erro: `AttributeError: 'NoneType' object has no attribute 'run'`

### Ambiente
- OS: Windows 11 23H2
- Python: 3.11.5
- Pinguim AI: v1.0.0
- Ollama: 0.1.0 / qwen3.5:4b

### Logs
```
Cole o log aqui (src/gui.py log ou terminal)
```

### Capturas de Tela
Se aplicável.

---

## ✨ Sugerindo Features

### Template
```markdown
## ✨ Feature Request

### Problema
Descreva o problema que a feature resolve.

### Solução Proposta
Descreva a solução ideal.

### Alternativas Consideradas
Outras abordagens que considerou.

### Contexto Adicional
Mockups, links, referências.
```

---

## 🏆 Reconhecimento

### Contributors
Todos os contribuidores aparecem no [README](../../README.md#-créditos) e no [CONTRIBUTORS.md](CONTRIBUTORS.md).

### Hall of Fame
| Contribuidor | Contribuição |
|-------------|--------------|
| @usuario1 | Feature: Memória de conversas |
| @usuario2 | Fix: Vazamento memória áudio |
| @usuario3 | Docs: Tradução PT-BR |

---

## 📞 Dúvidas?

- 💬 [Discussions](../../discussions) - Perguntas gerais
- 🐛 [Issues](../../issues) - Bugs e features
- 📧 Email: pinguim-ai@exemplo.com

---

> **Dica:** Comece com issues marcadas `good-first-issue`! 🌱