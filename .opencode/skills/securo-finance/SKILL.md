---
name: securo-finance
description: Securo finance API. Autenticacao, digests, budgets, regras e armadilhas.
---

# Securo finance

Securo roda na racknerd e expoe API REST em `https://securo.htrlab.duckdns.org`.
O MCP `securo` nao esta no notebook. Use os scripts da racknerd por ssh.

## Autenticacao

- OAuth2 password flow, `tokenUrl=/api/auth/login`, header `Authorization:
  Bearer <token>`.
- Token de script: `~/.geoffrey/scripts/securo-mint-token.py`: login com form
  `username`/`password`, depois `POST /api/access-tokens` com
  `{name, scopes[], expires_in_days}`.
- A UI nao tem tela de token: o item "Chaves de acesso" e passkey (WebAuthn).
  Nunca mande o Heitor para la.
- Expiracao padrao da API e 90 dias, o script grava 365. `--days` aceita ate
  3650, omitir grava 365. `--all` pega todos os escopos menos
  `delete/admin/revoke/purge/wipe`, apaga antes a chave de mesmo nome.
  `--apply-rules` encadeia a criacao de regras.
- 2FA quebra o login da API (`LOGIN_BAD_CREDENTIALS`). Emita o token antes de
  ligar o 2FA.
- `~/.geoffrey/securo.env` com `SECURO_URL`, `SECURO_TOKEN` e `SECURO_WORKSPACE`.
  Header `X-Workspace-Id` escopa a chamada, id de `GET /api/workspaces/current`.
- `GET /api/openapi.json` e publico e autoritativo (270 paths). Consulte antes
  de supor rota.

## Escopos de token somente leitura

Permitido: `/api/dashboard/*`, `/api/budgets/*`, `/api/transactions`,
`/api/reports/*`, `/api/accounts*`, `/api/goals/summary`,
`/api/recurring-transactions`. 403 em `/api/forecast/*`, `/api/access-tokens*`
e tudo de `/api/rules` incluindo `/api/rules/preview`. Avise antes de comecar.

## Scripts na racknerd

- `securo.py`: `digest`, `digest --month AAAA-MM`, `month --months N`,
  `GET <path> "<query>"...`. Sem token sai com codigo 2 e `SEM_TOKEN`.
  `call()` e so GET. JSON body vai por `post(path, body, method="PATCH")`.
- `securo-orcamento.py [AAAA-MM]`: por categoria, gasto, teto, resta, quanto
  cabe por dia e veredito (FOLGADO, NO RITMO, APERTADO, ESTOUROU).
- `securo-apply-rules.py`: cria regras das transacoes reais, `--fix-uber`
  corrige Transporte, sem `--apply` e dry-run.
- `securo-sync-financiamento.py`: reajusta o HLTS e estima a prestacao (0,8% do
  saldo + 19,02 + 25,00). Os resumos do financiamento e da obra ficam em
  `~/.geoffrey/moradia-*.md` na racknerd.
- `securo-sweep.py`: varredura de classificacao por valor exato, cala quando
  nada muda. Bom para cron `no_agent`.

## Endpoints principais

- Dashboard: `/api/dashboard/summary`, `/spending-by-category`,
  `/monthly-trend`, `/projected-transactions`, com `month=YYYY-MM`.
- Relatorios: `/api/reports/income-expenses`, `/net-worth`, `/cash-flow`,
  `/category-statement` com `months`, `interval`, `start_date`, `end_date`.
- Orcamento: `/api/budgets/comparison`, `/forecast`, `/rollover-summary`,
  `/suggestions`. Criar teto e `POST /api/budgets` com
  `{category_id, amount, month: "AAAA-MM-01", is_recurring: true}`.
- Transacoes: `/api/transactions` com `uncategorized=true`, `from`, `to`,
  `type`, `min_amount`, `sort_by`, `limit`. `PATCH
  /api/transactions/bulk-categorize`.
- Contas: `/api/accounts`, `/api/accounts/{id}/summary`, `/api/assets`
  (sub-rota `portfolio-trend`), `/api/goals/summary`.
- Pluggy: `/api/connections`, `/api/connections/{id}/sync`.

## Financiamento

- Divida e conta `type: "loan"` com `balance` negativo. Imovel e `/api/assets`
  com `type: "real_estate"`.
- Securo so entende amortizacao `price` ou `sac`. Contrato JMC (juros durante
  obra, amortizacao zero) fica com `loan_amortization` nulo. Marcar Price
  inventa cronograma e contamina o relatorio.
- Em JMC a prestacao sobe a cada etapa liberada: orcaculo de moradia recalibra
  pelo valor atual, nunca pela media historica.
- Entrada da construtora e prestacao do banco sao series separadas, com
  cronogramas proprios. Nao divida total por parcela.

## Armadilhas

- `q=` busca so em `description`, nao em `payee_name`. Pagina com `limit=200` e
  filtre local.
- `exclude_transfers=true` em qualquer soma, senao transferencia conta duas
  vezes.
- Descricoes vem concatenadas com a cidade no fim. Ancore em separador:
  `regex (?i)^uber(\s|\*|$)`. Corridas reais: `contains uberrides` e
  `regex (?i)99\s*ride`.
- Valores em centavos em alguns endpoints, decimal em outros. Confira o campo.
- Recorrente de receita: `start_date` no proximo pagamento, senao o mes pago
  conta duas vezes. `day_of_month` nao move a ocorrencia, quem manda e
  `start_date`.
- Aviso de RH que muda calendario (13o, adiantamento, salario em janeiro)
  quebra a recorrencia: encerre o template com `end_date`, crie o pagamento
  deslocado e reinicie o mensal.
- `/api/rules/preview` da 403 com token read-only: simule com
  `GET /api/transactions` + `GET /api/categories` e avalie as condicoes.
- Antes de culpar a regra, simule: o Pluggy manda categoria no import.
- Nunca aplicar `bulk-categorize` sem mostrar lancamentos e categoria antes.
- Escrita (regra, orcamento) so com o OK do Heitor, mostrando a previa.

## Regras

- Valores e dados financeiros ficam no Securo e em `~/.geoffrey`, nunca no
  Anytype e nunca no repo.
- Nao edite scripts. Peca ao Ops pelo Geoffrey.
- O que nao reconhecer vai para "Outros".
