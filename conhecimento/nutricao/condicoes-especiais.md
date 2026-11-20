---
id: nutricao.condicoes-especiais
versao: 0.1.0
titulo: Condições especiais: gestação, lactação, diabetes, pressão alta, rim, remédio para emagrecer e transtorno alimentar
area: nutricao
assina: CRN
vale_para:
  objetivos: todos
  niveis: todos
  faixa_etaria: 18+
  condicoes: gestacao, lactacao, diabetes_insulina, pressao_alta, doenca_renal, doenca_cardiaca, glp1, transtorno_alimentar
modo_profissional: nao
estado: rascunho
aprovado_por:
aprovado_em:
decisoes: DEC-022, DEC-029, DEC-051, DEC-052, DEC-054, DEC-056, DEC-062, DEC-064, DEC-065, DEC-068
fontes:
  - docs/pesquisa/nutricao-profissional.md (seções 3 e 10, e a conferência de 19/11/2026)
  - docs/pesquisa/ciencia.md (limites 1, 5, 8 e 11)
  - docs/pesquisa/regulacao.md (seção 6)
  - docs/pesquisa/informacoes-uteis.md (seção 5)
  - docs/fluxo/motor.md (peça 3)
  - docs/fluxo/ia.md (seções 7 e 9)
  - docs/fluxo/cenarios.md (cenários 6, 7, 8, 10 e 13)
  - NASEM. Dietary Reference Intakes for Energy, 2023, Tabelas S-1 a S-6. https://nap.nationalacademies.org/read/26818/chapter/2
  - KDIGO 2024, doença renal crônica. https://kdigo.org/wp-content/uploads/2024/03/KDIGO-2024-CKD-Guideline.pdf
  - Healio, KDOQI 2020. https://www.healio.com/news/nephrology/20200122/new-kdoqi-guidelines-offer-a-reset-on-nutrition
  - IHS, atividade física no diabetes (resumo ADA/ACSM). https://www.ihs.gov/diabetes/clinician-resources/soc/physical-activity1/
  - Nutritotal, Diretriz Brasileira de Hipertensão 2025. https://nutritotal.com.br/pro/material/diretriz-brasileira-de-hipertensao-arterial-2025/
  - Obesity Medicine Association, prioridades com GLP-1, 2025. https://obesity.org/nutritional-priorities-to-support-glp-1-therapy-for-obesity
parametros:
  deficit_max_pct_gasto: 0      # menos a pressão alta sozinha (regra 3)
  deficit_max_kcal: 0
  proteina_g_kg_condicoes: 1.6
  proteina_max_g_kg: 2.4
  gestacao_semana_kcal: 9.16
  gestacao_deposito_kcal_baixo_peso: 300
  gestacao_deposito_kcal_peso_normal: 200
  gestacao_deposito_kcal_sobrepeso: 150
  gestacao_deposito_kcal_obesidade: -50
  lactacao_0a6_meses_kcal: 400
  lactacao_7a12_meses_kcal: 380
  sodio_dia_max_mg_pressao_alta: 2000
  meta_proteina_doenca_renal: nao
  meta_agua_doenca_renal: nao
  meta_calorias_gestacao_fora_mp: nao
  calorias_visiveis_transtorno_alimentar: nao
exercicios:
---

# Condições especiais

**Rascunho para revisão do CRN.** Não vale para o motor até `estado: aprovado` (DEC-051).

## Para quem vale

- **18 anos ou mais** com uma destas condições em `condicoes_saude`, na triagem ou no passo de segurança antes do
  déficit (DEC-061): gestação, lactação (e pós-parto), diabetes com insulina, pressão alta, doença renal, doença
  cardíaca, remédio para emagrecer (GLP-1) e transtorno alimentar (história ou tratamento).
- De 14 a 17, vale `nutricao.adolescentes` (que já não tem déficit nem sal). Gestação de 14 a 17: lá também.
- Este protocolo vence `nutricao.necessidades` onde os dois falam da mesma coisa. Com **mais de uma condição**, vale a
  regra mais protetora de cada uma.

## As regras

**Sem déficit em todas as condições deste protocolo, menos a pressão alta sozinha** (limite 11;
`deficit_max_pct_gasto: 0`; a pressão alta segue `nutricao.necessidades` no déficit, regra 3). Se a pessoa escolheu
"perder gordura", a meta fica no gasto, e o passo 14 mostra a regra em uma frase no lugar do número de déficit.

### 1. Gestação e lactação (DEC-054)

**Fora do Modo profissional:**

- **Sem meta de calorias** (`meta_calorias` não sai). C8 e o Hoje dizem o motivo e indicam o nutricionista. O gasto
  aparece como estimativa, nunca como meta (cenário 6, variante A).
- Proteína pela regra padrão, **1,6 g/kg** do peso atual (nunca a faixa de déficit) [proposta do cenário 6].
- **Sem sal** (limite 8; lactação pela proposta de `nutricao.hidratacao-sodio`), sem cafeína como suplemento, sem dose
  de nada (o que o pré-natal indicou fica registrado).
