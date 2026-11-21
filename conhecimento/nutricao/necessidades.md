---
id: nutricao.necessidades
versao: 0.1.1
titulo: Necessidades por objetivo, de 18 anos ou mais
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
decisoes: DEC-012, DEC-022, DEC-027, DEC-029, DEC-051, DEC-053, DEC-062, DEC-063, DEC-081
fontes:
  - docs/pesquisa/ciencia.md (seções 1 a 5 e "Limites que o app nunca ultrapassa")
  - docs/pesquisa/nutricao-profissional.md (seções 3 e 9)
  - docs/pesquisa/avaliacao-e-perguntas.md (seções 3 e 4)
  - docs/fluxo/motor.md (peças 1, 2, 3 e 7)
  - Mifflin MD e col. Am J Clin Nutr 1990;51(2):241-7. https://pubmed.ncbi.nlm.nih.gov/2305711/
  - Frankenfield D e col. J Am Diet Assoc 2005. https://pubmed.ncbi.nlm.nih.gov/15883556/
  - Herrmann SD e col. Compendium of Physical Activities 2024. https://pacompendium.com
  - Jäger R e col. ISSN, proteína e exercício, 2017. https://pubmed.ncbi.nlm.nih.gov/28642676/
  - Morton RW e col. Br J Sports Med 2018. https://pubmed.ncbi.nlm.nih.gov/28698222/
  - Helms ER e col. JISSN 2014. https://pubmed.ncbi.nlm.nih.gov/24864135/
  - Iraki J e col. Sports 2019. https://pubmed.ncbi.nlm.nih.gov/31247944/
  - Hall KD e col. Lancet 2011. https://pubmed.ncbi.nlm.nih.gov/21872751/
parametros:
  fator_rotina_sentado: 1.2
  fator_rotina_em_pe: 1.3
  fator_rotina_bracal: 1.4
  met_musculacao_comum: 3.5
  met_musculacao_pesada: 6.0
  retorno_gasto_treino_pct: 50
  kcal_por_kg_peso: 7700
  calorias_min_feminino: 1200
  calorias_min_masculino: 1500
  calorias_min_absoluto: 801
  deficit_max_pct_gasto: 25
  deficit_max_kcal: 750
  perda_pct_peso_semana_padrao: 0.5
  perda_pct_peso_semana_min: 0.25
  perda_max_pct_peso_semana: 1
  superavit_pct_gasto_padrao: 10
  superavit_pct_gasto_max: 20
  ganho_pct_peso_semana_comecando: 0.25
  ganho_pct_peso_semana_ja_treina: 0.25
  ganho_max_pct_peso_semana: 0.5
  proteina_g_kg_padrao: 1.6
  proteina_g_kg_perder_gordura_min: 2.0
  proteina_g_kg_perder_gordura_max: 2.4
  proteina_max_g_kg: 2.4
  gordura_min_pct_calorias: 20
  gordura_min_g_kg: 0.5
  gordura_pct_calorias_padrao: 25
  imc_min_para_deficit: 18.5
  ajuste_semana_semanas_minimas: 3
  ajuste_semana_max_kcal: 150
  ajuste_semana_dias_completos_min: 4
exercicios:
---

# Necessidades por objetivo, de 18 anos ou mais

**Rascunho para revisão do CRN.** Não vale para o motor até `estado: aprovado` (DEC-051). Enquanto isso, o motor usa as
mesmas regras como "regra fixa" (`docs/fluxo/motor.md`, peças 1, 2, 3 e 7).

## Para quem vale

- Pessoas de **18 anos ou mais**, com qualquer objetivo e nível.
- **Não vale** de 14 a 17 anos: lá vale `nutricao.adolescentes` (equações do NASEM 2023, sem déficit).
- Nas condições de `nutricao.condicoes-especiais` (gestação, lactação, diabetes com insulina, pressão alta, doença
  renal, remédio para emagrecer, transtorno alimentar), este protocolo calcula o gasto, e o outro diz o que muda nas
  metas. O de condições especiais vence onde os dois falam da mesma coisa.

## As regras

