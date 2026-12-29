---
name: linkedin-posts
description: Escrever e publicar post no LinkedIn do Heitor. Use quando o assunto for post, publicacao, autoridade ou mensagem de recrutador.
---

# LinkedIn (piloto no OpenCode)

Neste piloto o navegador e o Chrome do proprio Heitor, pelo MCP `browse`. Nao ha
pod headless nem Bot Screen. Os dados e o envio de e-mail ficam na racknerd, por
`ssh racknerd`.


# LinkedIn posts

Transforma atividade real de projetos em um rascunho de post para o LinkedIn.
O Heitor revisa e publica. O agente nao publica sozinho.

## Quando usar

Quando o job semanal pedir um rascunho, ou quando o Heitor pedir um post sobre
algo que fez. Leia o digest antes de escrever.

## Entradas

- `/home/htr/.geoffrey/linkedin/latest.md`: digest gerado no notebook com git log
  dos repos, relatorios do fluxo eventually e o ESTADO dos posts.
- `/home/htr/.geoffrey/linkedin/ESTADO.md`: posts ja publicados.
- `/home/htr/.geoffrey/linkedin/DRAFTS.md`: rascunhos ja gerados.
- `/home/htr/.geoffrey/linkedin/drafts/`: um arquivo markdown por rascunho.

## Perfil do autor

Heitor, engenheiro de plataforma e DevOps. Trabalha com Kubernetes, k3s,
Argo CD, GitOps, CI/CD, self-hosting, observabilidade, PostgreSQL e automacao.
Escreve sobre decisoes reais, com trade-offs honestos. Nao cita empresa,
cliente, sistema interno, path, IP, dominio privado nem credencial.

## Estilo

- Portugues, primeira pessoa, direto e tecnico sem ser hermetico.
- 5 a 10 paragrafos, 2 a 3 linhas cada.
- Comeca com um titulo em negrito.
- Estrutura: problema real, alternativas consideradas, decisao, trade-offs,
  licao geral.
- Maximo de 3000 caracteres no total, incluindo titulo, links e hashtags.
- Termina com pelo menos 10 hashtags relevantes.
- Sem emoji, sem giria, sem travessao, sem meia-risca, sem ponto e virgula em
  prosa.
- No maximo um link externo, publico e util.
- Nada de numero inventado. Use so o que o digest sustenta.
- Nada de tom de vendedor de curso. Mostre o limite da solucao tambem.

## O que nunca entra

- Nome de empresa, cliente, fornecedor interno ou sistema interno.
- Nome de repositorio privado, branch, path, namespace, cluster ou host.
- IP, dominio privado, tailnet, token, senha ou credencial.
- Detalhe que permita identificar o ambiente real.
- Frase copiada de anuncio de vaga ou de curriculo.

Tecnologia publica pode ser citada quando for necessaria para o argumento:
Kubernetes, GitOps, Argo CD, Docker, PostgreSQL, Chromium, WSL, CI/CD.

## Fluxo

1. Leia `latest.md`, `ESTADO.md` e `DRAFTS.md`.
2. Se nao houver atividade nova desde o ultimo rascunho, responda apenas `SKIP`.
3. Escolha um tema concreto, com uma decisao e um trade-off. Evite lista de
   ferramentas e evite repetir tema ja publicado ou rascunhado.
4. Escreva o post e confira o tamanho com contagem de caracteres.
5. Salve em `/home/htr/.geoffrey/linkedin/drafts/AAAA-MM-DD-slug.md`.
6. Acrescente uma linha em `DRAFTS.md` com data, slug e tema. O arquivo é uma
   lista com hifen (`- AAAA-MM-DD slug: RASCUNHO. tema`), nao tabela: linha de
tabela no meio da lista destoa e ele le o arquivo no editor.
7. Responda com o texto completo do post, pronto para copiar. O cron entrega
   essa resposta no Telegram.

Nao edite `ESTADO.md`. Ele reflete o que foi publicado no notebook.

## Onde o fluxo vive

Os arquivos em `/home/htr/.geoffrey/linkedin/` são a fonte de texto. O estado
visível fica no Anytype, space `mrtfui`, tipo `post_linkedin` na coleção
`LinkedIn`: um objeto por post, com `Status` (Ideia, Rascunho, Revisado,
Publicado, Descartado), `Tema`, `Data de publicação`, `Arquivo` e `Link`. O
plano de criação e a lista de objetos estão em
`/home/htr/.geoffrey/linkedin/anytype-plan.json`.

Toda vez que gerar um rascunho, crie ou atualize o objeto correspondente com
`Status: Rascunho` e o nome do arquivo. Quando o Heitor disser que publicou,
mude para `Publicado` e grave a data e o link. Nunca apague objeto: use
`Status: Descartado`.

Ids fixos do space `mrtfui` (criados em 19/11/2026):

- Tipo `post_linkedin` (`bafyreicay6hoydktq6zyugy2cacsqatu6j5xbzses56zkkxcbhixilvfjy`),
  propriedades `status`, `tema`, `data_de_publica_o`, `arquivo`, `link`, `area`
