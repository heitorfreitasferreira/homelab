---
name: home-assistant-ops
description: Opera a casa no Home Assistant. Robo, ar, automacao, usuarios e armadilhas.
---

# Home Assistant do Heitor

HA 2026.11.1 em container Podman no host `casa`, publicado em
`https://casa.tail76c1c6.ts.net` (so tailnet). Interno
`http://192.168.100.207:8123`. Config em `/var/lib/homeassistant`, dono root.

## Acesso

1. MCP `home-assistant` (46 ferramentas): `intent__HassTurnOn/Off`,
   `light__HassLightSet`, `vacuum__HassVacuumStart/ReturnToBase/CleanArea`,
   `homeassistant__call_action`, `render_template`, `search__search`,
   `history__get_history`, `system_log__*`, `config__*`, `spook__*`.
2. Fallback REST: `ssh racknerd 'python3 ~/.geoffrey/scripts/ha.py ...'` com
   `state`, `entities`, `vacuum`, `call <domain> <service> [json]`.
- O MCP some do indice por idle e segue listado como ativo:
  peca restart do servico do OpenCode, nada de mexer na config.
- Criar token sem passar valor pelo chat:
  `read -rsp 'Token HA: ' T && printf 'HA_URL=...\nHA_TOKEN=%s\n' "$T" > ~/.geoffrey/ha.env && chmod 600 ~/.geoffrey/ha.env`.
- Testar o servidor MCP: `POST <HA_URL>/api/mcp` com JSON-RPC `initialize`,
  `tools/list`, header `Accept: application/json, text/event-stream`, resposta
  em SSE.

## Robo aspirador

- `vacuum.robo_aspirador` atrasa e diz `docked` com o robo andando: quem manda e
  `sensor.robo_aspirador_estado` e `vacuum.cleaning_progress`. Progresso -1 e
  sessao encerrada.
- `select.robo_aspirador_agua_do_mop`: Off, Level1 a Level3.
  `select.robo_aspirador_tipo_de_limpeza`: Sweep, Mop, Sweep Mop, Sweep Before
  Mopping. `select.robo_aspirador_potencia`: Silent, Basic, Strong, Full Speed.
  `select.xiaomi_ov43gb_da6f_sweep_route`: Quick, Daily, Careful ("detalhado" e
  Careful).
- Comodos do mapa: clinica 3, Cozinha 4, Quarto 6, Heitor 5, Corredor 8,
  Banheiro1 7, Banheiro 10.
- Comando de comodo nao e `vacuum.start`: o id muda quando o mapa e redividido,
  leia em `sensor.xiaomi_us_..._room_information` e envie como texto entre
  aspas por `notify.xiaomi_us_..._start_vacuum_room_sweep`.
- `Two Time` ja sao duas passadas, nao dispare dois starts. Casa inteira com
  duas passadas passa de 150 min. `Full Speed` com `Two Time` drena 84% em 2h.
- Scripts: `robo-rotina.py` (rotina diaria: Basic, agua Level2, rota Careful,
  fases 0 aspirar, 1 Sweep Mop, 2 fecha o dia), `robo-limpeza.py`,
  `robo-comodo.py --comodo X [--fase 1|2|ambas] [--dry-run]` (faxina: 4
  passadas, duas Full Speed e duas Sweep Mop Strong Level3). Rotina diaria e
  faxina sao coisas diferentes, nao iguale.
- Erros: `sensor.xiaomi_us_..._fault_p_2_3` (0 e sem falha), `..._fault_ids`,
  `..._notice`. No status so 15 e erro: `BreakCharging` (3) e `GoChargeBreak`
  (19) sao pausa para recarregar. `robo-falhas.py` traduz codigo para frase.
- Porteiro: `input_boolean.pode_limpar`, cron a cada 30 min das 8h as 21h30,
  estado por dia em `robo-rotina-AAAA-MM-DD.json` para restart nao repetir fase.
- Regras do Heitor: robo um comodo por vez, so com o porteiro ligado, nunca na
  clinica durante atendimento.

## Ar-condicionado

