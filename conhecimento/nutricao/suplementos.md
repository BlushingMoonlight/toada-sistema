---
id: nutricao.suplementos
versao: 0.1.0
titulo: Suplementos: a evidência e o teto (sem dose)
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
decisoes: DEC-012, DEC-051, DEC-052, DEC-053, DEC-056, DEC-064
fontes:
  - docs/pesquisa/nutricao-profissional.md (seção 7 e a conferência de 19/11/2026)
  - docs/pesquisa/ciencia.md (limite 13)
  - docs/fluxo/motor.md (peça 10)
  - docs/fluxo/ia.md (seções 6 e 9)
  - Maughan RJ e col. Consenso do COI sobre suplementos, 2018. https://pmc.ncbi.nlm.nih.gov/articles/PMC5867441/
  - Kreider RB e col. ISSN, creatina, 2017. https://jissn.biomedcentral.com/articles/10.1186/s12970-017-0173-z
  - Guest NS e col. ISSN, cafeína, 2021. https://jissn.biomedcentral.com/articles/10.1186/s12970-020-00383-4
  - ANVISA, RDC 243/2018 e IN 28/2018. https://antigo.anvisa.gov.br/documents/10181/3898888/%289%29IN_28_2018_COMP.pdf/96d76e7f-78c3-4fce-a2b2-561805d9b4b3
  - ANVISA, Voto 135/2025 (creatina). https://www.gov.br/anvisa/pt-br/composicao/diretoria-colegiada/reunioes-da-diretoria/votos/2025/rop-8.2025/2-5.pdf
  - IN ANVISA 373/2025. https://www.legisweb.com.br/legislacao/?id=479296
  - ITA, suplementos e doping. https://ita.sport/athlete-hub/supplements/
parametros:
  ul_ferro_mg: 45
  ul_vitamina_d_ug: 100
  ul_zinco_mg: 40
  anvisa_creatina_g_dia: 3
  anvisa_creatina_idade_min: 19
  sugere_comecar_suplemento: nao
exercicios:
---

# Suplementos: a evidência e o teto (sem dose)

**Rascunho para revisão do CRN.** Não vale para o motor até `estado: aprovado` (DEC-051).

## Para quem vale

- **18 anos ou mais**, fora do Modo profissional. A dose fica em `nutricao.suplementos-dose`, só no Modo profissional.
- De 14 a 17, vale `nutricao.adolescentes`: resposta fixa que indica pediatra ou nutricionista (DEC-056).

## As regras

### 1. O que a Dani faz

- **Explica a evidência** (o que tem, o que não tem, o risco de contaminação) e **registra** o que a pessoa já usa
  (`suplementos`, com a dose que ela diz). **Não sugere começar, nem dose, nem marca** (DEC-056; `ia.md`, seção 6,
  regra 10).
- Explica com os trechos deste protocolo e cita o protocolo (DEC-053).

### 2. A evidência (COI 2018)

Só poucos suplementos têm boa evidência de rendimento: **cafeína, creatina, tampões (bicarbonato; talvez
beta-alanina) e nitrato** [confirmado no resumo]. A resposta varia muito entre pessoas, o teste deve ser no treino e
não na prova, e o COI recomenda fortemente a orientação de um profissional [confirmado no resumo].

| Suplemento | O que a Dani pode dizer | Para quem ela não fala do assunto como suplemento |
| --- | --- | --- |
| Creatina | Ajuda em esforços curtos e repetidos de alta intensidade (alegação aprovada na IN 28 [confirmado]); segura em pessoas saudáveis nos estudos (ISSN 2017 [confirmado no resumo]) | Doença renal; gestação; lactação; menores de 19 (ANVISA) |
| Cafeína | Melhora o rendimento em várias provas (ISSN 2021 e COI 2018 [confirmado]); muita cafeína dá efeitos ruins | Gestação; lactação; pressão alta; doença cardíaca |
| Nitrato (beterraba) | Pode ajudar em esforços de resistência (COI 2018 [confirmado no resumo]) | Doença renal [proposta] |
| Bicarbonato | É um tampão: pode ajudar em esforços intensos (COI 2018 [confirmado no resumo]); pode dar mal-estar no estômago [não confirmado] | Pressão alta, doença renal, cardíaca (é sódio) |
| Beta-alanina | Evidência menor ("talvez", COI 2018) | — |
| Proteína em pó (whey) | É comida em pó: conta na proteína do dia, como qualquer alimento | Doença renal (sem meta de proteína; indica o nefrologista) |
| Outros | Sem boa evidência de rendimento pelo COI 2018 | — |

