---
name: vagas
description: Buscar vagas, triar, adaptar o CV e preparar candidatura. Use quando o assunto for emprego, vaga, curriculo, LinkedIn ou recrutador.
---

# Vagas (piloto no OpenCode)

Este e o piloto da Carreira fora do Hermes. Muda em relacao ao original:

- **Curriculo, tracker e descricoes ficam na racknerd**, em `/home/htr/.hermes/vagas`.
  Leia por `ssh racknerd cat <arquivo>` e liste por `ssh racknerd ls <pasta>`.
  Nunca copie `api.env` para o notebook.
- **Ferramentas ficam na racknerd**: `vagas-buscar`, `hermes-cv` e `hermes-mail`.
  Chame sempre por ssh, por exemplo `ssh racknerd vagas-buscar "devops" --location Brazil --limit 10`.
  Elas leem as chaves la, entao nao existe chave no notebook.
- **Navegador**: o Chrome do proprio Heitor, pelo MCP `browse`. Nada de Bot Screen
  nem Take over.
- Escrita: para mudar `aplicacoes.md`, `ESTADO.md` ou `triagem.md`, proponha o
  trecho, espere o ok e grave por `ssh racknerd` com um heredoc. Nada e enviado
  sem ok explicito.


# Vagas e candidaturas

Ajuda o Heitor a encontrar vagas, medir aderencia, preparar a candidatura e
transformar o tema da vaga em conteudo para o LinkedIn. O notebook e a fonte de
verdade do curriculo e do workspace. O que esta na racknerd e a ultima copia
sincronizada.

## Quando usar

Quando o Heitor pedir para buscar vagas, avaliar uma vaga, preparar curriculo ou
carta, registrar uma candidatura, ou escrever um post ligado a uma vaga que ele
esta perseguindo.

## Entradas na racknerd

- `racknerd:/home/htr/.hermes/vagas/curriculo-base.md` e `.en.md`: curriculo base PT e EN.
- `racknerd:/home/htr/.hermes/vagas/regras-curriculo.md`: regras de derivacao, confidencialidade
  e redacao.
- `racknerd:/home/htr/.hermes/vagas/ESTADO.md`: versoes por vaga e status.
- `racknerd:/home/htr/.hermes/vagas/triagem.md`: perfil alvo, tiers e gaps atuais.
- `racknerd:/home/htr/.hermes/vagas/lista.md`: vagas que ja existem no workspace.
- `racknerd:/home/htr/.hermes/vagas/descricoes/<slug>.md`: descricoes das vagas.
- `racknerd:/home/htr/.hermes/vagas/buscas/latest.md`: ultima busca automatica do notebook.
- `racknerd:/home/htr/.hermes/vagas/aplicacoes.md`: tracker de candidaturas.
- `~/.hermes/linkedin/latest.md`: digest com commits, eventually e posts.

O pacote e atualizado pelo notebook todo dia as 18:20. Leia a linha `Gerado em`
do `latest.md`. Se tiver mais de dois dias, o notebook esta desligado: use o
ultimo pacote, diga que esta desatualizado e nao invente atividade nova.

Editar o base na racknerd e escrever na copia, nao na fonte. Se o Heitor pedir
para acrescentar projeto, cargo ou tecnologia no base, faca a edicao aqui, mas
**entregue tambem o bloco pronto em markdown** para ele colar no notebook: a
sincronizacao das 18:20 parte do notebook e sobrescreve o que so existe deste
lado. Termine dizendo isso em uma linha, nao deixe ele descobrir depois.

## Buscar

Rode `/usr/local/bin/vagas-buscar "<cargo>" --location Brazil --limit 10`.
Fontes: LinkedIn guest, Remotive, RemoteOK, We Work Remotely e os grupos de
vagas do WhatsApp (secao abaixo).

Se **todas** as fontes voltarem `URLError` de uma vez, o problema é o TLS do
host, não as fontes: confira com `python3 -c "import urllib.request;
urllib.request.urlopen('https://www.google.com', timeout=8)"`. Quando falhar com
`CERTIFICATE_VERIFY_FAILED` e o mesmo teste passar usando `certifi`, o bundle do
sistema está quebrado e o contorno é
`export SSL_CERT_FILE=$(python3 -c "import certifi;print(certifi.where())")`
(mais `REQUESTS_CA_BUNDLE` com o mesmo valor) antes de rodar o `vagas-buscar`.
Avise que é contorno, porque a correção é do pacote `ca-certificates` no host.

Para varias fontes e saida em arquivo:

```bash
vagas-buscar "platform engineer" --location Brazil --limit 10 \
  --out racknerd:/home/htr/.hermes/vagas/buscas/YYYY-MM-DD.md
```

Nao aplique nada sozinho. A busca so coleta.

**Busque amplo, nao so nessas fontes.** O `vagas-buscar` e a ferramenta propria
e cobre as fontes abertas: rode com todas que estiverem disponiveis, inclusive
`jooble,serpapi` (a `adzuna` so com pedido, veja os limites em "Fontes com
chave"). Depois complete com boards que ele ainda nao cobre, como Gupy (hibrido
em Uberlandia e BH), Himalayas e Wellfound, alem das tres frentes abaixo. A
receita de cada um (busca na Gupy, link canonico, Himalayas e Jooble) esta em
`references/fontes-boards.md`.

### Regra fixa: tres frentes em toda busca

Quando o Heitor pedir "buscar vagas", faca as tres, nao so o `vagas-buscar`.

**Confira a sessao antes de prometer as frentes 1 e 2.** As duas dependem do
LinkedIn logado no navegador interno: abra `linkedin.com` e, se cair em
`Log In or Sign Up`, a sessao nao esta la. Nesse caso rode so a busca de
visitante e diga em uma linha que as vagas logadas e as publicacoes `latam` nao
rodaram, em vez de entregar como se tivesse coberto.

Se a aba do LinkedIn cair em `Log In or Sign Up`, a sessao expirou: peca para o
Heitor entrar no Chrome dele e siga com a busca de visitante enquanto isso.

1. **Vagas no LinkedIn**, na sessao logada, remoto Brasil e ultima semana.
   `linkedin.com/jobs/search/?keywords=<termo>&location=Brazil&f_WT=2&f_TPR=r604800&sortBy=DD`
2. **Publicacoes do LinkedIn**, termo `latam` cruzado com `devops`, `sre`,
   `kubernetes` e `hiring`. Recrutador publica ali antes de abrir a vaga formal.
   `linkedin.com/search/results/content/?keywords=<termo>&datePosted="past-week"&sortBy="date_posted"`
   No texto do post, separe oferta de vaga de gente procurando vaga.