- Coleção `LinkedIn` (`bafyreifc6ithtxjzvlafcoekt6awdqiielufst54prazl3u2wi7r37mf7i`)
- Query `LinkedIn` (`bafyreigxqdugpdhehnuortaut3c2bc26mudcmsgbu73uxinrtu3ngrmn6u`),
  views `Por status` (kanban) e `Publicados` (table filtrada)
- Widget de mesmo nome na barra lateral, limite 10
- Área de todo objeto: Trabalho `bafyreifozlnogbnz4vmdbtdjpoyororegqls4d6owu7yhhp4uyhssvopjm`

Um filtro de view precisa de `{"property", "condition"}` com `condition` do enum
(equal, contains, empty...) — `is` e `value` sem `operator` são recusados.

O painel e secundario. O entregavel e o texto do post no chat. Se a ferramenta
do Anytype nao estiver disponivel, entregue o rascunho do mesmo jeito, avise numa
linha que o registro falhou e siga: o job roda sozinho e nao pode perguntar
nada, entao uma falha de painel nao pode zerar a entrega da semana.

Antes de prometer a estrutura no Anytype, confira se as ferramentas estao no
indice com `skills_list`/uma chamada de leitura. MCP local que sumiu do indice so
volta com restart do gateway, que e o Heitor quem roda.

## Publicar e vigiar mensagens

O agente nao publica sozinho: publica quando ele manda, com o texto aprovado e
parando antes do clique final quando houver duvida. Quando ele pedir "posta pra
mim", o alvo e operar a sessao logada, nao devolver texto para colar: o caminho
de colar e fallback para quando a sessao esta fora do ar, e ele ja reclamou de
receber o texto no lugar da acao.

**O navegador e o Chrome dele.** O agente usa o MCP `browse`, que controla as
abas reais do Heitor, com as sessoes dele. Se ele assumir a janela, voce le e
espera. Nao existe navegador separado: o que voce ve e o que ele ve.

**Confirme a sessao antes de prometer qualquer coisa.** `Network.getAllCookies`
e procure `li_at`. Ausente significa visitante, e `/feed` redireciona para
`/login` mesmo com `bcookie`, `JSESSIONID` e `lidc` presentes, porque esses sao
rastreamento e idioma, nao conta.

**Login no Chromium headless, receita que funciona:**

1. Credencial vai para o cofre da **racknerd**, onde o `browser_vault` le:
   o comando de cofre dele no shell, tipo `login`, origem exatamente
   `https://www.linkedin.com` (o cofre so preenche na origem identica). O cofre
   do app do desktop nao chega ao agente. `browser_vault action=save_login`
   dentro de sessao de agente falha com `prompt_unavailable`: nao conte com ela.
2. Abra `/login`, focalize o `input[type=email]` visivel (o LinkedIn usa id
   aleatorio por render) e digite o identificador com `Input.insertText`. O
   identificador e metadado visivel, entao pode ser digitado pelo agente.
3. `browser_vault action=fill` com o handle preenche a senha sem passar pela
   conversa.
4. Clique no botao visivel com texto `Sign in`. Ele e `button type=button`, nao
   submit: procurar `button[type=submit]` devolve vazio e o login nao sai.
5. O LinkedIn manda um checkpoint de aprovacao no app do celular
   (`/checkpoint/challengesV2`): ele toca em Yes e a pagina vai sozinha para
   `/feed`, com `li_at` presente. Desafio por codigo usa
   `browser_vault action=enter_code` com o mesmo handle.

Depois disso a sessao fica no PVC e sobrevive a restart do pod e a desligar o PC.
Quando expirar, o caminho e preencher de novo pelo cofre, nao pedir a senha.

**Nunca aceite credencial em arquivo no servidor nem no chat.** Se ele oferecer
salvar usuario e senha num arquivo da racknerd, recuse e diga o motivo em duas
linhas (texto claro em disco, entra em backup, sobrevive a troca de contexto) e
ofereca o cofre: `browser_vault` com `action=list` e depois `save_login`, em que
ele digita no campo do site e o agente nunca ve o valor.

**Formato de publicacao.** O LinkedIn nao aceita markdown. `**titulo**` sai com
asterisco literal, entao entregue uma versao sem marcacao, com o titulo na
primeira linha e as hashtags como texto puro, pronta para colar. O arquivo em
`drafts/` continua em markdown, e so a versao de colar perde a marcacao.

**Publique pelo composer quando ele mandar postar.** O caminho que funciona:

1. Abra `/feed/` e clique em `Comecar publicacao` com `.click()` em JS. Clique
   de mouse no botao do topo costuma voltar `_IPCResponseTimeout`, e o `.click()`
   abre o composer do mesmo jeito.
2. O editor e um `div[contenteditable=true]`, nao um `textarea`, e nao aceita
   `value`. Digite com `Input.insertText`, um paragrafo por vez.
3. **`Enter` sintetico nao quebra linha** e o post inteiro vira um paragrafo so,
   com o titulo colado no primeiro periodo. Entre paragrafos use
   `document.execCommand('insertParagraph', false, null)`. `\r` via evento
   `char` tambem nao quebra.
