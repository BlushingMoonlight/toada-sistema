---
id: nutricao.periodizacao
versao: 0.1.0
titulo: Dia de treino, de descanso e de prova
area: nutricao
assina: CRN
vale_para:
  objetivos: todos
  niveis: todos
  faixa_etaria: 18+
  condicoes: nenhuma
modo_profissional: nao
estado: rascunho
aprovado_por:
aprovado_em:
decisoes: DEC-029, DEC-051, DEC-052, DEC-055, DEC-059
fontes:
  - docs/pesquisa/nutricao-profissional.md (seções 4 e 6)
  - docs/pesquisa/ciencia.md (seções 3 e 4)
  - docs/fluxo/motor.md (peças 3 e 8)
  - docs/fluxo/cenarios.md (cenários 3 e 12)
  - Thomas DT, Erdman KA, Burke LM. AND/DC/ACSM 2016. https://www.dietitians.ca/DietitiansOfCanada/media/Documents/Resources/noap-position-paper.pdf
  - Kerksick CM e col. ISSN, nutrient timing, 2017. https://jissn.biomedcentral.com/articles/10.1186/s12970-017-0189-4
  - Impey SG e col. Fuel for the work required, 2018. https://researchonline.ljmu.ac.uk/id/eprint/8142/
  - Jeukendrup A. Multiple transportable carbohydrates, 2014. https://pmc.ncbi.nlm.nih.gov/articles/PMC4008807
parametros:
  retorno_gasto_treino_pct: 50
  treino_longo_min: 60
  carboidrato_g_kg_leve_min: 3
  carboidrato_g_kg_leve_max: 5
  carboidrato_g_kg_1h_moderado_min: 5
  carboidrato_g_kg_1h_moderado_max: 7
  carboidrato_g_kg_1a3h_min: 6
  carboidrato_g_kg_1a3h_max: 10
  carboidrato_g_kg_4a5h_min: 8
  carboidrato_g_kg_4a5h_max: 12
  carboidrato_extra_vespera_longo_pct: 0
  gordura_min_pct_calorias: 20
  proteina_max_g_kg: 2.4
exercicios:
---

# Dia de treino, de descanso e de prova

**Rascunho para revisão do CRN.** Não vale para o motor até `estado: aprovado` (DEC-051).

## Para quem vale

- **18 anos ou mais**, sobretudo quem corre ou pedala (objetivo `corrida_bike`) e quem faz treino longo.
- De 14 a 17 a meta não muda pelo dia de treino: o treino entra pelo nível de atividade da equação do NASEM
  (`nutricao.adolescentes`). Por isso este protocolo é só 18+.

## As regras

### 1. O princípio: comer para o treino que vai fazer

O carboidrato muda de dia para dia e de refeição para refeição conforme o treino, e não por restrição contínua (Impey
2018 [secundário]; AND/DC/ACSM 2016). Para o público principal do Boora (musculação e um pouco de corrida), a
periodização é simples: **mais carboidrato no dia de treino longo, um pouco menos no descanso, proteína igual todo
dia** (`nutricao-profissional.md`, seção 6 [opinião]).

### 2. Dia de treino e dia de descanso

- A meta do dia sobe com **50%** das calorias estimadas do treino (DEC-029; `nutricao.necessidades`, regra 3).
- **Essa parte a mais vai para o carboidrato.** Proteína e gordura ficam iguais às do dia de descanso.
- O carboidrato a mais vai para a refeição antes e para a depois do treino (`nutricao.distribuicao-refeicoes`).
- A Dani explica: "hoje tem mais arroz porque tem o longão" (cenário 3).

### 3. A referência de carboidrato por carga

Tabela da AND/DC/ACSM 2016 [secundário em `ciencia.md`; a tabela de carboidrato da p. 14-15 foi lida para os números
de antes do treino e de prova]:

| Carga do dia | Carboidrato (g/kg/dia) |
| --- | --- |
| Leve (baixa intensidade ou habilidade) | 3 a 5 |
| Moderada (~1 h por dia) | 5 a 7 |
| Alta (1 a 3 h por dia, moderada a forte) | 6 a 10 |
| Muito alta (4 a 5 h por dia) | 8 a 12 |

- **Como o motor usa:** só como **conferência**, para quem corre ou pedala 1 hora ou mais por dia. Se o carboidrato do
  dia (o resto da meta) ficar abaixo do início da faixa da carga do dia, a Dani comenta que vale caprichar no
  carboidrato nesse dia, **sem mudar a meta de calorias** e sem mostrar g/kg [proposta].
- Para musculação, o carboidrato é o resto das calorias (`ciencia.md`, seção 4 [opinião]).
- **Em déficit**, a faixa pode não caber na meta. A meta de calorias e os limites vencem; a Dani não propõe comer
  acima da meta, e se a falta se repete com treino alto, olha `nutricao.energia-disponivel`.

