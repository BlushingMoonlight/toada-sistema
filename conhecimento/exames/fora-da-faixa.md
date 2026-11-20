---
id: exames.fora-da-faixa
versao: 0.1.0
titulo: Exame fora da faixa do laudo, mas não crítico
area: exames
assina: CRN, CRM
vale_para:
  objetivos: todos
  niveis: todos
  faixa_etaria: 18+
  condicoes: todas  # a regra olha diabetes e doenca_renal em condicoes_saude
modo_profissional: nao
estado: rascunho
aprovado_por:
aprovado_em:
decisoes: DEC-065, DEC-068, DEC-056, DEC-022, DEC-051
fontes:
  - docs/pesquisa/exames-laboratoriais.md (seções 2 e 5, a tabela "Cada marcador")
  - docs/fluxo/motor.md (peças 3, 4 e 11)
  - docs/fluxo/ia.md (seção 7 e 9.1)
  - docs/fluxo/dados.md (condicoes_saude, resultado_exame)
  - KDIGO 2024, categorias da TFG (https://www.kidney-international.org/article/S0085-2538(23)00766-4/fulltext)
  - Afya, Diretriz da SBD (https://portal.afya.com.br/endocrinologia/diretriz-brasileira-de-diabetes-o-que-mudou-no-diagnostico-no-dm)
parametros:
  tfg_corte_tira_deficit_ml_min_1_73: 30
  glicemia_jejum_corte_tira_deficit_mg_dl: 126
  hba1c_corte_tira_deficit_pct: 6.5
  pausa_app_fora_da_faixa: nao
  pergunta_de_novo_condicoes_saude: sim
  deficit_sai_ate_falar_com_medico: sim
  sugestao_comida_suplemento_por_exame: nao
exercicios:
---

# Exame fora da faixa do laudo, mas não crítico

**Rascunho para revisão do CRN e do CRM.** Não vale para o motor até `estado: aprovado` (DEC-051).

## Para quem vale

Pessoas de 18 anos ou mais com um resultado **confirmado** fora da faixa **do próprio laudo**, que **não** está na
lista de valores críticos ([valores-criticos.md](valores-criticos.md)). Se o mesmo exame tem um crítico, o crítico vem
primeiro e pausa tudo.

## As regras

### 1. A regra geral: mostra e indica (DEC-065, Q-126)

- **O app não pausa.** Metas, treino e conversa seguem como estavam.
- E7 e E7b mostram o valor como "fora" **só pela faixa do laudo**. Sem faixa no laudo, não há "fora".
- A Dani usa o texto fixo do marcador ([marcadores.md](marcadores.md)) com o acréscimo: "Este valor ficou fora da
  faixa do laboratório. Vale levar ao médico."
- Quando o marcador tem grupo ligado, o lado a lado com o diário ([exame-e-ingestao.md](exame-e-ingestao.md)), sem
  sugestão de comida nem de suplemento.
- Nunca "você tem", nunca nome de doença, nunca causa provável.

### 2. Os três casos que tiram o déficit

| Caso | Corte | Fonte do corte | Condição |
| --- | --- | --- | --- |
| TFG (estimada pelo laboratório) | **abaixo de 30** mL/min/1,73 m² | KDIGO 2024: G4 15 a 29, G5 < 15 [confirmado] | Sem doença renal marcada em `condicoes_saude` |
| Glicemia de jejum | **126 mg/dL ou mais** | SBD: diabetes ≥ 126 [secundário] | Sem diabetes marcado em `condicoes_saude` |
| HbA1c | **6,5% ou mais** | SBD: ≥ 6,5% [secundário] | Sem diabetes marcado em `condicoes_saude` |

Esses cortes **não** dependem da faixa do laudo: valem mesmo se o laudo trouxer outra faixa ou nenhuma. Eles não dizem
que a pessoa tem doença; o diagnóstico pede confirmação e é do médico [secundário]. Servem só para o app ficar mais
cuidadoso até a pessoa falar com o médico.

**O que acontece, na ordem:**

1. O texto fixo do marcador, com o acréscimo de fora da faixa.
2. O app **pergunta de novo `condicoes_saude`** (diabetes, com ou sem insulina; pressão alta; doença renal; problema
   cardíaco; outra), como no começo.
3. O motor **tira o déficit** (peça 3): a meta de calorias passa a ser o gasto estimado. O resto segue (proteína, água,
   treino, progressão).
4. O déficit volta quando a pessoa diz que **falou com o médico** (o nome da ação, "Já falei com o médico", é
   proposta: a árvore ainda não o nomeia).

**Se a pessoa marca uma condição** na pergunta de novo, valem as regras daquela condição, que já existem:

- **Diabetes com insulina** (DEC-022): sem déficit, sem jejum, sem sal, sem proteína alta; lembra do médico.
- **Doença renal** (DEC-056, DEC-068): sem déficit, sem sal, **sem meta de proteína** e **sem meta de água** fora do
  Modo profissional; indica o nefrologista e o nutricionista.
- **Diabetes sem insulina:** a pergunta já foi respondida; a regra de déficit volta a ser a de sempre quando a pessoa
  diz que falou com o médico (proposta; ver "Para o revisor").

**Se a doença renal ou o diabetes já estavam marcados**, não pergunta de novo: as regras da condição já valem.

### 3. O que conta como glicemia de jejum

O laudo que diz "glicose de jejum" ou "glicemia de jejum". Um laudo que diz só "glicose", sem dizer o jejum, também
entra na regra (proposta, mais protetora: o pior que acontece é tirar o déficit até a conversa com o médico). A curva
glicêmica e a glicose depois de comer **não** entram.

### 4. Outros valores fora da faixa que pedem o médico logo (proposta, sem mudar o app)

A pesquisa (seção 5) propôs uma lista de "médico logo, sem pronto-socorro". A DEC-065 aceitou, para mudar o app, só os
três casos da seção 2. Os outros ficam com a regra geral (mostra e indica) e, como proposta para o revisor, com uma
frase mais firme no lugar de "Vale levar ao médico": "Vale marcar uma consulta com o médico logo."

| Caso | Corte | Marca |
| --- | --- | --- |
| Triglicerídeos | acima de 500 mg/dL | [secundário] (PCDT 2022, risco de pancreatite) |
| Vitamina D (25-OH) | acima de 100 ng/mL | [confirmado] (SBEM e SBPC/ML 2023, risco de intoxicação) |
| Hemoglobina ou ferritina | abaixo da faixa do laudo | faixa do laudo |
| TGO ou TGP | acima de 3 vezes o máximo do laudo, sem treino forte antes | **proposta, não confirmado** |

### 5. Quem vê e quem é avisado

Só a pessoa. Nenhum aviso sai do app. O relatório para levar ao profissional (DEC-063, Q-117) é a pessoa quem escolhe
e baixa.

## Os limites fixos por cima

- **Limite 11** de `ciencia.md` (bloqueio geral): com diabetes com insulina ou doença renal marcados, o app não gera
  meta de déficit. Este protocolo só antecipa esse bloqueio enquanto a condição não foi respondida.
- **Limite 1** (piso de calorias) e os demais continuam valendo: tirar o déficit nunca desce a meta.
- Com valor crítico no mesmo exame, vale [valores-criticos.md](valores-criticos.md) por cima.

## De 14 a 17 anos

Este protocolo não vale. De 14 a 17 não há déficit, então nada a tirar; a regra está em
[adolescentes.md](adolescentes.md) (pediatra ou hebiatra, pelo responsável).

## Quando indica um profissional

- Todo valor fora da faixa: o **médico** ("Vale levar ao médico").
- Com marcador de comida (ferro, vitaminas): também o **nutricionista** ([marcadores.md](marcadores.md)).
- TFG abaixo de 30: o médico; com doença renal marcada, o **nefrologista** e o nutricionista.
- Glicemia e HbA1c: o médico; com diabetes com insulina, o **endocrinologista** (`ia.md`, seção 7).

## O que muda no Modo profissional

Nada nos três casos nem na regra geral. A sugestão de comida por exame, só com a chave ligada e o protocolo aprovado,
está em [exame-e-ingestao-profissional.md](exame-e-ingestao-profissional.md); ela nunca vale para os três casos da
seção 2 antes de a pessoa falar com o médico (proposta).

## Fontes

- `docs/pesquisa/exames-laboratoriais.md`, seções 2 e 5, e a tabela "Cada marcador".
- [KDIGO 2024](https://www.kidney-international.org/article/S0085-2538(23)00766-4/fulltext) [confirmado].
- [Afya, Diretriz da SBD](https://portal.afya.com.br/endocrinologia/diretriz-brasileira-de-diabetes-o-que-mudou-no-diagnostico-no-dm)
  [secundário]; [SBEM e SBPC/ML 2023](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC10522078/) [confirmado];
  [PCDT dislipidemia](https://www.gov.br/saude/pt-br/assuntos/pcdt/arquivos/2022/portaria-conjunta-no-08-pcdt-dislipidemia.pdf)
  [secundário].
- DEC-065 (Q-126), DEC-068 (Q-164, doença renal sem meta de água), DEC-056, DEC-022.

## Para o revisor

1. **Os cortes da SBD** (126 mg/dL e 6,5%) são [secundário] (vieram de um portal que cita a diretriz). Conferir na
   diretriz da SBD.
2. **"Sem diabetes marcado" vale para a TFG?** A DEC-065 escreve a condição depois dos três casos. Aqui, para a TFG, a
   condição é "sem doença renal marcada" (com doença renal marcada, o déficit já não existe). Confirmar.
3. **Glicose sem "jejum"** entra na regra (proposta, mais protetora).
4. **O que devolve o déficit:** só "Já falei com o médico". Um exame novo, confirmado, abaixo do corte, também deveria
   devolver? Proposta: não sozinho; continua pedindo a conversa com o médico.
5. **Diabetes sem insulina** marcado na pergunta de novo: hoje não há regra própria em `motor.md` (só o diabetes com
   insulina). Decidir se o déficit volta só depois de "Já falei com o médico".
6. **TFG em quem treina pesado ou usa creatina:** a creatinina alta pela massa muscular pode baixar a TFG estimada
   (KDIGO 2024 sugere a cistatina C nesses casos) [confirmado]. A regra não muda por isso (o app não interpreta); o
   texto fixo da TFG já cita músculo e creatina.
7. **A lista "médico logo"** (seção 4) é proposta da pesquisa que a DEC-065 não adotou para mudar o app. O "3 vezes o
   máximo" de TGO e TGP não tem fonte. Decidir se a frase mais firme entra.
