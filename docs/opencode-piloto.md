# Piloto do OpenCode no notebook

Teste de tirar a Carreira do Hermes e viver no OpenCode do notebook, com o
Geoffrey como agente principal. Ainda nao substitui nada: o Hermes segue
rodando os outros bots e a Carreira antiga continua intacta.

## O que existe

- `.opencode/agents/geoffrey.md`: agente principal, `mode: primary`. Conversa
  com o Heitor e repassa para a Carreira. Os outros especialistas ainda estao no
  Hermes, e ele diz isso em vez de fingir que resolveu.
- `.opencode/agents/carreira.md`: subagente, `mode: subagent`. Permissoes:
  `vagas` e `linkedin-posts` liberadas, `edit` negado, `shell` so com prefixo
  `ssh racknerd` ou `scp` para a racknerd, `read` negado em `~/.aws`,
  `~/agromercantil` e `~/.hermes`.
- `.opencode/skills/vagas/SKILL.md` e `.opencode/skills/linkedin-posts/SKILL.md`:
  as skills do Hermes adaptadas. Dados e ferramentas ficam na racknerd, por ssh.
  O navegador e o Chrome do Heitor, pelo MCP `browse`.

## Como rodar

```bash
cd ~/homelab
opencode run --agent geoffrey "..."     # conversa principal
opencode run --agent carreira "..."     # direto na especialista
```

Na interface interativa, escolha o agente com `/agent`.

## Dependencia fora do repo

`~/.ssh/config` ganhou o bloco abaixo, porque `ssh racknerd` caia como
`heitor@` e o usuario certo e `htr`:

```
Host racknerd racknerd.tail76c1c6.ts.net
  User htr
```

## O que ja foi testado

- Busca de vagas pelo `vagas-buscar` na racknerd, com triagem em USD e BRL.
- Geoffrey chamando a Carreira como subagente e trazendo a resposta.
- Rodada de sugestao de post no LinkedIn, sem publicar.
- Candidatura na Paymentology (Ashby): CV gerado com `hermes-cv`, formulario
  aberto no Chrome e 30 de 52 campos preenchidos, com o CV anexado e o Submit
  intocado.

## Memoria no Anytype

O OpenCode do notebook fala com a API do Anytype que roda na racknerd, por um
tunel SSH que sobe com o usuario:

- `~/.config/systemd/user/anytype-tunnel.service`: `ssh -N -L
  127.0.0.1:31012:127.0.0.1:31012 racknerd`.
- `~/.config/opencode/mcp/anytype.sh`: wrapper que le a chave em
  `~/.config/opencode-secrets/anytype.token` e roda `@anyproto/anytype-mcp`.
- `~/.config/opencode/opencode.jsonc`: servidor `anytype` ao lado do `browse`.

Os dados continuam na racknerd. O notebook so empresta o MCP.

## Rotinas

- `opencode-carreira-linkedin` (script em `scripts/hermes/`), com
  `opencode-carreira-linkedin.timer` sexta as 18:40. Roda o agente, guarda a
  saida em `~/.local/state/opencode-carreira/` e avisa no Telegram pelo
  `avisar.py` da racknerd. Se nao houver atividade nova, responde `[SILENT]` e
  nao manda nada.
- O cron equivalente do Hermes (`[bot:carreira] LinkedIn: rascunho semanal`)
  ficou pausado para nao rodar duas vezes.

## O que falta

- Memoria no Anytype: o OpenCode do notebook so tem o MCP `browse`. Falta
  configurar o `anytype` para o agente gravar e ler a memoria.
- As rotinas da Carreira continuam no Hermes ate o piloto ser aprovado.
- Decidir o destino dos dados: hoje sao lidos na racknerd por ssh.
- Testar uma candidatura completa, com o Heitor preenchendo o que e decisao dele
  e clicando no Submit.

## Agentes migrados

- `geoffrey` (primary), `carreira`, `financas`, `casa`, `ops` e `hilbert`
  (subagents), em `.opencode/agents/`.
- Skills em `.opencode/skills/`: `vagas`, `linkedin-posts`, `securo-finance`,
  `ponto-jornada`, `home-assistant-ops`, `homelab-ops`, `anytype-api`,
  `relacao`, `whatsapp`, `hermes-agent`, `peer-agent-briefs` e `github`.
- Dados e scripts continuam na racknerd, por `ssh racknerd`. O MCP `anytype` e o
  `browse` ficam no notebook.
- O Hermes segue no ar. A migracao e incremental e nao desliga o gateway.
- Falta testar cada agente com um pedido real. Os MCPs de ops (Grafana,
  Tailscale, Pi-hole) so existem na VPS, entao esses agentes usam ssh e os
  scripts, nao o MCP.

## Segunda leva: videogame, fotos e memorias

- `videogame` e `fotos` criados como subagents, com skills `xbox360` e `fotos`.
- O handoff do Xbox vive em `~/xbox360-backup/XBOX360.md`.
- O agente `fotos` opera o Nextcloud pelo rclone (remote `nc`, vendor nextcloud,
  `X-OC-Mtime`) e edita imagem com ImageMagick.
- As memorias dos bots do Hermes vieram para os agentes: `financas`, `casa`,
  `ops`, `hilbert` e `carreira` ganharam secao `## Memoria` com o conteudo de
  `~/.hermes/profiles/<p>/memories/MEMORY.md` e `USER.md`. A memoria comum do
  usuario foi para o `geoffrey`.
- Interface: a sessao do Geoffrey no notebook e o canal unico. O app do celular
  continua a mesma sessao pelo tunel do OpenCode. O Geoffrey despacha aos
  subagents e traz a resposta resumida.