### 4. A véspera do treino longo

- No rascunho, a véspera **não ganha calorias a mais** (`carboidrato_extra_vespera_longo_pct: 0`): a Dani só sugere
  que o carboidrato do jantar da véspera e do café venha da família dos cereais e tubérculos ("capricha no carboidrato
  no sábado à noite e no café", cenário 3). O CRN decide se a véspera ganha uma parte do carboidrato.

### 5. Dia de prova

- Fora do Modo profissional, **só informação geral**: comer uma refeição conhecida com carboidrato algumas horas
  antes; não testar nada novo no dia da prova; levar água; em prova de mais de 1 hora, um pouco de carboidrato ajuda.
- **Sem números em g/kg nem em g/h** fora do Modo profissional.

### 6. O que o Boora nunca propõe

- **Treino em jejum** e "treinar com pouco carboidrato" (dormir com pouco, dois treinos no dia sem comer): exigem
  profissional e aumentam o risco de energia baixa (`nutricao-profissional.md`, seções 6 e 10).
- Cortar carboidrato no dia de descanso abaixo da meta do dia.

## Os limites fixos por cima

- **Limites 1 e 2:** a meta do dia de descanso já passou pelo piso e pelo déficit máximo; a periodização só soma.
- **Limite 5 e 6:** proteína até 2,4 g/kg; gordura nunca abaixo de 20%. O carboidrato a mais nunca empurra a gordura
  abaixo do mínimo.
- **DEC-029:** volta só 50% do treino.
- **Limite 12:** energia disponível (`nutricao.energia-disponivel`).

## De 14 a 17 anos

Este protocolo não vale. De 14 a 17: a meta não muda pelo treino; em treino de mais de 1 hora, "leve água e uma
fruta" (`nutricao.adolescentes`). Nunca treino em jejum, nem como informação de método.

## Quando indica um profissional

- Prova de mais de 90 minutos, dois treinos por dia, ou quem quer "treinar com pouco carboidrato": indica o
  nutricionista esportivo.
- Diabetes com insulina: o carboidrato em volta do treino é do médico; a Dani lembra de levar um carboidrato rápido e
  de falar com o médico (`nutricao.condicoes-especiais`).

## O que muda no Modo profissional

Com a chave ligada e este protocolo aprovado, a Dani pode mostrar os números de prova [proposta: o CRN decide se esta
parte vira um protocolo separado, `nutricao.periodizacao-prova`, com `modo_profissional: sim`]:

- **antes do treino de mais de 60 min:** 1 a 4 g/kg de carboidrato de 1 a 4 h antes (AND/DC/ACSM 2016 [confirmado]);
- **durante:** 30 a 60 g/h em treino intenso de mais de 60 min (ISSN 2017 [confirmado no resumo]; AND/DC/ACSM 2016:
  30 a 60 g/h de 1 a 2,5 h [confirmado]); **até 90 g/h** de glicose com frutose acima de 2,5 a 3 h (AND/DC/ACSM 2016
  [confirmado]). Os 120 g/h dos estudos recentes ficam fora (sem consenso [secundário]);
- **supercompensação:** 10 a 12 g/kg/dia nas 36 a 48 h antes de prova de mais de 90 min (AND/DC/ACSM 2016
  [confirmado]);
- **recuperação rápida** (menos de 4 h até o próximo treino): ~1,2 g/kg/h de carboidrato, ou 0,8 g/kg/h com 0,2 a 0,4
  g/kg/h de proteína (ISSN 2017 [confirmado no resumo]).

Mesmo no Modo profissional, a supercompensação e o g/h ficam dentro do piso, do déficit, da proteína e da gordura
mínima: em déficit, a véspera de prova longa não pede supercompensação; a Dani indica o nutricionista.

## Fontes

As do cabeçalho. Carboidrato por carga diária [secundário]; antes do treino e supercompensação [confirmado]; 30 a 60
g/h e até 90 g/h [confirmado]; recuperação rápida [confirmado no resumo]; Impey 2018 [secundário].

## Para o revisor

1. **A faixa por carga como conferência** (só comentário, sem mudar a meta): de acordo, ou o carboidrato do dia de
   treino longo deve subir até o início da faixa, dentro do piso e do teto?
2. **A véspera do longão:** ganha uma parte do carboidrato (ex.: metade do que o longão vai devolver), ou só a troca de
   família, como no rascunho?
3. **Separar a parte de prova** num protocolo `nutricao.periodizacao-prova` do Modo profissional?
4. A tabela de carga diária está [secundário]: conferir no texto da AND/DC/ACSM 2016, que já foi lido para os outros
   números.