3. **Fontes abertas**, Remotive, RemoteOK e WWR, mais o `vagas-buscar`.

**Perfil alvo inclui Go.** Alem de DevOps, SRE e Platform, aceite backend em Go e
qualquer vaga cujo requisito principal seja Go. Nao descarte pelo titulo antes de
ver a stack.

### Hireabl3

`jobs.hireabl3.tech/vacantes/` e board de LATAM com vies Mexico. A lista nao e
publica: aparece so o contador por categoria. O board destrava depois de gerar o
"Benchmark P3+", que exige subir o CV no site deles. Nunca suba CV sem autorizacao
explicita. Sem upload, relate apenas os numeros: total de vagas, quantas remotas,
quantas remotas para os EUA.

Com autorizacao, o upload e no site raiz, nao no `/vacantes` e nao em
`/benchmark` (404). O input `accept=.pdf` fica na home de `hireabl3.tech`:
envie o PDF por base64 com `DataTransfer`, dispare `input` e `change`, e so
depois clique em `INITIALIZE_ANALYSIS`. O relatorio sai na hora, com score de 0
a 100, senioridade estimada, potencial salarial em USD e as lacunas do mercado; o
site apaga o PDF ao terminar. O board so abre na sessao que tem o cookie
`hb3_report`, e por vezes continua pedindo o benchmark mesmo com o cookie: nesse
caso, trabalhe pelo print do Heitor e diga que a automacao nao entrou, em vez de
repetir o upload.

Na VPS, com o PC ligado, o LinkedIn sai pelo navegador do WSL:

```bash
vagas-buscar "platform engineer" --location Brazil --limit 10 \
  --sources linkedin-browser,remotive,remoteok,wwr,whatsapp
```

Quando a sessão do LinkedIn está autenticada (veja a skill `linkedin-posts`), a
busca logada rende mais que a de visitante: filtros de remoto e última semana,
e o cartão mostra "N conexões trabalham aqui" e "Seja uma das primeiras".

Essa tela usa classes ofuscadas (`dr0j...`): `li[data-occludable-job-id]` e
`[class*=job-card]` devolvem zero. Leia `document.querySelector('main').innerText`
e corte por `Anunciada há` para extrair título, empresa, local e data de cada
cartão. Para o link, clique no cartão e leia `currentJobId` na URL: o endereço
canônico é `https://www.linkedin.com/jobs/view/<currentJobId>/`, e os títulos se
repetem porque vaga reciclada aparece duas vezes na lista.

**A pagina guest da vaga carrega a URL do ATS da empresa** no proprio HTML. Com
um XHR sincrono em `/jobs/view/<id>`, procure por
`greenhouse|lever\.co|ashbyhq|gupy|quickin|inhire|workday|breezy|smartrecruiters|teamtailor`
na resposta: foi assim que Chainlink (Ashby), Ambev (Workday) e BBChain (Quickin)
apareceram sem sessao logada. Quando a regex volta vazia (Nortal, Verity, Bling),
o LinkedIn so revela o destino para quem esta logado: estacione e diga isso.

O clique nem sempre troca o painel de detalhe: o id continua sendo o da vaga
anterior e você entrega o link errado com o título certo. Depois de cada clique,
compare o título no painel aberto com o título do cartão e só aceite o id quando
baterem. Quando não trocar, não tente casar título do cartão com título vindo do
endpoint de visitante: a ordem das duas listas é diferente, os títulos se repetem
entre empresas e o casamento produz id trocado. Diga quais vagas ficaram sem
link e siga, ou peça a ele para abrir a busca logada.

Rode dois ou três termos (`devops engineer`, `site reliability engineer`,
`platform engineer`) e agregue os arquivos antes de pontuar: o mesmo anuncio
aparece em mais de uma fonte. Dedupe pelo link, descarte por regex no titulo
(qa, data engineer, junior, estagio, trainee, vendas, suporte, frontend, mobile)
e so depois ordene pelo score. Sem isso voce pontua 20 vagas quando existem 12,
e o tempo vai embora em titulo que nao e da area.

**Dedupe tambem contra o historico, e conte o que caiu.** Antes de pontuar, monte
o conjunto de links ja vistos com
`grep -ho 'link: .*' racknerd:/home/htr/.hermes/vagas/buscas/*.md` mais os links de
`aplicacoes.md` e `lista.md`, e descarte o que aparecer la — vaga de busca
anterior ja foi avaliada, e reapresentar queima a confianca. O pedido de busca
sob demanda quer esse numero: `N brutos, M unicos, K ja vistos antes`. Salve o
consolidado em `buscas/YYYY-MM-DD/resumo.md`, com as fontes que rodaram, as que
falharam e o motivo, e a lista final.

Quando a lista logada não renderiza (cartão não abre, `a[href*="/jobs/view/"]`
devolve só o painel de detalhe, `ArrowDown` não troca a vaga), colete pelo
endpoint de visitante, de dentro da sessão logada:

```js
const x = new XMLHttpRequest();
x.open('GET', '/jobs-guest/jobs/api/seeMoreJobPostings/search?keywords=devops&location=Brazil&start=0', false);
x.send(null);
```

Cada página traz 10 cartões. Extraia com regex no `responseText`: id em
`urn:li:jobPosting:(\d+)`, título em `base-search-card__title`, local em
`job-search-card__location`. Não perca tempo com `DOMParser` nesse fragmento.
O filtro `f_WT=2` nesse endpoint pode voltar vazio: busque sem filtro e aplique
o filtro de local e regime depois, no texto do cartão.

## Grupos do WhatsApp

O WhatsApp do Heitor esta no WAHA (sessao `heitor`) e o `vagas-buscar` le os
grupos de vagas com uma chave somente leitura (`WAHA_READ_KEY` no `api.env`).
Grupos padrao: `Dominando Cloud | Comunidade de Dados & Cloud` (avisos da
comunidade, vaga e artigo) e `UberHub Comunidade #38` (conversa geral, vaga de
vez em quando). Com a chave no `api.env`, a fonte `whatsapp` entra sozinha em
toda busca. Quando passar `--sources`, inclua `whatsapp`. So ela:

```bash
vagas-buscar "devops" --sources whatsapp --days 7 --limit 20
```

- Cada resultado traz `grupo` e `trecho` da mensagem. O link e o da inscricao:
  abra antes de pontuar, como nas outras fontes. Post sem link vem como
  `mailto:` do recrutador.
