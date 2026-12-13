# ?? Guia de Contribui‡Æo - Pinguim AI

> Obrigado por querer contribuir! ??

---

## ?? Como Come‡ar

### 1. Fork e Clone
```bash
# 1. Fork no GitHub (botÆo Fork no topo)
# 2. Clone seu fork
git clone https://github.com/SEU-USUARIO/pinguim-ai.git
cd pinguim-ai

# 3. Adicione upstream (reposit¢rio original)
git remote add upstream https://github.com/morluto/pinguim-ai.git
```

### 2. Ambiente de Desenvolvimento
```bash
# Crie venv
python -m venv venv
source venv/bin/activate  # Linux/macOS
# ou
venv\Scripts\activate     # Windows

# Instale dependˆncias
pip install -r requirements.txt
pip install -r requirements-dev.txt  # se existir

# Instale pre-commit hooks
pip install pre-commit
pre-commit install
```

### 3. Rodar Testes
```bash
# Testes unit rios
pytest tests/ -v

# Linting
ruff check src/
black --check src/

# Type checking
mypy src/
```

---

## ?? Fluxo de Branches

```
main (protegida)
  
  ³ÄÄ feature/nova-funcionalidade
  ³ÄÄ fix/corrigir-bug
  ³ÄÄ docs/atualizar-readme
  ³ÄÄ refactor/melhorar-codigo
```

### Regras
- **main**: S¢ via PR aprovado
- **feature/***: Novas funcionalidades
- **fix/***: Corre‡äes de bugs
- **docs/***: Documenta‡Æo
- **refactor/***: Refatora‡Æo sem mudan‡a de comportamento
- **chore/***: Manuten‡Æo (deps, configs, etc)

---

## ?? Commits - Conven‡Æo

Use **Conventional Commits**:

```
tipo(escopo): descri‡Æo curta

Corpo explicando o quˆ e porquˆ (opcional)

Fecha #123
```

### Tipos
| Tipo | Emoji | Uso |
|------|-------|-----|
| `feat` | ? | Nova funcionalidade |
| `fix` | ?? | Corre‡Æo de bug |
| `docs` | ?? | Documenta‡Æo |
| `style` | ?? | Formata‡Æo (sem l¢gica) |
| `refactor` | ?? | Refatora‡Æo |
| `perf` | ? | Performance |
| `test` | ? | Testes |
| `chore` | ?? | Manuten‡Æo |
| `build` | ??? | Build/CI |
| `ci` | ?? | CI/CD |

### Exemplos
```bash
feat(voice): adiciona suporte a m£ltiplos wake words

Permite configurar "Ei pinguim", "Oi pinguim", etc.
Usu rio escolhe na GUI.

Fecha #42
```

```bash
fix(audio): corrige vazamento de mem¢ria no stream Vosk

Stream nÆo era fechado ao parar assistente.
Causava vazamento em conversas longas (>30 min).

Fecha #15
```

---

## ?? Pull Requests

### Checklist antes de abrir PR
- [ ] Branch atualizada com `main` (`git rebase upstream/main`)
- [ ] Testes passam (`pytest`)
- [ ] Linting passa (`ruff`, `black`, `mypy`)
- [ ] Commits seguem conven‡Æo
- [ ] Documenta‡Æo atualizada (se necess rio)
- [ ] CHANGELOG.md atualizado (se feature/fix)

### Template de PR
```markdown
## ?? Descri‡Æo
Breve descri‡Æo do que muda.

## ?? Issue Relacionada
Fecha #123

## ?? Como Testar
1. Passo 1
2. Passo 2
3. Resultado esperado

## ?? Screenshots (se UI)
| Antes | Depois |
|-------|--------|
| ![antes](url) | ![depois](url) |

## ? Checklist
- [ ] Testes passam
- [ ] Linting OK
- [ ] Docs atualizadas
- [ ] Breaking changes documentadas
```

---

## ??? Labels das Issues/PRs

| Label | Cor | Significado |
|-------|-----|-------------|
| `bug` | ?? | Bug confirmado |
| `feature` | ?? | Nova funcionalidade |
| `enhancement` | ?? | Melhoria |
| `docs` | ?? | Documenta‡Æo |
| `good-first-issue` | ?? | Bom para iniciantes |
| `help-wanted` | ?? | Precisa ajuda |
| `priority:high` | ?? | Urgente |
| `priority:low` | ?? | Quando poss¡vel |
| `breaking-change` | ?? | Quebra compatibilidade |
| `needs-review` | ?? | Aguardando review |
| `needs-test` | ?? | Precisa testes |

---

## ?? Testes

### Estrutura
```
tests/
ÃÄÄ unit/
³   ÃÄÄ test_voice_assistant.py
³   ÃÄÄ test_gui.py
³   ÀÄÄ test_integrations.py
ÃÄÄ integration/
³   ÀÄÄ test_full_flow.py
ÀÄÄ fixtures/
    ÀÄÄ audio_samples/
```

### Executar
```bash
# Todos
pytest

# Com coverage
pytest --cov=src --cov-report=html

# S¢ unit rios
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
        result = assistant.process_wake_word("ei pinguim, que horas sÆo?")
        assert result == "wake"

    @pytest.mark.parametrize("command,expected", [
        ("que horas sÆo", "time"),
        ("abre chrome", "app"),
        ("pesquisa python", "search"),
    ])
    def test_command_classification(self, command, expected):
        assistant = VoiceAssistant()
        assert assistant.classify_command(command) == expected
```

---

## ?? Code Style

### Python
- **Black** (formata‡Æo): `black src/ tests/`
- **Ruff** (linting): `ruff check src/`
- **MyPy** (tipos): `mypy src/`
- **isort** (imports): `isort src/`

### Configura‡Æo (pyproject.toml)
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

## ?? Reportando Bugs

### Template
```markdown
## ?? Bug Report

### Descri‡Æo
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
Se aplic vel.

---

## ? Sugerindo Features

### Template
```markdown
## ? Feature Request

### Problema
Descreva o problema que a feature resolve.

### Solu‡Æo Proposta
Descreva a solu‡Æo ideal.

### Alternativas Consideradas
Outras abordagens que considerou.

### Contexto Adicional
Mockups, links, referˆncias.
```

---

## ?? Reconhecimento

### Contributors
Todos os contribuidores aparecem no [README](../../README.md#-cr‚ditos) e no [CONTRIBUTORS.md](CONTRIBUTORS.md).

### Hall of Fame
| Contribuidor | Contribui‡Æo |
|-------------|--------------|
| @usuario1 | Feature: Mem¢ria de conversas |
| @usuario2 | Fix: Vazamento mem¢ria  udio |
| @usuario3 | Docs: Tradu‡Æo PT-BR |

---

## ?? D£vidas?

- ?? [Discussions](../../discussions) - Perguntas gerais
- ?? [Issues](../../issues) - Bugs e features
- ?? Email: pinguim-ai@exemplo.com

---

> **Dica:** Comece com issues marcadas `good-first-issue`! ??