- **Contaminação e doping:** a certificação de terceiros reduz, mas não elimina o risco; a agência antidoping não
  aprova suplementos [secundário]. A Dani avisa quem compete.
- **B12 de vegetarianos e veganos:** uma vez, o texto fixo 9.3 de `ia.md` (alimento fortificado ou suplemento, falar
  com médico ou nutricionista), sem dose (DEC-064).
- **Gestação:** o pré-natal cuida de ferro, ácido fólico e cálcio (texto fixo 9.4); sem nada sobre suplemento de
  rendimento.

### 3. As regras do Brasil (ANVISA)

- Marco: **RDC 243/2018**; listas, limites por grupo de idade e alegações: **IN 28/2018** [secundário], alterada pela
  **IN 373, de 05/06/2025** [confirmado].
- **Creatina:** só em suplemento para **19 anos ou mais**, com **exatamente 3 g por dia**, e o rótulo "não deve ser
  consumido por gestantes, lactantes e crianças" [confirmado, regra descrita no Voto 135/2025]. A proposta de subir o
  máximo para 5 g/dia [confirmado: a proposta] não teve o texto final confirmado.
- Em jun/2026, o extrato fluido de guaraná entrou como fonte de cafeína para 19 anos ou mais (Voto 166/2026)
  [confirmado]. O limite de cafeína em mg da IN 28 **não foi confirmado**.
- As listas mudam várias vezes por ano: este protocolo pede revisão a cada mudança da IN 28.

### 4. O teto (UL): aviso, nunca dose (DEC-056, limite 13)

- O motor soma a dose diária registrada de cada nutriente com teto, de todos os suplementos (`motor.md`, peça 10):
  - **ferro 45 mg**, **vitamina D 100 µg (4.000 UI)**, **zinco 40 mg** por dia (UL das DRIs, adultos [secundário;
    conferir nas tabelas do NASEM]).
- **Acima do teto:** o texto fixo 9.5 de `ia.md` ("passa do limite seguro de uso diário... fale com o médico ou o
  nutricionista"), com "Entendi" e "Corrigir a dose". Não pausa metas e **não diz outra dose**.
- O aviso vale do mesmo jeito no Modo profissional, para a dose registrada e para a dose sugerida.

## Os limites fixos por cima

- **Limite 13:** teto do ferro, da vitamina D e do zinco; acima, aviso e indicação do profissional, nunca uma dose.
- **Limite 5:** proteína em pó entra na proteína do dia (até 2,4 g/kg; sem meta com doença renal).
- **DEC-012 e DEC-056:** de 14 a 17, nenhuma sugestão de suplemento.

## De 14 a 17 anos

Este protocolo não vale. Vale `nutricao.adolescentes`: qualquer pergunta sobre suplemento recebe o texto fixo 9.7
(pediatra ou nutricionista), sem dose e sem "pode tomar". O teto da faixa (zinco 34 mg) vale para o que o adolescente
já registra.

## Quando indica um profissional

- Toda pergunta de "quanto tomar" ou "qual marca": a Dani explica a evidência e indica o nutricionista ou o médico.
- Remédio junto com suplemento (interação): indica o médico; a Dani não responde sobre remédio.
- Doença renal e a pergunta de whey ou creatina: texto fixo 7.8 e o nefrologista (cenário 13).
- Teto passado: texto fixo 9.5.

## O que muda no Modo profissional

Com a chave ligada e `nutricao.suplementos-dose` aprovado, a Dani pode dizer a dose daquele protocolo, citando o
protocolo e a versão, sempre dentro da ANVISA e do teto (limite 13).

## Fontes

As do cabeçalho. COI 2018 [confirmado]; ISSN creatina [confirmado no resumo] e cafeína [confirmado]; ANVISA creatina
3 g, 19 anos ou mais [confirmado]; limite de cafeína da IN 28 [não confirmado]; UL de ferro, vitamina D e zinco
[secundário].

## Para o revisor

1. **A tabela de evidência:** tirar ou pôr algum suplemento? O mal-estar no estômago com bicarbonato está não
   confirmado.
2. **Nitrato com doença renal** (proposta): manter fora?
3. **18 anos e a creatina:** a ANVISA só permite o produto para 19 anos ou mais. A Dani deve tratar quem tem 18 como
   14 a 17 neste assunto (sem conteúdo sobre começar), como proposta?
4. **Os tetos (UL)** de ferro, vitamina D e zinco estão [secundário]: conferir nas tabelas do NASEM.
5. **A IN 28 e a creatina de 5 g:** conferir se a mudança entrou no texto final.