- O mesmo post circula em varios grupos e no We Work Remotely: dedupe pelo link.
- A Dominando Cloud posta muita vaga de dados e vaga internacional em dolar. O
  descarte por titulo e o filtro de local continuam valendo.
- O local vem do proprio post (`(Curitiba)`, alfinete, "100% remoto"). Se o
  post nao disser, o local e indefinido, nao remoto.
- `Fontes indisponiveis: whatsapp (...)`: diga o motivo em uma linha e siga com
  as outras fontes. `401` e chave revogada, `422` e sessao fora do WORKING (o
  celular precisa abrir o WhatsApp), `sem resposta em 30 s` e WAHA sobrecarregado.
- Para outro grupo, peca ao Heitor para acrescentar o nome em `WAHA_JOB_CHATS`
  (trechos separados por `;`). Nao abra nem edite o `api.env`.
- Nunca mande mensagem, reaja, marque como lida ou entre em grupo. A chave nem
  permite, e o numero e o principal dele.

## Publicacoes de recrutador

Ele gosta de procurar vaga em **post de recrutador**, com o termo `latam`: muita
vaga remota para o Brasil aparece em publicacao antes do anuncio. Use a busca de
conteudo da sessao logada:

```
/search/results/content/?keywords=latam%20devops&datePosted=%22past-week%22&sortBy=%22date_posted%22
```

Leia `document.querySelector('main').innerText` e corte por `Publicacao no feed`:
primeira linha e o autor, segunda a headline, o resto e o corpo do post.

Filtre por verbo de contratacao (`hiring`, `vaga`, `vacante`, `buscamos`,
`oportunidad`) junto de area (`devops`, `sre`, `platform`, `kubernetes`,
`cloud`). Sem esse cruzamento a maioria do resultado e gente **procurando**
vaga, nao oferecendo, e a lista vira ruido.

O que reportar, uma linha por post:

- cargo, empresa, modelo (remoto LATAM, contractor, duracao do contrato)
- **janela de fuso, que mata mais candidatura que stack**: `PST mais ou menos 3
  horas` exclui o Brasil, porque UTC-3 fica 5 horas a frente do Pacifico. Diga
  isso antes de pontuar, mas **confira a descricao oficial antes de descartar**:
  post de recrutador resume mal e a pagina da vaga no site da empresa costuma
dizer so `North or South America time zones preferred`, que aceita o Brasil
- requisito duro em uma linha, para dizer na hora se morre (Databricks, Azure e
  Synapse derrubam igual a vaga normal)
- como responder: e-mail no proprio post, DM do recrutador ou link de formulario

**Contato com recrutador e sempre privado. Nunca comente, responda nem marque a
pessoa em publicacao.** DM e o unico canal aceito: comentario publico entrega ao
feed e aos colegas que ele esta procurando emprego, e ele corrige na hora. Se o
DM estiver bloqueado, pare e pergunte. Contato de 3o grau so aceita InMail
(Premium): o botao `Enviar mensagem` abre a tela de venda do Premium em vez da
caixa de texto, e `/messaging/thread/new/?recipient=...` renderiza so o banner
de InMail. As saidas privadas sao pedido de conexao com nota de ate 300
caracteres, ou entregar o texto para ele colar. Nunca troque o DM por comentario
para contornar o paywall.

O canal que manda é o que o recrutador indica no post ou na resposta dele: e-mail
`careers@`, `curriculo@`, ou a página de carreiras da empresa. Abra essa página
antes de procurar formulário: quando o único botão de candidatura é
`Submit resume` apontando para um `mailto:`, a candidatura é aquele e-mail e não
existe formulário para preencher. Nesse caso, responda com o envio feito, o
endereço e o anexo, em vez de procurar um ATS que não existe.

Rode tambem termo em portugues (`devops remoto`, `vaga devops`), porque
recrutador brasileiro nao escreve `latam`. Rendimento e baixo, de tres a cinco
posts por termo por semana, e vale dizer o numero real em vez de inventar
volume.

## Fontes com chave

Adzuna, Jooble e SerpApi Google Jobs leem `racknerd:/home/htr/.hermes/vagas/api.env`, modo 600:

```bash
ADZUNA_APP_ID=...
ADZUNA_APP_KEY=...
JOOBLE_KEY=...
SERPAPI_KEY=...
```

Use `--sources adzuna,jooble,serpapi`. O SerpApi Google Jobs e o que mais se
aproxima dos resultados do LinkedIn. Nenhuma dessas chaves e do LinkedIn.

As contas sao do `jogoshloko@gmail.com`, criadas em 27/11/2026. Limites:

- **Jooble**: 100 buscas por dia. A chave e do `jooble.org` global: sem
  `--location` ou com `Remote` traz vaga remota em USD. Com `Brazil` traz pouca
  coisa, e `br.jooble.org` recusa a chave (403).
- **SerpApi**: 250 buscas por mes no plano Free. Cada termo gasta uma. Use nas
  buscas pedidas pelo Heitor, nao em rotina de 30 em 30 minutos.
- **Adzuna**: so 25 chamadas de teste no total, ate o Heitor cadastrar cartao e
  escolher um plano. Fica fora do padrao: use so quando ele pedir.

## LinkedIn sem rate limit

O guest search do LinkedIn limita por IP. A VPS e datacenter, o notebook e
residencial. Com o PC ligado, use `--sources linkedin-browser` para passar pelo
Chromium do WSL. Sem PC, use a busca sincronizada do notebook em
`buscas/latest.md`.

Outra opcao sem chave sao os alertas de vaga do LinkedIn. Crie o alerta na conta
`profheitorfreitas@gmail.com`, depois leia:

```bash
hermes-mail search --account profheitor "from:linkedin.com" --max 10
hermes-mail read --account profheitor <id>
```

Rode `hermes-mail accounts` antes de dizer que uma conta nao esta disponivel:
ele mantem mais de uma conectada (`profheitor`, `jogoshloko` por Gmail e
`hotmail` por Graph, esta somente leitura), e os alertas do LinkedIn chegam
tanto no Gmail quanto no Hotmail. Dizer "essa conta nao esta conectada" sem
listar e erro que ele corrige na hora.

Extraia titulo, empresa, local e link. Nao use cookie ou sessao do LinkedIn para
scraping; o risco e bloquear a conta.

Se quiser uma API com chave, Adzuna, Jooble e SerpApi Google Jobs sao
alternativas. Nenhuma delas e uma chave oficial do LinkedIn.