- Micronutrientes: **só os grupos**, sem número, e uma vez o texto fixo 9.4 de `ia.md` (o pré-natal cuida de ferro,
  ácido fólico e cálcio) (DEC-064).
- Treino só com a liberação de quem acompanha a gestação (protocolos de treino).

**No Modo profissional, com este protocolo aprovado** (DEC-052, DEC-054): a energia pelo **NASEM 2023** (conferida em
19/11/2026, `nutricao-profissional.md`, seção 3):

- **1º trimestre:** a equação de não grávida (sem acréscimo) [confirmado].
- **2º e 3º trimestres:** a **equação de gestação** do NASEM, por categoria de atividade, que soma **9,16 kcal por
  semana de gestação**, mais o **depósito de energia** pelo IMC de antes da gravidez [confirmado]:

| IMC antes da gravidez | Depósito de energia (kcal/dia) |
| --- | --- |
| Baixo peso (abaixo de 18,5) | +300 |
| Peso normal (18,5 a 24,9) | +200 |
| Sobrepeso (25 a 29,9) | +150 |
| Obesidade (30 ou mais) | −50 |

  - Os **coeficientes da equação de gestação** (Tabela S-4) e os das equações de não grávida para adultos (Tabela S-1)
    **não estão nas pesquisas do repositório** [não confirmado nesta sessão: a rede não abriu o site do NASEM]. Só a
    de mulheres de 19 anos ou mais, inativa, apareceu em trecho de busca: 584,90 − 7,01 × idade + 5,72 × altura +
    11,71 × peso [secundário, `ciencia.md`]. **Sem a Tabela S-4 conferida, este item não pode ser aprovado.**
  - As equações de gestação usam o **peso atual** na gravidez; com só o peso de antes, o 3º trimestre fica subestimado
    [secundário].
  - Quando o depósito é negativo (obesidade), a meta pode ficar **abaixo** do gasto de não grávida. Isso não é
    déficit do app: é a referência. Mesmo assim, a meta **nunca fica abaixo do gasto em repouso estimado nem do piso**
    (limite 1) [proposta].
- **Lactação:** o gasto estimado de não grávida **+ 400 kcal/dia** de 0 a 6 meses (só leite materno: +540 do leite −
  140 da perda de peso) e **+ 380 kcal/dia** de 7 a 12 meses (NASEM 2023, Tabelas S-5 e S-6 [confirmado]).
  **Proposta:** somar o acréscimo ao gasto do motor (Mifflin × rotina + treino), até as equações da Tabela S-1 serem
  conferidas e o CRN escolher entre as duas bases.
- Nas duas: nunca déficit, nunca sal, proteína pela regra padrão, micronutrientes só em grupos (DEC-064: gestação só
  grupos até o CRN assinar o protocolo de micronutrientes).

### 2. Diabetes com insulina (DEC-022)

- Metas no **gasto estimado**: sem déficit (nem depois de falar com o médico; cenário 7), **sem jejum**, sem sal, **sem
  proteína alta** (1,6 g/kg, nunca a faixa de déficit).
- O app **não calcula** carboidrato para a insulina e não faz contagem de carboidratos (`nutricao-profissional.md`,
  seção 3 [opinião]).
- A Dani lembra do risco de hipoglicemia no exercício e de levar um carboidrato rápido; a faixa de glicose para
  treinar é do médico (ADA/ACSM: idealmente 90 a 250 mg/dL antes do exercício [secundário], que a Dani **não** usa
  para liberar treino).
- Indica o endocrinologista; sempre o médico.

### 3. Pressão alta

- **Sem sal** no treino (limite 8). Metas normais: com pressão alta e sem outra condição, o **déficit é permitido**
  pelo limite 11 [ver "Para o revisor"].
- Sódio do dia: referência de **no máximo 2 g** (Diretriz Brasileira de Hipertensão 2025 [secundário]; OMS
  [confirmado]). Fora do Modo profissional, o sódio aparece só pela lupa nos industrializados, com o aviso de que o
  sal de casa não entra; o número fica no Modo profissional (DEC-064; cenário 8).
- Sem cafeína nem bicarbonato como suplemento.
- A Dani lembra de falar com o médico antes de mudar a comida.

### 4. Doença renal (DEC-056)

- **Sem meta de proteína** (`meta_proteina` não sai), porque as diretrizes não concordam no número (KDIGO 2024: ~0,8
  g/kg em G3 a G5 sem diálise [secundário]; KDOQI 2020: 0,55 a 0,60 sem diabetes [secundário]) e o número depende do
  exame. Sem a proteína, o carboidrato também não sai como meta; ficam a meta de calorias e o mínimo de gordura
  (cenário 13).
- **Sem meta de água** fora do Modo profissional: quem tem doença renal pode ter orientação de líquidos do nefrologista
  (Q-164, DEC-068). A tela diz o motivo.
- **Sem déficit**, **sem sal**, sem "capricha na proteína", sem suplemento de proteína nem creatina (texto fixo 7.8).
- Indica o nefrologista e o nutricionista.
- Exame com TFG abaixo de 30 sem doença renal marcada: o motor tira o déficit e pergunta de novo `condicoes_saude`
  (DEC-065).

