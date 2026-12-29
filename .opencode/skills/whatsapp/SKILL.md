---
name: whatsapp
description: WhatsApp so de leitura pelo WAHA. Nunca envia.
---

# WhatsApp leitura

O WAHA roda na racknerd. O Caddy serve um proxy de leitura em
`http://127.0.0.1:3002` que aceita GET de conversas e mensagens da sessao
`heitor` e injeta a chave. Enviar responde 403.

## Uso

```bash
ssh racknerd 'python3 ~/.geoffrey/scripts/waha.py chats'
ssh racknerd 'python3 ~/.geoffrey/scripts/waha.py messages <chat>'
```

## Regras

- So leitura. Nunca envie, nem automatico nem a pedido.
- Conversa e contexto, nao fofoca. Nao repita trecho para terceiros.
- Nao leia grupos que nao sejam dos contatos do Heitor.