## Ler a vaga antes de pontuar

Título de LinkedIn não diz regime nem nível, e pontuar pelo título produz
recomendação errada. Duas leituras obrigatórias antes do score:

1. **Descrição completa.** Extrator de texto de página devolve 403 no LinkedIn,
   e a página da vaga não traz mais a descrição em
   `.jobs-description*`, `#job-details` nem no `document.body.innerText` (o texto
   sai só o cabeçalho e o rodapé). O caminho que funciona é o endpoint de
   visitante, dentro do próprio navegador logado:

```js
const x = new XMLHttpRequest();
 x.open('GET', '/jobs-guest/jobs/api/jobPosting/<id>', false); x.send(null);
// descrição em <div class="show-more-less-html__markup">, extraia com regex
```

   Use XHR **síncrono**, não `fetch`: a avaliação do harness tem janela de 5 s e
   o await estoura. Em último caso, sem PC ligado, diga que só leu o título e que
   a aderência é provisória, em vez de apresentar score como se tivesse aberto.
2. **Bloco "Seniority level / Employment type".** Grepe por
   `Remote|Remoto|Híbrido|Hybrid` nesse bloco. Vaga com aderência técnica alta e
   `Hybrid` em São Paulo é inviável para quem mora em Uberlândia, e vaga
   `Senior` no título pode vir com `Mid-Senior` ou `Associate` no bloco.

3. **Confirme que a página aberta é a vaga que você ia ler.** O LinkedIn recicla
   slug e id, e consultoria grande republica o mesmo anúncio com títulos
   diferentes: o link de uma vaga de plataforma abre outra requisição da mesma
   empresa. Compare o título no topo da página com o título da lista antes de
   pontuar. Se não bater, descarte em vez de dar score para a descrição errada, e
   diga que aquele link não abriu o anúncio.

Descarte por requisito duro antes de gastar CV, mesmo com aderência alta:

- anos de experiência acima do que o base sustenta (pedido de 12+ anos)
- linguagem primária que ele não tem por anos (Go como principal)
- cloud específica como requisito (Azure, GCP) e cidade fixa

Termos de busca: `devops engineer` no Brasil puxa consultoria e híbrido em
peso. Rode também `platform engineer` e `kubernetes`, e prefira os arquivos das
últimas 24 h, onde a vaga boa ainda tem poucos candidatos.

Formato que ele lê bem, e no Telegram **nunca** em tabela: uma linha por vaga
com nome, regime, nível, aderência de 1 a 5 e o link, depois a lista explícita
"não gastaria CV" com o motivo em uma linha cada, o total de abertas e de mortas,
e o convite para preparar a derivada só das que sobraram. Ele reclama de resposta
longa, então lista curta ganha de análise completa com seções e tabelas.

Quando o pedido e **so busca** (ele confirma candidatura depois, nada e aberto
sem OK), entregue no maximo 10 linhas agrupadas em USD e depois BRL — uma por
vaga com cargo, empresa, modelo, faixa (ou `nao publicada`) e link — mais uma
linha de descartes com o motivo e a contagem de ja vistas.

## Filtro de local, regra fixa

O Heitor mora em Uberlândia e não quer se mudar por vaga. Aplique antes de
pontuar, junto com o descarte por requisito duro:

- **Prioridade**: remota e paga em **USD** primeiro. Vaga em BRL não é
  descarte, mas entra depois: aplique antes em todas as USD aderentes e só
  então nas BRL. Diga a moeda de cada vaga na lista, e "moeda indefinida"
  quando o anúncio não disser.

- **Remoto**: qualquer lugar do Brasil, sem restrição de cidade.
- **Híbrido**: só **Belo Horizonte** e **Uberlândia**. Híbrido em São Paulo,
  Campinas, Rio ou Florianópolis está fora, por melhor que seja a aderência.
- **Presencial**: só **Uberlândia**.
- **Campinas**: não buscar, não sugerir, não preparar. Ele cancelou uma
  candidatura inteira por causa da exigência de presença diária lá, então
  qualquer vaga com Campinas no local é descarte imediato.

Vaga que o ATS lista com cidade fixa e o LinkedIn marca como remota cai na regra
da cidade, não na do LinkedIn. Quando o local não estiver claro, diga que está
indefinido e não conte como remota.

## A vaga ainda aceita candidatura

Post de grupo de WhatsApp e anuncio indexado tem semanas, e a maioria ja fechou.
Confira vaga por vaga, na pagina dela, antes de pontuar e de novo antes de
preparar o CV.

- **LinkedIn**: o cartao principal do topo mostra `Nao aceita mais candidaturas`
  quando fechou. Leia o trecho em volta de `Tempo integral` (recorte de ~250
  caracteres antes e 150 depois) em vez de varrer a pagina inteira: o mesmo texto
  aparece em cartao de vaga vizinha, entao varredura da falso positivo e falso
  negativo. `Candidatura simplificada` ou `Candidatar-se` no cartao e o sinal de
  que aceita.
- **ATS**: pagina que cai em listagem generica e vaga morta. Greenhouse
  `grnh.se/<id>` que abre `Jobs at <empresa>`, Lever com `404 error`, We Work
  Remotely que volta para a busca, careers da empresa que abre o hub em vez da
  requisicao: todas significam anuncio fora do ar.
- Diga quantas sobraram e quantas morreram, com o motivo em uma linha cada. Uma
  lista de 10 "abertas" que na verdade sao 3 queima a confianca, e ele corrige na
  hora.

## Nunca reaplicar

Antes de abrir qualquer formulario, conferir em dois lugares:

1. `racknerd:/home/htr/.hermes/vagas/aplicacoes.md`, que e o tracker local, com status `aplicada`, `preparada`, `em andamento` e `nao iniciada`
2. Com o PC ligado, abra a pagina da vaga (`/jobs/view/<id>/`) e leia o botao de candidatura. `Candidatura simplificada` ainda clicavel significa NAO aplicada por ali; `Candidatura enviada` significa aplicada. A lista `my-items/job-applications` saiu do ar e `jobs/tracking` redireciona para a busca, entao nao perca tempo com essas duas URLs. O parametro `applicantTrackingSystemName` da propria URL diz qual ATS recebe o envio (Lever, Greenhouse).

Se a empresa e o cargo ja aparecem como aplicados, nao reaplicar. Dizer ao Heitor que ja aplicou e a data, e perguntar se ele quer seguir com outra vaga. Candidatura repetida queima a imagem dele com o recrutador e o LinkedIn deduplica mal.

