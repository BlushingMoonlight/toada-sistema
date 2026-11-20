---
id: nutricao.hidratacao-sodio
versao: 0.1.0
titulo: Hidratação e sódio, de 18 anos ou mais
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
decisoes: DEC-012, DEC-022, DEC-029, DEC-051, DEC-052, DEC-064
fontes:
  - docs/pesquisa/ciencia.md (seções 6 e 7; limites 7 e 8)
  - docs/pesquisa/nutricao-profissional.md (seção 8)
  - docs/fluxo/motor.md (peça 3)
  - National Academies 2004, água, sal e potássio. https://www.nationalacademies.org/news/report-sets-dietary-intake-levels-for-water-salt-and-potassium-to-maintain-health-and-reduce-chronic-disease-risk
  - EFSA 2010, valores de referência para água. https://www.efsa.europa.eu/en/efsajournal/pub/1459
  - Sawka MN e col. ACSM, exercício e reposição de líquidos, 2007. https://pubmed.ncbi.nlm.nih.gov/17277604/
  - DGE 2020, reposição de líquidos no esporte. https://www.germanjournalsportsmedicine.com/archive/archive-2020/issue-7-8-9/fluid-replacement-in-sports-position-of-the-working-group-sports-nutrition-of-the-german-nutrition-society-dge/
  - Hew-Butler T e col. Consenso de hiponatremia, Clin J Sport Med 2015;25(4):303-320.
  - OMS, ingestão de sódio para adultos e crianças, 2012. https://www.who.int/publications/i/item/9789241504836
  - GSSI, SSE 234 (teste de suor). https://www.gssiweb.org/docs/default-source/sse-docs/sse_234.pdf?sfvrsn=2
parametros:
  agua_total_l_dia_feminino_min: 2.0
  agua_total_l_dia_feminino_max: 2.7
  agua_total_l_dia_masculino_min: 2.5
  agua_total_l_dia_masculino_max: 3.7
  agua_da_comida_pct: 20
  agua_base_ml_kg: 35
  agua_treino_l_hora_padrao: 0.5
  agua_max_l_hora: 1
  calor_acrescimo_l_dia: 0.5
  calor_temperatura_min_c: 30
  perda_peso_treino_max_pct: 2
  reposicao_depois_l_por_kg: 1.5
  sal_treino_min_horas: 2
  sal_calor_treino_min_horas: 1
  sodio_treino_mg_hora_min: 300
  sodio_treino_mg_hora_max: 500
  sodio_dia_max_mg_oms: 2000
exercicios:
---

# Hidratação e sódio, de 18 anos ou mais

**Rascunho para revisão do CRN.** Não vale para o motor até `estado: aprovado` (DEC-051).

## Para quem vale

- **18 anos ou mais.** O protocolo é 18+ porque tem a parte do sal (limite 8; DEC-012). A água de 14 a 17 fica em
  `nutricao.adolescentes`, com as mesmas regras de água e **nunca** sal.
- **Doença renal:** sem meta de água fora do Modo profissional (`nutricao.condicoes-especiais`; Q-164).

## As regras

### 1. A água do dia (`meta_agua`)

- **Referência de água total** (bebidas + comida), em clima temperado, para quem é pouco ativo:
  - feminino **2,0 a 2,7 L**; masculino **2,5 a 3,7 L** (EFSA 2010 [confirmado no resumo]; National Academies 2004
    [confirmado]). A comida dá cerca de 19 a 20% disso [confirmado]. Não há limite superior definido [confirmado].
  - "Prefiro não dizer": a faixa feminina (a mais protetora contra beber demais) [proposta].
- **A base do dia** = **35 mL por kg** de peso, presa dentro da faixa do sexo [proposta; não confirmado: número de
  prática, sem fonte primária nas pesquisas]. Ex.: 70 kg × 35 = 2,45 L, dentro de 2,0 a 2,7.
- A meta mostrada é de **água para beber**; a tela diz que a comida também conta.
- **Sem peso informado** (DEC-027): a base é o início da faixa do sexo.

### 2. A reposição do treino

- Mais **0,5 L por hora** de treino como padrão [proposta; a faixa de 400 a 800 mL/h atribuída ao ACSM 2007 está
  não confirmada].
- **Nunca mais de 1 L por hora** de treino (limite 7), em nenhuma regra, nem pelo teste de suor.
- A meta no treino é **perder menos de 2% do peso** e **nunca ganhar peso** (ACSM 2007 [confirmado]; consenso de
  hiponatremia 2015: beber conforme a sede [confirmado]).

### 3. O calor

- Em dia de calor (`clima_dia` com máxima de **30 °C ou mais** [proposta]), mais **0,5 L** no dia [proposta, sem
  fonte] e um lembrete de beber durante o treino, sempre dentro do teto de 1 L por hora.

### 4. O teste de suor (`peso_antes_depois`)

Guiado pelo app antes do primeiro treino longo, e repetido a cada estação [proposta], como o profissional faz (GSSI
[secundário]): pesar com o mínimo de roupa antes e depois, secar o suor, anotar o que bebeu e se urinou.