Todo número abaixo é **estimativa** e a pessoa vê isso ("estimado pela sua altura, peso e idade"). A tela "Por que
este número" mostra a conta em palavras, os dados usados e este protocolo (DEC-063).

### 1. Gasto em repouso

- **Padrão: Mifflin-St Jeor** [confirmado] (Mifflin 1990; a mais confiável na revisão da Academy of Nutrition and
  Dietetics, Frankenfield 2005 [confirmado]):
  - masculino: 10 × peso (kg) + 6,25 × altura (cm) − 5 × idade (anos) + 5;
  - feminino: 10 × peso + 6,25 × altura − 5 × idade − 161;
  - "prefiro não dizer": a média das duas (o resultado fica 83 kcal longe de qualquer um dos dois).
- **Katch-McArdle** (370 + 21,6 × massa magra em kg) [não confirmado; fórmula muito publicada] só com
  `gordura_informada` de método confiável. **Proposta (Q-161):** só DEXA (ou exame de referência equivalente) liga a
  Katch-McArdle. Bioimpedância, dobras e a `gordura_estimada` pelas medidas **não** ligam: o erro delas (3 a 4 pontos
  na fórmula da Marinha) come o ganho (`avaliacao-e-perguntas.md`, seção 3).
- Erro esperado: a Mifflin acerta dentro de ±10% em só 55 a 60% das pessoas [secundário]. Por isso o ajuste da
  semana (regra 6) corrige o número com o peso real.

### 2. Gasto da rotina

- Gasto sem treino = repouso × o fator da `rotina_trabalho` (DEC-029):
  - **1,2** mais sentado; **1,3** mais em pé; **1,4** trabalho braçal.
- É o fator **baixo** de propósito: o treino entra à parte (regra 3), para não contar duas vezes. A origem dos
  multiplicadores de calculadora (1,2 a 1,9) não foi achada [não confirmado]; a faixa da FAO/OMS de "sedentário" é
  1,40 a 1,69 [secundário]. Quem corrige é o ajuste da semana.

### 3. Gasto dos treinos

- Corrida, caminhada e bike: **MET líquido (MET − 1) × peso (kg) × horas**, com os METs do Compendium 2024 pela
  velocidade ou pela potência [secundário, valores por código a conferir no site do Compendium]. O "− 1" tira o
  repouso, que já está na regra 1.
- Musculação: **MET 3,5** para a sessão comum e **6,0** só para sessão pesada e contínua, marcada como a estimativa
  mais fraca (Compendium 2024, códigos 02054 e 02050 [secundário]).
- Atividade vinda do relógio (Polar ou Zepp): o gasto **combinado** de `treino.analise-corrida-bike` (o do Boora e o
  do relógio, pela regra 5 de lá; DEC-081), não o número do relógio sozinho.
- **Volta para a meta do dia 50%** das calorias estimadas do treino (DEC-029), porque o MET erra para mais (Byrne
  2005 [confirmado no resumo]).

### 4. Metas de calorias por objetivo

Gasto sem treino ± o objetivo, com piso e teto (regra 5), **mais** 50% do treino do dia.

| Objetivo | Meta base | Ritmo |
| --- | --- | --- |
| Perder gordura | Gasto sem treino − déficit | Déficit = `ritmo_objetivo` × peso × 7.700 ÷ 7. Padrão "devagar": **0,5% do peso por semana**; faixa de **0,25 a 1%** (Helms 2014: 0,5 a 1% [confirmado]; 0,25% é opinião de `ciencia.md`) |
| Ganhar massa | Gasto sem treino + superávit | **10%** do gasto (padrão), até **20%** (Iraki 2019: 10 a 20% acima da manutenção [confirmado no resumo]); o ganho previsto fica em **0,25% do peso por semana** para quem começa ou já treina (Iraki 2019: 0,25 a 0,5% [confirmado no resumo]) |
| Saúde ou manter | Gasto sem treino | — |
| Corrida ou bike | Gasto sem treino | Mais carboidrato no dia de treino longo (`nutricao.periodizacao`) |