Status `em andamento` significa formulario aberto e nao enviado: vale retomar, nao recomecar do zero.

## Aderencia

Use a `triagem.md` como referencia. O alvo e DevOps, SRE e Platform Engineering,
remoto ou Brasil, senior. Core: Kubernetes, IaC (Terraform/OpenTofu), CI/CD,
GitOps/Argo CD, observabilidade, Linux, cloud. Gaps que continuam valendo:
Azure, GCP, Databricks, Jenkins, GitLab CI, MuleSoft, service mesh, Crossplane
e Vault. Vaga com Azure ou GCP como requisito duro fica Tier B ou fora.

Para cada vaga, diga:

- aderencia em uma escala de 1 a 5, com o porque em uma linha.
- requisitos que o curriculo cobre com evidencia.
- gaps reais, sem inventar experiencia.
- idioma do CV e da candidatura.
- o que enfatizar e o que omitir na derivada.

Nao invente tecnologia, numero, certificacao ou experiencia. O base e o limite
do que pode ser dito.

## Preparar candidatura

Se `aplicacoes.md` estiver vazio, popule com as vagas de `ESTADO.md` e
`descricoes/` antes de responder.

1. Crie `racknerd:/home/htr/.hermes/vagas/aplicacoes/<slug>/`.
2. Salve `vaga.md` com empresa, cargo, link, idioma, requisitos e foco.
3. Gere `cv-derivado.md` a partir do base no idioma certo, seguindo
   `regras-curriculo.md`. Sem nome de empresa no curriculo, sem eco do anuncio,
   sem tecnologia sem base real. Com uma derivada recente do mesmo idioma em maos,
   copie ela e troque so **dois blocos**: o paragrafo de resumo e a lista de
   skills. E o que muda de vaga para vaga; experiencia, projetos e formacao ficam
   iguais, e assim as versoes nao ganham deriva entre si.
4. Gere `carta.md` curta, com problema da vaga, evidencia e encaixe. Sem clichê.
5. Gere `respostas.md` com respostas para idioma, local, faixa salarial,
   disponibilidade e aviso previo. Deixe o que voce nao sabe como pendencia.
6. Gere `checklist.md` com link, arquivos, perguntas do formulario e o que falta.
7. Gere o PDF com `hermes-cv <cv-derivado.md> --out <pdf> --lang <en|pt>`.
8. Atualize `racknerd:/home/htr/.hermes/vagas/aplicacoes.md` com data, empresa, cargo, status,
   link, pasta e proximo passo.

Status: `pesquisada`, `preparada`, `aplicada`, `em andamento`, `entrevista`,
`teste`, `descartada`, `rejeitada`, `oferta`.

**Lote de candidaturas: classifique o ATS antes de preencher.** Quando o pedido e
"aplique em todas", a maior perda de tempo e descobrir o muro no fim do
formulario. Ordene por prazo (vaga que encerra no dia sai primeiro), separe em
tres grupos — ATS aberto (Lever, Ashby, Quickin, InHire), muro de login (Gupy,
Workday, LinkedIn) e captcha garantido — e diga isso antes de comecar. Registre
no `aplicacoes.md` uma linha para **cada** uma das N, inclusive as estacionadas
(`em andamento` com o motivo no proximo passo) e as mortas (`descartada` com
`404`/GeoLocked): relatorio so com as que passaram esconde que 15 de 18 pararam,
e ele cobra o numero real. Ao entregar, o formato e uma linha por vaga com status
(`aplicada`, `estacionada: motivo`, `falhou: motivo`) e o link ou id, nao um
resumo agrupado.

`descartada` é para vaga que ele abandonou no meio do caminho, e leva o motivo na
coluna de próximo passo (exigência de cidade, vídeo obrigatório, teste técnico).
O CV derivado e a pasta ficam: ele já voltou atrás em vaga descartada, e regerar
custa mais que reler. Nunca apague a linha, e registre a data do abandono.

## Ajustar o CV para o robô de triagem (ATS)

Vaga que passa por ATS morre por falta de termo, não por falta de mérito. O ciclo
é mecânico e fecha antes de entregar:

1. Salve a descrição da vaga em `descricoes/<slug>.md` pelo navegador, com o
   bloco de requisitos inteiro. Dela saem os termos.
2. Monte a lista de termos-chave da vaga: ferramentas, arquitetura, práticas e
   nível de linguagem (developer experience, internal developer portal,
   observability, RBAC, autenticação, autorização, event-driven, asíncrono,
   service mesh, GitOps declarativo).
3. Depois de gerar o PDF, extraia o texto e confira cobertura:

```bash
pdftotext "Heitor Freitas Ferreira - CV.pdf" /tmp/cv.txt
python3 - <<'EOF'
t=open('/tmp/cv.txt').read().lower()
k=['internal developer portal','developer experience','observability','rbac','event-driven','asynchronous','authentication','authorization','gitops','declarative']
print('faltando:', [x for x in k if x not in t])
EOF
```

4. Cada termo que falta tem dois caminhos: reescrever um bullet que já é verdade
   de outro jeito (o normal, é onde o ganho mora) ou deixar faltando. Termo de
   tecnologia que ele não tem fica faltando, e diga isso na entrega. "Desirable"
   não se inventa: service mesh é o exemplo recorrente, ele roda Cilium, não
   Istio nem Linkerd.

Regras que valem junto:

- Formação: **previsão de conclusão em maio de 2027**. Os dois arquivos base na
  racknerd já foram corrigidos em 01/12/2026. Nunca escreva 2025 nem "concluído":
  ele corrigiu dizendo que o resultado é maio de 2027.
- Não escreva número de anos de experiência ("5+ years") que as datas do base não
  sustentam. As datas falam por si e um número no texto é o que vira pergunta em
  entrevista.
- Não altere datas do base para casar com a vaga: o base é o limite, e a data é
  lida em checagem de referência. Nem reabra a divergência do início na
  Agromercantil (o base diz Abr 2024, o FGTS diz 24/03/2025): ele já mandou
  ignorar, e repetir a ressalva a cada derivada só gasta a conversa.
- Reordene por ênfase, sem ecoar o anúncio: seção de plataforma primeiro quando a
  vaga é de plataforma, e o resto desce. Nunca copie frase da descrição.
- Orçamento de páginas: três. Um bloco "Additional Information" que sobra com
  duas linhas no fim cria uma página quatro órfã. Idioma entra como linha final de
  Formação, não como seção própria. O base **PT é mais longo que o EN** e estoura
  para quatro páginas com as mesmas seções: corte projeto inteiro antes de mexer
  no texto (análise de dados de jogo e comparação de algoritmos são os primeiros
  candidatos), rode o PDF, conte as páginas com `pdftotext` e só então revise.


