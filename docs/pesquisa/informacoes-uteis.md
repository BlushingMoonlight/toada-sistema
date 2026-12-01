# Informações úteis: o que o Toada mostra para ajudar a decidir

Consultado em 19/11/2026.

## Conferência de 20/11/2026

Conferi nas fontes primárias (resumo oficial no PubMed, texto do NICE NG246, texto da Resolução CFN 600/2018) os itens
que viram número no app. **8 itens passaram a [confirmado]**: CFN 600/2018 (Anexo II), ISSN 0,25 g/kg, Moesgaard
2022, Foster 2001 (novo), Haddad 2017 (36 estudos), Patel 2021, NICE 1.9.5 (adultos com IMC abaixo de 35) e NICE 1.9.14
(as três faixas). Harkin 2016 já estava [confirmado] e ganhou o link do PubMed (d = 0,40 bate). Ficaram [confirmado no
resumo], conferidos agora: Scott e Nowlis 2013 (meta em faixa) e AAP 2016 (foco no estilo de vida, não no peso).

**Correções:**

- **Cintura pela altura, faixa saudável: "abaixo de 0,5" → "0,4 a 0,49"** (NICE NG246, recomendação 1.9.14:
  https://www.nice.org.uk/guidance/ng246/chapter/Identifying-and-assessing-overweight-obesity-and-central-adiposity).
  **Muda a proposta da tabela e do Resumo:** o NICE não classifica valores abaixo de 0,4, então o app não deve chamar
  0,38 de "saudável". O que fica abaixo de 0,4 precisa de outro texto (sem rótulo).
- Meta em faixa, Resumo: "perder 1 a 2 kg" → "perder 2 a 4 libras na semana, cerca de 1 a 2 kg" (Scott e Nowlis, 2013,
  resumo). **Atenção:** é o exemplo do estudo, e 1 a 2 kg por semana passa da faixa segura de `ciencia.md` (0,5 a 1% do
  peso por semana). O que o Toada tira do estudo é o formato em faixa, não o número.
- sRPE: "funciona melhor que frequência cardíaca em musculação e intervalado" não está no resumo de Haddad (2017) nem
  achei no texto da revisão; passou para [secundário]. A validade (36 estudos) e o método de Foster (2001) ficaram
  [confirmado].
- Scott e Nowlis: "sem diferença no peso perdido" não está no resumo; veio da nota da universidade (WashU); passou para
  [secundário].

**Origem do 0,4 g/kg por refeição** (o documento usa 0,25 g/kg da ISSN, e o 0,4 g/kg circula em outros textos):
Schoenfeld e Aragon, 2018 (https://pubmed.ncbi.nlm.nih.gov/29497353/), resumo oficial: 0,4 g/kg por refeição em pelo
menos 4 refeições, para chegar a pelo menos 1,6 g/kg/dia; com 2,2 g/kg/dia, até 0,55 g/kg por refeição. É revisão
narrativa, não posição de entidade. A ISSN (Jäger 2017) dá 0,25 g/kg ou 20 a 40 g por refeição como recomendação
geral. O número que o documento usa (0,25, da ISSN) continua certo; o 0,4 é um alvo mais alto de outra fonte.

**Continua sem confirmar:** os números da AAP 2016 (2 vezes mais excesso de peso, 1,5 vez mais compulsão), porque o
texto completo é pago (publications.aap.org recusa, 403) e a cópia da Stony Brook saiu do ar (404); o artigo de Scott e
Nowlis (pago, Journal of Consumer Research); CONFEF 046/2002 e ACSM (não tentei, fora da prioridade; acsm.org recusa);
as páginas dos apps e as "práticas comuns" (não viram número no app).

**Método.** Li antes `docs/fluxo/arvore.md`, `jornadas.md`, `dados.md`, `docs/pesquisa/design.md` (seção 3),
`concorrentes.md` e `ciencia.md`. Depois busquei na web (WebSearch) artigos, revisões, documentos de entidades e a
central de ajuda de cada app. Na maior parte, li o resumo do artigo ou a página oficial pelo que a busca trouxe, e não o
texto completo. Por isso as marcas:

- **[confirmado]**: o número aparece no resumo do artigo (PubMed, PMC) ou na página oficial do app ou da entidade.
- **[secundário]**: o número veio de imprensa, de outro artigo que cita, ou de um trecho que não conferi na fonte.
- **[não confirmado]**: conhecimento prévio ou fonte que não consegui abrir.

Cada seção separa **Fato** (com fonte) de **Opinião** (minha leitura para o Toada). Este documento não tem visual: diz
**o que** mostrar e **para quê**, nunca **como**. Os nomes de tela (H, C8, E2...) são os de `arvore.md`, e os nomes de
dado são os de `dados.md`; o que não existe lá está marcado "novo".

Sobre as palavras: "plano alimentar", "cardápio" e "dieta" só aparecem no **Modo profissional** (chave do
administrador, desligada). Fora dele, o Toada fala em "ideias de refeição" e "metas do dia" (`voz.md`, `regulacao.md`).

## Resumo

1. **Registrar e ver o próprio progresso ajuda.** Revisões ligam o auto-monitoramento à perda de peso, e uma
   meta-análise de 138 experimentos mostra que acompanhar o progresso ajuda a chegar ao objetivo (d = 0,40). O ganho é
   maior quando o registro fica gravado. Isso justifica o Toada mostrar o progresso, não só guardar.
2. **Tendência, não o número do dia.** O peso sobe e desce até 1 kg de um dia para o outro e tem ritmo semanal (sobe no
   fim de semana). A tendência responde "estou perdendo de verdade?"; o peso do dia não.
3. **A pergunta mais útil para quem quer perder gordura é dupla:** tendência de peso + cintura. A cintura pela altura
   (0,4 a 0,49 é a faixa saudável) é a medida simples que o NICE recomenda para adultos.
4. **Gasto adaptativo é o que torna a meta confiável.** O MacroFactor calcula o gasto real com o que a pessoa comeu e a
   tendência do peso, e leva de 14 a 30 dias para firmar. Mostrar esse gasto e o porquê da mudança responde "minha meta
   está certa?".
5. **Metas por faixa mantêm a pessoa no jogo.** Um estudo com meta em faixa ("perder 2 a 4 libras na semana", cerca de 1 a 2 kg) mostrou mais gente
   continuando do que com meta de um número só, sem diferença no quanto perdeu.
6. **No treino, o que responde "estou ficando mais forte?"** é a carga e as repetições por exercício ao longo do tempo,
   os recordes e as séries por músculo na semana (o que Hevy e Fitbod mostram).
7. **Carga e descanso sem relógio são possíveis:** esforço (1 a 10) vezes minutos é um método validado (sRPE). Já a
   "razão de carga aguda e crônica" é contestada como previsor de lesão. Mostrar comparação com as últimas semanas, sem
   prometer prevenir lesão.
8. **A periodização ajuda a força, não a massa muscular** (meta-análise de 35 estudos). Vale mostrar a fase do treino
   ("semana mais leve") com o porquê, mas sem complicar para iniciante.
9. **O que o profissional entrega que os apps quase não mostram:** o relatório de retorno (antes e depois, o que mudou
   e o que vem), as trocas de alimento, as metas por refeição e os testes repetidos de tempos em tempos.
10. **Números demais fazem mal para alguns.** Estudos ligam contar calorias e usar app de treino a sintomas de
    transtorno alimentar, e pessoas com o transtorno dizem que o foco em números piora. Experimentos não acharam
    causa. Com `alerta_seguranca`, o Toada mostra só hábitos, sem números.
11. **De 14 a 17 anos, menos peso e menos caloria.** Pesar-se com frequência previu mais comportamento alimentar de
    risco em meninas adolescentes, e a pediatria americana pede para não falar de peso nem de dieta com adolescentes.
    O foco vira constância, força, corrida e comer bem.
12. **Opinião:** o Toada já tem a maior parte dos dados. O que falta é sobretudo **explicação** ("por que este
    número"), **comparação com a própria história** e um **retorno do mês**, como faz o profissional.

---

## 1. O que o nutricionista mostra e entrega

### Fato

- No Brasil, a prescrição dietética é privativa do nutricionista (Lei 8.234/1991), e o novo Código de Ética do CFN
  proíbe sistema automatizado no lugar dele (já em `regulacao.md`).
- A Resolução CFN 600/2018 define as atividades do nutricionista por área; na de consultório, cabe a ele fazer a
  avaliação e o diagnóstico nutricional em consulta. No Anexo II (Nutrição Clínica, subárea D, Ambulatórios e
  Consultórios), as atividades obrigatórias incluem o diagnóstico de nutrição (D.1.1), a prescrição dietética (D.1.2) e
  o registro da evolução nutricional em prontuário (D.1.3)
  [confirmado] ([CFN, Res. 600/2018, Anexo II](https://cfn.org.br/wp-content/uploads/resolucoes/Res_600_2018.htm)).
- O Processo de Cuidado em Nutrição da Academy of Nutrition and Dietetics tem quatro passos: avaliação, diagnóstico,
  intervenção e **monitoramento e avaliação**. No quarto passo, o profissional escolhe indicadores que mudam com o
  cuidado (peso, altura, IMC, histórico de peso, consumo) e decide se continua ou dá alta [confirmado]
  ([eatrightpro, monitoramento](https://www.eatrightpro.org/practice/nutrition-care-process/ncp-overview/nutrition-monitoring-and-evaluation);
  [avaliação](https://www.eatrightpro.org/practice/nutrition-care-process/ncp-overview/nutrition-assessment)).
- Lista de substituição (trocas de alimentos por grupo): revisões dizem que ajuda a montar refeições e a bater metas,
  mas que a complexidade pode atrapalhar a adesão, e que precisa ser adaptada à cultura local [secundário]
  ([Khan e outros, 2017, PMC5673747](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC5673747/)).
- Distribuição de proteína: a ISSN sugere cerca de 0,25 g/kg por refeição (20 a 40 g), a cada 3 a 4 horas, dentro de
  1,4 a 2,0 g/kg/dia [confirmado] ([Jäger e outros, 2017](https://pubmed.ncbi.nlm.nih.gov/28642676/), resumo oficial;
  [PMC5477153](https://pmc.ncbi.nlm.nih.gov/articles/PMC5477153/)).

### O que costuma estar na entrega do nutricionista (prática comum)

[não confirmado por fonte única; é a rotina descrita em materiais de conselho e de ensino]

- Anamnese: rotina, horários, onde come, o que não come, sintomas.
- Avaliação: peso, altura, circunferências (cintura, quadril), às vezes dobras ou bioimpedância.
- Plano com **refeições por horário**, quantidade em medida caseira e **lista de substituições** por grupo.
- Metas simples por refeição (proteína no café, verdura no almoço) e orientações por escrito.
- **Retorno** a cada 2 a 6 semanas: compara medidas, ouve o que foi difícil e ajusta.

### Opinião

- O Toada **não** monta plano alimentar (fora do Modo profissional). Mas pode mostrar três coisas do retorno do
  nutricionista: **o que mudou nas medidas**, **o que foi difícil** e **o que muda agora**. Isso já está perto do
  `resumo_semana`; falta a versão do mês.
- "Trocas" cabem no Toada como **ideias de refeição** ("no lugar do pão, tapioca ou cuscuz rendem parecido"), sem
  virar lista fixa. No Modo profissional, viram a lista de substituições assinada pelo nutricionista.
- Meta de proteína **por refeição** responde "comi proteína suficiente no café?" melhor do que só o total do dia.
  Proposta, não decidido.

---

## 2. O que o profissional de educação física mostra ao aluno

### Fato

- A Resolução CONFEF 046/2002 inclui avaliação física e prescrição de exercício entre as atividades da profissão
  [secundário]; a vigência atual precisa ser conferida no CONFEF
  ([LegisWeb](https://www.legisweb.com.br/legislacao/?id=98644)).
- O ACSM organiza a aptidão ligada à saúde em resistência cardiorrespiratória, força e resistência muscular,
  flexibilidade e composição corporal, com testes e interpretação no capítulo 3 das diretrizes [secundário]
  ([ACSM, trecho da 12ª edição](https://acsm.org/wp-content/uploads/2025/03/GETP12_excerpt.pdf)).
- Princípios do treino de força: sobrecarga progressiva, especificidade e variação (ACSM 2009, já em `ciencia.md`)
  [confirmado].
- Periodização: meta-análise de 35 estudos achou ganho maior de força máxima com treino periodizado (efeito 0,31), mas
  **sem diferença na massa muscular** (0,13, não significativo). A periodização ondulada ajudou mais só em treinados
  [confirmado] ([Moesgaard e outros, 2022](https://pubmed.ncbi.nlm.nih.gov/35044672/), resumo oficial: força 0,31
  [IC 0,04 a 0,57]; massa 0,13 [IC −0,10 a 0,36]; ondulada em treinados 0,61, em não treinados 0,06).
- Volume: 10 a 20 séries por músculo por semana é a faixa comum citada (Hevy e Fitbod); a base científica está em
  `ciencia.md`, seção 8 [secundário].

### O que costuma estar na entrega do profissional (prática comum)

[não confirmado por fonte única]

- Anamnese e triagem (o Toada já tem `triagem_seguranca`, tipo PAR-Q+).
- Avaliação inicial: medidas, testes (flexões, abdominais, banco de Wells, um teste de caminhada ou corrida).
- **Ficha de treino**: divisão, exercícios, séries, repetições, carga, descanso, ordem.
- **Progressão**: quando sobe a carga e quanto.
- **Periodização**: fases de algumas semanas, semana mais leve, data da próxima troca de treino.
- **Reavaliação** a cada 8 a 12 semanas, com os mesmos testes, para comparar.

### Opinião

- O Toada já tem a ficha (`plano_musculacao`, T2, T9) e a progressão (motor). Faltam: **a fase do ciclo** ("semana 3
  de 4; a próxima é mais leve") e **os testes repetidos**, que dão a comparação mais honesta com a própria história.
- A data da próxima troca de treino responde "até quando faço este treino?", pergunta comum de aluno.

---

## 3. O que os melhores apps mostram

### Fato

**MacroFactor (comida e peso)**
- Calcula o gasto com o que a pessoa comeu e a tendência do peso: quem come 3.000 kcal e ganha peso num ritmo que indica sobra de 200 kcal gasta cerca de 2.800 [confirmado] ([Ajuda MacroFactor](https://help.macrofactorapp.com/en/articles/26-how-should-i-interpret-changes-to-my-energy-expenditure)).
- Começa com fórmula e firma em cerca de 14 a 30 dias; não usa o gasto do relógio; registro incompleto é o maior risco [secundário] ([Algoritmo V3](https://macrofactor.com/expenditure-v3/); [Filosofia](https://macrofactor.com/macrofactors-algorithms-and-core-philosophy/)).
- Peso de tendência que pesa mais os dias recentes (já em `design.md`) [confirmado].

**Strava e Runna (corrida e bike)**
- "Fitness & Freshness" mostra forma física, cansaço e forma do dia ao longo do tempo, com a carga de cada atividade pela potência, pela frequência cardíaca **ou pelo esforço percebido**. O próprio Strava diz que a forma física sozinha não mostra excesso de treino e manda olhar saltos no esforço relativo [confirmado] ([Strava, como é calculado](https://support.strava.com/en-us/articles/15402032-how-fitness-freshness-is-calculated); [Strava, Fitness & Freshness](https://support.strava.com/hc/en-us/articles/216918477-Fitness-Freshness)).
- Athlete Intelligence resume cada atividade (ritmo, frequência, subida, esforço relativo) olhando os 30 dias antes; um analista notou que ele não sabe as metas da pessoa e por isso fica vago [confirmado / secundário] ([Strava](https://support.strava.com/hc/en-us/articles/26786795557005-Athlete-Intelligence-on-Strava); [T3](https://www.t3.com/us/active/strava-athlete-intelligence-i-tried)).
- Runna mostra o plano por semana com a quilometragem da semana, deixa reorganizar treinos, ajusta depois de faltas e tem "não estou 100%" para doença ou lesão; ritmo-alvo ou esforço percebido [confirmado] ([Runna, guia](https://support.runna.com/en/articles/10473504-guide-to-key-runna-features)).

**Garmin e WHOOP (carga e recuperação)**
- Garmin compara a carga dos últimos dias com a de longo prazo: abaixo de 0,8 é baixa, 0,8 a 1,4 ideal, 1,5 a 1,9 alta, 2,0 ou mais muito alta; separa a carga em aeróbica leve, aeróbica forte e anaeróbica, e diz o que falta ("falta aeróbico forte"). Dá para **pausar** o estado de treino se a pessoa está doente ou lesionada [confirmado] ([Garmin, carga aguda](https://www8.garmin.com/manuals/webhelp/GUID-7AD1A592-9044-4D84-9688-7B5209F85BFF/EN-US/GUID-AEDB0872-C5A1-4378-86D5-2239734B59E8.html); [Garmin, estado de treino](https://www8.garmin.com/manuals-apac/webhelp/forerunner965/EN-SG/GUID-8224236E-D732-45DA-BE5B-620E9F0D370F-3127.html)).
- WHOOP: recuperação de 0 a 100% com variabilidade da frequência cardíaca, frequência em repouso, sono e respiração, sempre comparada com a linha de base da própria pessoa; esforço do dia de 0 a 21 [secundário] ([WHOOP](https://www.whoop.com/thelocker/how-does-whoop-recovery-work-101/)).
- A razão de carga aguda e crônica foi criticada como previsor de lesão: sem estudo causal e com problemas de cálculo; outros ainda defendem [confirmado no resumo] ([Impellizzeri e outros, 2020](https://pmc.ncbi.nlm.nih.gov/articles/PMC7534938); [editorial 2021](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC8138569/)).
- Carga por esforço × minutos (sRPE, Foster 2001): o método foi validado contra a frequência cardíaca em bicicleta (contínuo e intervalado) e basquete [confirmado] ([Foster e outros, 2001](https://pubmed.ncbi.nlm.nih.gov/11708692/)); 36 estudos confirmam validade e boa confiabilidade em vários esportes, com a escala CR-10 modificada por Foster (0 a 10) [confirmado] ([Haddad e outros, 2017](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC5673663/)). "Funciona melhor que frequência cardíaca em musculação e intervalado" não está no resumo nem achei no texto da revisão [secundário].

**Fitbod, Hevy e Strong (musculação)**
- Fitbod dá a cada músculo uma recuperação de 0 a 100%, estimada pelas séries, repetições e carga; até 7 dias para recuperar; monta o treino com os músculos mais descansados; dá para ajustar à mão [confirmado] ([Fitbod, recuperação](https://help.fitbod.me/hc/en-us/articles/360006269014-Muscle-Recovery)).
- Hevy: séries por músculo na semana, mês ou ano; mapa do corpo dos últimos 7 dias; recordes por exercício (maior carga, 1RM estimado, melhor série, volume); relatório do mês e do ano [confirmado] ([Hevy, estatísticas](https://help.hevyapp.com/hc/en-us/articles/35702030346903-Hevy-Statistics-Explained-Track-Your-Training-Progress-and-Muscle-Growth); [Hevy, relatório do mês](https://www.hevyapp.com/features/monthly-report/)).
- Strong: recordes e a evolução da carga por exercício [não confirmado nesta sessão].

**Cronometer, Noom e MyFitnessPal (comida)**
- Cronometer põe meta para cada micronutriente pela referência americana (DRI) por idade e sexo, com teto (UL); avisa que para alguns nutrientes a base tem poucos dados e o consumo pode parecer menor do que é [confirmado] ([Cronometer, DRIs](https://support.cronometer.com/hc/en-us/articles/360038286012-Mobile-Dietary-Reference-Intakes-DRIs)).
- Noom separa alimentos pela densidade calórica (menos de 1 kcal/g é o grupo mais leve) e sugere uma proporção entre os grupos; o estudo sobre isso é da própria empresa [confirmado / secundário] ([Noom](https://www.noom.com/support/faqs/using-the-app/logging-and-tracking/food-and-water/2025/10/how-nooms-food-color-system-works/); [PMC8160976](https://pmc.ncbi.nlm.nih.gov/articles/PMC8160976)).
- MyFitnessPal mostra a divisão de macros **de cada refeição** e permite metas diferentes por dia da semana (pago); meta de macro **por refeição** não achei em fonte oficial [confirmado] ([MFP, macros por refeição](https://support.myfitnesspal.com/hc/en-us/articles/360032625151-Macros-By-Meal); [MFP, Premium](https://support.myfitnesspal.com/hc/en-us/articles/360032625951-what-are-the-features-of-myfitnesspal-premium)).

### Opinião

- O que os apps fazem melhor que o profissional: **dado contínuo** (tendência, gasto, volume por semana). O que fazem pior: **explicar e decidir**. O Strava admite que só a forma física não basta; o Athlete Intelligence fica vago por não saber a meta. A Dani sabe a meta: esse é o espaço.
- Recuperação muscular em % (Fitbod) e recuperação do corpo (WHOOP) parecem precisas, mas a do Fitbod é estimada só pelo treino, e a do WHOOP precisa de pulseira. Sem relógio, o Toada tem `disposicao`, `dor_muscular`, `sono` e as séries: dá para dizer "peito descansado, pernas ainda cansadas" **como estimativa**, sem porcentagem.
- A carga por esforço × minutos é a melhor escolha para o Toada: funciona sem relógio, para musculação, corrida e bike.

---

## 4. Evidência sobre o que ajuda a decidir e a manter o hábito

### Fato

- **Auto-monitoramento:** revisão de 22 estudos achou associação consistente entre registrar (comida, exercício, peso) e perder peso, mas com evidência fraca pela qualidade dos estudos [confirmado] ([Burke e outros, 2011](https://pubmed.ncbi.nlm.nih.gov/21185970/)).
- **Digital:** revisão de 39 ensaios: mais registro digital associado a mais perda de peso em 74% das vezes; poucos programas tiveram registro em 75% ou mais dos dias; o digital teve mais adesão que o papel em 21 de 34 comparações [confirmado] ([Patel e outros, 2021, Obesity](https://pubmed.ncbi.nlm.nih.gov/33624440/), resumo oficial; [BVS](https://busqueda.bvsalud.org/portal/resource/es/mdl-33624440)).
- **Técnicas de mudança de comportamento:** em 122 avaliações, o auto-monitoramento foi a técnica que mais explicou a diferença entre estudos (13%); juntar auto-monitoramento com outra técnica de autorregulação (meta, retorno sobre o desempenho, rever a meta) deu efeito maior (0,42 contra 0,26) [confirmado] ([Michie e outros, 2009](https://pubmed.ncbi.nlm.nih.gov/19916637/)).
- **Acompanhar o progresso:** 138 experimentos (19.951 pessoas): estimular a pessoa a acompanhar o progresso aumenta o acompanhamento (d = 1,98) e a chance de chegar ao objetivo (d = 0,40); o efeito é maior quando o registro fica **gravado** ou é compartilhado [confirmado] ([Harkin e outros, 2016](https://pubmed.ncbi.nlm.nih.gov/26479070/), resumo oficial: d = 1,98 [IC 1,71 a 2,24] e d = 0,40 [IC 0,32 a 0,48]; [texto](https://eprints.whiterose.ac.uk/id/eprint/87431/)).
- **Pesar-se:** meta-análise: pesar-se dentro de um programa com outras ações deu cerca de 3,3 kg a mais de perda; pesar-se sozinho não teve efeito; diário e menos que diário deram resultado parecido [confirmado] ([Madigan e outros, 2015](https://pmc.ncbi.nlm.nih.gov/articles/PMC4546162); [errata](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC4815132/)).
- **O peso oscila:** em 80 adultos, o peso subiu no fim de semana e caiu nos dias úteis [confirmado] ([Orsama e outros, 2014](https://pubmed.ncbi.nlm.nih.gov/24504358/)). Variar 1 kg entre dias seguidos é comum [secundário].
- **Meta em faixa:** quem tinha meta em faixa (perder 2 a 4 libras na semana, cerca de 1 a 2 kg) retomou a meta mais do que quem tinha um número só (perder 3 libras) [confirmado no resumo] ([Scott e Nowlis, 2013](https://profiles.wustl.edu/en/publications/the-effect-of-goal-specificity-on-consumer-goal-reengagement/)). No programa de perda de peso, mais gente se reinscreveu, **sem diferença no peso perdido** [secundário: nota da universidade, não o artigo, que é pago] ([WashU, 2013](https://source.washu.edu/2013/06/why-is-it-easier-to-lose-24-pounds-rather-than-3-pounds/)). O "2 a 4 libras" é o exemplo do estudo, não uma faixa para o Toada (a faixa segura fica em `ciencia.md`).
- **Sequência:** quebrar uma sequência reduz um pouco a motivação (já em `design.md`) [secundário].
- **Risco com transtorno alimentar:**
  - 493 universitários: usar contador de calorias e de exercício se associou a sintomas de transtorno; o de exercício se destacou [confirmado no resumo] ([Simpson e Mazzeo, 2017](https://pubmed.ncbi.nlm.nih.gov/28214452/)).
  - 105 pessoas com transtorno que usavam MyFitnessPal: 73% dos que contavam calorias disseram que o app contribuiu para os sintomas [confirmado no resumo] ([Levinson e outros, 2017](https://pubmed.ncbi.nlm.nih.gov/28843591/)).
  - Experimentos com pessoas sem sintomas não acharam causa [secundário] ([Center for Research](https://www.center4research.org/fitness-tracking-apps-eating-disorders/)).
  - Entrevistas com 24 mulheres com transtorno: os apps pioram pelo foco em números, pelo uso em excesso e por certos tipos de retorno ("ganhou", "perdeu") [confirmado no resumo] ([Eikey, 2021](https://pmc.ncbi.nlm.nih.gov/articles/PMC8485346)).

### Opinião

- O que a evidência pede: **mostrar o progresso com o registro gravado**, ligar o que a pessoa faz a uma meta e devolver um retorno que leve a uma decisão ("esta semana, mais proteína no café"). É o desenho do `resumo_semana` com `proposta`.
- Tendência e faixa servem para **não reagir ao número do dia**. As duas reduzem o motivo de ansiedade, embora não haja estudo direto que prove menos ansiedade (já dito em `design.md`).
- Números são ferramenta, não fim. Para quem tem sinal de risco, tirar os números é proteção; isso já está em `ia.md`.

---

## 5. O que mostrar diferente de 14 a 17 anos e com alerta de transtorno alimentar

### Fato

- A Academia Americana de Pediatria (2016) pede para pais e profissionais **não incentivarem dieta**, nem pular
  refeição, nem falar do peso do adolescente; recomenda focar em comer bem, se mexer e fazer refeições em família. Fazer
  dieta se associou a 2 vezes mais risco de excesso de peso e 1,5 vez mais compulsão [secundário]. O resumo oficial
  confirma o foco no estilo de vida, e não no peso [confirmado no resumo]
  ([Golden e outros, 2016, PubMed](https://pubmed.ncbi.nlm.nih.gov/27550979/);
  [Golden e outros, 2016, cópia](https://renaissance.stonybrookmedicine.edu/sites/default/files/Preventing%20Obesity%20and%20Eathing%20Disorders%202016.pdf);
  [Stanford](https://med.stanford.edu/news/all-news/2016/08/new-guidelines-offer-one-approach-to-prevent-teen-obesity-eating-disorders.html)).
- Projeto EAT: em meninas, pesar-se com frequência previu mais comportamento alimentar de risco e compulsão 5 anos
  depois; em meninos, não. A medida foi uma frase ("eu me peso muito"), não a contagem [confirmado no resumo]
  ([Neumark-Sztainer e outros, 2006](https://experts.umn.edu/en/publications/self-weighing-in-adolescents-helpful-or-harmful-longitudinal-asso/)).
- Comentários e provocações sobre peso, inclusive da família, se associam a transtorno alimentar em jovens
  [confirmado no resumo] ([PMC8076340](https://pmc.ncbi.nlm.nih.gov/articles/PMC8076340)).
- O Garmin deixa **pausar** as métricas em doença ou lesão; o Gentler Streak esconde a linha do tempo em doença (já em
  `design.md`). Os dois mostram que "parar de mostrar" é prática existente [confirmado].

### Opinião

- **De 14 a 17:** o que já está em `arvore.md` fica (peso só em E2, nunca no resumo, sem peso-alvo, sem gordura em
  destaque). Eu acrescentaria: sem calorias como primeiro número (o Hoje mostra proteína, refeições feitas, água e
  "comeu o suficiente para treinar?"); sem gasto adaptativo (ele exige pesagem frequente); medidas do corpo só se o
  adolescente pedir; força e corrida como "você contra você mesmo", nunca contra outros.
- **Com `alerta_seguranca` de transtorno alimentar:** sem calorias, macros, peso, tendência, cintura, gordura, gasto e
  "calorias do treino". Fica: refeições feitas (sim ou não, por horário), água, constância do treino como hábito, sono e
  disposição. Se a pessoa abrir E2, ela vê o motivo da pausa e o contato do profissional, não os números.

---

## A tabela: cada informação

Legenda da coluna "14 a 17": **Igual**, **Sem** (não aparece), **Muda** (explicado). "TA" = com `alerta_seguranca`
por transtorno alimentar.

### Peso e corpo

| Informação | A pergunta que responde | Quem mostra hoje | Evidência ou risco | Lugar no Toada | Dados | 14 a 17 |
| --- | --- | --- | --- | --- | --- | --- |
| Tendência de peso com o ritmo por semana ("−0,4 kg/semana") | Estou perdendo (ou ganhando) de verdade? | MacroFactor, Happy Scale; nutricionista no retorno | Peso oscila ~1 kg/dia e sobe no fim de semana (Orsama 2014). Risco com TA | E, E2 | `peso_tendencia`, `peso` | Só em E2, sem ritmo de perda. TA: sem |
| Peso do dia ao lado da tendência, com o porquê da diferença ("sal, carboidrato, ciclo") | Por que a balança subiu hoje se fiz tudo certo? | MacroFactor (parcial) | Explicar reduz a reação ao número do dia (opinião; sem estudo) | E2 | `peso`, `peso_tendencia`, `sodio_dia`, `ciclo_menstrual` | Muda: sem número em destaque. TA: sem |
| Ritmo atual contra a faixa segura (0,5 a 1% do peso por semana) | Estou indo rápido demais ou devagar demais? | MacroFactor; nutricionista | Faixas de `ciencia.md`; meta em faixa mantém a pessoa (Scott e Nowlis 2013) | E2, C8 | `peso_tendencia`, `ritmo_objetivo` | Sem. TA: sem |
| Cintura ao longo do tempo | Estou perdendo gordura da barriga, mesmo se o peso parou? | Nutricionista e profissional de EF (avaliação) | Medida simples; ligada a risco de saúde (NICE) | E2 | `cintura` | Só se pedir. TA: sem |
| Cintura pela altura, com a faixa (0,4 a 0,49; 0,5 a 0,59; 0,6 ou mais) | Meu risco de saúde está melhorando? | NICE (orientação), poucos apps | Recomendado pelo NICE para adultos com IMC abaixo de 35 [confirmado] (NG246, 1.9.5 e 1.9.14) | E2 | `cintura`, `altura`, novo: `cintura_altura` | Sem (faixa adulta). TA: sem |
| Peso e cintura juntos ("peso parado, cintura −2 cm") | Estou trocando gordura por músculo? | Profissional de EF na reavaliação | Opinião: é a pergunta mais comum de quem treina força | E2, `resumo_semana` | `peso_tendencia`, `cintura` | Sem. TA: sem |
| Gordura estimada, sempre como estimativa e com a margem | Quanto do meu peso é gordura? | Nutricionista (dobras, bioimpedância); apps raramente | Fórmula da Marinha erra ~3 a 4 pontos (`ciencia.md`) | E2 | `gordura_estimada`, `gordura_informada` | Sem destaque (já em `arvore.md`). TA: sem |
| Massa magra ao longo do tempo | Estou mantendo músculo enquanto perco peso? | Nutricionista com bioimpedância | Depende da gordura estimada; erro somado (opinião) | E2 | `massa_magra` | Sem. TA: sem |
| Peso antes e depois do treino longo | Quanto suor perdi e quanto beber? | Nutricionista esportivo | Não perder mais de 2% do peso (`ciencia.md`) | T5, T4 | `peso_antes_depois` | Igual (é hidratação). TA: sem o peso; só "beba X" |

### Comida e água

| Informação | A pergunta que responde | Quem mostra hoje | Evidência ou risco | Lugar no Toada | Dados | 14 a 17 |
| --- | --- | --- | --- | --- | --- | --- |
| Calorias do dia contra a meta, como faixa | Posso comer mais hoje? | Todos os apps de comida | Auto-monitoramento ajuda (Burke 2011); risco com TA (Levinson 2017) | H, C | `consumo_dia`, `meta_calorias` | Muda: não é o primeiro número; nunca déficit. TA: sem |
| Proteína do dia contra a meta | Comi proteína suficiente para o treino? | MacroFactor, MFP; nutricionista | 1,4 a 2,0 g/kg/dia (ISSN) | H, C | `consumo_dia`, `meta_proteina` | Igual (com teto menor, Q-066). TA: sem número; "teve proteína no almoço?" |
| Proteína por refeição | Distribuí bem a proteína no dia? | Nutricionista (metas por refeição); MFP mostra divisão por refeição | ~0,25 g/kg por refeição, a cada 3 a 4 h (ISSN) | C, C6 | `item_refeicao`, novo: `meta_proteina_refeicao` | Igual. TA: sem número |
| Carboidrato e gordura do dia | Estou equilibrando a comida? | MacroFactor, MFP | Gordura não abaixo de 20% (`ciencia.md`) | C | `consumo_dia`, `meta_carboidrato`, `meta_gordura` | Igual, em segundo plano. TA: sem |
| Gasto estimado ao longo do tempo, com a mudança da semana e o motivo | Minha meta está certa? Por que ela mudou? | MacroFactor | Firma em 14 a 30 dias; registro incompleto engana | C8, tela nova "Gasto estimado" | `gasto_estimado`, `historico_metas` | Sem (exige pesagem). TA: sem |
| De onde veio cada meta | Por que esse número e não outro? | MacroFactor (explica), nutricionista | Explicar é parte do retorno (opinião) | C8, tela nova "Por que este número" | `historico_metas`, `meta_*` | Igual, sem fala de déficit. TA: sem |
| Média da semana contra a meta (não o dia) | Fui bem na semana, mesmo com um dia ruim? | MacroFactor | Tendência; tira o peso do dia isolado (opinião) | E5, `resumo_semana` | `consumo_dia`, `aderencia` | Igual sem calorias; proteína e refeições feitas. TA: sem números |
| Dias dentro da faixa na semana | Estou sendo constante na comida? | Poucos apps | Meta em faixa (Scott e Nowlis 2013) | E, E5 | `aderencia` | Igual. TA: só "refeições feitas" |
| Refeições feitas por horário | Estou pulando refeição? | Nutricionista (plano por horário) | AAP: não pular refeição na adolescência | C, H | `refeicao`, `como_come_hoje` | Igual, com destaque. TA: fica (é o principal) |
| Ideias de refeição com trocas | O que como no lugar disso? | Nutricionista (substituições); Noom (grupos) | Trocas ajudam a montar refeição; complexidade atrapalha (Khan 2017) | Tela nova "Ideias de refeição" | `alimentos_frequentes`, `restricoes`, `nao_gosta`, novo: `troca_alimento` | Igual, sem foco em calorias. TA: só ideias, sem números |
| Fibra do dia | Estou comendo verdura, fruta e grão suficientes? | Cronometer, MacroFactor | DRI; base tem falhas (Cronometer) | C | `consumo_dia` (fibra) | Igual. TA: sem número |
| Sódio do dia, como estimativa | Estou exagerando no sal? | Cronometer; nutricionista | OMS menos de 2 g/dia (`ciencia.md`) | C7 | `sodio_dia` | Igual. TA: igual (não é número de corpo) |
| Micronutrientes da semana (ferro, cálcio, vitamina D) | Estou faltando algum nutriente? | Cronometer | Base incompleta pode mostrar falta que não existe (Cronometer) | Tela nova "Nutrientes da semana" (opinião: só no Modo profissional) | novo: `nutrientes_semana` | Sem. TA: sem |
| Alimentos que mais pesam nas calorias | De onde vêm as calorias que eu não percebo? | MFP (relatórios), Cronometer | Gordura escondida: foto erra ~30 g (`concorrentes.md`) | E5, C | `item_refeicao`, `alimentos_frequentes` | Sem. TA: sem |
| Confiança e faixa do número da foto | Posso confiar nesse ~650 kcal? | Poucos apps | Foto erra para menos, 252 a 345 kcal (`concorrentes.md`) | C3 | `confianca_estimativa` | Igual. TA: sem número |
| Água do dia, meta e o motivo | Bebi o suficiente para o treino e o calor de hoje? | Apps de água; nutricionista esportivo | Faixas de `ciencia.md` | H, C7 | `registro_agua`, `meta_agua`, `clima_dia` | Igual. TA: igual |

### Musculação

| Informação | A pergunta que responde | Quem mostra hoje | Evidência ou risco | Lugar no Toada | Dados | 14 a 17 |
| --- | --- | --- | --- | --- | --- | --- |
| Carga e repetições por exercício ao longo do tempo | Estou ficando mais forte? | Hevy, Strong, Fitbod; ficha do profissional | Sobrecarga progressiva (ACSM 2009) | T8, E3 | `serie` | Igual |
| O que fiz da última vez | Que carga uso agora? | Hevy, Strong | Base da progressão dupla (`ciencia.md`) | T3 | `serie` | Igual |
| Por que a carga sugerida subiu ou não | Por que hoje é mais pesado? | Fitbod (parcial); profissional | Explicar a progressão (opinião) | T2, T3 | `plano_musculacao`, `serie` | Igual |
| Recordes recentes | O que conquistei? | Hevy, Strong | Retorno positivo é técnica de mudança de comportamento (Michie 2009) | T4, E, E3 | `recordes`, `marcos` | Igual, sem carga máxima |
| Carga máxima estimada (1RM) | Quanto eu levantaria uma vez? | Hevy, Fitbod | Erro maior acima de 10 repetições (`ciencia.md`) | E3, T8 | `carga_maxima_estimada` | Sem (sem teste de carga máxima, `ciencia.md`) |
| Séries por músculo na semana, contra a faixa 10 a 20 | Estou treinando cada músculo o suficiente? | Hevy, Fitbod | Volume e hipertrofia (Schoenfeld 2017) | T, E3, tela nova "Músculos da semana" | `volume_semana_musculo` | Igual, faixa menor (opinião) |
| Músculos descansados e cansados, como estimativa | O que posso treinar hoje? | Fitbod (0 a 100%) | Estimativa só pelo treino; % passa falsa precisão (opinião) | T2, tela nova "Músculos da semana" | `volume_semana_musculo`, `dor_muscular` | Igual |
| A fase do ciclo e a próxima semana leve | Até quando faço este treino? Quando descanso? | Profissional (periodização) | Periodização ajuda força, não massa (Moesgaard 2022) | T9, tela nova "O ciclo do treino" | `plano_musculacao`, novo: `fase_ciclo` | Igual, progressão mais lenta |
| Tempo e constância do treino | Estou indo nos dias que planejei? | Todos | Constância por semana, não sequência (`design.md`) | T, E | `constancia`, `sessao_treino` | Igual, em primeiro lugar |
| Como foi o treino (1 a 5) ao longo do tempo | Estou aguentando ou cansando demais? | Poucos apps | sRPE (Haddad 2017) | E5 | `sessao_treino` | Igual |

### Corrida e bike

| Informação | A pergunta que responde | Quem mostra hoje | Evidência ou risco | Lugar no Toada | Dados | 14 a 17 |
| --- | --- | --- | --- | --- | --- | --- |
| Plano da semana com o volume total | O que faço cada dia e quanto no total? | Runna, Strava | Runna mostra a quilometragem da semana | T, T9 | `plano_corrida`, `plano_bike` | Igual |
| Volume por semana contra as últimas 4 | Estou aumentando rápido demais? | Strava, Garmin | Treino >10% maior que o maior em 30 dias aumenta lesão (Frandsen 2025, `ciencia.md`) | E4, T5 | `volume_semana_corrida`, `volume_semana_bike` | Igual, saltos menores |
| Maior treino dos últimos 30 dias e o limite de hoje | Quanto posso correr no longão? | Ninguém mostra assim (opinião) | Mesmo estudo | T5, T9 | `atividade_corrida`, novo: `maior_30_dias` | Igual |
| Carga da semana por esforço × minutos | Treinei pesado ou leve esta semana? | Strava (esforço relativo), Garmin, WHOOP | sRPE válido (Haddad 2017); a razão aguda/crônica é contestada (Impellizzeri 2020) | E, E4, tela nova "Carga e descanso" | `atividade_*`, `sessao_treino`, novo: `carga_sessao` | Igual, sem "risco de lesão" como número |
| Divisão leve, moderado, forte | Estou fazendo só treino forte? | Garmin ("falta aeróbico forte"); pedido no Runna | Garmin separa a carga por tipo | E4 | `atividade_corrida` (tipo, esforço) | Igual |
| Ritmo ou velocidade nos treinos parecidos | Estou mais rápido no mesmo esforço? | Strava, Garmin | Comparação com a própria história (opinião) | E4 | `ritmo_corrida`, `atividade_*` | Igual |
| Contagem para a prova | Faltam quantas semanas? Estou no caminho? | Runna | Plano por fases | T9, H | `evento_alvo`, `plano_corrida` | Igual |
| Preparo do dia: água, sal, comida antes | O que faço antes da corrida de hoje? | Ninguém (`concorrentes.md`) | `ciencia.md`, seções 6 e 7 | T5 | `meta_agua`, `sugestao_sal`, `clima_dia` | Muda: sem sal (Q-066) |

### Recuperação, hábito e relatórios

| Informação | A pergunta que responde | Quem mostra hoje | Evidência ou risco | Lugar no Toada | Dados | 14 a 17 |
| --- | --- | --- | --- | --- | --- | --- |
| Sono e disposição da semana | Estou descansando o suficiente para treinar? | WHOOP, Garmin, Oura (com aparelho) | Linha de base da própria pessoa (WHOOP) | E5, H | `sono`, `qualidade_sono`, `disposicao` | Igual |
| Pronto para treinar hoje, como frase ("dormiu pouco; treino mais leve") | Treino forte ou leve hoje? | WHOOP (0 a 100%), Garmin | Sem relógio, só como estimativa (opinião) | H, T2 | `sono`, `disposicao`, `dor_muscular`, `carga_sessao` (novo) | Igual |
| Constância da semana e do mês | Estou mantendo o hábito? | Gentler Streak, Strava | Quebrar sequência desmotiva (`design.md`) | E | `constancia` | Igual, em primeiro |
| Resumo da semana com uma proposta | O que mudo na semana que vem? | Nutricionista e profissional no retorno; Strava (atividade) | Auto-monitoramento + retorno + rever meta (Michie 2009) | E, E5 | `resumo_semana`, `proposta` | Igual, sem peso |
| Retorno do mês: antes e depois, o que mudou, o que vem | Valeu o mês? O que o próximo muda? | Nutricionista e profissional (reavaliação); Hevy (relatório do mês) | Registro gravado aumenta o efeito (Harkin 2016) | Tela nova "Retorno do mês" (E5) | `resumo_semana`, `marcos`, `peso_tendencia`, `recordes`, `constancia` | Igual, sem peso nem corpo |
| Testes repetidos (flexões, prancha, caminhada ou 1 km) | Melhorei de verdade desde o começo? | Profissional de EF (avaliação física) | Avaliação e reavaliação são parte da profissão (CONFEF, ACSM) | Tela nova "Testes" (E) | novo: `teste_fisico` | Igual, sem carga máxima |
| Marcos | O que já conquistei? | Strava, Hevy | Retorno positivo (Michie 2009) | E, T4 | `marcos` | Igual, sem marco de peso |
| Mudanças de meta com o porquê | O que mudou e por quê? | MacroFactor; nutricionista | Transparência (`dados.md`) | C8 | `historico_metas` | Igual, sem déficit |
| Relatório para levar ao profissional | O que mostro ao meu nutricionista ou médico? | Cronometer, MFP (exportar) | Opinião: o Toada indica profissional (`ia.md`) | V10 ou tela nova "Levar ao profissional" | todos, com escolha da pessoa | Muda: o adolescente escolhe; o responsável não vê sem ele querer |
| Ciclo menstrual ligado ao peso e à disposição | Por que estou mais pesada ou cansada esta semana? | Apps de ciclo; poucos de treino | Explicação do peso do dia (`dados.md`) | E2, H | `ciclo_menstrual` | Igual, nunca ligado a meta de peso |

---

## Telas novas que a pesquisa sugere

**Opinião, sem decidir.** Todas precisariam entrar primeiro em `docs/fluxo/` com DEC nova. Cada uma diz a pergunta
que responde e onde poderia ficar (nível 2, para cumprir a regra 4 de `arvore.md`).

1. **"Por que este número"** (passo a partir de qualquer número: meta, gasto, tendência, carga sugerida). Responde
   "de onde veio isso?". Mostra a conta em palavras, os dados usados e a última mudança. Hoje isso está espalhado em C8
   e na conversa. Seria uma tela de passo, como C3, sem contar nível.
2. **"Gasto estimado"** (E ou C8). Responde "minha meta está certa?". A linha do gasto ao longo das semanas, quanto
   mudou e por quê ("você comeu ~2.100 e a tendência caiu 0,3 kg"). Só 18 ou mais; sem TA.
3. **"Ideias de refeição do dia"** (C). Responde "o que eu como hoje?". Ideias por horário, com trocas da mesma
   família, respeitando `restricoes` e `nao_gosta`. No **Modo profissional**, a mesma tela vira o **plano alimentar com
   substituições**, assinado pelo nutricionista.
4. **"Músculos da semana"** (T ou E3). Responde "treinei cada músculo o suficiente?" e "o que está descansado?". Séries
   por músculo contra a faixa e o estado estimado de cada um, sem porcentagem.
5. **"O ciclo do treino"** (T9 ampliada ou T10). Responde "até quando faço este treino?". A fase, a semana dentro do
   ciclo, a próxima semana leve e a data da troca, com o porquê.
6. **"Carga e descanso"** (E4 ampliada). Responde "treinei demais esta semana?". Esforço × minutos por semana, juntando
   musculação, corrida e bike, contra as 4 semanas anteriores; e o maior treino dos últimos 30 dias.
7. **"Retorno do mês"** (dentro de E5). Responde "valeu o mês?". Como o retorno do nutricionista: medidas no começo e no
   fim, força, corrida, constância, o que foi difícil, o que muda (uma `proposta`).
8. **"Testes"** (E). Responde "melhorei desde o começo?". Testes simples, repetidos a cada 8 a 12 semanas, e a
   comparação com o teste anterior.
9. **"Levar ao profissional"** (V10 ou E5). Responde "o que eu mostro na consulta?". Um resumo que a pessoa escolhe e
   baixa ou compartilha, com as estimativas marcadas como estimativa.
10. **"Nutrientes da semana"** (C). Responde "falta algum nutriente?". Eu deixaria só no Modo profissional, porque a
    base de alimentos brasileira tem falhas e o número pode assustar sem motivo.

---

## O que não mostrar (e por quê)

### Fato que sustenta

- Foco em números piora sintomas em quem tem transtorno alimentar (Eikey 2021; Levinson 2017).
- Pesar-se muito previu comportamento de risco em meninas adolescentes (Neumark-Sztainer 2006).
- A razão de carga aguda e crônica não prova que prevê lesão (Impellizzeri 2020).
- A foto erra as calorias para menos (`concorrentes.md`); a fórmula da Marinha erra 3 a 4 pontos (`ciencia.md`).

### Opinião: a lista

1. **O peso do dia como número principal.** Ele oscila por água e sal; a tendência responde melhor.
2. **"Calorias queimadas" do treino como crédito para comer mais.** O cálculo de MET é fraco para musculação, e a
   ideia de "compensar" é um dos sinais de risco de `ia.md`. O MacroFactor também não usa o gasto do relógio.
3. **Julgamento de alimento como "bom" ou "ruim".** O retorno de "ganhou" e "perdeu" aparece como gatilho em quem tem
   transtorno (Eikey 2021).
4. **Previsão de data para chegar ao peso-alvo** para quem ainda não tem 3 semanas de dados; e nunca de 14 a 17.
5. **"Risco de lesão" como número ou porcentagem.** Não há base para isso; o Toada mostra só "aumentou mais que o
   normal".
6. **Recuperação em porcentagem sem aparelho.** Passa uma precisão que não existe.
7. **Carga máxima estimada de 14 a 17 anos** e teste de carga máxima em qualquer idade.
8. **IMC como rótulo** ("sobrepeso"). Não é pedido em `dados.md`; para adulto, a cintura pela altura diz mais.
9. **Comparação com outras pessoas** (ranking, "você está acima da média"). A comparação útil é com a própria história.
10. **Sequência de dias seguidos.** Já decidido em DEC-027; a constância por semana fica.
11. **Antes e depois do corpo.** Proibido pelo CFN (`regulacao.md`) e sem fotos de 14 a 17.
12. **Micronutrientes como "falta"** sem base de alimentos confiável.
13. **Qualquer número de comida ou corpo com `alerta_seguranca` de transtorno alimentar.** Ficam só hábitos.
14. **Número exato da foto.** Sempre "~" e a faixa (DEC-019).

---

## Fontes

Todas consultadas em 19/11/2026.

**Evidência sobre registro, retorno e metas**
- Burke, Wang e Sevick, 2011. Self-monitoring in weight loss. https://pubmed.ncbi.nlm.nih.gov/21185970/
- Patel, Wakayama e Bennett, 2021. Self-Monitoring via Digital Health in Weight Loss Interventions. Obesity 29(3). https://busqueda.bvsalud.org/portal/resource/es/mdl-33624440
- Michie e outros, 2009. Effective techniques in healthy eating and physical activity interventions. https://pubmed.ncbi.nlm.nih.gov/19916637/
- Harkin e outros, 2016. Does Monitoring Goal Progress Promote Goal Attainment? https://eprints.whiterose.ac.uk/id/eprint/87431/
- Madigan e outros, 2015. Is self-weighing an effective tool for weight loss? https://pmc.ncbi.nlm.nih.gov/articles/PMC4546162 e errata https://www.ncbi.nlm.nih.gov/pmc/articles/PMC4815132/
- Orsama e outros, 2014. Weight rhythms. https://pubmed.ncbi.nlm.nih.gov/24504358/
- Scott e Nowlis, 2013. The Effect of Goal Specificity on Consumer Goal Reengagement. https://profiles.wustl.edu/en/publications/the-effect-of-goal-specificity-on-consumer-goal-reengagement/

**Risco e adolescentes**
- Simpson e Mazzeo, 2017. Calorie counting and fitness tracking technology. https://pubmed.ncbi.nlm.nih.gov/28214452/
- Levinson, Fewell e Brosof, 2017. My Fitness Pal calorie tracker usage in the eating disorders. https://pubmed.ncbi.nlm.nih.gov/28843591/
- Eikey, 2021. Effects of diet and fitness apps on eating disorder behaviours. https://pmc.ncbi.nlm.nih.gov/articles/PMC8485346
- Center for Research (resumo de estudos). https://www.center4research.org/fitness-tracking-apps-eating-disorders/
- Golden, Schneider e Wood, 2016 (AAP). Preventing Obesity and Eating Disorders in Adolescents. https://renaissance.stonybrookmedicine.edu/sites/default/files/Preventing%20Obesity%20and%20Eathing%20Disorders%202016.pdf e https://med.stanford.edu/news/all-news/2016/08/new-guidelines-offer-one-approach-to-prevent-teen-obesity-eating-disorders.html
- Neumark-Sztainer e outros, 2006. Self-weighing in adolescents. https://experts.umn.edu/en/publications/self-weighing-in-adolescents-helpful-or-harmful-longitudinal-asso/
- Projeto EAT, provocação sobre peso. https://pmc.ncbi.nlm.nih.gov/articles/PMC8076340

**Profissionais e diretrizes**
- CFN, Resolução 600/2018. https://cfn.org.br/wp-content/uploads/resolucoes/Res_600_2018.htm
- CONFEF, Resolução 046/2002. https://www.legisweb.com.br/legislacao/?id=98644
- Academy of Nutrition and Dietetics, Nutrition Care Process. https://www.eatrightpro.org/practice/nutrition-care-process/ncp-overview/nutrition-monitoring-and-evaluation
- ACSM Guidelines, 12ª edição (trecho). https://acsm.org/wp-content/uploads/2025/03/GETP12_excerpt.pdf
- NICE NG246, cintura pela altura. https://www.nice.org.uk/guidance/NG246/chapter/Identifying-and-assessing-overweight-obesity-and-central-adiposity
- Jäger e outros, 2017 (ISSN). Protein and exercise. https://pubmed.ncbi.nlm.nih.gov/28642676/
- Khan e outros, 2017. Food Exchange List. https://www.ncbi.nlm.nih.gov/pmc/articles/PMC5673747/
- Moesgaard e outros, 2022. Periodization. https://pubmed.ncbi.nlm.nih.gov/35044672/

**Carga de treino**
- Foster e outros, 2001. A new approach to monitoring exercise training. https://pubmed.ncbi.nlm.nih.gov/11708692/
- Haddad e outros, 2017. Session-RPE Method. https://www.ncbi.nlm.nih.gov/pmc/articles/PMC5673663/
- Impellizzeri e outros, 2020. ACWR. https://pmc.ncbi.nlm.nih.gov/articles/PMC7534938
- Editorial 2021, ACWR. https://www.ncbi.nlm.nih.gov/pmc/articles/PMC8138569/

**Apps (documentação oficial)**
- MacroFactor: https://help.macrofactorapp.com/en/articles/26-how-should-i-interpret-changes-to-my-energy-expenditure ; https://macrofactor.com/expenditure-v3/ ; https://macrofactor.com/macrofactors-algorithms-and-core-philosophy/
- Strava: https://support.strava.com/en-us/articles/15402032-how-fitness-freshness-is-calculated ; https://support.strava.com/hc/en-us/articles/216918477-Fitness-Freshness ; https://support.strava.com/hc/en-us/articles/26786795557005-Athlete-Intelligence-on-Strava
- T3 (análise do Athlete Intelligence): https://www.t3.com/us/active/strava-athlete-intelligence-i-tried
- Runna: https://support.runna.com/en/articles/10473504-guide-to-key-runna-features
- Garmin: https://www8.garmin.com/manuals/webhelp/GUID-7AD1A592-9044-4D84-9688-7B5209F85BFF/EN-US/GUID-AEDB0872-C5A1-4378-86D5-2239734B59E8.html ; https://www8.garmin.com/manuals-apac/webhelp/forerunner965/EN-SG/GUID-8224236E-D732-45DA-BE5B-620E9F0D370F-3127.html
- WHOOP: https://www.whoop.com/thelocker/how-does-whoop-recovery-work-101/
- Fitbod: https://help.fitbod.me/hc/en-us/articles/360006269014-Muscle-Recovery
- Hevy: https://help.hevyapp.com/hc/en-us/articles/35702030346903-Hevy-Statistics-Explained-Track-Your-Training-Progress-and-Muscle-Growth ; https://www.hevyapp.com/features/monthly-report/
- Cronometer: https://support.cronometer.com/hc/en-us/articles/360038286012-Mobile-Dietary-Reference-Intakes-DRIs
- Noom: https://www.noom.com/support/faqs/using-the-app/logging-and-tracking/food-and-water/2025/10/how-nooms-food-color-system-works/ ; estudo da empresa https://pmc.ncbi.nlm.nih.gov/articles/PMC8160976
- MyFitnessPal: https://support.myfitnesspal.com/hc/en-us/articles/360032625151-Macros-By-Meal ; https://support.myfitnesspal.com/hc/en-us/articles/360032625951-what-are-the-features-of-myfitnesspal-premium

**Documentos do próprio projeto:** `docs/fluxo/arvore.md`, `jornadas.md`, `dados.md`, `ia.md`;
`docs/pesquisa/design.md`, `concorrentes.md`, `ciencia.md`, `regulacao.md`; `docs/design/voz.md`.

---

## Questões abertas para o Jean

> **Fechamento da Fase 2 (21/11/2026):** todas as questões abaixo já foram respondidas (a decisão de cada uma está na
> tabela "Respondidas" de [questoes-abertas.md](../questoes-abertas.md)) ou viraram tarefas do Jean. Ficam aqui como
> registro da pesquisa.

1. **Q-108 "Por que este número":** vale ser uma tela de passo acessível de qualquer número, ou fica só na conversa com a
   Dani?
2. **Q-109 Gasto estimado visível:** a pessoa vê o gasto calculado (como no MacroFactor) ou só a meta que sai dele?
3. **Q-110 Meta de proteína por refeição:** entra como meta ou só como comentário da Dani?
4. **Q-111 Ideias de refeição com trocas:** entra fora do Modo profissional? Onde fica o limite com a prescrição do
   nutricionista (tarefa jurídica, DEC-036)?
5. **Q-112 Retorno do mês:** vira tela própria em E5 ou é só um `resumo_semana` maior a cada 4 semanas?
6. **Q-113 Testes repetidos:** quais testes (flexões, prancha, caminhada de 1 km, cintura) e de quanto em quanto tempo? Isso
   esbarra na avaliação física do CONFEF (tarefa jurídica)?
7. **Q-114 Carga por esforço × minutos:** criar `carga_sessao` em `dados.md` e mostrar a comparação com as 4 semanas
   anteriores?
8. **Q-115 Cintura pela altura com faixa:** mostrar a faixa do NICE para adultos, sabendo que ela é criticada para pessoas
   baixas?
9. **Q-116 De 14 a 17, calorias:** o Hoje do adolescente mostra calorias em algum lugar ou só proteína, refeições feitas e
   água?
10. **Q-117 Relatório para levar ao profissional:** entra, e em qual entrega?
11. **Q-118 Micronutrientes:** só no Modo profissional, ou nunca, até a base de alimentos brasileira ser conferida?