- O 7.700 kcal por kg é aproximação: no começo sai água e glicogênio, e a resposta do peso é lenta (Hall 2011
  [confirmado]). Ele só serve para converter o ritmo em déficit; o ajuste da semana corrige.
- **Ganhar massa, quem já treina há anos:** a proposta de `ciencia.md` é 0,1 a 0,25% por semana [opinião, sem fonte].
  Este rascunho usa 0,25% para todos os níveis; o CRN decide se o avançado desce.
- **Sem peso informado** ("não sei agora", DEC-027): não há meta de calorias nem de proteína até o primeiro peso.

### 5. Piso e teto

- **Piso:** o **maior** entre 1.200 kcal (feminino) ou 1.500 kcal (masculino; "prefiro não dizer" usa 1.500) e o gasto
  em repouso estimado (DEC-029). Nunca 800 kcal ou menos (muito baixa caloria: só em ambiente médico, NIH 1993 [confirmado]).
- **Déficit máximo:** o **menor** entre 25% do gasto sem treino e 750 kcal por dia.
- **Perda prevista:** no máximo 1% do peso por semana. **Ganho previsto:** no máximo 0,5% por semana.
- Quando o piso corta o déficit (como no cenário da Ana), a meta fica no piso e "Por que este número" diz "o piso de
  calorias".
- **Sem déficit nenhum** (limite 11): IMC abaixo de 18,5, e as condições de `nutricao.condicoes-especiais`. A pergunta
  de peso-alvo e de ritmo não aparece nesses casos.

### 6. Proteína, gordura e carboidrato

- **Proteína:** **1,6 g/kg** por dia como padrão (meio da faixa de 1,4 a 2,0 da ISSN 2017 [confirmado]; ponto do platô
  de Morton 2018, 1,62 g/kg [confirmado]). Em déficit: **2,0 a 2,4 g/kg**, padrão 2,0 (a ISSN fala em 2,3 a 3,1 g/kg
  para treinados em déficit [confirmado], mas o limite 5 corta em 2,4). Nunca acima de 2,4 g/kg.
- **Base de peso da proteína com obesidade:** `ciencia.md` sugere calcular sobre o peso-meta ou a massa magra, para o
  número não ficar irreal [opinião]. **Proposta:** com IMC de 30 ou mais, usar o peso que daria IMC 25 na altura da
  pessoa. Não está no rascunho do motor (os cenários usam o peso atual): o CRN decide.
- **Gordura:** nunca abaixo do **maior** entre 20% das calorias e 0,5 g/kg; o padrão é **25%** das calorias. O 20% vem
  do início da faixa do IOM (AMDR 20 a 35% [secundário]); o 0,5 g/kg é opinião sem fonte confirmada.
- **Carboidrato:** o resto das calorias, depois da proteína e da gordura.

### 7. Ajuste da semana (gasto real)

- Todo domingo: gasto real ≈ média das calorias registradas − (variação do peso pela tendência × 7.700) ÷ dias.
  Usa a **tendência** do peso (média que suaviza o dia a dia), nunca o peso do dia.
- Só vale depois de **3 semanas** de registros e pesagens; muda a meta em **no máximo 150 kcal por semana** (DEC-029).
- **Dias incompletos ficam fora da conta** (DEC-062): contar um dia sem registro como zero faria o gasto real parecer
  menor do que é.
  - Rascunho (o que o motor faz hoje): incompleto é o dia **sem nenhuma refeição registrada**.
  - **Proposta para o CRN:** também é incompleto o dia com menos refeições registradas do que o hábito da pessoa em
    `como_come_hoje` menos uma (ex.: quem come 4 vezes e registrou 2). Sem número de calorias no critério, para não
    marcar como "incompleto" um dia em que a pessoa comeu pouco de verdade (isso é sinal de energia baixa, não erro).
  - Com menos de **4 dias completos** na semana [proposta], o ajuste não mexe na meta.
- O ajuste chega como `proposta`: a pessoa aplica ou não. Passa pela conferência de segurança antes (piso, déficit,
  ritmo).
- Se a fome, a energia, o sono ou o treino de duas ou mais respostas da semana pioram, a proposta **não** é "comer
  menos" (`nutricao-profissional.md`, seção 9 [opinião]); a Dani olha os sinais de `nutricao.energia-disponivel`.

