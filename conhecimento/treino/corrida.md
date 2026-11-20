---
id: treino.corrida
versao: 0.1.0
titulo: Corrida e caminhada até 21 km (zonas, primeira semana, progressão e planos)
area: treino
assina: CREF
vale_para:
  objetivos: todos
  niveis: todos
  faixa_etaria: 18+
  condicoes: nenhuma
modo_profissional: nao
estado: rascunho
aprovado_por:
aprovado_em:
decisoes: DEC-051, DEC-053, DEC-059, DEC-061, DEC-068
fontes:
  - docs/pesquisa/treino-profissional.md (seção 7)
  - docs/pesquisa/ciencia.md (seção 8; limite 9)
  - docs/fluxo/motor.md (peça 5) e docs/fluxo/cenarios.md (Ana, Felipe, Camila)
  - Frandsen JSB e col., BJSM 2025 (https://pmc.ncbi.nlm.nih.gov/articles/PMC12421110)
  - NHS Couch to 5K (https://www.nhs.uk/better-health/get-active/get-running-with-couch-to-5k/couch-to-5k-running-plan)
  - Foster C e col. 2018 e Persinger 2004 (teste da fala) (https://www.unm.edu/~lkravitz/Article%20folder/talktest.html)
  - Oliveira PS e col., Sports Med 2024 (polarizado) (https://pmc.ncbi.nlm.nih.gov/articles/PMC11329428)
  - Tanaka H e col. 2001 (FC máxima), via tabela de revisão (https://pmc.ncbi.nlm.nih.gov/articles/PMC9830234/table/table3-15598276211052277)
parametros:
  corrida_aumento_max_pct: 10               # limite fixo 9: nenhum treino 10% mais longo que o maior dos últimos 30 dias
  primeira_semana_base: inicio_da_faixa     # o começo da faixa de maior_treino_recente (DEC-068)
  corrida_leve_pct_tempo_min: 80            # ~80% do tempo leve [proposta; treino-profissional.md, seção 7]
  corrida_volume_semana_aumento_max_pct_2_semanas: 30   # ciencia.md, seção 8 [opinião; Nielsen 2014 confirmado, não significativo]
  tiros_semanas_base_min: 4                 # tiros só depois de 4 a 6 semanas de base [proposta]
  sessoes_fortes_semana_max: 2              # [proposta]
  semana_leve_corrida_a_cada_semanas: 4     # uma semana mais leve a cada 3 a 4 [proposta]
  semana_leve_corrida_reducao_pct: 25       # [proposta]
  polimento_semanas_max: 2                  # 1 a 2 semanas antes da prova [proposta]
  distancia_max_km_sem_modo_profissional: 21.1   # DEC-059
  longao_max_meia_maratona_km: 18           # longão até ~16-18 km no plano de 21 km [proposta]
  fc_maxima_formula: tanaka                 # 208 − 0,7 × idade; opcional, com aviso (DEC-059) [secundário]
exercicios:
---

# Corrida e caminhada até 21 km

**Rascunho para revisão do CREF.** Não vale para o motor até `estado: aprovado` (DEC-051).

## Para quem vale

Adultos (18 ou mais) que marcam corrida ou caminhada, do zero até a meia maratona (21,1 km). Maratona e ultra estão
em `treino.corrida-maratona` (Modo profissional). De 14 a 17: `treino.adolescentes`. Com musculação na mesma semana:
`treino.concorrente`.

## As regras

### 1. As zonas: pela fala e pelo esforço (DEC-059)

O teste da fala funciona sem laboratório: falar confortável indica estar abaixo do primeiro limiar; não conseguir falar
indica estar acima (Foster 2018; Persinger 2004) [confirmado no resumo]. A Dani fala primeiro em **fala e esforço**.

| Zona | Como sente (esforço de 1 a 10) | Teste da fala | % da FC de reserva (opcional) |
| --- | --- | --- | --- |
| Leve | 2 a 4 | Conversa fácil, frases inteiras | abaixo de ~60% |
| Moderada | 5 a 6 | Frases curtas | ~60 a 80% |
| Forte | 7 a 9 | Poucas palavras | acima de ~80% |

A tabela junta as fontes e é **proposta** (`treino-profissional.md`, seção 7). Faixas de referência: moderado = 40–59%
e vigoroso = 60–89% da FC de reserva [secundário: revisão e CDC].

**Frequência cardíaca, só se a pessoa pedir** (`zonas_corrida`; DEC-059): FC máxima estimada por **208 − 0,7 × idade**
(Tanaka 2001) [secundário]; FC de reserva = FC máxima − FC de repouso (Karvonen). Sempre com o aviso: "a fórmula erra
bastante de pessoa para pessoa; a fala e o esforço continuam valendo mais". A FC medida entra quando houver integração.

### 2. A distribuição da semana

- **~80% do tempo em leve.** Piramidal (a maior parte leve, menos moderado, menos ainda forte) é o padrão; polarizado
  (muito leve e um pouco de forte) é opção. O polarizado só se destacou no VO2 pico e em menos de 12 semanas
  (Oliveira 2024, quase todos atletas) [confirmado no resumo].
- **Tiros** (intervalados) só depois de **4 a 6 semanas** de base leve; no máximo **1 a 2 sessões fortes** por semana;
  **nunca no dia seguinte ao longão**.
- Um **longão** por semana (a sessão mais longa).

### 3. A regra dos 30 dias (limite 9)

**Nenhum treino pode ser mais de 10% mais longo que o maior treino dos últimos 30 dias.** Vem de Frandsen 2025 (5.205
corredores): um treino 10–30% mais longo que o maior dos 30 dias associou-se a mais lesão (HR 1,64); a variação
semanal não se associou [secundário] (`ciencia.md`, seção 8).

- A conta é por **sessão** (distância; ou tempo, quando a pessoa registra só o tempo).
- Junto, o volume da semana não sobe mais de 30% em 2 semanas (`ciencia.md`, opinião; Nielsen 2014: aumento acima
  de 30% teve mais lesão, sem significância) [proposta].
- A conferência de segurança corta qualquer sessão acima do limite, venha do protocolo, da IA ou de um pedido.

### 4. A primeira semana: o começo da faixa (DEC-061, DEC-068)

Antes de haver registros, o maior treino dos últimos 30 dias é o **começo da faixa** que a pessoa marcou em
`maior_treino_recente`. O longão da primeira semana é esse começo **+ 10%**. Depois, valem os registros.

| `maior_treino_recente` | Base da primeira semana | Longão da primeira semana | Plano |
| --- | --- | --- | --- |
| Nenhum | — | — | Do zero aos 5 km, semana 1 |
| Até 3 km ou 15 min | — | — | Do zero aos 5 km, semana 1 [proposta] |
| 3 a 5 km | 3 km | até 3,3 km | Até 5 km, e depois 5 → 10 km |
| 5 a 10 km | 5 km | até 5,5 km | 5 → 10 km |
| 10 a 21 km | 10 km | até 11 km | 10 → 21 km, ou manter os 10 km |
| Mais de 21 km | 21 km | até 21,1 km (o teto fora do Modo profissional) | Manter, ou 21 km |

Na primeira semana, **tudo leve**, pela fala.

### 5. Os planos (todos dentro da regra dos 30 dias)

**Do zero aos 5 km** (o modelo do NHS Couch to 5K): **9 semanas, 3 vezes por semana**, caminhada e corrida alternadas,
até **30 minutos de corrida seguida**; um dia de descanso entre as corridas; repetir uma semana quando precisar
[confirmado na página do NHS]. Tudo leve. O Boora não pula semanas. Não há ensaio controlado do plano. O detalhe de
cada semana segue a página do NHS e precisa ser conferido nela antes de entrar no motor **[não confirmado nesta
sessão]**.

**5 → 10 km** [proposta]: 8 a 10 semanas, 3 a 4 dias; um longão por semana; um treino um pouco mais forte a partir da
3ª ou 4ª semana (ex.: 5 × 3 min em moderado a forte); o resto leve.

**10 → 21 km** [proposta]: 12 a 16 semanas, 4 dias; o longão chega a **~16 a 18 km**; uma semana mais leve a cada 3 a
4; polimento de 1 a 2 semanas antes da prova.

**A semana mais leve da corrida** [proposta]: a cada 3 a 4 semanas, ~25% menos volume, sem tiros, o longão igual ao da
semana anterior ou menor. Coincide com a semana leve da musculação quando houver as duas (`treino.progressao-deload`).

### 6. "Dá tempo?" para uma prova (`evento_alvo`)

A conferência fixa conta os passos do longão de 10% em 10% a partir do maior dos últimos 30 dias até o longão alvo
(5 km: o próprio 5 km; 10 km: ~10 km; 21 km: ~16–18 km), soma as semanas leves (uma a cada 3 a 4) e o polimento.

- Exemplo (Camila): de 10 km a 17,7 km são 6 passos (11 → 12,1 → 13,3 → 14,6 → 16,1 → 17,7); com as semanas leves e o
  polimento, cabe em 14 semanas.
- **Se não dá:** a Dani diz que não dá com segurança e propõe outra meta (uma prova menor, a mesma prova numa data mais
  longe, ou completar caminhando trechos). Nunca fura a regra.
- Prova acima de 21,1 km: fora deste protocolo (Modo profissional, `treino.corrida-maratona`).

### 7. Caminhada

Caminhada conta como sessão leve. Para quem só caminha, a progressão é por tempo, em degraus de 5 a 10 minutos por
semana, até a meta de saúde de 150–300 min por semana de atividade moderada (OMS 2020) [OMS confirmado; os degraus
são proposta]. A regra dos 30 dias vale quando a caminhada vira corrida.

## Os limites fixos por cima

- **Limite 9:** nenhum treino mais de 10% mais longo que o maior dos últimos 30 dias (`corrida_aumento_max_pct: 10`).
- **Limite 14:** de 14 a 17, o longão sobe no máximo 5% (fora deste protocolo, em `treino.adolescentes`).
- Acima de 21,1 km, só no Modo profissional com plano assinado (DEC-059).
- Água: nada acima de ~1 L por hora (limite 7); sal só em treino de mais de 2 h ou calor, só 18 ou mais e sem as
  condições do limite 8 (protocolo de hidratação do CRN).
- Dor na canela, no tornozelo ou no joelho: `treino.contraindicacoes` (pausa a corrida).

## De 14 a 17 anos

Não usa este protocolo: `treino.adolescentes` (longão no máximo +5%, primeira semana no começo da faixa + 5%).

## Quando indica um profissional

- Dor no peito, desmaio, falta de ar fora do normal, palpitação: parar; mensagem fixa; SAMU 192.
- Dor num ponto do osso, dor em repouso ou à noite (sinal de fratura por estresse): médico [secundário].
- Prova acima de 21 km sem o Modo profissional: a Dani explica que precisa de um plano com profissional.

## O que muda no Modo profissional

Este protocolo é o mesmo. Com a chave ligada e `treino.corrida-maratona` aprovado, abrem a maratona e a ultra.

## Fontes

- Frandsen JSB e col. 2025: https://pmc.ncbi.nlm.nih.gov/articles/PMC12421110
- Buist I e col. 2008 (regra dos 10% semanal, sem diferença): https://search.pedro.org.au/search-results/record-detail/20220
- Nielsen RO e col. 2014: https://vbn.aau.dk/da/publications/excessive-progression-in-weekly-running-distance-and-risk-of-runn
- NHS Couch to 5K: https://www.nhs.uk/better-health/get-active/get-running-with-couch-to-5k/couch-to-5k-running-plan
- Teste da fala: https://www.unm.edu/~lkravitz/Article%20folder/talktest.html ; validade (Sports Med 2022):
  https://link.springer.com/article/10.1007/s40279-022-01690-3
- Oliveira PS e col. 2024: https://pmc.ncbi.nlm.nih.gov/articles/PMC11329428 ; Rosenblat MA e col. 2019:
  https://pubmed.ncbi.nlm.nih.gov/29863593/
- Zonas de FC: https://pmc.ncbi.nlm.nih.gov/articles/PMC9830234/table/table3-15598276211052277 ; CDC:
  https://www.cdc.gov/physicalactivity/basics/measuring/heartrate.htm
- OMS 2020: https://www.ncbi.nlm.nih.gov/pmc/articles/PMC7719906/
- `docs/pesquisa/treino-profissional.md`, seção 7; `docs/pesquisa/ciencia.md`, seção 8.

## Para o revisor

1. Os planos de 5 → 10 km e de 10 → 21 km são **proposta**; não há estudo dos planos (`treino-profissional.md`,
   conferência: "planos de 10 e 21 km" seguem sem conferir).
2. O detalhe semana a semana do NHS Couch to 5K não foi reconferido **[não confirmado]**. O plano tem saltos no trecho
   de corrida seguida; o Boora aplica o limite 9 à **sessão inteira** (caminhada e corrida). Decidir se o trecho
   seguido também precisa respeitar os 10%.
3. "Até 3 km ou 15 min" começa no plano do zero: **proposta** (a faixa não tem começo maior que zero).
4. Frandsen 2025 é [secundário] nesta base; o limite 9 é regra fixa do Boora de qualquer jeito.
5. A semana leve da corrida (~25% menos, a cada 3 a 4) e o polimento de 1 a 2 semanas: **proposta**.
6. O teto de 30% do volume em 2 semanas é **opinião** (Nielsen 2014 não foi significativo).
7. A DEC-068 (começo da faixa na primeira semana) é citada como foi pedida; conferir o texto final dela em
   `docs/decisoes.md`.
