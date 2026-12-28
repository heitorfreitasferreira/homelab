---
name: homelab-ops
description: Homelab ops. CLI, diagnostico de resolucao, GitOps e armadilhas.
---

# Homelab ops

Topologia, caminhos de escrita e o roster de MCPs estao no `AGENTS.md` e no
`DECISIONS.md` do repo. Leia antes de propor mudanca.

## CLI de operacao

- Estado: `systemctl --failed`, `systemctl status <unidade>`,
  `journalctl -u <unidade>`, `podman ps`, `free -m`.
- Deploy: push no `main`, o comin aplica em ate 1 min. Confira com
  `systemctl status comin`.
- Rollback: `git revert` e push.
- Mudanca pesada (banco, storage, DNS publico, admin do Tailscale) pede janela,
  rollback e o OK do Heitor.

## Diagnostico de resolucao

1. Chame a ferramenta mais barata de cada MCP e veja qual responde. Se so os
   que usam `*.tail76c1c6.ts.net` falham, o problema e resolucao.
2. Leia o erro como evidencia: `fetch failed`, `lookup <host> on <resolver>:53:
   no such host` e `context deadline exceeded` apontam resolucao. Nome resolve e
   ainda da timeout muda a culpa para transporte.
3. Prove com `scripts/dns_probe.py` (UDP cru) contra o resolver do sistema e o
   que deveria responder. Cite os A records.
4. Ferramenta ausente com `hermes mcp list` enabled e evict de stdio no gateway:
   nada a corrigir na config, peca restart e siga por HTTP.
5. MagicDNS responde so em `100.100.100.100`. Resolver publico devolve NXDOMAIN
   para a zona da tailnet. O resolver do homelab e o Pi-hole preso na
   `tailscale0`.
6. Edicao de DNS no host toca `/etc/resolv.conf` e a linha `dns-nameservers` de
   `/etc/network/interfaces`, senao o `ifup` volta o antigo. `/etc/hosts`
   resolve sempre e disfarca meia aplicacao.

## Armadilhas

- Wrapper de MCP (`~/.config/opencode/mcp/*.sh`, `~/.config/hermes/mcp/*.sh`)
  exporta token inline. Nao leia o arquivo: recupere so os nomes com
  `strings $(command -v <bin>) | grep -oE '\bPREFIX_[A-Z_]+\b' | sort -u`.
- Arquivo inteiro com scrape config em plain scalar falha a validacao: edite com
  replace de string em Python.
- Grafana sem `enable_gzip` serve ~11 MB de JS no login e parece travamento.
- Anytype `7bef7m`, tipo `servico`, chaves sem acento: `namespace`, `endere_o`,
  `reposit_rio`, `backup`, `estado` (Rodando/Parado/Experimental), `notas`,
  `ltima_revis_o`. E snapshot, confirme no host.

## Como responder

Proposta de mudanca e diff mais comando, nao ensaio. Um item por linha. Justa
so se ele perguntar.