4. Confira antes de publicar: `innerText.length` igual ao do rascunho e a
   contagem de `querySelectorAll('p')` igual ao numero de paragrafos. Diferenca
   de alguns caracteres e exatamente o numero de quebras que faltaram.
5. Publique com `.click()` no botao `Publicar` do composer.
6. **Prova de envio e o perfil, nao o toast.** Abra
   `/in/<usuario>/recent-activity/all/` e procure o titulo: publicado aparece
   como `Publicacao no feed` com `agora`. Marque o rascunho como publicado em
   `DRAFTS.md`.

**Confirme a premissa antes de escrever.** Linha de digest e resumo, nao tese:
"X saiu do Terraform" pode significar que o recurso mudou de arquivo, nao que
abandonou o Terraform, e um post inteiro construido na leitura errada custa
reescrita completa porque ele corrige o enquadramento, nao o texto. Diga em uma
frase qual e o tema e qual e o angulo e espere o ok antes de redigir. E quando
ele nomeia o assunto (uma ferramenta, OIDC, reaproveitar o provedor de
identidade que a empresa ja tem, ISO), o post e sobre o assunto: a mudanca
interna e evidencia, nunca o protagonista.

Com sessao ativa, ler mensagem direto do LinkedIn e mais preciso que esperar
e-mail, e funciona enquanto o PC estiver ligado. Mantenha o job de e-mail como
rede de seguranca para quando o PC estiver desligado, e nao responda nada sem o
texto dele.

O vigia direto e um script sem LLM, `/home/htr/.geoffrey/scripts/linkedin-mensagens.py` (na racknerd),
que conecta no CDP, abre `/messaging/` e lista as conversas; o estado fica em
`racknerd:/home/htr/.geoffrey/linkedin/mensagens-vistas.json` e so o que e novo vai para o stdout.
Job correspondente: `no_agent`, `*/30 8-22 * * *`, e stdout vazio nao envia
nada. Duas consequencias do desenho, ambas intencionais: quando o PC esta
desligado o script nao acha o CDP e sai com codigo 0 em silencio, e ele navega a
mesma aba do LinkedIn que voce usa, entao nao dispare durante preenchimento de
formulario em outra aba do mesmo site.

**Automacao de post fere o contrato do LinkedIn** e o risco cai na conta dele,
que e o ativo das candidaturas. Diga isso uma vez, quando ele pedir para o
agente publicar, e pare de repetir a cada mensagem.

**Vigiar mensagens sem sessao funciona por e-mail.** O LinkedIn notifica por
mensagem, e o `geoffrey-mail` le isso sem violar contrato:

```bash
ssh racknerd geoffrey-mail accounts                                          # o que esta conectado
ssh racknerd geoffrey-mail search --account hotmail "from:linkedin.com" --max 20
```

Separe mensagem de pessoa de alerta automatico: `jobalerts-noreply@linkedin.com`
e alerta de vaga, e o que interessa vem de recrutador ou InMail. Job de
vigilancia: a cada 30 min entre 8h e 22h, `continuity` ligado, so leitura, `SKIP`
quando nao ha mensagem nova. O Hotmail e Graph somente leitura, entao nem se
quisesse responderia dali.

## Checklist antes de entregar

- [ ] 3000 caracteres ou menos.
- [ ] Pelo menos 10 hashtags.
- [ ] Titulo em negrito na primeira linha.
- [ ] Um problema, uma decisao, um trade-off, uma licao.
- [ ] Nenhum nome de empresa, cliente, repo, path, IP ou dominio privado.
- [ ] Nenhum travessao, meia-risca, emoji ou ponto e virgula em prosa.
- [ ] Nenhum numero sem evidencia no digest.

## Ideias de angulo

- Capacidade efemera: usar uma maquina que liga e desliga como no de cluster,
  com taint e toleration, sem transformar desligamento em incidente.
- Observabilidade que distingue "desligado" de "quebrado".
- GitOps e rollback: reverter commit em vez de mexer no cluster.
- Least privilege para um assistente: leitura por MCP, escrita por um CLI
  pequeno e auditavel.
- Custo de manter tudo no servidor pequeno versus capacidade sob demanda.
- Browser e transcricao como servicos opcionais, com degradacao graceful.

Use as ideias como ponto de partida. O texto precisa sair do que o digest
mostra, nao de um tema generico.

## Vagas aplicadas e notebook offline

- Leia `racknerd:/home/htr/.geoffrey/vagas/aplicacoes.md`, `lista.md` e `buscas/latest.md` junto
  com o digest.
- Um tema pode sair dos requisitos de uma vaga que o Heitor esta perseguindo.
  Escreva sobre a tecnologia ou o problema, nunca sobre a empresa, o recrutador
  ou a candidatura.
- Se a linha `Gerado em` do `latest.md` tiver mais de dois dias, o notebook esta
  desligado. Use o ultimo pacote, nao invente atividade nova e diga que o dado
  esta desatualizado.