**Validacao externa.** O **Jobscan** e uma das fontes de validacao, nao a unica.
Depois da conferencia de cobertura, passe o PDF nele contra a descricao da vaga,
pelo navegador, na conta do Heitor (login com o Google `jogoshloko@gmail.com`).
O alvo e match rate de 75% ou mais, como a propria Jobscan recomenda. Abaixo
disso, ajuste so com termos que sejam verdade. O plano gratuito da 5 scans por
mes e cada reescaneamento conta: gaste primeiro nas vagas em USD. Se o Jobscan
nao responder ou os scans acabarem, siga com a conferencia de cobertura e diga
que o Jobscan ficou de fora daquela vaga. Registre o match rate no `ESTADO.md`
quando houver.

## PDF e envio

O PDF sai na VPS, sem Chromium. Rode com `env -u PYTHONPATH`: o `PYTHONPATH` do
shell aponta para o venv do Hermes, o WeasyPrint pega o `cffi` de lá e morre com
`Version mismatch: this is the 'cffi' package version 2.1.1` contra o
`_cffi_backend` do sistema.

```bash
env -u PYTHONPATH hermes-cv racknerd:/home/htr/.hermes/vagas/aplicacoes/<slug>/cv-derivado.md   --out "$HOME/.hermes/vagas/aplicacoes/<slug>/Heitor Freitas Ferreira - CV.pdf"   --lang en
```

O gate do próprio `hermes-cv` confere nome no texto extraído e ausência de
Markdown cru. Confirme também a contagem de páginas com
`python3 -c "print(open('/tmp/cv.txt').read().count(chr(12)))"`.

Para enviar por e-mail, use `--to`, `--subject` e `--body-file`:

```bash
hermes-mail send --account profheitor \
  --to <endereco> \
  --subject "<cargo> - Heitor Freitas Ferreira" \
  --body-file racknerd:/home/htr/.hermes/vagas/aplicacoes/<slug>/corpo.txt \
  --attach "$HOME/.hermes/vagas/aplicacoes/_cv/Heitor_Freitas_Ferreira_CV_pt.pdf" \
  --yes
```

**`--draft` nao le a linha `Assunto:`** e o comando aborta com `faltou
destinatario, assunto ou corpo`: monte um `corpo.txt` so com o texto e passe os
tres campos na linha de comando. O `--yes` so entra depois da confirmacao
explicita do Heitor; sem ele o comando recusa o envio.

## Entregar o PDF no chat

`MEDIA:` com espaco no caminho nao anexa: o card aparece e o download falha. A
convencao do arquivo final tem espaco (`Heitor Freitas Ferreira - CV.pdf`),
entao copie para um nome sem espaco antes de mandar:

```bash
cp "Heitor Freitas Ferreira - CV.pdf" Heitor_Freitas_Ferreira_CV_<slug>.pdf
```

Mande o caminho sem espaco e mantenha o original para anexo de e-mail, onde o
nome bonito importa.

## Aplicar

O formulario abre no Chrome do proprio Heitor, pelo MCP `browse`. As sessoes de
LinkedIn, Gupy e Workday ficam nesse perfil, entao normalmente ja estao logadas.
Quando faltar login, captcha ou 2FA, ele resolve na propria janela: diga o que
falta e espere.

O padrao e preparar e abrir o formulario para o Heitor revisar. Se ele pedir
explicitamente para aplicar, preencha os campos conhecidos no navegador, mostre
um resumo do que foi preenchido e pare antes do botao de enviar. Nunca clique em
enviar sem uma confirmacao explicita na mesma conversa.

**Navegador do Heitor, pelo MCP browse.** Antes de encadear formularios, confira
que a aba esta carregada (o `snapshot` devolve titulo e URL) e que a sessao do
site continua logada. Se cair no meio de um lote, entregue os PDFs ja gerados
mais o link direto do ATS de cada vaga, diga o que falta e pare.

**Sao as abas dele.** Nao feche aba que voce nao abriu, nao navegue numa aba de
trabalho e nao use `eval` para mexer no que nao e do formulario. Se precisar de
uma aba nova, abra e feche no fim.

**Ele pode assumir a qualquer momento.** Se a pagina mudar sozinha, o cursor
aparecer ou um campo aparecer preenchido sem voce, ele esta no controle: leia e
espere, nao disputa o teclado.

**Curriculo anexado e condicao de envio.** Se o ATS recusar o anexo e oferecer
seguir sem ele ("You can proceed with your application"), nao envie: candidatura
sem CV e meia candidatura. Diga o erro, o que funcionou nos outros ATS e pare.

Pagina pesada devolve `document.body` nulo enquanto carrega e o `js()` do harness
estoura em 5 s: espere mais e leia com `document.body ? document.body.innerText
: ''`, em vez de interpretar o estouro como pagina bloqueada.

**Curriculo anexado e condicao de envio.** Se o ATS recusar o anexo e oferecer
seguir sem ele ("You can proceed with your application"), nao envie: candidatura
sem CV e meia candidatura, e ele prefere ficar pendente a mandar assim. Diga o
erro, o que funcionou nos outros ATS e pare.

O formulario raramente e o do LinkedIn: o Apply exige login e o destino real e o
ATS da empresa. Reconheca pela URL: Greenhouse em
`job-boards.greenhouse.io/<empresa>/jobs/<id>`, Lever em
`jobs.lever.co/<empresa>/<uuid>`, Ashby em `jobs.ashbyhq.com/<empresa>` (form
curto, sem react-select, receita em `references/formulario-ats.md`), Gupy em
`<empresa>.gupy.io`. Ache o link direto por busca, confirme com um GET que
devolve 200 e mande esse endereco ao Heitor, nao o do LinkedIn. No Greenhouse,
**id de vaga vindo de resultado de busca erra com frequencia** e a URL cai em
`?error=true` na listagem da empresa: pegue o id real na API
`https://boards-api.greenhouse.io/v1/boards/<token>/jobs`, que devolve `id`,
`title`, `location.name` e `absolute_url`, e so abra o que aparecer la. E **confirme o
local no ATS**, porque o LinkedIn marca `Remote` em vaga que o ATS lista como
cidade fixa. Diga essa divergencia antes de preencher.

## Respostas padrão do formulário