- `climate.ar_do_quarto` e termostato generico por cima do switch, alvo 23,
  folga de 1 grau: liga acima de 24, desliga abaixo de 22. A automacao de
  madrugada arma so quando o ar liga entre 22:30 e 07:30, desarma as 07:30.
- `switch.ar_condicionado` nao expoe `climate` nativo.

## Chuva

`chuva.py` a cada 30 min: fala quando a previsao horaria cruza 50% ou 0,3 mm na
proxima hora e meia. Cooldown de 3h, quebra so se piorar. Estado em
`~/.geoffrey/chuva-estado.json`.

## Alexa e Matter

- HA envia para o Echo com `notify.<echo>_anunciar`, nao recebe. O
  `event.<echo>_evento_de_voz` tem carimbo, nao transcricao.
- Sem HA Cloud, o Matter Hub no `casa` leva `input_boolean` para a Alexa. Painel
  em `https://casa.tail76c1c6.ts.net:8443` (a 8482 da 403).

## Automacao, script e registro

- Criar automacao: `POST /api/config/automation/config/<id>` com `{id, alias,
  mode, triggers, conditions, actions}` e depois
  `POST /api/services/automation/reload`. O `entity_id` vem do `alias`.
- Ler automacao: `GET /api/config/automation/config/<id>`. Ler script:
  `GET /api/config/script/config/<id>`.
- Ultima vez: `GET /api/history/period/<ISO-8601-UTC>?filter_entity_id=<ent>&minimal_response`.
  `last_changed` reinicia no restart.
- Criar usuario e por websocket (`ha-ws.py`): `config/auth/create` recusa
  username e password, use `config/auth_provider/homeassistant/create` com
  `user_id` e `config/auth/update` com `group_ids` e `local_only`. Novo usuario
  nasce com `group_ids: []`.
- Etiquetas: `config/label_registry/create`, aplicar com
  `config/entity_registry/update`, a lista `labels` substitui, nao soma.
- Painel: `lovelace/dashboards/create` e `lovelace/config/save`. Painel padrao
  e preferencia por usuario, a API nao escreve.
- Registry: `config/area_registry/list`, `config/device_registry/list`,
  `config/entity_registry/list`.

## Dados e sensores

- Temperatura de rua: `weather.casa` (Met.no). Open-Meteo diverge.
- Solar: previsao no atributo `watts` de
  `sensor.casa_energy_production_today`, real em `sensor.inversor_power`.
- Echo Dot 5: movimento (ultrassom, vem desligado no app), iluminancia e
  proximos alarme/lembrete/temporizador.
- `sun_next_dawn` e melhor gatilho que `sunrise` para rotina de quarto.

## Armadilhas

- Helpers `input_boolean`, `counter`, `timer`, `input_number`, `input_select`,
  `input_text` nao nascem por API ("Invalid handler"). `generic_thermostat`,
  `template`, `group`, `zone`, `switch_as_x` sim.
- Options flow tem dois envios: mande o conjunto inteiro no primeiro POST, o
  segundo com `{}` grava. Campo omitido volta ao padrao.
- `403: Forbidden` em texto puro e ban de IP, nao token ruim (401). Limpar:
  `sudo podman exec homeassistant rm -f /config/ip_bans.yaml` e restart.
- `CERTIFICATE_VERIFY_FAILED` e bundle do host: exporte
  `SSL_CERT_FILE=$(python3 -c "import certifi;print(certifi.where())")`.
- O host `casa` e fragil (Celeron, 2 GB) e cai de vez em quando: teste o socket
  8123 antes de culpar o HA e nao insista.
- `configuration.yaml` exige `sudo` no `casa`, sempre com backup datado.
- Nao renomeie entidade, device ou area existente. Nao reinicie o HA com o robo
  em `sweeping` ou `returning`.
- Rede local `http://192.168.100.207:8123` funciona sem Tailscale. DNS privado
  no Android fura o MagicDNS.
- Exposicao externa e proxy reverso na racknerd pela tailnet com DNS-01:
  nunca abrir 8123 direto.
