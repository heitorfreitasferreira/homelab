---
name: hermes-agent
description: Opera o Hermes na racknerd. Gateway, dashboard, MCPs e cron.
---

# Hermes Agent

O Hermes roda na racknerd como `hermes-gateway.service` e `hermes-dashboard.service`.
O OpenCode e o substituto em migracao. Enquanto os dois convivem, nao desligue o
Hermes sem o OK do Heitor.

## Operacao

```bash
ssh racknerd 'systemctl status hermes-gateway'
ssh racknerd 'journalctl -u hermes-gateway -n 100 --no-pager'
ssh racknerd 'hermes gateway status'
ssh racknerd 'hermes doctor'
```

- Reinicio sem sudo: `date > ~/.hermes/reiniciar.pedido` na racknerd.
- O gateway reinicia todo dia as 04:30.
- Nao rode `hermes gateway restart --system` nem `hermes gateway install`.
- MCPs stdio somem do indice com o tempo. O restart diario resolve.
