# Toada: exames de sangue (a área para enviar o exame)

Consultado em 19/11/2026.

## Conferência de 19/11/2026

> **Depois:** a DEC-186 trocou pela Anthropic (09/12/2026). O que esta conferência diz da OpenAI (preços, modelos,
> retenção, menores) fica como história; o pedido ao Claude está na [pesquisa da IA](ia-servidor.md), seção 7.

Feita em 19 e 20/11/2026, com cerca de 20 consultas. A leitura direta das páginas falhou em todos os sites (gov.br,
lacen.saude.sc.gov.br, labcorp.com, mayocliniclabs.com, developers.openai.com, pmc e pubmed não abriram). Só a busca
funcionou. Só passou a [confirmado] o número que veio **literal** da tabela ou do texto da fonte oficial no resultado da
busca.

**Confirmados (5 itens):**

- OMS 2024: anemia em mulheres não grávidas de 15 a 65 anos, < 12,0 g/dL (homens < 13,0 já estava confirmado).
- KDIGO 2024: as seis categorias da TFG (G1 a G5).
- Fatores de unidade da tabela da seção 4 (Labcorp e Manual MSD). Os da tabela batem com a conta (÷ 18 ≈ × 0,0555;
  ÷ 38,67 ≈ × 0,0259; ÷ 88,57 ≈ × 0,0113). Acrescentei a linha da **vitamina B12** (pg/mL × 0,738 = pmol/L).
- Labcorp 2024: glicose crítica 40 / 500 mg/dL.
- OpenAI: residência de dados custa 10% a mais nos modelos de 05/03/2026 em diante (página de preços).

**Correções:** nenhum número mudou. Nenhuma recomendação nem proposta mudou.

**Divergência a olhar:** a página de residência de dados da OpenAI, no trecho da busca, cita EUA, Japão e Índia
(guarda e processamento) e Canadá, Singapura, Coreia do Sul e Reino Unido (só guarda); outro guia da OpenAI fala só de
EUA e Europa no processamento. A Austrália, citada aqui, não apareceu no trecho. O Brasil continua sem aparecer.

**Continua sem confirmar:**

- Listas de críticos da Mayo, dos hospitais universitários (HC-UFTM, HU-UFRN, HU-UNIVASF) e o resto da Labcorp
  (potássio, sódio, cálcio, hemoglobina 6,1 / 21,4, que veio com a tabela embaralhada): os PDFs não abriram e a busca
  não trouxe as linhas. Por isso a **regra do corte mais protetor** (seção 5) segue como está, sem mudança.
