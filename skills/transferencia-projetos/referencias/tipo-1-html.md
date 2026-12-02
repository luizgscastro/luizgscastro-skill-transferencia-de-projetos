# Coletor — Tipo 1: HTML / software montado localmente

Cobre as duas variantes: **sem backend** (páginas estáticas, abre com duplo-clique) e **com backend** (servidor local Node/Python/etc. servindo o front).

## Sinais de detecção
- `*.html` na raiz, `src/` ou `public/`.
- Variante com backend: `package.json` com script `start`/`dev`, `server.js`, `app.py`/Flask/FastAPI, `*.csproj` — qualquer coisa que sirva o HTML ou exponha API consumida pelo front.

## O que coletar (vai em `projeto/`)
- **Todo o HTML, CSS e JS** — inclusive inline. Assets (imagens, fontes, ícones). Manifests (`package.json`, `requirements.txt`).
- Backend: código-fonte completo, configs de porta/rota (sem segredos — a exclusão estrutural cuida de `.env`).
- O que NÃO vai: `node_modules/`, builds (`dist/`, `build/`) — o receptor reconstrói com o manifest de dependências.

## O que extrair para o dossiê

### `regras-de-negocio.md`
- **Regras embutidas no JS/backend**: validações, cálculos, condições de exibição, limites, fórmulas. Varra os arquivos de lógica e descreva cada regra em linguagem de negócio ("desconto de 5% acima de 100 unidades" — não o código).
- **Paleta e identidade visual**: extraia as cores efetivamente usadas (variáveis CSS, valores hex recorrentes), tipografia e onde estão definidas. Se seguir o o padrão de identidade visual do projeto, registre isso explicitamente.
- Estrutura de telas/páginas: o que cada página faz, fluxo entre elas.

### `como-rodar.md`
- **Sem backend:** "abrir `projeto/<caminho>/index.html` no navegador" — confirme qual é o arquivo de entrada.
- **Com backend:** pré-requisitos com versão (Node X / Python Y), instalação de dependências (`npm install` / `pip install -r requirements.txt`), comando de subida, porta, URL local. Instalação de runtime que exija admin → nota para abrir service desk.
- Integrações externas: APIs consumidas, origens de dados, e os acessos a obter.

## Perguntas específicas da entrevista
1. Qual é a página/tela de entrada e o caminho feliz de uso?
2. O visual segue alguma identidade obrigatória (a empresa §6? do cliente?) — o que não pode mudar?
3. Há dados mockados/hardcoded que na verdade deveriam vir de sistema? Onde?
4. (Com backend) Onde o backend roda hoje (só local? alguma máquina compartilhada?) e alguém mais depende dele?

## Smoke de retomada (o que o receptor deve conseguir fazer)
- Sem backend: abrir o HTML de entrada e a página renderizar com estilos e navegação funcionando.
- Com backend: subir o servidor pelo `como-rodar.md` e a página de entrada responder na porta documentada.

## Lição 04 — receptor leigo: o pacote leva o runtime, e o Claude não para

Caso real (Carregamento Fabril, 23/09→06/10/2026): o pacote exigia Python instalado e `pip install`; o `CLAUDE.md` mandava o Claude "verificar o ambiente e orientar service desk se faltar Python". A pessoa do setor ficou duas semanas sem usar o programa.

Regras derivadas, obrigatórias para a variante **com backend** quando o receptor não é técnico:

1. **Runtime vai dentro do pacote.** Python embeddable do python.org em `projeto/runtime/` (`python3xx._pth` com `Lib\site-packages` e `import site`; dependências instaladas com `python -m pip --python runtime\python.exe install …`) ou build PyInstaller `onedir`. O `Executar.bat` aponta para o runtime embutido. Nunca escreva "pré-requisito: instalar Python" para pessoa leiga.
2. **Teste o pacote extraído em pasta limpa** antes de enviar (sem depender do `PATH` da origem).
3. **`CLAUDE.md` do pacote em modo autônomo**: o Claude executa até o resultado verificado, instala sozinho o que não exige administrador (Python per-user, `pip --user`, skill no perfil) e só para em bloqueio comprovado (UAC, AppLocker/WDAC, quarentena de antivírus, proxy recusando após tentativa) — e então **redige o chamado no service desk pronto**, em vez de "orientar a abrir chamado".
4. **`como-rodar.md` como escada de alternativas** (degrau 1 normal → … → degrau N bloqueio real), não como lista de pré-requisitos.
5. Distinguir "exige administrador" (bloqueia) de "software não homologado" (avaliação de governança para distribuição ampla; não impede teste supervisionado pelo a equipe).
