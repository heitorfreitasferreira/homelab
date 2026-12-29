# Google Workspace

Skill `productivity/google-workspace`. O Geoffrey usa para Gmail, Calendar,
Drive, Contatos, Sheets e Docs.

## Credencial

- Cliente OAuth: `hermes`, tipo Computador, no projeto `hermes-htr`.
- Client ID: `604658049002-vhko97cbut51pvegt8orno6v0ugp2bct.apps.googleusercontent.com`.
- Conta autorizada: a conta Google dele, adicionada em Test users do Google
  Auth Platform. O app esta em modo Testing, entao so os test users entram.
- Em Testing, o refresh token expira em 7 dias. Para uso permanente, publique o
  app (os escopos de Gmail passam por verificacao) ou refaca o consentimento a
  cada semana.
- Arquivos na VPS, fora do git, modo 600:
  - `~/.geoffrey/google_client_secret.json`
  - `~/.geoffrey/google_token.json`

## Escopos

- Gmail read, send e modify.
- Calendar.
- Drive.
- Contacts read.
- Sheets.
- Docs.

## Verificacao

A verificacao antiga rodava o `setup.py` da skill dentro da instalacao do
Hermes, que foi removida. Os tokens ficam em `~/.geoffrey` e a checagem volta
quando a skill ganhar um substituto no OpenCode. O resultado de 19/11/2026
(`AUTHENTICATED` e `LIVE_CHECK_OK`) e registro da epoca.

Em 19/11/2026: `AUTHENTICATED` e `LIVE_CHECK_OK`.

## Operacao

- O `setup.py --auth-url` rodava no ambiente do Hermes e nao existe mais
  junto com ele. Refazer o consentimento pede um substituto da skill.
- O `--auth-url` imprime a URL. O redirect e `http://localhost:1`, entao o
  navegador mostra erro. Copie a URL inteira e use `--auth-code`.
- O `setup.py` nao aceita `--services` nem `--format` nesta versao. Ele pede
  todos os escopos da lista acima.
- Se o consentimento der 403, falta a conta em Test users.
- O secret antigo do cliente `hermes` ainda esta ativo no console. Desative e
  exclua quando confirmar que o novo esta em uso.