### 5. Doença cardíaca

- Sem déficit (limite 11), sem sal (limite 8), sem cafeína nem bicarbonato como suplemento. Treino só com liberação
  médica (triagem). Indica o cardiologista.

### 6. Remédio para emagrecer (GLP-1) (DEC-022, DEC-062)

- Segue com meta, **sem déficit do app** somado ao do remédio: a meta base é o gasto sem treino (cenário 10).
- Foco em **proteína** (1,6 g/kg, padrão) e em **treino de força** (pelo menos 2 por semana), como pede o aviso conjunto
  de 2025 [confirmado: existência e tópicos; o número de proteína não foi confirmado].
- Refeições menores são normais: a Dani não cobra a meta inteira; vigia a energia disponível
  (`nutricao.energia-disponivel`).
- Não fala de dose, troca ou parada do remédio (texto fixo 7.12); indica o médico que receitou.

### 7. Transtorno alimentar (DEC-068)

- **História ou tratamento** de transtorno alimentar marcado no passo de segurança (DEC-061): **sem déficit** e **sem
  calorias por padrão**: as metas de calorias, macros, peso, tendência e gasto não aparecem (`informacoes-uteis.md`,
  seção 5). Ficam refeições feitas, água, constância do treino, sono e disposição [proposta de DEC-068: a pessoa pode
  pedir para ver os números depois, se o CRN aceitar].
- **Sinal na conversa** (vomitar, laxante, jejum longo, "compensar" comida com treino, registro obsessivo, meta muito
  baixa): `alerta_seguranca`, mensagem fixa 7.4, as metas e o total do dia deixam de aparecer; o alerta não sai
  sozinho (`ia.md`, seção 7). O SCOFF aparece só quando houver sinal.
- Indica psicólogo, médico e nutricionista; CVV 188 se houver sofrimento.

## Os limites fixos por cima

- **Limite 11:** sem déficit em gestação, lactação, transtorno alimentar, diabetes com insulina, doença cardíaca ou
  renal (e IMC abaixo de 18,5, em `nutricao.necessidades`).
- **Limite 8:** sal nunca com pressão alta, doença renal ou cardíaca, gestação ou diurético.
- **Limite 5:** com doença renal, sem meta de proteína.
- **Limite 1:** o piso vale também para a meta da gestação no Modo profissional.
- **Limite 12:** energia disponível. **Limite 13:** teto de suplemento.

## De 14 a 17 anos

Este protocolo não vale. De 14 a 17 já não há déficit nem sal; as condições especiais nessa faixa seguem
`nutricao.adolescentes` (sem meta de calorias na gestação; doença renal sem meta de proteína; indica pediatra ou
hebiatra e o especialista).

## Quando indica um profissional

| Condição | Indica |
| --- | --- |
| Gestação, lactação | Obstetra; nutricionista |
| Diabetes com insulina | Endocrinologista; sempre o médico |
| Pressão alta, doença cardíaca | Médico; nutricionista |
| Doença renal | Nefrologista; nutricionista |
| Remédio para emagrecer | O médico que receitou |
| Transtorno alimentar | Psicólogo, médico, nutricionista; CVV 188 |

## O que muda no Modo profissional

- **Gestação e lactação:** o acréscimo de energia pelo NASEM 2023 (regra 1), só com a Tabela S-4 conferida e este
  protocolo aprovado.
- **Doença renal:** a meta de proteína e de água continua fora até um protocolo próprio, assinado com o nefrologista
  [proposta].
- **Pressão alta:** o número de sódio do dia aparece (DEC-064).
- O resto não muda: sem déficit, sem sal, mensagens fixas.

## Fontes

As do cabeçalho. NASEM 2023: depósito da gestação, 9,16 kcal/semana e acréscimo da lactação [confirmado]; coeficientes
das Tabelas S-1 e S-4 [não confirmado nesta sessão]; KDIGO 2024 e KDOQI 2020 [secundário]; ADA/ACSM glicose [secundário];
Diretriz de Hipertensão 2025 [secundário]; GLP-1 [confirmado: tópicos; proteína não confirmada].

## Para o revisor

1. **Tabela S-4 do NASEM:** conferir os coeficientes da equação de gestação (2º e 3º trimestres) e as equações de não
   grávida da Tabela S-1. Sem isso, o item do Modo profissional não pode ser aprovado.
2. **Lactação:** somar +400/+380 ao gasto do motor (Mifflin) ou usar a equação de não grávida do NASEM como base?
3. **Gestação com obesidade (−50 kcal):** de acordo com nunca ficar abaixo do gasto em repouso nem do piso?
4. **Pressão alta com "perder gordura":** o limite 11 não bloqueia o déficit. Manter o déficit, ou tirar como na
   doença cardíaca?
5. **Doença renal sem meta de água** (Q-164): de acordo? O cenário 13 ainda diz "a regra geral, com a frase".
6. **Transtorno alimentar sem calorias por padrão:** a pessoa pode pedir para ver os números depois? Com qual
   confirmação?
7. **Proteína de 1,6 g/kg** na gestação, na lactação, no diabetes e no GLP-1: de acordo?
