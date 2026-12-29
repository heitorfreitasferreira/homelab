---
name: ponto-jornada
description: Espelho de ponto do Wiipo. Horas, jornada, saldo e pedido de ajuste.
---

# Ponto e jornada

Leitura do espelho de ponto do Wiipo (Senior), calculo de horas por dia e por
mes, comparacao com a jornada e preparo do pedido de ajuste.

## Entrada

- O Wiipo nao exporta PDF nem CSV, so a tela de "Marcacoes do periodo". O Heitor
  manda prints rolados, e as bordas cortam um ou dois dias: conte o legivel e
  diga o que ficou de fora.
- Leia as imagens pela visao do modelo. `tesseract` nao esta na maquina.
- Formato do dia: `DD/MM/AAAA • dia da semana`, horarios separados por `|`.
  Quatro marcacoes e o normal.

## Calculo

1. Monte `data -> [horarios]` na ordem lida.
2. So dia com numero par de marcacoes entra no total: horas = soma de
   `(saida_i - entrada_i)` aos pares. Dia impar fica fora e vai para pendencias.
   Somar dia impar inventa intervalo.
3. A jornada de referencia muda com o tempo: use a vigente em cada mes, nao uma
   so para o historico. Se nao souber a data da troca, diga a premissa.
4. Tire entrada e saida medias separadamente: mostra mudanca de rotina que a
   media diaria esconde.
5. Feriado sem marcacao nao e pendencia. Dia sem marcacao nao e falta ate
   perguntar.

## Reporte

Por mes: dias completos, horas, media diaria, saldo contra a jornada, tendencia
entre meses, pendencias com data e horario, e lista curta dos dias abaixo da
jornada.

## Pedido de ajuste

- Canal e o PSI, sistema interno da empresa. O dominio resolve IP privado e da
  timeout de fora da rede. Teste antes de prometer abertura. Cliente em
  `~/.geoffrey/scripts/psi.py`.
- Nunca abrir chamado sem confirmacao explicita de data e horario. O caso
  normal e "faltou uma batida" com 3 marcacoes: proponha a quarta pelo padrao do
  dia e diga qual foi a inferencia.

## Arquivo

- Guarde um arquivo por periodo em `~/.geoffrey/ponto-AAAA-MM-a-AAAA-MM.md` com
  numeros, pendencias e metodologia. Nota no Anytype (space `mrtfui`) depois do
  fechamento.
- Print nao e documento oficial, o espelho do app prevalece. Nao misture banco
  de horas com saldo do periodo sem regra escrita.
