---
id: exames.marcadores
versao: 0.2.0
titulo: Cada marcador do exame de sangue e o texto fixo que a Dani usa
area: exames
assina: CRN, CRM
vale_para:
  objetivos: todos
  niveis: todos
  faixa_etaria: 18+
  condicoes: nenhuma
modo_profissional: nao
estado: rascunho
aprovado_por:
aprovado_em:
decisoes: DEC-070, DEC-069, DEC-065, DEC-064, DEC-053, DEC-051, DEC-011
fontes:
  - docs/pesquisa/exames-laboratoriais.md (seções 2, 3, 6 e 7, a tabela "Cada marcador" e a Conferência)
  - docs/pesquisa/micronutrientes.md (seções 5 e 7)
  - docs/fluxo/ia.md (seções 6, 7 e 9.1)
  - docs/fluxo/arvore.md (E7b)
  - OMS 2024, anemia (https://www.who.int/publications-detail-redirect/9789240088542)
  - SBEM e SBPC/ML 2023, vitamina D (https://www.ncbi.nlm.nih.gov/pmc/articles/PMC10522078/)
  - KDIGO 2024 (https://kdigo.org/wp-content/uploads/2024/03/KDIGO-2024-CKD-Guideline.pdf)
  - ADLM, biotina (https://myadlm.org/science-and-research/academy-guidance/biotin-interference-in-laboratory-tests)
  - BJCP, transaminases e exercício (https://www.bps.ac.uk/publishing/our-journals/british-journal-of-clinical-pharmacology/volume-65/issue-2/muscular-exercise-can-cause-highly-pathological-li)
parametros:
  leitura_exame_dani: sim
  faixa_usada: laudo
  sem_faixa_no_laudo_mostra_dentro_fora: nao
  texto_gerado_com_valores: nao
  hormonios_com_faixa_texto_linha_tempo: nao
  marcadores_reconhecidos: 36
exercicios:
---

# Cada marcador do exame de sangue e o texto fixo que a Dani usa

**Rascunho para revisão do CRN e do CRM.** Não vale para o motor até `estado: aprovado` (DEC-051). Os textos fixos são
rascunhos para o Jean revisar, como os da seção 9 de `docs/fluxo/ia.md` (DEC-011).

## Para quem vale

Pessoas de 18 anos ou mais com um exame **confirmado** ([leitura-e-confirmacao.md](leitura-e-confirmacao.md)). De 14 a
17, a Dani não lê nem comenta o exame: [adolescentes.md](adolescentes.md).

## As regras

### 1. As quatro regras de todo marcador

1. **A faixa é sempre a do laudo.** "Dentro" ou "fora" só pela faixa daquele laudo. Sem faixa no laudo, sem "dentro"
   nem "fora". O Boora não tem tabela própria de faixa normal (pesquisa, seção 3). Os números de referência citados
   abaixo (OMS, SBD, SBEM) são **contexto para o revisor**, nunca entram no texto nem na comparação.
2. **Só texto fixo.** Fora do Modo profissional, a Dani fala do exame só com o texto fixo do marcador e os números da
   pessoa no lugar marcado (valor, unidade, faixa, data). Sem texto gerado com os valores (DEC-065, Q-124). Pergunta
   geral ("o que é ferritina?") pode ter resposta livre, sem os valores da pessoa no meio.
3. **Nunca "você tem"**, nunca nome de doença, nunca causa provável, nunca "não é nada", nunca remédio, nunca pedir
   exame, nem no Modo profissional (`ia.md`, seção 6, item 11).
4. **Sem sugestão** de comida nem de suplemento por causa do exame, fora do Modo profissional (DEC-065, Q-125). O lado a
   lado com o diário está em [exame-e-ingestao.md](exame-e-ingestao.md).

### 2. O modelo do texto (ia.md, 9.1)

Cada texto tem quatro partes fixas, nesta ordem, e uma quinta quando o valor está fora da faixa:

- **O que mede:** a frase do marcador (abaixo).
- **O que mexe nele:** a frase do marcador (abaixo).
- **A faixa do laudo:** "No seu exame de [data], deu [valor] [unidade]. A faixa do laboratório é de [mínimo] a
  [máximo]." Sem faixa: "O laudo não trouxe a faixa do laboratório para este valor."
- **Quem procurar:** a frase do marcador (abaixo).
- **Fora da faixa, não crítico, acrescenta:** "Este valor ficou fora da faixa do laboratório. Vale levar ao médico."
  As regras de fora da faixa estão em [fora-da-faixa.md](fora-da-faixa.md); as de valor crítico, em
  [valores-criticos.md](valores-criticos.md).

### 3. Os profissionais

- **Médico:** valor crítico, doença, hormônio e qualquer marcador fora da faixa.
- **Nutricionista:** ferro, vitaminas e comida.
- **Profissional de educação física:** recebe o "pode treinar" do médico; não interpreta exame (pesquisa, seção 7).

### 4. Os marcadores

A lista é **fechada** (36 marcadores, com os dois hormônios). O que não estiver nela fica como "outro": registrado com o nome do laudo, sem
texto e sem explicação (pesquisa, seção 2).

#### Hemograma

**Hemoglobina**
- Mede: o pigmento do sangue que leva oxigênio. Mexe: sexo, idade, altitude, perda de sangue, ferro, B12 e folato,
  hidratação na coleta. Treino e comida: oxigênio para o músculo; a falta derruba a resistência. Lado a lado: dias com
  fonte de ferro.
- **Texto, o que mede:** "A hemoglobina leva o oxigênio pelo sangue, inclusive para os músculos."
- **Texto, o que mexe:** "Ela muda com sexo e idade, com perda de sangue, com o ferro e algumas vitaminas, e com a
  hidratação no dia da coleta."
- **Quem procurar:** "Quem interpreta este valor com você é o médico. Para a comida, um nutricionista."
- Contexto do revisor: anemia pela OMS 2024, homens < 13,0 g/dL e mulheres não grávidas < 12,0 g/dL, de 15 a 65 anos
  [confirmado]. Não entra no texto. Valor crítico: [valores-criticos.md](valores-criticos.md).

**Hematócrito**
- Mede: a parte do sangue ocupada pelas células vermelhas. Mexe: hidratação na coleta, altitude, as mesmas causas da
  hemoglobina. Anabolizante costuma subir o hematócrito [não confirmado]; isso **nunca** entra no texto.
- **Texto, o que mede:** "O hematócrito mostra quanto do sangue é feito de glóbulos vermelhos."
- **Texto, o que mexe:** "Ele muda com a hidratação no dia da coleta, com a altitude e com o que muda a hemoglobina."
- **Quem procurar:** "Quem interpreta este valor com você é o médico."

**VCM**
- Mede: o tamanho médio do glóbulo vermelho. Mexe: ferro (menor), B12 e folato (maior) [secundário para B12 e folato].
- **Texto, o que mede:** "O VCM mostra o tamanho médio dos glóbulos vermelhos."
- **Texto, o que mexe:** "Ele muda com o ferro e com algumas vitaminas, como a B12 e o folato."
- **Quem procurar:** "Quem interpreta este valor com você é o médico."

**Glóbulos brancos (leucócitos)**
- Mede: as células de defesa. Mexe: infecção, treino pesado e baixa energia (REDs) [secundário], remédios. Só registra.
- **Texto, o que mede:** "Os glóbulos brancos são as células de defesa do corpo."
- **Texto, o que mexe:** "Eles mudam com infecções, com treino muito pesado, com pouca energia e com alguns remédios."
- **Quem procurar:** "Quem interpreta este valor com você é o médico."

**Plaquetas**
- Mede: as células da coagulação. Pouca ligação direta com treino e comida. Valor crítico em
  [valores-criticos.md](valores-criticos.md).
- **Texto, o que mede:** "As plaquetas ajudam o sangue a coagular."
- **Texto, o que mexe:** "Elas mudam com infecções, com alguns remédios e com outras condições que o médico avalia."
- **Quem procurar:** "Quem interpreta este valor com você é o médico."

#### Ferro

**Ferritina**
- Mede: o estoque de ferro. Mexe: comida (ligação **fraca e inconsistente** com o ferro ingerido [secundário]),
  menstruação, doação de sangue, absorção, inflamação, treino forte nos dias antes, suplemento. Treino: rendimento de
  resistência; mais risco em mulheres, vegetarianos e corredores [não confirmado]; liga-se a REDs [secundário]. Lado a
  lado: dias com fonte de ferro.
- **Texto, o que mede:** "A ferritina mostra o estoque de ferro do corpo."
- **Texto, o que mexe:** "Ela pode mudar com o que você come, com treino forte nos dias antes da coleta, com
  inflamação e com suplemento." (texto de `ia.md`, 9.1)
- **Quem procurar:** "Quem interpreta o exame com você é o médico. Para a comida, um nutricionista."
- **Com a PCR do mesmo exame acima da faixa do laudo**, acrescenta: "A PCR deste exame ficou acima da faixa do
  laboratório. Inflamação pode subir a ferritina, por isso vale o médico olhar as duas juntas." A ferritina sobe com
  inflamação [não confirmado].
- Contexto do revisor: em atletas, < 35 µg/L primeira fase da falta de ferro, < 20 segunda, < 12 com anemia (Sim 2019)
  [secundário]; "estoque baixo" de 35 a 50 µg/L (revisão 2024) [secundário]; não há corte único (20 a 40 µg/L)
  [secundário]. Nenhum desses números entra no texto: vale a faixa do laudo.

**Ferro sérico**
- Mede: o ferro circulando no sangue. Completa a ferritina (Sim 2019) [secundário]. Mexe: a última refeição, a hora do
  dia, inflamação, suplemento. Lado a lado: dias com fonte de ferro.
- **Texto, o que mede:** "O ferro sérico mostra o ferro que está circulando no sangue na hora da coleta."
- **Texto, o que mexe:** "Ele muda ao longo do dia, com a última refeição, com suplemento e com inflamação. Por isso é
  lido junto com a ferritina."
- **Quem procurar:** "Quem interpreta o exame com você é o médico. Para a comida, um nutricionista."

**Saturação de transferrina**
- Mede: quanto da proteína que transporta o ferro está ocupada. Abaixo de cerca de 16 a 20% apoia falta de ferro [não
  confirmado; não entra no texto]. Lado a lado: dias com fonte de ferro.
- **Texto, o que mede:** "A saturação de transferrina mostra quanto do transporte de ferro do sangue está em uso."
- **Texto, o que mexe:** "Ela muda com o ferro do corpo, com a última refeição, com suplemento e com inflamação."
- **Quem procurar:** "Quem interpreta o exame com você é o médico. Para a comida, um nutricionista."

#### Vitaminas

**Vitamina B12**
- Mede: a B12 do sangue (sangue e nervos). Mexe: alimentação vegetariana estrita (a B12 vem de fortificado ou
  suplemento) [secundário], metformina e omeprazol [não confirmado], suplemento. A falta se confirma com outros exames
  (ácido metilmalônico, holotranscobalamina) [confirmado, no resumo]. Lado a lado: se a pessoa é vegetariana ou vegana
  e se registra suplemento de B12 (não há grupo de comida para B12; a base não cobre, DEC-064).
- **Texto, o que mede:** "A vitamina B12 é usada para formar o sangue e cuidar dos nervos."
- **Texto, o que mexe:** "Ela muda com o que você come (quem não come alimento de origem animal precisa de alimento
  fortificado ou suplemento), com alguns remédios e com suplemento."
- **Quem procurar:** "Quem interpreta o exame com você é o médico. Para a comida, um nutricionista."

**Folato (ácido fólico)**
- Mede: o folato do sangue (formação de células). Mexe: frutas, verduras e feijão; suplemento; gestação. Lado a lado:
  porções de frutas e verduras e dias com feijão.
- **Texto, o que mede:** "O folato é uma vitamina usada para formar novas células, inclusive as do sangue."
- **Texto, o que mexe:** "Ele muda com o que você come, principalmente verduras, frutas e feijão, e com suplemento."
- **Quem procurar:** "Quem interpreta o exame com você é o médico. Para a comida, um nutricionista."

**Vitamina D (25-OH vitamina D)**
- Mede: o estoque de vitamina D. Mexe: **o sol** mais do que a comida (a ingestão explicou 9% da variação num estudo)
  [secundário]; estação, região, pele, suplemento. Treino: osso e músculo. Lado a lado: nenhum grupo; só o texto sobre
  sol e exame (DEC-064).
- **Texto, o que mede:** "A 25-OH vitamina D mostra o estoque de vitamina D do corpo, que cuida do osso e do músculo."
- **Texto, o que mexe:** "Ela depende mais do sol do que da comida. Muda com a estação do ano, com quanto tempo você
  fica ao ar livre e com suplemento."
- **Quem procurar:** "Quem interpreta o exame com você é o médico. Para a comida, um nutricionista."
- Contexto do revisor: laudo SBPC/ML e SBEM, < 20 ng/mL deficiente; 20 a 60 normal; 30 a 60 para grupos de risco;
  > 100 risco de intoxicação [confirmado]. A Endocrine Society (2024) sugere não dosar de rotina em adultos saudáveis
  [confirmado]. Nada disso entra no texto: vale a faixa do laudo, que costuma trazer essas faixas.

#### Açúcar no sangue

**Glicemia de jejum (glicose)**
- Mede: o açúcar no sangue em jejum. Mexe: tempo de jejum, última refeição, treino, sono, estresse, remédios. Treino e
  comida: diabetes; hipoglicemia no exercício. Valor crítico em [valores-criticos.md](valores-criticos.md); 126 mg/dL
  ou mais sem diabetes marcado em [fora-da-faixa.md](fora-da-faixa.md).
- **Texto, o que mede:** "A glicemia mostra a quantidade de açúcar no sangue na hora da coleta."
- **Texto, o que mexe:** "Ela muda com o tempo de jejum, com o que você comeu antes, com treino, sono, estresse e
  alguns remédios."
- **Quem procurar:** "Quem interpreta este valor com você é o médico."

**Hemoglobina glicada (HbA1c)**
- Mede: a média do açúcar no sangue dos últimos 3 meses. Mexe: o mesmo da glicemia, ao longo de meses; anemia e outras
  condições do sangue podem mudar a leitura [não confirmado; não entra no texto]. 6,5% ou mais sem diabetes marcado em
  [fora-da-faixa.md](fora-da-faixa.md).
- **Texto, o que mede:** "A hemoglobina glicada mostra a média do açúcar no sangue dos últimos três meses, mais ou
  menos."
- **Texto, o que mexe:** "Ela muda devagar, com a comida, o treino, o sono e os remédios ao longo dos meses."
- **Quem procurar:** "Quem interpreta este valor com você é o médico."

**Insulina de jejum**
- Mede: o hormônio que leva o açúcar para as células. Só registra (pesquisa, tabela). Sem corte universal [secundário].
- **Texto, o que mede:** "A insulina é o hormônio que ajuda o açúcar do sangue a entrar nas células."
- **Texto, o que mexe:** "Ela muda com o jejum, com a última refeição, com o peso, o treino e alguns remédios."
- **Quem procurar:** "Quem interpreta este valor com você é o médico."

**HOMA-IR**
- Mede: um índice calculado com a glicose e a insulina de jejum. **Só registra, sem explicar o índice** (pesquisa,
  tabela). Varia com a população e o IMC; no Brasil (BRAMS), > 2,7 [secundário; não entra no texto].
- **Texto, o que mede:** "O HOMA-IR é uma conta feita pelo laboratório com a glicose e a insulina de jejum."
- **Texto, o que mexe:** nenhum (não se explica o índice).
- **Quem procurar:** "Quem interpreta este valor com você é o médico."

#### Gorduras do sangue

**Colesterol total, LDL, HDL e triglicerídeos** (quatro marcadores, o mesmo modelo)
- Mede: as gorduras do sangue. Mexe: o tipo de gordura da comida, álcool, treino, peso, genética, remédios; o jejum
  não é preciso [secundário]. Alvo do LDL **por risco** (SBC 2025) [secundário]: o laudo costuma trazer o alvo; mostrar
  o que o laudo traz. Triglicerídeos acima de 500 mg/dL podem causar pancreatite (PCDT 2022) [secundário]: ver
  [fora-da-faixa.md](fora-da-faixa.md).
- **Texto, o que mede (colesterol total):** "O colesterol total soma as gorduras do tipo colesterol no sangue."
- **Texto, o que mede (LDL):** "O LDL é a parte do colesterol que, alta, se liga ao risco do coração."
- **Texto, o que mede (HDL):** "O HDL é a parte do colesterol que ajuda a tirar gordura das artérias."
- **Texto, o que mede (triglicerídeos):** "Os triglicerídeos são a gordura que o corpo usa e guarda como energia."
- **Texto, o que mexe (os quatro):** "Mudam com o tipo de gordura e de açúcar da comida, com álcool, treino, peso, a
  família e alguns remédios. O alvo pode ser diferente para cada pessoa, e o laudo às vezes mostra o seu."
- **Quem procurar:** "Quem interpreta este valor com você é o médico. Para a comida, um nutricionista."

#### Tireoide

**TSH e T4 livre** (dois marcadores, o mesmo modelo)
- Mede: a tireoide, que regula o gasto de energia. Mexe: remédios, gestação, baixa energia (em REDs o T3 pode cair)
  [não confirmado]; **biotina** (suplemento de cabelo e unha) dá TSH falsamente baixo, 10 mg/dia já interfere
  (alerta do FDA de 2017) [secundário]. Só registra.
- **Texto, o que mede (TSH):** "O TSH é o sinal que o cérebro manda para a tireoide trabalhar."
- **Texto, o que mede (T4 livre):** "O T4 livre é o hormônio que a tireoide produz."
- **Texto, o que mexe (os dois):** "Mudam com alguns remédios, com a gestação e com pouca energia. Suplemento de
  biotina, comum para cabelo e unha, pode mudar o resultado: conte ao médico se você usa."
- **Quem procurar:** "Quem interpreta este valor com você é o médico."

#### Rim

**Creatinina**
- Mede: um resíduo do músculo que o rim tira do sangue. Mexe: **massa muscular**, carne na véspera, desidratação e
  **creatina** (suplemento) sobem a creatinina sem piorar o rim [não confirmado]. Em esporte extremo e fisiculturismo,
  a cistatina C pode ser melhor (KDIGO 2024) [confirmado].
- **Texto, o que mede:** "A creatinina é um resíduo dos músculos que o rim tira do sangue. Ela é usada para estimar
  como o rim filtra."
- **Texto, o que mexe:** "Ela muda com a quantidade de músculo, com a hidratação, com carne na véspera e com
  suplemento de creatina."
- **Quem procurar:** "Quem interpreta este valor com você é o médico."

**TFG (taxa de filtração glomerular estimada)**
- Mede: a estimativa de quanto o rim filtra, calculada pelo laboratório. Mexe: o mesmo da creatinina (a conta usa a
  creatinina). Categorias KDIGO 2024 (mL/min/1,73 m²): G1 ≥ 90; G2 60 a 89; G3a 45 a 59; G3b 30 a 44; G4 15 a 29;
  G5 < 15 [confirmado; não entram no texto]. Abaixo de 30: [fora-da-faixa.md](fora-da-faixa.md).
- **Texto, o que mede:** "A TFG é uma estimativa de quanto o rim filtra o sangue, feita pelo laboratório a partir da
  creatinina."
- **Texto, o que mexe:** "Como usa a creatinina, ela muda com a quantidade de músculo, a hidratação e o suplemento de
  creatina."
- **Quem procurar:** "Quem interpreta este valor com você é o médico."

**Ureia**
- Mede: um resíduo da proteína. Mexe: proteína alta, desidratação [não confirmado]. Só registra.
- **Texto, o que mede:** "A ureia é um resíduo da proteína que o rim tira do sangue."
- **Texto, o que mexe:** "Ela muda com a quantidade de proteína da comida e com a hidratação."
- **Quem procurar:** "Quem interpreta este valor com você é o médico."

**Ácido úrico**
- Mede: um resíduo das purinas. Mexe: álcool, frutose, perda de peso rápida [não confirmado]. Só registra.
- **Texto, o que mede:** "O ácido úrico é um resíduo que o corpo produz ao usar algumas substâncias dos alimentos."
- **Texto, o que mexe:** "Ele muda com álcool, com bebidas e alimentos muito doces e com perda de peso rápida."
- **Quem procurar:** "Quem interpreta este valor com você é o médico."

#### Fígado e músculo

**TGO (AST) e TGP (ALT)** (dois marcadores, o mesmo modelo)
- Mede: enzimas do fígado e também do músculo. Mexe: **sobem depois de musculação intensa e ficam altas por pelo
  menos 7 dias** [secundário]; álcool, remédios. Anabolizante costuma subir [não confirmado; nunca entra no texto].
- **Texto, o que mede:** "A TGO e a TGP são enzimas do fígado, que também existem no músculo."
- **Texto, o que mexe:** "Elas sobem depois de treino forte de musculação e podem ficar altas por uma semana ou mais.
  Também mudam com álcool e alguns remédios."
- **Quem procurar:** "Quem interpreta este valor com você é o médico."

**GGT**
- Mede: uma enzima do fígado. Mexe: álcool, remédios; **não sobe com treino** [secundário]. Só registra.
- **Texto, o que mede:** "A GGT é uma enzima do fígado."
- **Texto, o que mexe:** "Ela muda com álcool e com alguns remédios. O treino não costuma mexer nela."
- **Quem procurar:** "Quem interpreta este valor com você é o médico."

**De 14 a 17 (DEC-069):** os mesmos textos de cada marcador, com "Quem procurar" trocado pelo pediatra ou hebiatra;
sem hormônios.

**CK (creatinoquinase)**
- Mede: uma enzima do músculo. Mexe: **sobe muito com treino**; não há faixa firme depois de exercício [secundário].
  CK muito alta é **sinal de emergência** (rabdomiólise, DEC-070): o corte está em [valores-criticos.md](valores-criticos.md)
  e passa pela revisão do médico (Q-153); com o corte, vale a mensagem fixa 7.15 de `voz.md`.
- **Texto, o que mede:** "A CK é uma enzima do músculo. Ela vai para o sangue quando o músculo trabalha muito."
- **Texto, o que mexe:** "Ela sobe muito depois de treino forte e pode ficar alta por dias."
- **Quem procurar:** "Quem interpreta este valor com você é o médico."

#### Inflamação

**PCR (proteína C reativa)**
- Mede: inflamação. Mexe: infecção, prova longa [não confirmado]. Muda a leitura da ferritina. Só registra.
- **Texto, o que mede:** "A PCR mostra se há inflamação no corpo."
- **Texto, o que mexe:** "Ela sobe com infecções, com machucados e depois de provas ou treinos muito longos."
- **Quem procurar:** "Quem interpreta este valor com você é o médico."

#### Sais

**Sódio, potássio, magnésio e cálcio** (quatro marcadores, o mesmo modelo)
- Mede: os sais do sangue, de que dependem o coração, o músculo e os nervos. **Pouco mudam com a comida** em quem é
  saudável; o sangue não mostra a ingestão (`micronutrientes.md`, tabela). Sódio baixo pode vir de água demais em prova
  longa (`ciencia.md`, seções 6 e 7). Potássio: diurético, vômito, rim. Valores críticos em
  [valores-criticos.md](valores-criticos.md). Sem lado a lado com o diário.
- **Texto, o que mede (sódio):** "O sódio do sangue ajuda a controlar a água do corpo."
- **Texto, o que mede (potássio):** "O potássio do sangue é importante para o coração e os músculos."
- **Texto, o que mede (magnésio):** "O magnésio do sangue ajuda os músculos e os nervos a funcionar."
- **Texto, o que mede (cálcio):** "O cálcio do sangue ajuda os músculos, os nervos e o coração."
- **Texto, o que mexe (os quatro):** "No sangue, ele muda pouco com a comida. Muda mais com a água que você bebe, com
  alguns remédios, com vômito ou diarreia e com o funcionamento do rim."
- **Quem procurar:** "Quem interpreta este valor com você é o médico."

#### Hormônios (só registro)

**Testosterona e estradiol**
- Guardados **sem faixa, sem texto e sem linha do tempo** para adultos (DEC-065, Q-127). A Dani não comenta, nem se a
  pessoa perguntar sobre o valor dela; a resposta é fixa: "Sobre hormônios, quem pode ler o seu exame é o médico."
- Contexto do revisor (nunca entra no texto): em REDs a testosterona cai e o ciclo pode sumir [secundário];
  anabolizante muda vários marcadores [não confirmado]. Os temas delicados (anabolizante, transição de gênero,
  gravidez) são o motivo de não haver texto.
- Parâmetro: `hormonios_com_faixa_texto_linha_tempo: nao`.

### 5. Um marcador muda a leitura de outro

Avisos fixos (sem interpretar), quando os dois estão no **mesmo exame**:

| Quando | O texto acrescentado |
| --- | --- |
| Ferritina e PCR acima da faixa do laudo | O da ferritina (acima) |
| TSH ou T4 livre, qualquer valor | A frase da biotina, já no texto fixo |
| Creatinina ou TFG, qualquer valor | A frase da creatina e da massa muscular, já no texto fixo |
| TGO, TGP ou CK, qualquer valor | A frase do treino forte, já no texto fixo |

## Os limites fixos por cima

- A lista de valores críticos ([valores-criticos.md](valores-criticos.md)) vence qualquer texto daqui: com crítico
  confirmado, a mensagem fixa 9.2 vem primeiro.
- As mensagens fixas (DEC-011): os textos daqui são fixos e revisados; a Dani só decide **quando** usar.
- Nenhum número deste protocolo vira meta.

## De 14 a 17 anos

Este protocolo não vale. A Dani não lê nem comenta o exame; testosterona e estradiol não são aceitos
([adolescentes.md](adolescentes.md)).

## Quando indica um profissional

Sempre, em todo texto, na parte "Quem procurar" (seção 3). Fora da faixa: "Vale levar ao médico." Crítico: médico na
hora ([valores-criticos.md](valores-criticos.md)).

## O que muda no Modo profissional

Os textos fixos continuam iguais e continuam sem "você tem". O Modo profissional só acrescenta a sugestão de comida por
exame, em [exame-e-ingestao-profissional.md](exame-e-ingestao-profissional.md).

## Fontes

- `docs/pesquisa/exames-laboratoriais.md`, seção 2 e a tabela "Cada marcador"; a Conferência de 19/11/2026 (OMS e
  KDIGO confirmados).
- `docs/pesquisa/micronutrientes.md`, seções 5 e 7 (ferro, B12, vitamina D).
- [OMS 2024](https://www.who.int/publications-detail-redirect/9789240088542);
  [SBEM e SBPC/ML 2023](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC10522078/);
  [Endocrine Society 2024](https://pubmed.ncbi.nlm.nih.gov/38828931/);
  [Sim 2019](https://acuresearchbank.acu.edu.au/download/6da8df5cf1062e16d95c18701d5812bbf4af2bc1fe551a89ba489e016d34e1d7/591843/AM_Sim_2019_Iron_considerations_for_the_athlete_a.pdf);
  [KDIGO 2024](https://kdigo.org/wp-content/uploads/2024/03/KDIGO-2024-CKD-Guideline.pdf);
  [ADLM, biotina](https://myadlm.org/science-and-research/academy-guidance/biotin-interference-in-laboratory-tests);
  [BJCP](https://www.bps.ac.uk/publishing/our-journals/british-journal-of-clinical-pharmacology/volume-65/issue-2/muscular-exercise-can-cause-highly-pathological-li);
  [ABEM 2009](https://www.scielo.br/j/abem/a/Fb4KV8mksGnjn9LzfQtQRqR/);
  [Afya, SBC 2025](https://portal.afya.com.br/cardiologia/sbc-2025-nova-diretriz-brasileira-de-dislipidemias).

## Para o revisor

1. **Cada texto fixo** (CRN para os de comida e vitaminas; CRM para os de doença, rim, fígado, tireoide e sais). Conferir
   se algum texto sugere causa provável ou diagnóstico.
2. **[não confirmado]** usados só como contexto: ferritina sobe com inflamação; saturação de transferrina abaixo de 16 a
   20%; metformina e omeprazol baixam B12; creatina sobe a creatinina sem piorar o rim; ureia e ácido úrico (o que mexe);
   PCR depois de prova longa; T3 em REDs; anabolizante; HbA1c com anemia. Os que aparecem no "o que mexe" dos textos
   (creatina, ureia, ácido úrico, PCR) precisam de confirmação antes de aprovar.
3. **[secundário]:** cortes de ferritina em atletas, transaminases por 7 dias, biotina 10 mg/dia, LDL por risco,
   triglicerídeos > 500, HOMA-IR > 2,7, glóbulos brancos e REDs.
4. **VCM** entrou na lista (a pesquisa o cita no hemograma, seção 2, mas não na tabela "Cada marcador"). Confirmar se
   fica ou vira "outro".
5. **HOMA-IR e insulina:** a pesquisa diz "só registra, sem explicar o índice". Aqui o HOMA-IR tem só a frase do que é,
   sem "o que mexe". Confirmar.
6. ~~CK com urina escura e dor forte~~ → sinal de emergência (DEC-070); o corte de CK vai para o médico (Q-153).
7. **Hormônios:** a frase fixa para quando a pessoa pergunta do valor dela é proposta deste rascunho.