- Norma PALC da SBPC/ML sobre valores críticos e o que a **RDC 978/2025** exige no laudo: páginas não abriram.
- Res. CFN 856/2026: o artigo da vigência (90 dias após o DOU) aparece **revogado pela Res. CFN 858/2026** no
  [Sisnormas do CFN](https://sisnormas.cfn.org.br/viewPage.html?id=856); a data nova não apareceu. A data de 23/01/2027
  segue sem confirmar.
- Retenção zero da OpenAI: o texto (30 dias de registro; retenção zero só com aprovação prévia da OpenAI) bate com o
  que estava, mas a página não abriu; fica como estava.
- Para a próxima rodada: liberar a leitura de gov.br, labcorp.com, mayocliniclabs.com, pmc e developers.openai.com
  (Q-128).

Aviso: o Toada não é médico, nutricionista nem profissional de educação física. Este documento descreve **o que os
exames mostram e o que as normas dizem**, como base para regras fixas e para protocolos que um profissional vai
revisar e assinar. Nada aqui passa por cima dos limites fixos de [ciencia.md](ciencia.md), dos sinais de risco de
[ia.md](../fluxo/ia.md) (seção 7) nem das regras de 14 a 17 anos (DEC-012). O "Modo profissional" (chave geral que só o
Jean liga, para recursos com protocolo assinado por CRN ou CREF) também fica abaixo desses limites.

**Conflito que já existe.** [dados.md](../fluxo/dados.md), "O que nunca é pedido", diz: "Exames médicos completos".
O Jean pediu esta área (PR #30), então essa linha muda no encaixe no fluxo (Parte 3), com DEC nova (Q-119).

**Método.** Cerca de 30 buscas na web, com resumos das fontes. A leitura direta das páginas foi bloqueada pela rede
desta sessão (mayocliniclabs.com, gov.br e pmc.ncbi.nlm.nih.gov não abriram); quase tudo veio dos trechos da busca.
Cada número tem uma marca, como em [ciencia.md](ciencia.md):

- **[confirmado]**: o número apareceu na fonte primária ou no resumo oficial dela;
- **[secundário]**: veio de fonte que cita a primária (revisão, portal médico, imprensa, POP de hospital);
- **[não confirmado]**: conhecimento prévio, não reconferido nesta sessão. Conferir antes de pôr no app.

REDs, doença renal, diabetes com insulina e GLP-1 já estão em [nutricao-profissional.md](nutricao-profissional.md).

---

## Resumo

1. O exame de sangue mostra ferro, vitaminas, glicose, gorduras, rim, fígado, músculo, tireoide e sais. Também mostra
   **doença**, e doença é assunto do médico.
2. O exame é **dado sensível de saúde** (LGPD, art. 5º, II e art. 11), o mais sensível que o Toada já pensou em guardar.
3. **A faixa certa é a do laudo**, não uma tabela fixa: muda com método, aparelho, sexo e idade.
4. **A IA lê o PDF ou a foto, mas erra** de jeitos previsíveis (vírgula, unidade, linha trocada, "resultado
   anterior"). Por isso **a pessoa confirma cada valor**.
5. **Valores críticos** existem para glicose, potássio, sódio, cálcio, magnésio, hemoglobina e plaquetas, mas as listas
   **mudam entre laboratórios**. Não achei lista oficial da SBPC/ML; ela pede que cada laboratório tenha a sua.
6. Proposta: valor crítico confirmado leva à **mensagem fixa** e ao médico **na hora**, e o `alerta_seguranca` pausa
   metas e números até a pessoa dizer que foi atendida.
7. Fora do crítico, o Toada **registra, mostra a evolução e explica** o que o marcador mede. **Nunca diz o que a pessoa
   tem**, nem sugere remédio, suplemento ou dose por causa do exame.
8. O **nutricionista pode pedir exames** para o cuidado nutricional (Lei 8.234/1991; Res. CFN 306/2003). O diagnóstico
   de doença é do médico. Para o profissional de educação física, não achei norma sobre exames.
9. **Guardar o mínimo:** marcador, valor, unidade, faixa, data da coleta, laboratório. O arquivo pode ser apagado depois
   da confirmação, como a foto do prato (DEC-029).
10. A leitura pela OpenAI é **transferência internacional** de dado sensível; o laudo traz nome, CPF e médico, que a
    tarefa não precisa.
11. **De 14 a 17:** faixas próprias e exame só com o responsável. Proposta: fora da primeira entrega.

## 1. Por que uma área de exames

### Fato

- O Processo de Cuidado em Nutrição inclui "dados bioquímicos, exames e procedimentos" na avaliação [secundário]
  ([nutricao-profissional.md](nutricao-profissional.md), seção 1).
- O consenso do COI sobre REDs (2023) traz a ferramenta clínica **REDs CAT2**; uma revisão achou **79 marcadores** em
  uso nos estudos de REDs, inclusive exames de sangue [secundário].
  ([HPA](https://humanperformancealliance.org/news/2023-international-olympic-committee-consensus-statement-on-reds/);
  [Frontiers 2024](https://frontiersin.org/journals/sports-and-active-living/articles/10.3389/fspor.2024.1375740/pdf))
- A Endocrine Society (2024) **sugere não dosar vitamina D de rotina** em adultos saudáveis [confirmado]
  ([PubMed 38828931](https://pubmed.ncbi.nlm.nih.gov/38828931/)). Nem todo exame tem indicação.

### Opinião

- A área ajuda quem já tem o exame e quer entender, mostra sinais de falta de ferro e de baixa energia que o diário
  não mostra, e dá sentido aos micronutrientes (decisão já aceita).
- O risco: o app vira "médico de bolso". Cada passo precisa deixar claro que o Toada guarda e mostra; quem interpreta é
  o profissional.

### O que isso muda no Toada

A área entra **só por iniciativa da pessoa** (como a foto do corpo), nunca como pergunta do começo. O app não pede nem
sugere exames.

## 2. Os marcadores e a ligação com treino, comida e REDs

### Fato

- **Hemograma** (hemoglobina, hematócrito, VCM, glóbulos brancos, plaquetas). Anemia pela OMS: homens de 15 a 65 anos
  **< 13,0 g/dL** [confirmado]; mulheres não grávidas de 15 a 65 anos **< 12,0 g/dL** [confirmado]
  ([OMS 2024](https://www.who.int/publications-detail-redirect/9789240088542);
  [tabela da diretriz](https://iris.who.int/server/api/core/bitstreams/f9f74397-1440-478d-a63c-26f29a01552f/content):
  "nonpregnant women <120", "men <130", em g/L).
- **Ferritina** (estoque de ferro). Em atletas: **< 35 µg/L** primeira fase da falta de ferro, **< 20** segunda,
  **< 12** com anemia (Sim 2019) [secundário]. Revisão de 2024: "estoque baixo" de 35 a 50 µg/L, e **ferritina sozinha
  não basta** [secundário]. A ferritina **sobe com inflamação**, por isso se olha junto com a **PCR** [não confirmado].
- **Ferro sérico e saturação de transferrina** completam a ferritina (Sim 2019) [secundário]; saturação abaixo de cerca
  de 16 a 20% apoia falta de ferro [não confirmado].
- Falta de ferro reduz o rendimento de resistência; mulheres, vegetarianos e corredores têm mais risco [não
  confirmado]. Pouco carboidrato acelera REDs e se liga a ferro baixo [secundário, COI 2023 via resumo].
- **B12 e folato:** a falta dá anemia de glóbulos grandes. B12 baixa é comum em vegano sem suplemento e com metformina
  [não confirmado].
- **Vitamina D (25-OH):** laudo SBPC/ML e SBEM: **< 20 ng/mL** deficiente; **20 a 60** normal; **30 a 60** ideal para
  grupos de risco; **> 100** risco de intoxicação [confirmado]
  ([SBEM e SBPC/ML 2023](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC10522078/)).
- **Glicemia e HbA1c (SBD):** jejum normal < 100 mg/dL, pré-diabetes 100 a 125, diabetes ≥ 126; HbA1c < 5,7%, 5,7 a
  6,4%, ≥ 6,5%. O diagnóstico pede **confirmação** [secundário]
  ([Afya, SBD](https://portal.afya.com.br/endocrinologia/diretriz-brasileira-de-diabetes-o-que-mudou-no-diagnostico-no-dm)).
  Hipoglicemia (ADA): nível 1 < 70; nível 2 < 54 mg/dL [confirmado] ([ADA 2025](https://pubmed.ncbi.nlm.nih.gov/39651981/)).
- **Insulina e HOMA-IR:** sem corte universal; varia com população e IMC. No BRAMS (Brasil), HOMA1-IR > 2,7
  [secundário] ([ABEM 2009](https://www.scielo.br/j/abem/a/Fb4KV8mksGnjn9LzfQtQRqR/)).
- **Perfil lipídico:** sem jejum serve; triglicerídeos desejáveis < 150 mg/dL em jejum e < 175 sem jejum; colesterol
  total < 190; HDL > 40 (consenso 2016) [secundário]. A **SBC 2025** dá alvos de LDL **por risco** (115, 100, 70, 50 e
  40 mg/dL) [secundário; a imprensa diverge]. Triglicerídeos **> 500** podem causar pancreatite (PCDT 2022) [secundário].
- **TSH e T4 livre:** tireoide muda o gasto de energia; em REDs o T3 pode cair [não confirmado]. A **biotina**
  (suplemento de cabelo e unha) dá TSH falsamente baixo; 10 mg/dia já interfere; alerta do FDA de 2017 [secundário]
  ([ADLM](https://myadlm.org/science-and-research/academy-guidance/biotin-interference-in-laboratory-tests)).
- **Creatinina e TFG (KDIGO 2024):** TFG pela creatinina; com cistatina C, a fórmula que junta as duas. Em **esporte
  extremo e fisiculturismo**, a cistatina C sozinha pode ser melhor quando o único "problema" é a massa muscular
  [confirmado] ([KDIGO 2024](https://kdigo.org/wp-content/uploads/2024/03/KDIGO-2024-CKD-Guideline.pdf)). Creatina
  (suplemento) eleva a creatinina sem piorar o rim [não confirmado]. Categorias (mL/min/1,73 m²): G1 ≥ 90; G2 60 a 89; G3a 45 a 59;
  G3b 30 a 44; G4 15 a 29; G5 < 15 [confirmado]
  ([KDIGO 2024, Kidney International](https://www.kidney-international.org/article/S0085-2538(23)00766-4/fulltext)).
- **Ureia** sobe com proteína alta e desidratação; **ácido úrico** com álcool, frutose e perda de peso rápida [não
  confirmado].
- **TGO, TGP e CK** sobem depois de musculação intensa e ficam altas **por pelo menos 7 dias**; GGT, bilirrubina e
  fosfatase alcalina não sobem [secundário]
  ([BJCP](https://www.bps.ac.uk/publishing/our-journals/british-journal-of-clinical-pharmacology/volume-65/issue-2/muscular-exercise-can-cause-highly-pathological-li)).
  Não há faixa firme de CK depois de exercício [secundário]. CK muito alta com dor forte e urina escura
  (rabdomiólise) é emergência [não confirmado].
- **PCR** sobe com infecção e depois de prova longa [não confirmado]. **Sódio, potássio, magnésio e cálcio** pouco
  mudam com a comida em quem é saudável; sódio baixo pode vir de água demais em prova longa
  ([ciencia.md](ciencia.md), seções 6 e 7).
- **Testosterona e estradiol (só menção):** em REDs, a testosterona cai e o ciclo pode sumir [secundário]. Anabolizante
  costuma dar hematócrito alto, HDL baixo e transaminases altas [não confirmado].

### Opinião

- Os mais úteis para treino e comida: hemograma, ferritina com PCR, B12, vitamina D, glicemia e HbA1c, lipídios,
  creatinina e TFG. Os outros entram como registro.
- **O treino engana o exame** (CK, TGO, TGP, creatinina, ferritina, PCR). O app pode perguntar "treinou forte nos 3
  dias antes da coleta?" e "usa creatina ou biotina?" e guardar junto. Isso não interpreta; dá contexto ao profissional.
- **Hormônios** são o ponto mais delicado (anabolizante, transição de gênero, gravidez): só registrar, sem texto.

### O que isso muda no Toada

Uma lista fechada de marcadores reconhecidos (tabela "Cada marcador"). O resto fica como "outro", sem explicação.

## 3. A faixa de referência do próprio laboratório

### Fato

- A norma de acreditação da SBPC/ML (PALC) exige que o laboratório **tenha valores de referência e valores críticos**
  [secundário] ([SBPC/ML](https://sbpc.org.br/download/2DraftNormaPALC_Rev01_ConsultaPublica.pdf)).
- A RDC ANVISA **978/2025** revogou a RDC 786/2023; a fase pós-analítica termina "com a emissão do laudo e providências
  de comunicação" [confirmado]. Não achei o artigo sobre o que o laudo deve trazer [não confirmado]
  ([RDC 978/2025](https://lacen.saude.sc.gov.br/arquivos/RDC_978_2025.pdf)).
- Faixas e cortes mudam com **método e aparelho** (a Mayo avisa isso na própria lista) [secundário], com **sexo**
  (hemoglobina, OMS) [confirmado] e com **idade** (fosfatase alcalina e creatinina, CALIPER) [secundário].
- Alguns marcadores têm **alvo por risco** (LDL) ou **faixa por objetivo** (vitamina D), não uma faixa só [secundário].

### Opinião

- Uma tabela fixa daria "fora da faixa" errado para muita gente (o atleta com creatinina alta, o adolescente com
  fosfatase alta, o laboratório com outro método).
- O app guarda **a faixa como está no laudo** e compara só com ela. Sem faixa no laudo, mostra o valor sem "dentro" nem
  "fora". A única tabela fixa é a de **valores críticos** (seção 5), onde errar para o lado da cautela é aceitável.

### O que isso muda no Toada

Cada resultado guarda `valor`, `unidade`, `faixa_texto`, `faixa_min`, `faixa_max` e o sinal do laudo (H, L, *). A
evolução só junta resultados da **mesma unidade**; se o laboratório mudou, o app avisa que a faixa mudou.

## 4. A leitura do PDF ou da foto pela IA

### Fato

- **PDF com texto** (baixado do site do laboratório) pode ser lido sem IA de visão; **foto ou PDF escaneado** precisa
  de OCR ou de modelo multimodal [não confirmado].
- Com laudos em papel e OCR clássico: cerca de **93%** de acerto no OCR e **F1 de 0,86** para nome, valor, unidade e
  faixa [secundário] ([IntuitionLabs](https://intuitionlabs.ai/articles/pharma-document-ai-ocr-benchmarks)).
- Estudos com GPT-4o separam **erro de valor** e **erro de formato** (unidade, pontuação). Na conferência de laudos, o
  GPT-4o achou só **51,9%** dos erros de formato e foi o **menos estável** entre execuções [secundário]
  ([arXiv 2610.00795](https://arxiv.org/pdf/2610.00795); [CCLM 2025](https://www.degruyterbrill.com/document/doi/10.1515/cclm-2025-0089/html)).
- Não achei estudo de modelo multimodal com **laudo brasileiro** [não confirmado]. A RXSync usa o `gpt-4o-mini` para
  fotos e PDFs ([tecnico.md](tecnico.md), seção 6).
- **Unidades** (fatores [confirmado] nas tabelas de conversão da
  [Labcorp](https://www.labcorp.com/resource/si-unit-conversion-table) e do
  [Manual MSD](https://www.merckmanuals.com/medical-calculators/SI_chem-es.htm): glicose × 0,0555; colesterol
  × 0,0259; triglicerídeos × 0,0113; creatinina × 88,4; vitamina D × 2,496; B12 × 0,738):

| Marcador | Comum no Brasil | Outra | Fator |
| --- | --- | --- | --- |
| Glicose | mg/dL | mmol/L | ÷ 18 |
| Creatinina | mg/dL | µmol/L | × 88,4 |
| Vitamina D | ng/mL | nmol/L | × 2,5 |
| Colesterol / triglicerídeos | mg/dL | mmol/L | ÷ 38,67 / ÷ 88,57 |
| Vitamina B12 | pg/mL | pmol/L | × 0,738 |
| Hemoglobina | g/dL | g/L | × 10 |
| Ferritina; potássio e sódio | ng/mL; mEq/L | µg/L; mmol/L | igual |
| Plaquetas | /mm³ | × 10⁹/L | ÷ 1.000 |

### Opinião: erros comuns e como pedir a confirmação

- Erros esperados: "1.000" e "1,000"; plaquetas "250.000" lidas como 250; pegar a coluna "resultado anterior" ou um
  número da faixa; valor do marcador de cima na linha de baixo; unidade inventada quando ela está no cabeçalho; marcador
  "completado" que não estava no laudo; "< 0,5" virar "0,5"; datas de coletas diferentes misturadas.
- A IA devolve **só o que leu**, com o trecho de origem de cada valor, e marca o que não tem certeza.
- O servidor confere por regra fixa: unidade conhecida para o marcador, valor possível para a vida (ex.: potássio entre
  1 e 10), data da coleta não futura.
- A pessoa confirma **cada valor**. O que não for confirmado não entra.
- Valor que bate na regra de crítico pede **uma conferência a mais** ("confira este número no papel"). Confirmado, o
  alerta sai na hora.
- Antes de lançar, um teste como o das 50 fotos do prato (DEC-016): 30 laudos inventados, de laboratórios diferentes,
  contando erro por campo.

### O que isso muda no Toada

A IA lê, o servidor confere, **a pessoa confirma**. Só então o número vira `resultado_exame`. O PDF com texto vem
primeiro: erra menos e não manda imagem à OpenAI.

## 5. Valores críticos: o que leva ao médico na hora

### Fato

- **Valor crítico** é o resultado que pode representar risco à vida e pede ação imediata; o laboratório comunica ao
  médico ou à enfermagem. **Não há padrão** de quais exames têm valor crítico; cada laboratório faz a sua lista
  (SBPC/ML, PALC) [secundário]. Hospitais universitários publicam listas "em atendimento à RDC 978:2025" [secundário].
- A Mayo avisa que **valor crítico não é a faixa de referência** [secundário]. O estudo Q-Probes do CAP (Wagar 2007,
  163 laboratórios) olhou potássio, cálcio, magnésio, TSH, hemoglobina, plaquetas e TTPa; a lista de consenso não abriu
  [secundário] ([CAP Today](https://www.captodayonline.com/Archives/1108/1108_critical_values_looking_07.html)).

**Listas de adultos encontradas** (baixo / alto; todas [secundário], lidas em trecho):

| Marcador | Mayo Clinic Labs | Labcorp | Hospitais universitários (Brasil) |
| --- | --- | --- | --- |
| Glicose (mg/dL) | 50 / 400 | 40 / 500 (2024) | 40 / 265 (HC-UFTM); 45 / 450 (HU-UFRN) |
| Potássio (mmol/L) | 2,5 / 6,0 | 2,5 / 6,5 | 2,8 / 6,8 (HC-UFTM); 2,8 / 6,1 (HU-UFRN, HU-UNIVASF) |
| Sódio (mmol/L) | 120 / 160 | 120 / 160 (2020) | 125 / 154 (HC-UFTM); 121 / 159 (HU-UFRN) |
| Cálcio total (mg/dL) | 6,5 / 13,0 | 7,0 / 13,0 (2020) | não achei |
| Magnésio (mg/dL) | 1,0 / 9,0 | não achei | não achei |
| Hemoglobina (g/dL) | 6,0 / 20,0 | 6,1 / 21,4 (2020) | não achei |
| Plaquetas (× 10⁹/L) | 40 / 1.000 | não achei | não achei |
| Creatinina | só crianças | não achei | não achei |

Na Labcorp de 2024, a glicose **40 / 500 mg/dL** apareceu na linha da tabela [confirmado]
([Labcorp 2024](https://www.labcorp.com/content/dam/labcorp/drupal/811850_DX_TL_Critical(Panic)Values011924_FINAL.pdf)).
O resto da tabela segue [secundário].

Links no grupo "Valores críticos" das Fontes.

### Opinião: a regra do Toada

- **Usar o corte mais protetor** de cada linha (o baixo mais alto e o alto mais baixo) até um médico revisar (Q-120):
  glicose ≤ 50 ou ≥ 265 mg/dL; potássio ≤ 2,8 ou ≥ 6,0; sódio ≤ 125 ou ≥ 154; cálcio ≤ 7,0 ou ≥ 13,0; magnésio
  ≤ 1,0 ou ≥ 9,0; hemoglobina ≤ 6,1 ou ≥ 20,0; plaquetas ≤ 40 ou ≥ 1.000.
- Também **na hora**: valor que o **próprio laudo marque como crítico** ("valor crítico", "comunicado ao médico") e os
  sinais de [ia.md](../fluxo/ia.md), seção 7 (ex.: CK alta com urina escura e dor forte).
- **Médico logo, sem pronto-socorro (proposta):** TFG < 30; triglicerídeos > 500; vitamina D > 100; glicemia ≥ 126 ou
  HbA1c ≥ 6,5% sem diabetes marcado; hemoglobina ou ferritina abaixo da faixa do laudo; TGO ou TGP acima de 3 vezes o
  máximo do laudo sem treino forte antes [o "3 vezes" é proposta, não confirmado].
- **A meta:** crítico confirmado liga o `alerta_seguranca` (motivo "exame crítico") e pausa calorias, déficit, sal e
  progressão de treino. Mensagem **fixa** (DEC-011): médico ou pronto-socorro, SAMU 192 se houver sintoma. O alerta sai
  quando a pessoa diz que foi atendida, ou com um exame novo, confirmado, sem o valor crítico.
- Nos casos "logo", o alerta é leve: sem déficit até a pessoa marcar que falou com o médico; o resto segue.

### O que isso muda no Toada

Uma lista fixa de críticos, guardada no sistema e revisada por gente, como as mensagens de segurança. A conferência de
segurança de [motor.md](../fluxo/motor.md) (peça 4) passa a olhar também o último exame confirmado.

## 6. O que o Toada pode e não pode fazer com cada marcador

### Fato

- O CFM trata o diagnóstico de doença (nosológico) como do médico; o inciso que dizia isso foi **vetado** na Lei
  12.842/2013, e o tema segue em disputa [secundário]
  ([Lei 12.842/2013](https://www.planalto.gov.br/ccivil_03/_ato2011-2014/2013/lei/L12842.htm)).
- O novo Código de Ética do nutricionista (Res. CFN 856/2026) diz que IA não substitui o nutricionista e que o uso de
  IA deve ser informado [secundário]. Uma fonte diz que a vigência foi adiada para 23/01/2027 [não confirmado]. A
  leitura jurídica é do Jean (DEC-036).

### Opinião: quatro níveis

1. **Registrar e mostrar a evolução** (sempre): valor, faixa do laudo, data, linha do tempo.
2. **Explicar em linguagem simples** (texto fixo por marcador): o que mede, o que mexe nele (treino, jejum,
   suplemento) e qual profissional procurar. Sem "você tem", sem causa provável.
3. **Ligar a micronutrientes:** mostrar lado a lado a ferritina e o ferro que o diário registrou; a B12 e se a pessoa é
   vegana e registra suplemento. Lado a lado não é prescrever. **Sugerir comida ou suplemento por causa do exame** é
   prescrição: só no Modo profissional, com protocolo do CRN.
4. **Nunca**, nem no Modo profissional: nomear doença, sugerir ou mudar remédio, pedir exame, dizer que um crítico
   "não é nada".

### O que isso muda no Toada

A Dani fala dos exames com textos fixos por marcador e os números da pessoa. Texto livre só para perguntas gerais ("o
que é ferritina?"), sem os valores dela no meio, até Q-124 ser decidida.

## 7. Quem pode pedir e interpretar exames no Brasil

### Fato

- **Nutricionista:** Lei 8.234/1991, art. 4º, VIII: "solicitação de exames laboratoriais necessários ao
  acompanhamento dietoterápico" [confirmado]. Res. CFN 306/2003: exames "necessários à avaliação, à prescrição e à
  evolução nutricional" [confirmado]. Recomendação CFN 005/2016: o CFN **não fixa rol** de exames; o profissional
  fundamenta o pedido [secundário]. Planos às vezes recusam esses pedidos [secundário]
  ([Res. CFN 306/2003](https://cfn.org.br/wp-content/uploads/resolucoes/Res_306_2003.htm)).
- **Médico:** prevenção, diagnóstico e tratamento de doenças (Lei 12.842/2013, art. 2º) [secundário].
- **Educação física:** não achei norma do CONFEF sobre pedir ou interpretar exame de sangue [não confirmado]. A Res.
  CONFEF 542/2024 garante **pedir atestado médico** quando necessário [secundário].

### Opinião

- No Modo profissional, o **CRN** pode assinar protocolos que usam o exame **para a comida**; o **CREF** pode assinar
  protocolos que usam o exame **como trava do treino** (pausar progressão), sem interpretá-lo.
- A lista de valores críticos é assunto médico: nem CRN nem CREF são a pessoa certa para assiná-la (Q-120).

### O que isso muda no Toada

O "procure um profissional" diz **qual**: médico para crítico, doença e hormônio; nutricionista para ferro, vitaminas
e comida; o profissional de educação física recebe o "pode treinar" do médico.

## 8. A guarda dos dados

### Fato

- Exame é **dado de saúde**, logo **sensível** (LGPD, art. 5º, II); base no art. 11 ([regulacao.md](regulacao.md),
  seção 1) [confirmado]. Minimização: tratar só o necessário (art. 6º, III) [não confirmado nesta sessão].
- O Toada já apaga a foto do prato depois da estimativa (DEC-029) e trata a OpenAI como transferência internacional
  ([tecnico.md](tecnico.md), seção 10).
- (Depois: a DEC-186 trocou pela Anthropic: a leitura vai ao Claude, só com as linhas de resultado (sem o cabeçalho) ou a foto só da tabela, nunca o laudo inteiro, e a retenção dela está na
  DEC-186.) **OpenAI:** a API guarda registros de monitoramento de abuso **por até 30 dias**, que podem conter o que foi enviado;
  clientes aprovados podem ter **retenção zero** [confirmado, documentação via busca]. A residência de dados tem
  regiões (EUA, Europa, Japão, Índia, Austrália e outras); **não achei o Brasil**; custa 10% a mais nos modelos de
  05/03/2026 em diante [10% e data: confirmado na [página de preços](https://developers.openai.com/api/docs/pricing);
  lista de regiões: secundário] ([OpenAI, seus dados](https://developers.openai.com/api/docs/guides/your-data)).
- O laudo traz nome, nascimento, CPF ou RG, médico e registro, convênio e número do pedido [não confirmado; varia].

### Opinião (técnica, não jurídica)

- **Guardar:** marcador, valor, unidade, faixa (texto, mínimo, máximo), sinal do laudo, data da coleta, laboratório,
  "confirmado pela pessoa" com data, e o contexto (treino forte antes, creatina, biotina).
- **Não guardar:** o arquivo, depois da confirmação; médico; CPF; pedido; convênio.
- **À OpenAI:** do PDF com texto, só as linhas de resultados, sem o cabeçalho. Na foto, pedir que a pessoa enquadre só a
  tabela, ou recortar no aparelho. Pedir à OpenAI a retenção zero para essa função, se ela aceitar. (Depois: sem pedido, DEC-172;
  e a DEC-186 trocou pela Anthropic.)
- A pessoa vê, corrige e apaga cada resultado e o exame inteiro (art. 18).
- Consentimento, base legal e cláusulas com a OpenAI são **tarefa jurídica do Jean** (DEC-036); nada é proposto aqui.

### O que isso muda no Toada

Com a área, duas entradas em [dados.md](../fluxo/dados.md): `exame_laboratorial` (data da coleta, laboratório,
arquivo temporário) e `resultado_exame` (os campos acima). Um consentimento próprio para exames, com texto do Jean.

## 9. De 14 a 17 anos

### Fato

- Faixas de adulto **não servem** para vários marcadores: fosfatase alcalina sobe no estirão; creatinina é menor;
  hemoglobina muda com idade e sexo (CALIPER); as faixas pediátricas ainda variam muito entre laboratórios [secundário]
  ([Statistics Canada](https://www150.statcan.gc.ca/n1/pub/82-624-x/2016001/article/14637-eng.htm)).
- Hemoglobina no percentil 5, de 12 a 17 anos: **12,2 g/dL** nas meninas e **12,8 g/dL** nos meninos [secundário]
  ([PubMed 38432242](https://pubmed.ncbi.nlm.nih.gov/38432242/)).
- Há **valores próprios** de lipídios para crianças e adolescentes (consenso 2016; SBP) [secundário]. As listas de
  críticos têm faixas por idade [secundário].
- LGPD, art. 14 (melhor interesse) e as regras do Toada (DEC-012; vínculo com o responsável, DEC-035) estão em
  [regulacao.md](regulacao.md), seção 5.

### Opinião: o fluxo, se um dia entrar

1. Só o **responsável vinculado** envia ou aprova; o adolescente não envia sozinho.
2. Mostra a faixa do laudo e confere se é faixa da idade; se não houver, sem "dentro" nem "fora".
3. Valor crítico: a mesma regra, e o **responsável é avisado** junto.
4. Sem hormônios, sem ligar exame a peso ou corpo, sem sugestão de comida por causa do exame.
5. Profissional indicado: **pediatra ou hebiatra**; nutricionista para comida.

### O que isso muda no Toada

De 14 a 17, a área fica **fora da primeira entrega**, desenhada no esqueleto com ordem posterior (DEC-010) (Q-123).

---

## Cada marcador

| Marcador | O que mostra | Ligação com treino e comida | O que o Toada faz | Valor crítico que leva ao médico na hora | 14 a 17 |
| --- | --- | --- | --- | --- | --- |
| Hemoglobina, hematócrito | Anemia ou sangue grosso | Oxigênio para o músculo; anemia derruba a resistência | Registra, evolução, texto fixo; abaixo da faixa: médico logo | Hb ≤ 6,1 ou ≥ 20 g/dL | Faixa por idade e sexo |
| Glóbulos brancos | Defesa | Treino pesado e REDs baixam a defesa | Só registra | Não proposto (não achei corte) | Faixa própria |
| Plaquetas | Coagulação | Pouca ligação direta | Só registra | ≤ 40 ou ≥ 1.000 × 10⁹/L | Faixa própria |
| Ferritina | Estoque de ferro | Rendimento; REDs; mulheres, vegetarianos, corredores | Registra; ao lado do ferro do diário; com PCR alta, avisa que a leitura muda | Não tem | Faixa própria; sem ligar à comida |
| Ferro sérico, saturação de transferrina | Ferro circulando | Completa a ferritina | Registra | Não tem | Faixa própria |
| B12, folato | Vitaminas do sangue e dos nervos | Vegano, metformina | Registra; mostra se é vegano e se registra suplemento | Não tem | Faixa própria |
| Vitamina D (25-OH) | Estoque de vitamina D | Osso e músculo; pouco sol | Registra com a faixa do laudo | > 100 ng/mL: médico logo | Mesmo modelo de laudo |
| Glicemia de jejum | Açúcar em jejum | Diabetes; hipoglicemia no treino | Registra; ≥ 126 sem diabetes marcado: médico logo | ≤ 50 ou ≥ 265 mg/dL | Mesmos críticos; pediatra |
| HbA1c | Média de 3 meses | Mesmo da glicemia | Registra; ≥ 6,5% sem diabetes marcado: médico logo | Não tem | Pediatra |
| Insulina, HOMA-IR | Resistência à insulina | Peso, treino | Só registra, sem explicar o índice | Não tem | Só registra |
| Colesterol, LDL, HDL, triglicerídeos | Gorduras do sangue | Coração; tipo de gordura da comida | Registra; mostra o alvo que o laudo traz | TG > 500 mg/dL: médico logo | Faixas pediátricas |
| TSH, T4 livre | Tireoide | Gasto de energia; REDs | Só registra; pergunta por biotina | Não proposto | Só registra |
| Creatinina, TFG | Rim | Massa muscular e creatina sobem a creatinina | Registra; TFG < 30: médico logo e regra de doença renal | Não achei corte de adulto | Faixa e fórmula infantis |
| Ureia | Rim, proteína, água | Proteína alta, desidratação | Só registra | Não tem | Só registra |
| Ácido úrico | Purinas | Álcool, frutose, perda de peso rápida | Só registra | Não tem | Só registra |
| TGO, TGP | Fígado e músculo | Sobem até 7 dias depois de musculação | Registra; pergunta pelo treino antes | Não tem | Faixa própria |
| GGT | Fígado | Álcool; não sobe com treino | Só registra | Não tem | Faixa própria |
| CK | Músculo | Sobe muito com treino; rabdomiólise é rara e grave | Registra; pergunta pelo treino | Com urina escura e dor forte (sinal, não número) | Faixa própria |
| PCR | Inflamação | Muda a leitura da ferritina | Só registra | Não tem | Só registra |
| Sódio | Sal e água | Água demais em prova longa | Registra | ≤ 125 ou ≥ 154 mmol/L | Mesmos cortes |
| Potássio | Coração e músculo | Diurético, vômito, rim | Registra | ≤ 2,8 ou ≥ 6,0 mmol/L | Mesmos cortes |
| Magnésio | Músculo e nervo | Pouco muda com a comida | Registra | ≤ 1,0 ou ≥ 9,0 mg/dL | Mesmos cortes |
| Cálcio | Osso e músculo | REDs e osso | Registra | ≤ 7,0 ou ≥ 13,0 mg/dL | Mesmos cortes |
| Testosterona, estradiol | Hormônios | REDs; anabolizante | Só registra, sem texto nem faixa | Não tem | Não registra |

Os cortes críticos são a **proposta** da seção 5, feita com fontes [secundário]; nenhum foi revisado por médico.

## Do consultório para o app

| O que o profissional faz | O que o Toada faz sozinho, por regra fixa | O que precisa do profissional ou do Modo profissional |
| --- | --- | --- |
| Pede exames com indicação | Nada: não pede, não sugere, não lembra de fazer exame | Pedir exame: fora do app |
| Lê o laudo e a faixa do laboratório | Lê o arquivo; a pessoa confirma cada valor; guarda com a faixa do laudo | — |
| Interpreta o conjunto (ferritina com PCR) | Texto fixo por marcador; avisa quando um marcador muda a leitura de outro | Interpretação para a comida: Modo profissional (CRN) |
| Diagnostica doença | Nunca | Médico, fora do app |
| Faz o diagnóstico nutricional | Nunca | Nutricionista |
| Liga exame e comida | Mostra lado a lado o exame e o diário | Sugestão por causa do exame: Modo profissional (CRN) |
| Age na hora em valor crítico | Lista fixa; mensagem fixa; `alerta_seguranca`; pausa metas | Revisão da lista por médico (Q-120) |
| Ajusta o treino pelo exame | Pausa progressão e déficit com o alerta | Liberar: o médico; protocolo de trava: Modo profissional (CREF) |
| Acompanha a evolução | Linha do tempo na mesma unidade, com a faixa de cada laudo | — |
| Cuida do adolescente com o responsável | Fora da primeira entrega (proposta) | Pediatra ou hebiatra |

---

## Fontes

Consultadas em 19/11/2026, pelo resumo da busca (as páginas não abriram nesta sessão).

- **Normas:** [Res. CFN 306/2003](https://cfn.org.br/wp-content/uploads/resolucoes/Res_306_2003.htm);
  [CFN, recomendação sobre exames](https://www.cfn.org.br/wp-content/uploads/2015/07/Recomendacao_sobre_exames_laboratoriais.pdf);
  [CFN, exames e planos](https://cfn.org.br/o-nutricionista-pode-solicitar-exames-laboratoriais-por-que-os-planos-de-saude-estao-recusando-os-pedidos/);
  [Res. CFN 856/2026](https://www.legisweb.com.br/legislacao/?id=494878);
  [Exame, código e IA](https://exame.com/brasil/o-que-o-novo-codigo-de-nutricionistas-define-sobre-uso-de-ia-e-redes-sociais/);
  [Lei 12.842/2013](https://www.planalto.gov.br/ccivil_03/_ato2011-2014/2013/lei/L12842.htm);
  [CFM](https://portal.cfm.org.br/noticias/defesa-profissional-diagnostico-nosologico-e-exclusivo);
  [Res. CONFEF 542/2024](https://www.normasbrasil.com.br/norma/resolucao-542-2024_463073.html);
  [RDC 978/2025](https://lacen.saude.sc.gov.br/arquivos/RDC_978_2025.pdf).
- **Valores críticos:** [SBPC/ML, PALC](https://sbpc.org.br/download/2DraftNormaPALC_Rev01_ConsultaPublica.pdf);
  [HC-UFTM](https://www.gov.br/hubrasil/pt-br/hospitais-universitarios/regiao-sudeste/hc-uftm/documentos/procedimentos-e-rotinas-operacionais-padrao/pops/POP.HCUFTMUACAP.005ComunicacaodeExamescomResultadosCriticosversao4.pdf);
  [HU-UFRN](https://www.gov.br/hubrasil/pt-br/hospitais-universitarios/regiao-nordeste/huab-ufrn/documentos-institucionais/pop-udide-045-resultados-criticos-dos-exames-laboratoriais.pdf);
  [Mayo](https://www.mayocliniclabs.com/it-mmfiles/DLMP_Critical_Values_-_Critical_Results_List.pdf);
  [Labcorp 2024](https://www.labcorp.com/content/dam/labcorp/drupal/811850_DX_TL_Critical(Panic)Values011924_FINAL.pdf);
  [Labcorp 2020](https://oncprojectracking.healthit.gov/support/secure/attachment/49822/LabCorp_Panic_%28Critical%29_Values_%283-6-20%29.pdf);
  [CAP Today](https://www.captodayonline.com/Archives/1108/1108_critical_values_looking_07.html).
- **Sangue e vitaminas:** [OMS 2024](https://www.who.int/publications-detail-redirect/9789240088542);
  [Lancet Haematology 2024](https://pubmed.ncbi.nlm.nih.gov/38432242/);
  [Sim 2019](https://acuresearchbank.acu.edu.au/download/6da8df5cf1062e16d95c18701d5812bbf4af2bc1fe551a89ba489e016d34e1d7/591843/AM_Sim_2019_Iron_considerations_for_the_athlete_a.pdf);
  [Int J Sports Med 2024](https://thieme-connect.com/products/ejournals/html/10.1055/a-2211-0813?lang=de);
  [SBEM e SBPC/ML 2023](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC10522078/);
  [Endocrine Society 2024](https://pubmed.ncbi.nlm.nih.gov/38828931/).
- **Glicose e lipídios:** [Afya, SBD](https://portal.afya.com.br/endocrinologia/diretriz-brasileira-de-diabetes-o-que-mudou-no-diagnostico-no-dm);
  [ADA 2025](https://pubmed.ncbi.nlm.nih.gov/39651981/); [ABEM 2009](https://www.scielo.br/j/abem/a/Fb4KV8mksGnjn9LzfQtQRqR/);
  [Consenso lipídico 2016](https://www.sbac.org.br/wp-content/uploads/2017/09/ConsensoOficial_PerfilLipidico_2016_v13.pdf);
  [Afya, SBC 2025](https://portal.afya.com.br/cardiologia/sbc-2025-nova-diretriz-brasileira-de-dislipidemias);
  [PCDT dislipidemia](https://www.gov.br/saude/pt-br/assuntos/pcdt/arquivos/2022/portaria-conjunta-no-08-pcdt-dislipidemia.pdf);
  [SBP, adolescente](https://www.sbp.com.br/fileadmin/user_upload/22336c-GPA_-_Dislipidemia_Crianca_e_Adoles.pdf).
- **Rim, fígado, músculo, tireoide, REDs:** [KDIGO 2024](https://kdigo.org/wp-content/uploads/2024/03/KDIGO-2024-CKD-Guideline.pdf);
  [BJCP](https://www.bps.ac.uk/publishing/our-journals/british-journal-of-clinical-pharmacology/volume-65/issue-2/muscular-exercise-can-cause-highly-pathological-li);
  [MDedge, CK](https://www.mdedge.com/content/how-much-can-exercise-raise-creatine-kinase-level-and-does-it-matter/page/0/1);
  [ADLM, biotina](https://myadlm.org/science-and-research/academy-guidance/biotin-interference-in-laboratory-tests);
  [HPA, REDs](https://humanperformancealliance.org/news/2023-international-olympic-committee-consensus-statement-on-reds/);
  [Frontiers 2024](https://frontiersin.org/journals/sports-and-active-living/articles/10.3389/fspor.2024.1375740/pdf).
- **Adolescentes:** [Statistics Canada, CALIPER](https://www150.statcan.gc.ca/n1/pub/82-624-x/2016001/article/14637-eng.htm);
  [CALIPER na Croácia](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC7271758/).
- **IA e OpenAI:** [IntuitionLabs](https://intuitionlabs.ai/articles/pharma-document-ai-ocr-benchmarks);
  [arXiv 2610.00795](https://arxiv.org/pdf/2610.00795);
  [CCLM 2025](https://www.degruyterbrill.com/document/doi/10.1515/cclm-2025-0089/html);
  [OpenAI, seus dados](https://developers.openai.com/api/docs/guides/your-data);
  [OpenAI, residência de dados](https://developers.openai.com/api/docs/guides/data-residency.md).

**Não confirmados:** lista oficial de críticos da SBPC/ML (talvez não exista); corte crítico de creatinina em adulto;
as listas da Mayo, da Labcorp e dos hospitais (só em trecho); o que a RDC 978/2025 exige no laudo; corte de hemoglobina
da OMS para mulheres (confirmado em 20/11/2026); fatores de unidade e categorias da TFG (confirmados em 20/11/2026);
norma do CONFEF sobre exames; vigência da Res. CFN
856/2026; se a OpenAI dá retenção zero ao Toada.

---

## Questões abertas para o Jean

> **Fechamento da Fase 2 (21/11/2026):** todas as questões abaixo já foram respondidas (a decisão de cada uma está na
> tabela "Respondidas" de [questoes-abertas.md](../questoes-abertas.md)) ou viraram tarefas do Jean. Ficam aqui como
> registro da pesquisa.

1. **Q-119 Para quem e em que entrega.** O Jean já pediu a área de exames (comentário do revisor no PR #30, aceito
   em 19/11/2026). Isso muda a linha "exames médicos completos" de "O que nunca é pedido" em
   [dados.md](../fluxo/dados.md), com DEC na Parte 3. Falta decidir: a área é só por iniciativa da pessoa (nunca pedida
   pela Dani)? Em que entrega? Sugiro: só por iniciativa da pessoa; de 14 a 17, com o responsável (Q-123); na entrega 4
   (evolução), junto com as medidas.
2. **Q-120 A lista de valores críticos.** Não há lista brasileira única. Sugiro usar o corte mais protetor das fontes
   (seção 5) e pedir a revisão de um **médico** (patologista clínico ou clínico), porque CRN e CREF não cobrem o
   assunto. Até lá, a lista não afrouxa.
3. **Q-121 O arquivo original.** Sugiro apagar o PDF ou a foto logo depois da confirmação (como a foto do prato,
   DEC-029), guardando só marcador, valor, unidade, faixa, data e laboratório. A outra opção é guardar cifrado para a
   pessoa baixar.
4. **Q-122 O que vai para a OpenAI.** Sugiro: PDF com texto lido sem IA de visão, só as linhas de resultados enviadas;
   foto só com a tabela; pedir à OpenAI a retenção zero (depois, sem pedido, DEC-172; e a DEC-186 trocou pela Anthropic). Mandar exames para fora do Brasil, e com que instrumento, é
   tarefa jurídica sua (DEC-036).
5. **Q-123 De 14 a 17 anos.** Sugiro deixar a área fora da primeira entrega nessa faixa, desenhada no esqueleto com o
   fluxo da seção 9 (só o responsável envia, pediatra ou hebiatra, sem hormônios).
6. **Q-124 O que a Dani diz sobre o exame.** Sugiro, fora do Modo profissional, só textos fixos por marcador (o que
   mede, o que mexe nele, a faixa do laudo, o profissional), sem texto gerado com os valores e sem "você tem".
7. **Q-125 Exame e micronutrientes.** Sugiro mostrar lado a lado o exame e o diário (ex.: ferritina e ferro da semana),
   sem sugerir comida nem suplemento por causa do exame. Essa sugestão só no Modo profissional, com protocolo do CRN.
8. **Q-126 Fora da faixa, mas não crítico.** Sugiro não pausar o app; mostrar e indicar o profissional. Para TFG < 30,
   glicemia ≥ 126 ou HbA1c ≥ 6,5% sem diabetes marcado: perguntar de novo `condicoes_saude` e tirar o déficit até a
   pessoa dizer que falou com o médico.
9. **Q-127 Hormônios.** Sugiro registrar testosterona e estradiol sem faixa, sem texto e sem linha do tempo para
   adultos, e não aceitar de 14 a 17. A outra opção é não reconhecer esses marcadores (ficam como "outro").
10. **Q-128 Conferir as fontes.** Sugiro liberar a rede da sessão para mayocliniclabs.com, gov.br e
    pmc.ncbi.nlm.nih.gov, para a próxima rodada abrir as listas de críticos e os textos lidos só em trecho, antes da
    revisão médica.
