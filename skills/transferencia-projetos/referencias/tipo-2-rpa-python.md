# Coletor — Tipo 2: RPA / automações Python

Automações, robôs, scripts de integração e ETLzinhos em Python (inclusive orquestrados por N8N/Task Scheduler).

## Sinais de detecção
- `*.py` + `requirements.txt`/`pyproject.toml`; pastas `workflows/`, `payloads/`; menções a agendamento.

## O que coletar (vai em `projeto/`)
- **Todos os scripts** e módulos; `requirements.txt`/`pyproject.toml` (se não existir, gere um a partir dos imports e marque como "reconstruído na exportação — validar versões").
- Exports de workflow (N8N JSON), configs de agendamento (XMLs do Task Scheduler, prints das telas se for o caso).
- Payloads de exemplo APENAS anonimizados (payload real com dado de pessoa: fluxo de PII).
- O que NÃO vai: `.venv/`, `__pycache__/`, logs, credenciais (exclusão estrutural).

## O que extrair para o dossiê

### `regras-de-negocio.md` — a LÓGICA DE EXECUÇÃO é a alma deste tipo
- **O que a automação faz, ponta a ponta**: gatilho (agendamento? manual? evento?) → entradas (de onde lê) → transformações/decisões → saídas (onde grava/envia) → notificações.
- **Ordem de execução** quando há múltiplos scripts: qual roda primeiro, o que depende do quê, parâmetros de cada um.
- Regras de decisão no código (filtros, condições de reprocesso, tratamentos de exceção) em linguagem de negócio.
- **Janelas e frequência**: quando roda, o que acontece se não rodar, se pode rodar duas vezes (é idempotente?).

### `como-rodar.md`
- Versão do Python; criação de venv; `pip install -r requirements.txt`.
- Comando de execução de cada script com parâmetros; **modo dry-run se existir** (se não existir, diga como testar sem efeito colateral).
- Sistemas tocados e acessos a obter (conta de serviço? SSPI? API key — com quem obter).
- Como reprocessar em caso de falha e como saber que falhou (logs? e-mail?).

## Perguntas específicas da entrevista
1. O que acontece se a automação ficar 1 semana sem rodar? Alguém percebe? Precisa reprocessar o período?
2. Rodar duas vezes o mesmo período duplica algo?
3. Onde ela roda em produção (máquina, agendador, usuário de serviço)?
4. Quais falhas já aconteceram e como foram resolvidas (isso vira seção no historico-decisoes)?

## Smoke de retomada
- Ambiente: `python --version` compatível + `pip install -r requirements.txt` sem erro.
- `python -m py_compile <script principal>` sem erro; se houver dry-run, executá-lo com payload de exemplo e conferir a saída esperada.
