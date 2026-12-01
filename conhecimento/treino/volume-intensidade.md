---
id: treino.volume-intensidade
versao: 0.1.0
titulo: Volume e intensidade da musculação por nível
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
decisoes: DEC-051, DEC-053, DEC-057, DEC-058, DEC-059
fontes:
  - docs/pesquisa/treino-profissional.md (seção 3 e a conferência de 19/11/2026)
  - docs/pesquisa/ciencia.md (seção 8; limite 10)
  - Phillips SM e col., ACSM 2026, Med Sci Sports Exerc (https://pmc.ncbi.nlm.nih.gov/articles/PMC12965823)
  - ACSM 2009, Progression models in resistance training (https://pubmed.ncbi.nlm.nih.gov/19204579/)
  - Pelland JC e col., Sports Med 2026;56(2):481-505 (https://pubmed.ncbi.nlm.nih.gov/41343037/)
  - Robinson ZP e col., Sports Med 2024;54(9):2209-31 (https://pubmed.ncbi.nlm.nih.gov/38970765/)
  - Schoenfeld BJ e col., Sports Med 2016 (frequência) (https://pubmed.ncbi.nlm.nih.gov/27102172/)
  - Schoenfeld BJ e col., 2016 (descanso 1 × 3 min) (https://pubmed.ncbi.nlm.nih.gov/26605807/)
parametros:
  series_max_musculo_semana: 20             # limite fixo 10; nunca passa (ciencia.md)
  series_min_por_exercicio: 2               # ACSM 2026, texto completo [confirmado]
  frequencia_min_musculo_semana: 2          # ACSM 2026, Conclusões [confirmado]
  series_musculo_semana_saude_min: 4        # [proposta; tabela de treino-profissional.md]
  series_musculo_semana_saude_max: 8
  series_musculo_semana_iniciante_min: 6    # [proposta]
  series_musculo_semana_iniciante_max: 10
  series_musculo_semana_intermediario_min: 10   # ACSM 2026: ≥ 10 para hipertrofia [confirmado]
  series_musculo_semana_intermediario_max: 15   # [proposta]
  series_musculo_semana_avancado_min: 12    # [proposta]
  series_musculo_semana_avancado_max: 20    # retorno decrescente acima de ~18-20 (ACSM 2026) [confirmado]
  repeticoes_iniciante_min: 8               # ACSM 2009: 8-12 RM no iniciante [confirmado no resumo]
  repeticoes_iniciante_max: 12
  repeticoes_hipertrofia_min: 6             # [proposta]
  repeticoes_hipertrofia_max: 15
  repeticoes_forca_min: 3                   # [proposta; só intermediário e avançado]
  repeticoes_forca_max: 6
  rir_adultos_min: 1                        # [proposta; treino-profissional.md, seção 3]
  rir_adultos_max: 3
  rir_iniciante_primeiras_semanas_min: 2    # [proposta]
  rir_saude_min: 3                          # [proposta]
  descanso_basicos_min_s: 90                # [proposta; Singer 2024 secundário; Schoenfeld 2016]
  descanso_basicos_max_s: 180
  descanso_acessorios_min_s: 60
  descanso_acessorios_max_s: 90
  serie_ate_falha: nao                      # a Dani não pede falha (ACSM 2026: não muda o resultado médio)
exercicios:
---

# Volume e intensidade da musculação por nível

**Rascunho para revisão do CREF.** Não vale para o motor até `estado: aprovado` (DEC-051).

## Para quem vale

Adultos (18 ou mais) que marcam musculação, em qualquer `local_treino`. De 14 a 17, valem as faixas de
`treino.adolescentes`, que são menores e mais protetoras.

## As regras

### Termos

- **Série por músculo por semana:** cada série difícil que trabalha aquele músculo, somada na semana. Exercício que
  trabalha o músculo de forma indireta (o tríceps no supino) conta **meia série** (método "fracionado" de Pelland 2026,
  o de melhor ajuste) [confirmado no resumo].
- **Quanto ainda dava (RIR):** quantas repetições ainda daria para fazer ao parar a série. É o que a pessoa lê no app.

### O que as fontes dizem

- **ACSM 2026** (137 revisões): hipertrofia melhor com **≥ 10 séries por músculo por semana**; força com cargas
  pesadas (**≥ 80% de 1RM**), **2 a 3 séries por sessão**, **≥ 2 sessões por semana**; cada grande grupo **pelo
  menos 2 vezes por semana**; **pelo menos 2 séries por exercício**; retorno decrescente acima de **~18–20 séries por
  semana** (hipertrofia) [confirmado no texto completo, Tabela 6 e Conclusões].
- **ACSM 2026:** ir até a falha, máquina ou peso livre, tempo sob tensão e periodização **não** mudaram o resultado de
  forma consistente no adulto saudável comum [confirmado no resumo].
- **ACSM 2026 não tem faixa própria de repetições**: cita as diretrizes anteriores (8 a 20 repetições, 40–70% de 1RM,
  1 a 4 séries, 2 a 3 min de descanso) [confirmado no texto completo].
- **ACSM 2009:** 8–12 RM no iniciante; 1–12 RM no intermediário e avançado, com ênfase em 6–12 RM para hipertrofia e
  1–6 RM para força; frequência de 2–3 dias (iniciante), 3–4 (intermediário) e 4–5 (avançado) [confirmado no resumo].
  O equivalente "60–70% de 1RM" do iniciante **[não confirmado]** (só no texto completo).
- **Proximidade da falha** (Robinson 2024): a hipertrofia melhora quanto mais perto da falha; a força fica parecida
  numa faixa larga. Análise exploratória [confirmado no resumo].

### A tabela do Toada (proposta para o CREF assinar)

Por objetivo:

| Objetivo | Séries por músculo por semana | Repetições | Quanto ainda dava | Descanso | Vezes por músculo |
| --- | --- | --- | --- | --- | --- |
| Saúde (começando) | 4–8 | 8–15 | 3–4 | 1–2 min | 2 |
| Ganhar massa (hipertrofia) | 10–20 | 6–15 | 1–3 | 1,5–3 min | 2 |
| Força (só intermediário e avançado) | 6–12 nos básicos pesados | 3–6 | 1–3 | 2–3 min ou mais | 2–3 |
| Resistência muscular | 6–12 | 15–25 | 2–3 | 30–90 s | 2–3 |

Por nível (o nível vem de `treino.avaliacao-inicial`):

| Nível | Dias de musculação | Séries por músculo por semana (início) | Repetições | Quanto ainda dava |
| --- | --- | --- | --- | --- |
| Iniciante | 2–3 | 6–10 (saúde: 4–8) | 8–12 | 2–3 nas 4 primeiras semanas; depois 1–3 |
| Intermediário | 3–4 | 10–15 | 6–12 (força: 3–6 num básico) | 1–3 |
| Avançado | 4–5 | 12–20 | 6–15 (força: 3–6) | 1–3 |

Como o motor escolhe:

1. Começa **no início da faixa** do nível (ex.: intermediário com 10 séries por músculo).
2. Sobe **no máximo 2 séries por músculo por semana**, de um ciclo para o outro, e só se a recuperação for boa (sem
   sinais de deload, `treino.progressao-deload`) [proposta].
3. **Nunca passa de 20 séries por músculo por semana** (limite 10), mesmo para avançado.
4. Cada exercício tem **2 a 4 séries**; cada grande grupo aparece **pelo menos 2 vezes por semana**. Com 1 dia só, a
   frequência fica 1 vez (melhor que nada, ACSM 2026) e isso é dito à pessoa.
5. Ordem na sessão: aquecimento específico (1 a 2 séries leves do primeiro exercício) → básicos de várias articulações
   (`varias_articulacoes: true` no catálogo) → acessórios → tronco (`core`) [ACSM 2009, confirmado no resumo].
6. A faixa de força (3–6) só entra para quem já treina e escolheu ficar mais forte, em **um** básico por sessão, e
   nunca nas 4 primeiras semanas no Toada [proposta].

### Tempo por treino

Proposta para caber no `tempo_por_treino`, contando aquecimento e descanso:

| Tempo | Exercícios | Séries por sessão (total) |
| --- | --- | --- |
| 20–30 min | 3–4 | 8–10 |
| 45 min | 5–6 | 12–16 |
| 60 min | 6–7 | 16–20 |
| 75–90 min | 7–8 | 18–24 |

Se o tempo não cabe o volume mínimo da faixa, o motor diminui os exercícios isoladores primeiro, e depois junta pares
de exercícios que não disputam o mesmo músculo (ex.: remada e agachamento), com o descanso entre eles.

### Em casa, com pouca carga

Elástico e peso do corpo dão ganho de força parecido com o de pesos (Lopes 2019; ACSM 2026) [confirmado no resumo].
Sem carga suficiente, o esforço vem de mais repetições (**até 20–30**) e de chegar ao quanto ainda dava alvo
(`treino-profissional.md`, seção 6, opinião). A série conta como série difícil só se terminar com quanto ainda dava 3
ou menos.

## Os limites fixos por cima

- **Limite 10:** até ~20 séries por músculo por semana (`series_max_musculo_semana: 20`). Nenhum nível, objetivo ou
  pedido passa disso. O ACSM 2026 não tem teto oficial; o retorno decrescente acima de ~18–20 sustenta o número.
- O treino até a falha não é pedido para ninguém. De 14 a 17, é proibido (DEC-012).
- Com `alerta_seguranca` ou triagem sem liberação (modo cuidado), não há faixa de carga nem intensidade.

## De 14 a 17 anos

Não usa este protocolo. Usa `treino.adolescentes` (1 a 3 séries de 8 a 15, quanto ainda dava 3 ou mais, 2 a 3 dias
não seguidos).

## Quando indica um profissional

- Quando a pessoa não progride em 6 semanas seguidas, ou progride rápido demais (vários degraus por semana), a Dani
  sugere uma avaliação com um profissional de educação física. O Toada não ajusta casos fora do padrão.
- Dor durante a série: `treino.contraindicacoes`.

## O que muda no Modo profissional

Nada. As faixas são as mesmas com a chave ligada (DEC-052).

## Fontes

- ACSM 2026 (Phillips e col.), texto completo lido em 19/11/2026: https://pmc.ncbi.nlm.nih.gov/articles/PMC12965823
- ACSM 2009: https://pubmed.ncbi.nlm.nih.gov/19204579/
- Pelland JC e col. 2026: https://pubmed.ncbi.nlm.nih.gov/41343037/
- Robinson ZP e col. 2024: https://pubmed.ncbi.nlm.nih.gov/38970765/
- Schoenfeld BJ e col. 2016 (frequência): https://pubmed.ncbi.nlm.nih.gov/27102172/
- Schoenfeld BJ e col. 2016 (descanso): https://pubmed.ncbi.nlm.nih.gov/26605807/
- Singer A e col. 2024 (descanso, [secundário]): https://www.frontiersin.org/articles/10.3389/fspor.2024.1429789/full
- Lopes JSS e col. 2019 (elástico × pesos): https://pmc.ncbi.nlm.nih.gov/articles/PMC6383082
- `docs/pesquisa/treino-profissional.md`, seção 3; `docs/pesquisa/ciencia.md`, seção 8 e limite 10.

## Para o revisor

1. As faixas por nível e por objetivo são **proposta** montada com as fontes; só "≥ 10 séries", "≥ 2 vezes por semana",
   "≥ 2 séries por exercício" e "8–12 RM no iniciante" são números confirmados.
2. O teto de 20 séries é limite fixo do Toada (limite 10), não número oficial. Não pode subir neste protocolo.
3. Quanto ainda dava 1–3 para adultos e 2–3 nas 4 primeiras semanas do iniciante: **proposta**.
4. A subida de no máximo 2 séries por músculo por semana entre ciclos: **proposta** sem fonte.
5. A tabela de tempo por treino: **proposta**.
6. "60–70% de 1RM" do iniciante (ACSM 2009) e o "~3 séries" de Pelland seguem **[não confirmado]** (texto completo
   pago). O Toada não usa % de 1RM para prescrever: usa repetições e quanto ainda dava.
7. Contar exercício indireto como meia série (Pelland): confirmar se o CREF quer esse método na conta do teto.
