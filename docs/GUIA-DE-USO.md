# Skill de Transferência de Projetos — guia de uso e distribuição

Para quem vai **usar** a skill (entregar ou assumir um projeto) e para quem vai **distribuí-la** na a empresa.

---

## Parte 1 — Instalar (uma vez por pessoa)

A skill é uma pasta. Instalar = copiar essa pasta para o lugar onde o Claude Code procura skills.

### No Windows (Claude Code — caminho normal na a empresa)

1. Abra o Explorador de Arquivos.
2. Na barra de endereço, cole isto e pressione Enter:
   ```
   %USERPROFILE%\.claude\skills
   ```
   Se a pasta `skills` não existir, crie uma pasta com esse nome exato.
3. Copie a pasta `transferencia-projetos` (inteira) para dentro dela.
4. Confira: deve existir o arquivo
   ```
   %USERPROFILE%\.claude\skills\transferencia-projetos\SKILL.md
   ```
5. Feche e abra o Claude Code. Pronto.

Nada disso exige privilégio de administrador — é uma pasta no seu próprio perfil.

### No Cowork / ambiente Linux

Copie a pasta para `~/.claude/skills/transferencia-projetos/`. Se você só vai **receber** projetos, não precisa instalar nada: o pacote já vem com tudo (veja a Parte 3).

---

## Parte 2 — Entregar um projeto (quem está saindo)

1. Abra o Claude Code **na pasta do projeto** que você vai entregar.
2. Diga, em português normal:
   > transferir este projeto para outra pessoa
   
   Outras formas que também funcionam: "exportar o projeto", "vou sair de férias, preciso passar este projeto", "empacotar o projeto para o João assumir".
3. O Claude vai:
   - identificar o tipo do projeto e pedir sua confirmação;
   - ler o histórico das suas conversas sobre o projeto e destilar as decisões;
   - fazer **cerca de 5 perguntas** — as únicas coisas que os arquivos não contam: o que está pendente, o que ficou combinado só de boca, quem são as pessoas-chave, prazos, e quais acessos o receptor vai precisar;
   - varrer o projeto, montar o dossiê e checar dados pessoais e segredos;
   - gerar um arquivo `.zip`.
4. Envie o `.zip` pelo canal corporativo (Teams, SharePoint ou e-mail interno) com esta frase:
   > Extraia o zip, abra o Claude na pasta extraída e diga: **assuma este projeto**.

**Tempo:** de 15 a 30 minutos, a maior parte esperando o Claude trabalhar. Se você está com pressa (último dia), diga isso — o Claude abrevia e registra no pacote o que não deu tempo de capturar.

### O que NÃO vai no pacote (de propósito)

Senhas, chaves de API, arquivos `.env`, certificados. Em vez dos valores, o pacote leva uma **lista de acessos a obter**: o que é cada credencial e com quem pedir. Isso é requisito de segurança, não limitação.

---

## Parte 3 — Assumir um projeto (quem está recebendo)

Você **não precisa instalar nada**.

1. Extraia o `.zip` numa pasta sua.
2. Abra o Claude (Claude Code ou Cowork) nessa pasta.
3. Diga:
   > assuma este projeto

O Claude lê o pacote e te apresenta, na primeira resposta: o que é o projeto, em que pé está, o que está pendente, o que falta instalar/obter na sua máquina, e qual o próximo passo concreto. A partir daí é só continuar o trabalho.

Se quiser também poder **exportar** projetos no futuro, o Claude oferece instalar a cópia da skill que veio dentro do pacote (`_handoff/skill/`).

---

## Parte 4 — O que tem dentro do pacote

| Arquivo | Para que serve |
|---|---|
| `CLAUDE.md` | faz o Claude do receptor entrar em modo de assunção automaticamente |
| `manifest.json` | ficha técnica: tipo, data, autor, fonte do histórico, resultado da checagem de dados pessoais |
| `_handoff/LEIA-ME-PRIMEIRO.md` | as 3 instruções para o humano que recebeu |
| `_handoff/contexto.md` | o que é o projeto, por que existe, para quem |
| `_handoff/estado-e-pendencias.md` | onde parou e o que falta |
| `_handoff/regras-de-negocio.md` | as regras que o código não conta sozinho |
| `_handoff/historico-decisoes.md` | decisões e **por quê** — inclusive o que já foi tentado e descartado |
| `_handoff/como-rodar.md` | pré-requisitos, passo a passo e acessos a obter |
| `_handoff/inventario.md` | o que é cada arquivo e o que ficou de fora |
| `_handoff/skill/` | cópia da skill, para o receptor também exportar depois |
| `projeto/` | os arquivos do projeto |

---

## Parte 5 — Tipos de projeto suportados (v1)

| Tipo | Exemplos | O que o pacote leva de específico |
|---|---|---|
| HTML / software local | calculadora, controle que abre no navegador, app com backend local | todo o HTML/CSS/JS, regras no código, paleta e identidade visual, como subir o backend |
| RPA / automação Python | robô que lê planilha e gera arquivo, integração agendada | scripts, **ordem e lógica de execução**, agendamento, dependências, como reprocessar |
| BI / dashboard | Power BI | medidas e o que significam, fontes, modelo, calendário fiscal, onde está publicado |
| Excel | controle, calculadora, mini-sistema com macro | mapa de abas, fórmulas-chave explicadas, o que a macro faz, ciclo de uso |

Projeto que não encaixa em nenhum: a skill trata como tipo `outro` — coleta o que existe e cobre o resto pela entrevista, declarando o que não foi possível classificar.

---

## Parte 6 — Distribuição na a empresa (para o a equipe)

1. **Antes de divulgar amplamente**, submeter à a área de governança (e TI, se aplicável) o pacote de evidências: resultado da eval (`evals/resultados/`), revisão de segurança e a descrição do fluxo de dados pessoais e minimização. Requisito do §7 do `CLAUDE.md` e da política de segurança da informação: solução nova com impacto em dado corporativo passa por avaliação prévia.
2. Com o aceite, publicar a pasta `transferencia-projetos` num local de rede/SharePoint do a equipe, junto deste guia.
3. A skill **se auto-propaga**: cada pacote gerado carrega uma cópia dela. Quem recebe um projeto ganha a capacidade de exportar. Isso é intencional — e é o motivo de o passo 1 existir antes da divulgação.

### Limitações conhecidas (diga isso a quem for usar)

- **Conversas fora do Claude Code** (claude.ai no navegador, Teams, presencial) não têm arquivo local para ler. Nesses casos o histórico vem só da entrevista, e o pacote declara isso — o receptor deve calibrar a confiança.
- **Arquivos binários** (`.pbix`, `.xlsx` grande) não são lidos pelo Claude. O pacote leva o binário mais a documentação extraível; o receptor precisa abrir o arquivo na ferramenta nativa.
- **Exportação plena é no Claude Code (Windows).** No Cowork a exportação funciona em modo degradado (sem transcripts locais e sem os scripts PowerShell); a **assunção** funciona plenamente em qualquer ambiente.