- Taxa de suor (L/h) = (peso antes − peso depois + líquido bebido − urina) ÷ horas.
- % perdido = (peso antes − peso depois) ÷ peso antes × 100.
- **Reposição depois:** cerca de **1,5 L por kg** perdido (DGE 2020 [confirmado]); a faixa de 1,25 a 1,5 L/kg é
  citada, sem a fonte do ACSM confirmada.
- **Perdeu 2% ou mais:** a Dani sugere beber mais no próximo treino longo, dentro do teto de 1 L/h.
- **Ganhou peso no treino:** alerta de beber **menos** (risco de hiponatremia: náusea, dor de cabeça, inchaço de mãos,
  confusão; emergência) [confirmado: consenso 2015].

### 5. O sal no treino (`sugestao_sal`)

A sugestão só existe quando **todas** valem (limite 8; `motor.md`, peça 3):

1. treino de **mais de 2 horas**, ou calor forte com treino de **mais de 1 hora**, ou suor salgado (manchas brancas na
   roupa) com cãibras (`ciencia.md`, seção 7 [opinião]);
2. `condicoes_saude` **respondido**, sem pressão alta, doença renal, doença cardíaca nem uso de diurético;
3. sem gestação e sem lactação [proposta: o limite 8 cita só a gestação];
4. sem `alerta_seguranca`;
5. **18 anos ou mais** (de 14 a 17, nunca; DEC-029).

Quanto: **"comece com 300 a 500 mg de sódio por hora"**, como estimativa (`ciencia.md`, seção 7 [opinião]; os 300 a
600 mg/h atribuídos ao ACSM estão não confirmados). O sódio do suor varia de cerca de 230 a 2.070 mg/L
[secundário]: por isso o número fica no começo da faixa.

- O `sodio_dia` estimado pode **reforçar** ("comeu pouco sal ontem"), nunca criar a sugestão sozinho.
- **Fora do treino**, o Boora segue a OMS: menos de **2 g de sódio por dia** (5 g de sal) [confirmado], e não
  incentiva sal. O sódio dos industrializados aparece só pela lupa, com o aviso de que o sal de casa não entra
  (DEC-064).

## Os limites fixos por cima

- **Limite 7:** nada acima de ~1 L por hora de treino; alerta se ganhou peso.
- **Limite 8:** sal nunca com pressão alta, doença renal ou cardíaca, gestação ou diurético; para os outros, só treino
  de mais de 2 horas ou calor. Este protocolo não afrouxa: ele só acrescenta condições (lactação, `condicoes_saude`
  respondido).
- **DEC-012:** de 14 a 17, nunca sal.

## De 14 a 17 anos

Este protocolo não vale. A água de 14 a 17 está em `nutricao.adolescentes` (a EFSA trata quem tem 14 anos ou mais como
adulto para água [confirmado no resumo]); sal, nunca.

## Quando indica um profissional

- Ganho de peso no treino, ou sinais de hiponatremia: mensagem de alerta; se houver confusão ou vômito, SAMU 192.
- Pressão alta, doença renal ou cardíaca, diurético, gestação: nada de sal; a Dani lembra de falar com o médico.
- Doença renal ou cardíaca com orientação de líquidos: segue o médico (sem meta de água com doença renal).
- Prova longa ou quem sua muito e quer um plano de sódio: indica o nutricionista esportivo.

## O que muda no Modo profissional

Com a chave ligada e este protocolo aprovado, o número individual de sódio por hora pela taxa de suor (acima do
"comece com 300 a 500 mg/h") fica com o nutricionista [proposta: o CRN escreve essa parte em protocolo próprio do Modo
profissional]. Os limites 7 e 8 continuam por cima, e o número de sódio do dia fica no Modo profissional (DEC-064).

## Fontes

As do cabeçalho. Água total (NASEM 2004, EFSA 2010) [confirmado]; não perder mais de 2% (ACSM 2007) [confirmado];
1,5 L por kg (DGE 2020) [confirmado]; beber conforme a sede (2015) [confirmado]; OMS menos de 2 g de sódio
[confirmado]; 300 a 500 mg/h [opinião]; 35 mL/kg, 0,5 L/h e o acréscimo de calor [proposta].

## Para o revisor

1. **35 mL/kg** presos na faixa do sexo como base: de acordo, ou só a faixa?
2. **0,5 L por hora** de treino como reposição padrão: de acordo? (o 400 a 800 mL/h do ACSM está não confirmado)
3. **O calor:** 30 °C e mais 0,5 L no dia (proposta sem fonte). Outra regra (índice de calor, umidade)?
4. **Lactação** sem sal (proposta a mais que o limite 8): de acordo?
5. **300 a 500 mg de sódio por hora:** manter como "comece com", ou só a frase "salgue a gosto" do consenso de 2015?
6. **Repetir o teste de suor a cada estação** (proposta): de acordo?
