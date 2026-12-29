---
name: anytype-api
description: Anytype API pelo MCP. Spaces, tipos, templates, queries e patch.
---

# Anytype API

Use o MCP `anytype` do OpenCode. A API roda na racknerd em `127.0.0.1:31012`,
o MCP fala com ela. CLI `~/.local/bin/anytype` e so lista: `space list|join`,
`auth`, `serve`, `inspect`. `--json` embrulha em `schema_version`, `state`,
`result`.

## Spaces

- `mrtfui`: Geoffrey's mental mind palace (organizacao, diario, memorias).
- `r3ujxy`: Hilbert (Presentes, Datas, Gente, Viagens, Painel).
- Nunca use os spaces `7bef7m` e `723ija`.

## Procedimento

1. Ler antes de escrever: `API_list_types`, `API_list_properties` (paginado,
   pegue a segunda pagina), `API_list_templates`, `API_get_type`.
2. `API_get_schema` com `kind=filters` (gramatica de filtro) e
   `kind=template` (bloco com exemplo).
3. Criar o menor objeto que prova a forma, ler de volta, depois criar o resto.
4. Apontar o tipo para o template: `API_update_type` com `default_template`.

## Formas

- Template: `API_create_template` com `template_for`, `properties`, `blocks`
  (`{type, text}`, `{type: checkbox, text, checked}`, `heading_2`,
  `bulleted_list_item`).
- Query: `API_create_query` com `space_id`, `name`, `type` = key, `views[]`
  com `name`, `type` (table/list/kanban/calendar/gallery), `filters`, `sorts`,
  `columns`. Prefira `views[].filters` ao `filter` compacto.
- Widget: `API_create_widget` com `target` = id da query, `scope: space`,
  `layout: view`, `limit` em 6/10/14/30/50, `position: first`.
- Chat: `API_create_chat` so nome, mensagens por outra rota.

## patch_object

- Ops: `set_properties`, `set_type`, `update_block`, `replace_subtree`,
  `insert_blocks`, `move_block`, `delete_block`, `replace_text`, `set_cell`,
  `add_items`, `remove_items`, `insert_view`, `update_view`.
- `API_get_op_schema` devolve schema e `example` por op. O edit e atomico.
- Ids de bloco vem de `API_get_object` com `outline: true`. Locator so por
  texto e recusado quando o texto aparece em mais de um bloco.
- `delete_block` com `recursive: true` remove a subarvore.
- Etag: `expected_etag` no MCP, `if_match` no HTTP. Omita quando for o unico
  escritor.
- `set_properties` escreve em `set`, com `unset`, `add`, `remove`. Valor em
  `properties` e recusado. Data e string (`2026-08-01`).
- `insert_blocks` aceita `markdown`, sem `after`/`before` anexa no fim.
- Colecao: `{"op":"add_items","items":["<id>"]}` no objeto da colecao.
- `format=md` le o corpo inteiro e e read-only: para acrescentar use
  `insert_blocks` e releia.

## Fallback HTTP

`~/.geoffrey/scripts/anytype_call.py` posta em `127.0.0.1:31012/mcp/full` com o
token de `~/.config/opencode-secrets/anytype.token`, faz handshake e roda lote:
`anytype_call.py '{"calls":[{"name":"search_space","arguments":{...}}]}'`.
Nomes em snake case: `search_space`, `get_collection_objects`, `get_object`,
`get_op_schema`, `patch_object`. Em cron, escreva payload e parser em arquivo e
rode `python3 script.py`.

## Armadilhas

- Chave de propriedade perde acento: `Endereco` vira `endere_o`, `Repositorio`
  vira `reposit_rio`. Use a chave devolvida pelo create.
- `API_list_objects` ignora `type`: filtre com `API_search_space`.
- Objeto sem `template` herda o padrao e duplica o corpo: passe
  `template: "none"`.
- Propriedade que o tipo nao carrega fica invisivel em query escopada: corrija
  com `API_update_type` e `add_property`, nunca reenviando
  `property_definitions`, que substitui a lista inteira.
- Filtro de select usa nome da opcao, nunca id. Data aceita unix seconds ou
  `date_preset` (`today`, `current_week`).
- Filtro de view e no, nao tripla: `condition` do enum (`equal`, `not_equal`,
  `greater`, `contains`, `empty`, `not_empty`, `in`), grupo com `operator`
  `and|or`. O erro so nomeia o primeiro campo invalido.
- Select novo precisa `create_missing_options: true`, no create_type e no
  create_object.
- Atalho `{type, name, properties, markdown}` aceita `name` no topo. Forma com
  `blocks` exige `properties.name` e recusa `name` no topo.
- `create_object` descarta o primeiro heading que repete o `name`.
- Query sem filtro alem do tipo devolve tudo e avisa em `warnings`. Query com 0
  resultados nao e filtro quebrado: confira se o space tem objeto do tipo.
- Nao existe plugin system: gallery.any.coop e export zip manual.
- API e pre-release: erro de campo desconhecido apos update do app, releia o
  `API_get_schema`.
