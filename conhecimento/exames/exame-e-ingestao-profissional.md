---
id: exames.exame-e-ingestao-profissional
versao: 0.1.0
titulo: Modo profissional - a sugestão de comida por causa do exame
area: exames
assina: CRN
vale_para:
  objetivos: todos
  niveis: todos
  faixa_etaria: 18+
  condicoes: nenhuma
modo_profissional: sim
estado: rascunho
aprovado_por:
aprovado_em:
decisoes: DEC-052, DEC-065, DEC-064, DEC-056, DEC-054, DEC-051
fontes:
  - docs/pesquisa/micronutrientes.md (seções 3, 5, 7 e 9, as tabelas "Cada micronutriente" e "Do consultório para o app")
  - docs/pesquisa/exames-laboratoriais.md (seções 6 e 7, "Do consultório para o app")
  - docs/fluxo/ia.md (seção 8)
  - docs/fluxo/motor.md (peças 8 e 10)
  - NASEM, DRIs (https://www.nationalacademies.org/read/13050/chapter/24)
  - NIH ODS, ferro (https://ods.od.nih.gov/factsheet/Iron-HealthProfessional/)
  - docs/pesquisa/ciencia.md (limite 13)
parametros:
  ul_ferro_mg: 45
  ul_vitamina_d_ug: 100
  ul_zinco_mg: 40
  dose_suplemento_fora_do_protocolo_de_suplementos: nao
  janela_nutrientes_semanas: 4
  fator_ferro_vegetariano: 1.8
  rda_ferro_mg_mulher_19_50: 18
  rda_ferro_mg_homem_19_50: 8
  rda_b12_ug_adulto: 2.4
  rda_folato_ug_dfe_adulto: 400
  rda_vitamina_d_ug_adulto: 15
  sugestao_com_alerta_critico: nao
exercicios:
---

# Modo profissional: a sugestão de comida por causa do exame

**Rascunho para revisão do CRN.** Item do **Modo profissional** (DEC-052): só aparece com a chave geral ligada pelo
Jean **e** este protocolo aprovado (`estado: aprovado`, com CRN). Sem os dois, vale
[exame-e-ingestao.md](exame-e-ingestao.md) (DEC-051, DEC-052).

## Para quem vale

Pessoas de 18 anos ou mais, com o Modo profissional ligado, que têm um exame confirmado de ferro, B12, folato ou
vitamina D fora da faixa do próprio laudo. **Nunca de 14 a 17.**

## As regras

### 1. O que este protocolo libera (a coluna da direita das pesquisas)

1. **Os miligramas ao lado do exame** (`nutrientes_semana`, motor, peça 8): a estimativa das últimas 4 semanas em mg
   por dia, **com a faixa de erro** e a marca "base completa" ou "base incompleta" (DEC-064, Q-141 e Q-145). B12,
   vitamina D e folato ficam **sem estimativa** enquanto a TBCA não estiver autorizada (Q-154).
2. **A referência individual** (DRIs do NASEM, por idade, sexo, gestação e vegetariano; DEC-064, Q-144), mostrada como
   referência, nunca como "falta". O VDR do rótulo (IN 75) não é meta.
3. **A sugestão de comida por causa do exame**, no plano alimentar (o plano de refeições com substituições, quando o
   protocolo de equivalentes também estiver aprovado) ou nas ideias de refeição, pela tabela da seção 2.

### 2. A sugestão por marcador

Só quando o valor está **abaixo** da faixa do laudo. Acima da faixa, nenhuma sugestão de comida: só o médico.

| Marcador abaixo da faixa | O que a sugestão pode trazer | Referência (adulto 19 a 50) | Marca |
| --- | --- | --- | --- |
| Ferritina, ferro sérico, saturação de transferrina | Fontes de ferro no plano alimentar (carne, frango, peixe, ovo, feijão, lentilha, grão-de-bico, folhas escuras), com fonte de vitamina C na mesma refeição para as fontes vegetais | Ferro: mulher 18 mg, homem 8 mg; vegetariano 1,8 vez | 18 e 8 [não confirmado]; 1,8 [secundário]; vitamina C junto [não confirmado, proposta da pesquisa] |
| Hemoglobina | O mesmo do ferro, **só** se a ferritina do mesmo exame também estiver abaixo da faixa; sem ferritina, nenhuma sugestão (proposta) | Igual ao ferro | proposta |
| Vitamina B12 | Fontes de origem animal para quem come; alimentos fortificados com B12 para vegetarianos e veganos | 2,4 µg | [secundário] |
| Folato | Verduras, legumes, frutas e feijão | 400 µg DFE | [secundário] |
| Vitamina D (25-OH) | **Nenhuma sugestão de comida** (a comida explica pouco); o texto de sol e exame; dose, só pelo protocolo de suplementos | 15 µg | [confirmado] |
| Lipídios, glicemia, HbA1c | A definir pelo CRN; até lá, **nenhuma sugestão** | — | — |
| Cálcio, potássio, sódio, magnésio do sangue | **Nenhuma** (o sangue não mostra a ingestão) | — | — |

**Como a sugestão é dita:** "Pelo seu exame de ferritina, o plano desta semana traz mais fontes de ferro. Coloquei
feijão no almoço e laranja de sobremesa amanhã. Quem interpreta o exame é o médico." Sempre com o `protocolo_usado` (id e versão), visível em "Por que este
número" (DEC-063). Nunca "porque você tem anemia", nunca "isso vai resolver".

### 3. Suplemento: nunca dose fora do protocolo de suplementos

- Este protocolo **não dá dose** de nada. A dose de ferro, B12 ou vitamina D só sai do **protocolo de suplementos**
  (pasta `nutricao/`), aprovado, com o Modo profissional ligado (DEC-056, Q-084).
- Toda dose passa pelo **teto** (limite 13; motor, peça 10): **ferro 45 mg/dia, vitamina D 100 µg/dia (4.000 UI),
  zinco 40 mg/dia** [secundário; conferir nas tabelas do NASEM]. Somado ao que a pessoa já registra.
- Fora disso, a resposta é a de sempre: a evidência, sem dose, e o médico ou o nutricionista.

### 4. Quando não há sugestão nenhuma

| Situação | Por quê |
| --- | --- |
| `alerta_seguranca` ativo (valor crítico, energia baixa, transtorno alimentar) | O alerta pausa as metas; com transtorno alimentar, nem os grupos (`micronutrientes.md`, seção 8) |
| TFG abaixo de 30, glicemia de 126 ou mais ou HbA1c de 6,5% ou mais, antes de "falar com o médico" | [fora-da-faixa.md](fora-da-faixa.md) (proposta) |
| Doença renal marcada | Sem meta de proteína nem de água; a comida segue o nefrologista (DEC-056, DEC-068) |
| Gestação ou lactação | Só o protocolo de condições especiais aprovado decide (DEC-054); sem ele, os grupos e o texto 9.4 |
| Ferritina com PCR acima da faixa do laudo no mesmo exame | A inflamação muda a leitura (proposta: não sugerir; o médico olha as duas) |
| Exame com mais de 6 meses | Proposta: o exame pode não mostrar o agora |

### 5. O que não muda, nem com a chave ligada

- A Dani continua a Dani: não se apresenta como nutricionista, não diz que um profissional aprovou **aquela** sugestão
  para **aquela** pessoa, não diz "você tem", não nomeia doença, não diz a causa, não sugere remédio nem pede exame
  (`ia.md`, seções 6 e 8; pesquisa de exames, seção 6, nível 4).
- "Plano alimentar", "cardápio" e "dieta" podem aparecer nos textos deste item (DEC-052). "Prescrição", nunca.
- Os limites fixos e as mensagens fixas ficam por cima.

## Os limites fixos por cima

- **Limite 13** (teto de suplemento): ferro 45 mg, vitamina D 100 µg, zinco 40 mg (`ul_ferro_mg`, `ul_vitamina_d_ug`,
  `ul_zinco_mg`).
- **Limites 1, 2, 5 e 6** (piso de calorias, déficit, proteína até 2,4 g/kg, gordura de 20% ou mais): a sugestão de
  comida mexe nos alimentos, não nas metas; qualquer plano alimentar passa pela conferência de segurança (motor, peça 4).
- Valor crítico ([valores-criticos.md](valores-criticos.md)) vem antes e suspende este item.

## De 14 a 17 anos

**Não vale.** Item do Modo profissional nunca vale de 14 a 17 (DEC-052, DEC-012): sem leitura de exame pela Dani, sem
miligramas, sem dose de suplemento ([adolescentes.md](adolescentes.md)).

## Quando indica um profissional

Sempre: o médico interpreta o exame; o nutricionista acompanha a comida. A sugestão nunca substitui os dois.

## O que muda no Modo profissional

Este protocolo **é** o item do Modo profissional. Desligada a chave, a pessoa volta a [exame-e-ingestao.md](exame-e-ingestao.md)
na próxima abertura do app, com uma mensagem da Dani explicando a troca (DEC-068, Q-162).

## Fontes

- `docs/pesquisa/micronutrientes.md`, seção 3 (DRIs e UL), 5, 7 e 9, e as tabelas finais.
- `docs/pesquisa/exames-laboratoriais.md`, seções 6 e 7.
- [NASEM, cálcio e vitamina D 2011](https://www.nationalacademies.org/read/13050/chapter/24) (o UL não é meta)
  [confirmado]; [Ross e col., JCEM 2011](https://pmc.ncbi.nlm.nih.gov/articles/PMC3046611) (600 UI, 1 µg = 40 UI)
  [confirmado]; [NIH ODS, ferro](https://ods.od.nih.gov/factsheet/Iron-HealthProfessional/) (1,8 vez) [secundário];
  [Pawlak e col. 2013](https://pubmed.ncbi.nlm.nih.gov/23356638/) (B12) [secundário].
- `docs/pesquisa/ciencia.md`, limite 13.
- DEC-052, DEC-054, DEC-056, DEC-064, DEC-065, DEC-068.

## Para o revisor

1. **RDA de ferro de adultos** (18 e 8 mg) [não confirmado]; B12 2,4 µg e folato 400 µg [secundário]; o fator 1,8 do
   vegetariano [secundário]. A tabela de referências da pasta `micronutrientes/` é a fonte única; estes números têm de
   bater com ela.
2. **Os tetos do limite 13** estão como [secundário] em `ciencia.md`. Conferir nas tabelas do NASEM.
3. **Vitamina C junto das fontes vegetais de ferro** [não confirmado; proposta da pesquisa, `micronutrientes.md`,
   seção 9].
4. **Hemoglobina sem ferritina:** proposta de não sugerir nada (a anemia tem várias causas).
5. **Lipídios, glicemia e HbA1c:** o CRN decide se este protocolo traz sugestão para eles. O rascunho não traz.
6. **Ferritina com PCR alta** e **exame com mais de 6 meses**: propostas de não sugerir. Decidir os 6 meses.
7. **A frase de exemplo** da sugestão (seção 2) é rascunho de texto; a forma final passa pela voz (`docs/design/voz.md`).