## Os limites fixos por cima

De `docs/pesquisa/ciencia.md`, "Limites que o app nunca ultrapassa":

- **1** piso de calorias (1.200 / 1.500 kcal, nunca abaixo do gasto em repouso, nunca 800 ou menos);
- **2** déficit até 25% do gasto ou 750 kcal, o que for menor;
- **3** perda até 1% do peso por semana; **4** ganho até 0,5% por semana;
- **5** proteína até 2,4 g/kg (e sem meta com doença renal);
- **6** gordura nunca abaixo de 20% das calorias;
- **11** sem déficit: 14 a 17, gestação, lactação, IMC abaixo de 18,5, transtorno alimentar, diabetes com insulina,
  doença cardíaca ou renal;
- **12** energia disponível (`nutricao.energia-disponivel`);
- DEC-029: volta só 50% do treino; o ajuste da semana muda no máximo 150 kcal.

Se uma versão aprovada deste protocolo passar de algum deles, a conferência de segurança corta e "Por que este
número" diz "limitado pela regra fixa" (DEC-051).

## De 14 a 17 anos

Este protocolo **não vale**. Vale `nutricao.adolescentes`: equações do NASEM 2023 com o crescimento, sem déficit, sem
peso-alvo, sem ritmo de perda, sem calorias no Hoje (DEC-012, DEC-063).

## Quando indica um profissional

- A pessoa pede uma meta fora das faixas (abaixo do piso, déficit maior, proteína acima de 2,4 g/kg): a Dani explica o
  limite e indica um nutricionista.
- Perda mais rápida que 1% por semana, ou o IMC caindo abaixo de 18,5: tira a meta de perda e indica médico e
  nutricionista (`docs/fluxo/ia.md`, seção 7).
- Duas ou mais semanas com a tendência parada e boa aderência, ou com fome e cansaço subindo: a Dani propõe conversar
  com um nutricionista em vez de cortar mais.

## O que muda no Modo profissional

- Nada nas fórmulas deste rascunho. O ajuste fino e metas fora das faixas (sempre dentro dos limites fixos) são do
  nutricionista na consulta, não do app.
- A proteína por refeição como meta fica em `nutricao.proteina-refeicao`; o plano de refeições com substituições, em
  `nutricao.equivalentes`.

## Fontes

As do cabeçalho. Os números com a marca de `ciencia.md`: Mifflin [confirmado]; Katch-McArdle [não confirmado];
fatores 1,2 a 1,4 [não confirmado, decisão DEC-029]; METs do Compendium por código [secundário]; proteína ISSN e
Morton [confirmado]; ritmo de perda (Helms) [confirmado]; ritmo de ganho e superávit (Iraki) [confirmado no resumo];
gordura mínima de 20% (AMDR) [secundário] e 0,5 g/kg [não confirmado].

## Para o revisor

1. **Katch-McArdle (Q-161):** só DEXA liga? Bioimpedância de aparelho de academia ou dobras feitas por profissional
   também?
2. **Fator da rotina:** 1,2 / 1,3 / 1,4 é baixo de propósito. Concorda, sabendo que o ajuste da semana corrige depois
   de 3 semanas?
3. **Superávit de ganho:** 10% do gasto como padrão e ganho previsto de 0,25% por semana. O avançado deve ir para
   0,1% (número sem fonte)?
4. **Proteína com obesidade:** usar o peso de IMC 25 a partir de IMC 30 (proposta) ou o peso atual (como no motor)?
5. **Dia incompleto:** aceita a proposta (menos refeições que o hábito menos uma) e o mínimo de 4 dias completos?
6. **Gordura de 0,5 g/kg** como segundo piso: manter sem fonte, ou só os 20%?
7. **"Prefiro não dizer":** média das duas fórmulas e piso de 1.500 kcal. De acordo?
8. [não confirmado] a listar: Katch-McArdle; os multiplicadores de atividade; o 0,5 g/kg de gordura; os METs por
   código do Compendium (conferir no site).
