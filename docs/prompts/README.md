# Prompts de execução

Prompts prontos para colar em interface que o Claude não opera diretamente: Power Automate, Excel Online, Copilot Studio, portais web, Copilot do M365.

Boa parte do trabalho a equipe tem etapa em UI. Em vez de descrever o que fazer em prosa, o Claude gera aqui o texto exato a colar — e quem executa é você.

---

## Quando criar um prompt aqui

- A etapa exige clique em UI que o Claude não alcança.
- O passo vai se repetir (por ambiente, por período, por unidade).
- O texto é longo o suficiente para dar erro se for reconstruído de memória.

Etapa que se resolve com um comando não precisa de prompt: precisa do comando.

---

## Formato

Um arquivo por etapa: `NN-<contexto>-<acao>.md`.

```markdown
# <Título> — <onde colar>

| | |
|---|---|
| **Onde** | <Power Automate > flow X > ação Y> |
| **Quando** | <em que ponto do processo> |
| **Pré-requisito** | <o que precisa estar pronto antes> |
| **Resultado esperado** | <como saber que funcionou> |

## Prompt

```
<o texto exato, pronto para colar — nada de instrução para o leitor aqui dentro>
```

## Depois de colar

- [ ] <verificação 1>
- [ ] <verificação 2>

## Se der errado

<sintoma → o que fazer>
```

---

## Regras

1. **O bloco do prompt é literal.** Nada de `<preencher aqui>` no meio do texto a colar — se há parte variável, liste-a acima do bloco.
2. **Nenhum dado pessoal no prompt.** Use identificador interno ou valor de exemplo.
3. **Nenhum segredo.** Token e credencial nunca entram em documento.
4. **Registre o resultado esperado.** Prompt sem critério de sucesso não é executável.
5. Prompt que deu errado na prática ganha a seção "se der errado" — e, se a causa foi não trivial, uma lição em `docs/lessons-learned/`.