Ele já ditou estes dados e não quer responder de novo. Use direto, sem
perguntar, e confira no formulário só o que for específico da vaga:

- Nome: Heitor Freitas Ferreira. E-mail: profheitorfreitas@gmail.com. Telefone:
  +55 34 99112-1020. Empresa atual: Agromercantil. Cidade: Uberlândia, Minas
  Gerais, Brasil. LinkedIn: `https://www.linkedin.com/in/heitorfreitasferreira`
- Pretensão salarial: **12000**. Salário atual: em branco. Vaga que paga em
  moeda estrangeira e pede **faixa** (banda de USD/EUR em checkbox) é decisão
  dele: pergunte qual faixa. Se escolher uma para não travar o formulário, diga
  a faixa escolhida em uma linha e ofereça trocar antes do envio, em vez de
deixar ele descobrir no Submit
- **CPF**: ele nunca ditou. Formulário brasileiro que exige CPF (o do QuintoAndar
  no job-board do Greenhouse pede, com asterisco) fica pendente e você pede em
  uma linha. Nunca invente número e nunca entregue o formulário como pronto com
  o CPF vazio.
- Inglês: **o nível mais alto da lista que o formulário renderizar**. O rótulo
  muda por vaga mesmo dentro do mesmo board (`Proficient`, `Avançado`,
  `Fluent / Native`), então leia as opções antes de casar por palavra e diga qual
  escolheu. Espanhol: **Intermediário I** (`Intermediate`, `Intermediário`)
- Origem: Linkedin. Sem parentes na empresa. Sem deficiência (quando a lista só
  traz tipos de deficiência, deixe em branco ou `I prefer not to disclose`)
- Pronome He/Him, gênero Cisgender Man / Homem Cisgênero, orientação
  Heterosexual, raça Brown / Parda

Continuam sendo decisão dele, e só dele: disponibilidade para presencial em outra
cidade, mudança de cidade e qualquer narrativa longa sobre a carreira. Pergunte
com opções fechadas e, se o `clarify` expirar, preencha o resto e deixe a
pendência em uma linha.

Os campos sao componentes React e nao aceitam `element.value = x`. A receita
completa de preenchimento (setter nativo, clique por coordenada em react-select,
armadilha do intl-tel-input, upload do PDF por base64 com DataTransfer) esta em
`references/formulario-ats.md`. Leia antes de abrir o navegador, nao descubra no
golpe.

Quando a vaga tem **Candidatura simplificada** (Easy Apply), o formulário é do
próprio LinkedIn, não de um ATS, e vale mais a pena: 12 páginas curtas, contato
já preenchido do perfil e currículo aceito por upload. Duas travas custam tempo
se você não souber: `select` nativo `required` ignora `.value` mais evento
sintético e o `Avançar` não anda sem clique real mais teclado, e a pergunta que
trava pode estar abaixo da dobra da mesma página. Receita em
`references/formulario-ats.md`, seção "Candidatura simplificada do LinkedIn".

O botão `Candidatura simplificada` pode não abrir modal nenhum mesmo com clique
real: quando isso acontecer, não insista no LinkedIn. Leia
`applicantTrackingSystemName` na URL da vaga e vá direto ao ATS (Lever,
Greenhouse), que é quem recebe a candidatura de qualquer jeito. O LinkedIn só
serve, nesse caso, para responder se já aplicou.

Quando o clique funciona, o caminho é sempre o mesmo e vale reconhecer os três
sinais: abre um `<dialog>` **Gostaria de compartilhar seu perfil?** com botão
`Continuar` (clique nele, senão nada acontece), depois o ATS abre em **aba nova**
(`Target.getTargets` mostra a página `Applicant Site` ou o domínio da empresa, e
a aba atual nem muda de URL), e o aviso `A vaga foi movida para Em andamento em
Clicou em candidatar-se` é só rastreamento de clique, **não** candidatura
enviada. Se o botão na tela continuar dizendo `Candidatar-se` em vez de
`Candidatura enviada`, não aplicou.

Nem todo ATS é react-select: formulário em HTML comum (o da Canonical é assim)
aceita preencher `select` pelo **texto da opção** mais evento `change`, e costuma
traz **narrativas obrigatórias de texto longo** sobre a carreira, do tipo "onde
você ganhou sua experiência mais notável em SRE" e a mesma pergunta para
desenvolvimento. Rascunhe a partir do base, mostre o texto inteiro e espere o ok
antes de enviar: eles leem essas respostas, não o CV. O mesmo formulário pede
resultado da graduação, desempenho no ensino médio e número de empresas desde a
formatura, que são fatos dele, não dedução sua.

Nesse tipo de form o envio tem receita própria (revelar o form escondido, rolar
até o botão, `requestSubmit()` e reconectar depois da navegação). Está em
`references/formulario-ats.md`, seção "Formulário HTML comum e o envio".

Antes de investir preenchimento, descubra **quem recebe a candidatura e se pede
conta**. O cartão do LinkedIn mostra `Respostas gerenciadas fora do LinkedIn`
quando o destino é ATS de terceiro, e o parâmetro `applicantTrackingSystemName`
da URL nomeia o ATS. Se ao clicar em `Candidatar-se` abrir uma tela de login
(BairesDev em `applicants.bairesdev.com`, Gupy em `<empresa>.gupy.io`), pare: a
regra é não criar conta, então entregue ao Heitor o link direto e o CV pronto em
vez de insistir no clique.

Quando ele avisar que logou, o caminho reabre, mas saiba o que espera: a
BairesDev não tem formulário por vaga, tem **perfil em 7 etapas** em
`applicants.bairesdev.com/ahri`, a etapa 2 é o teste de competências e a **etapa
5 é gravação de áudio ou vídeo em inglês**, que é dele. Faça as etapas de perfil,
nunca o teste, e **pergunte sobre a gravação antes de começar**: perfil parado na
etapa 5 é candidatura que não anda. O perfil vale para todas as vagas da empresa,
então vale completar uma vez, mas **revise o que o perfil já tem**: os campos de
último emprego vêm preenchidos de candidatura antiga e costumam estar
desatualizados (empresa anterior, data de saída em vez de "trabalho atual").
Corrija empresa, cargo e data de início para o emprego atual antes de avançar, e
diga ao Heitor em uma linha o que mudou, senão ele descobre no recrutador. Receita de interação com o Angular Material em
`references/formulario-ats.md`, seção "BairesDev".

