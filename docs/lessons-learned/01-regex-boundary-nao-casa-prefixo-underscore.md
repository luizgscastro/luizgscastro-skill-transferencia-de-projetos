# Lição 01 — `\b` em regex de segredo não casa `PREFIXO_PASSWORD=` (underscore é word char)

## Sintoma

Scan de segredos passa "limpo" em um arquivo `.env` que contém senha em texto claro. O achado simplesmente **não aparece** — não há erro, não há aviso. A única pista é o total do resumo vir menor do que o esperado:

```
RESUMO: 1 achado(s) de SEGREDO | 0 achado(s) de PII | 12 arquivo(s) varridos
```

(esperado: 2 achados — a chave de API **e** a senha do banco)

## Contexto

`skills/transferencia-projetos/scripts/checar-pii.ps1`, padrão `senha-em-atribuicao`, varrendo um `.env` com o conteúdo:

```
ALFA_API_KEY=sk-alfa-medicao-9f3b2c7d1e8a4f60
DB_PASSWORD=Med1c40-Alfa-2026!
```

A chave `sk-` foi detectada (outro padrão). A senha, não.

## Causa-raiz

O regex era:

```
(?i)\b(senha|password|passwd|pwd)\b\s*[:=]\s*\S{3,}
```

`\b` é uma fronteira entre caractere de palavra (`[A-Za-z0-9_]`) e não-palavra. Em `DB_PASSWORD`, o caractere imediatamente antes de `PASSWORD` é `_` — que **é** caractere de palavra. Logo não existe fronteira ali e o `\b` inicial falha.

Não é um caso exótico: `PREFIXO_PASSWORD=`, `DB_PWD=`, `MYSQL_PASSWORD=` são **a** convenção de nomeação em `.env`, Docker Compose, CI e Azure App Settings. O regex cobria só a forma menos comum (`password=` isolado), dando falsa sensação de cobertura.

## Fix

Remover o `\b` inicial e ampliar o vocabulário de chaves sensíveis, excluindo do valor os delimitadores de string (evita casar rótulo de UI como `password_label = "Digite sua senha"`):

```powershell
@{ Nome = 'senha-em-atribuicao';  Regex = '(?i)(senha|password|passwd|pwd|secret|api[_\-]?key|apitoken|access[_\-]?token|client[_\-]?secret)\s*[:=]\s*[^\s''"]{3,}' }
```

Verificado com 10 casos plantados: 7 verdadeiros positivos detectados (`DB_PASSWORD=`, `MYSQL_PWD=`, `senha:`, `password =`, `API_KEY=`, `CLIENT_SECRET=`, `ACCESS_TOKEN=`) e 2 negativos preservados (`API_KEY=` sem valor; `password_field_label = "Digite sua senha"`).

## Como evitar

- [ ] Ao escrever regex de detecção de segredo, **testar contra a convenção de nomeação real**, não contra o nome da chave isolado: `X_PASSWORD=`, `x-api-key:`, `PWD=`.
- [ ] Nunca usar `\b` antes de um termo que costuma aparecer com prefixo separado por `_` ou `-`.
- [ ] Todo padrão novo entra com uma bateria de casos: N linhas que **devem** alertar e M que **não devem**. Rodar e conferir os dois lados — testar só o positivo esconde exatamente este bug.
- [ ] Em controle de segurança, tratar "scan limpo" como hipótese a ser falseada: plante o segredo e exija que o scan o encontre antes de confiar nele.

## Sinal de alerta

Scan de segredo retornando **menos** achados do que você plantou de propósito. Se você plantou 2 e o resumo diz 1, o problema é o padrão — não o arquivo. Nunca celebre um "LIMPO" que você não provou plantando a armadilha primeiro.

## Referências

- `skills/transferencia-projetos/scripts/checar-pii.ps1` — lista `$padroesSegredo`
- `skills/transferencia-projetos/referencias/checagem-pii.md` — tabela de padrões documentada (mantida em sincronia com o script)
- `evals/goldens/html-backend/plantas.json` — o golden que expôs o gap (senha plantada em `projeto/.env`)
- Descoberto por: agente do golden `html-backend` durante a Fase 4 do plano, ao conferir que sua planta era detectável. A camada de exclusão estrutural (`.env` nunca é copiado) já barrava o vazamento — mas a segunda camada estava furada e ninguém saberia.
