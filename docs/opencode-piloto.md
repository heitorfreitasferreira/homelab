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

## O que falta

- Memoria no Anytype: o OpenCode do notebook so tem o MCP `browse`. Falta
  configurar o `anytype` para o agente gravar e ler a memoria.
- As rotinas da Carreira continuam no Hermes ate o piloto ser aprovado.
- Decidir o destino dos dados: hoje sao lidos na racknerd por ssh.
- Testar uma candidatura completa, com o Heitor preenchendo o que e decisao dele
  e clicando no Submit.