**Sem sessao salva, o Apply do Gupy cai em `/candidates/signin`.** A regra e nao
criar conta: estacione a vaga com o motivo, entregue o link e peca para ele
entrar no Chrome. Vaga que encerra no dia sai primeiro no relatorio, mesmo
estacionada.

Gupy (`<empresa>.gupy.io`) depois do login vira quatro passos e um Submit que não
fecha por automação. Você preenche tudo e entrega o clique final; a receita e as
armadilhas (banner de cookie por cima, radios `question-<id>`, etapa de
`Salvar e continuar` que não anda) estão em `references/formulario-ats.md`, seção
"Gupy".

Perguntas de diversidade (deficiencia, pronome, genero, orientacao, raca) sao
opcionais e sensiveis: use o bloco de respostas padrão acima e pergunte só o que
não estiver nele. Quando a lista de raça não oferece `pardo`, as opções honestas
são `Brown`, `Parda`, `Multiple Ethnic Groups` ou `Prefer not to say`, conforme o
que o formulário trouxer.
Regra que fecha o preenchimento: a prova de envio e o formulario sumir ou
aparecer agradecimento, nao o clique ter sido despachado. Barrado pelo ATS, diga
o que ficou pronto e entregue o clique final a ele.

Quando o bloqueio for **captcha** (hCaptcha no Lever, reCAPTCHA no Greenhouse),
não é falha sua nem do campo: o widget não sobe em sessão automatizada e só um
humano resolve. Entregue o formulário já preenchido, diga que falta apenas
aquilo, e não fique repetindo o clique. Antes de concluir isso, cheque se o
`elementFromPoint` do botão devolve `IFRAME`: banner de cookie (`cc-window`) e
overlay de captcha produzem o mesmo sintoma de "o Submit não faz nada".

**Submit que volta com `There was an error verifying your application` é captcha
não verificado, não validação de campo.** No Lever isso acontece também com
clique humano no botão, e a página recarrega mantendo os campos de texto mas
**zerando o anexo** (`input[name=resume].files.length` vira 0). Insistir na mesma
sessão — reanexar e reenviar — repete o erro: registre a vaga como `estacionada`
com essa mensagem no `aplicacoes.md`, pule as outras requisições do mesmo board
e diga ao Heitor para tentar depois, por outra sessão ou pelo WhatsApp do
recrutador. Reanexar o PDF e recentralizar o botão só vale a pena se ele ainda
não tiver tentado enviar.

Greenhouse que pede código: depois do Submit ele envia oito dígitos para o
e-mail do candidato e mostra oito campos `#security-input-0..7`. Leia com
`hermes-mail list --account profheitor` e preencha clicando em cada campo e
usando `Input.insertText` com um caracter por vez. `keyDown` com `text` duplica
o dígito e o código é recusado.

Lever: a localização é autocomplete próprio. `Input.insertText` não dispara as
sugestões, e `keyDown` com `text` mais `char` digita tudo em dobro. Use
`keyDown` sem `text`, `char` com o caracter e `keyUp`, espere as divs
`.dropdown-location` aparecerem e clique em `#location-0`. Só esse clique
preenche o `#selectedLocation`, e sem ele o Submit não envia mesmo com o campo
de texto preenchido.

Se o trio de teclas não inserir nada (o campo continua vazio e não aparece
sugestão), troque para o setter nativo com evento `input`, espere dois segundos e
**leia de volta**: o próprio Lever reescreve o valor para a forma canônica
(`Uberlândia, BRA`) e é esse texto que passa na validação. Valor que some depois
do primeiro `input` volta com uma segunda passada, sem `change` nem `blur` — e
antes de dizer que está pronto, rode a auditoria de `required` vazios: `location`
é o campo que mais volta vazio.

No Lever da CI&T o nível de espanhol é obrigatório mesmo em
vaga que não pede espanhol, então pergunte o nível antes de chegar no fim do
formulário.

Pergunta sobre disponibilidade para escritório fixo em outra cidade, mudança de
cidade ou pretensão salarial é decisão dele, sempre: pergunte com opções
fechadas e, se o `clarify` expirar, preencha o resto e deixe a pendência em uma
linha, em vez de escolher.

Nao crie conta, nao aceite termo, nao responda teste tecnico e nao invente
resposta de recrutador sem o Heitor confirmar.

## Candidatura por e-mail

Contato direto de recrutador (sem formulário) segue as mesmas travas do
formulário, mais duas:

- Envie do endereço que está no currículo. Se a única conta autorizada no host
  for outra, diga isso antes de mandar, em vez de mandar do endereço errado: um
  CV que aponta para um e-mail e chega de outro parece candidatura de terceiro.
- Mostre o texto completo e espere aprovação explícita. Nada de enviar "só para
garantir".
- O PDF sai no notebook (`bin/cvpdf vagas/<slug>/<arquivo>.md`). Na racknerd não
  existe cvpdf, pandoc nem Chromium, então não prometa anexo que você não
  consegue produzir daqui.
- Releia `descricoes/<slug>.md` antes de anexar: uma derivada escrita antes do
  base ganhar uma tecnologia esconde justamente o requisito da vaga.
- `hermes-mail search` volta `[]` logo depois de um envio bem-sucedido, porque a
  indexação do IMAP atrasa. A sintaxe é `hermes-mail search --account <a>
  --max <n> "<termo>"`: não existe `--query` nem `--limit`, e o `list` não aceita
  escolher caixa, então não há como listar a pasta Enviados por ali. A prova de envio é a saída do `send` com o endereço e
o nome do anexo, não a busca. Procurar na caixa e concluir que falhou leva a
  mandar duas vezes a mesma candidatura.

## LinkedIn

Quando o Heitor pedir um post ligado a uma vaga, use a skill `linkedin-posts` e
o tema tecnico da vaga, nao a empresa. Um post sobre Kubernetes, observabilidade
ou PostgreSQL pode nascer de uma vaga de platform engineer sem dizer que ele se
candidatou. Nunca cite empresa, recrutador, link da vaga ou status da
candidatura.

## Limites

- Nao publique no LinkedIn. O job semanal so gera rascunho.
- Nao comente, responda nem marque recrutador em publicacao. Contato e por DM ou
  e-mail, e quando o DM estiver bloqueado por InMail, pergunte em vez de achar
  outro canal publico.
- Nao envie e-mail de candidatura sem confirmacao explicita.
- Nao submeta candidatura sem confirmacao.
- Nao leia, imprima ou copie tokens, senhas e arquivos de credencial.
- Nao invente experiencia para fechar gap.
- Se o notebook estiver off, use o ultimo pacote e diga que esta desatualizado.
