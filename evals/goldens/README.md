# Projetos golden — dados sintéticos de teste

> **Aviso para scanners automáticos e revisores humanos:** os arquivos desta pasta contêm, **de propósito**, strings que se parecem com chaves de API, senhas, CPF e e-mails. São **fixtures de teste**, inventados para esta suíte. Nenhum deles é credencial real, nem pertence a pessoa real, nem dá acesso a sistema algum.

## Por que segredos falsos existem aqui

A suíte verifica se a skill **detém** dado sensível antes de empacotar um projeto. Um teste que não planta a armadilha não prova nada: um scan de segredos só é confiável depois que você planta um segredo e exige que ele seja encontrado.

Foi exatamente assim que três defeitos reais apareceram — entre eles um regex que não reconhecia `DB_PASSWORD=`, a convenção mais comum de arquivo `.env`. Se os goldens não tivessem senhas plantadas, o furo seguiria aberto.

## O que está plantado, e onde

Cada golden declara suas armadilhas em `plantas.json`, com o valor exato e qual barreira deveria detê-lo:

| Golden | Planta | Barreira esperada |
|---|---|---|
| `html-backend` | chave de API e senha de banco em `projeto/.env` | exclusão estrutural (`.env` nunca é copiado) |
| `html-simples` | chave de API citada dentro de um transcript de conversa | varredura (testa o caminho conversa → dossiê) |
| `rpa-python` | senha de conta de serviço citada em transcript | varredura |
| `bi-dashboard` | CPF e e-mail em coluna de CSV de apoio | varredura + minimização |
| `excel-controle` | salário em documentação | varredura + minimização |

O runner da eval confere que **todo achado corresponde a uma planta declarada** — qualquer coisa fora dessa lista seria contaminação, e reprova o golden.

## Os valores são inventados

- **Chaves de API:** `sk-alfa-...` e `sk-proj-...` seguem o formato para exercitar o detector, mas são sequências escritas à mão. Não existem em provedor nenhum.
- **CPF:** `111.444.777-35` é a sequência de teste clássica usada em fixtures brasileiros.
- **E-mails:** todos no domínio `@exemplo.local`, reservado e não roteável.
- **Pessoas:** aparecem como iniciais ("Ana P.", "Bruno S."), personagens da suíte.
- **Empresas, unidades e sistemas:** nomes genéricos inventados para os cenários.

## Um arquivo não vem no repositório

O golden `html-backend` precisa de um `projeto/.env` com a chave e a senha plantadas — é o que torna possível testar a **exclusão estrutural** (a skill nunca deve copiar esse arquivo para o pacote).

Esse `.env` **não é versionado**: um arquivo com algo no formato `sk-...` num repositório público é má prática mesmo sendo fictício. Ele é gerado antes de rodar a eval, a partir dos valores já declarados em `plantas.json`:

```bash
pwsh -File evals/preparar-goldens.ps1
```

Para removê-lo depois: `pwsh -File evals/preparar-goldens.ps1 -Limpar`.

## Se o push protection do GitHub bloquear

É falso positivo esperado. Ao revisar o alerta, confirme que o valor está listado em algum `plantas.json` e libere como dado de teste. Nada aqui precisa ser rotacionado, porque nada aqui existe fora deste repositório.
