---
id: micronutrientes.nutrientes-profissional
versao: 0.1.0
titulo: Os micronutrientes em miligramas, no Modo profissional
area: micronutrientes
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
decisoes: DEC-051, DEC-052, DEC-053, DEC-064, DEC-065
fontes:
  - docs/pesquisa/micronutrientes.md (conferência de 20/11/2026, seções 1, 3, 4 e "Cada micronutriente")
  - docs/fluxo/dados.md (nutrientes_semana, sodio_dia)
  - docs/fluxo/motor.md (seção 8)
  - NASEM 2019, Apêndice J, tabelas-resumo das DRIs (https://nap.nationalacademies.org/read/25353/chapter/28)
  - NASEM 2001, ferro, cap. 9 (https://nap.nationalacademies.org/read/10026/chapter/11)
  - TACO 4ª ed., NEPA/UNICAMP, 2011, p. 14
  - ANVISA. IN 75/2020, Anexo II (VDR)
  - Fridolfsson e col. Curr Dev Nutr 2025 (https://www.ncbi.nlm.nih.gov/pmc/articles/PMC12513282/)
  - Open Food Facts, contagem pela API em 20/11/2026
parametros:
  janela_dias: 7
  faixa_erro_foto_pct: 40
  base_completa_min_pct_gramas: 80
  ferro_rda_mg_homem: 8
  ferro_rda_mg_mulher_19_50: 18
  ferro_fator_vegetariano: 1.8
  calcio_rda_mg_19_50: 1000
  vitamina_d_rda_ug: 15
  b12_rda_ug: 2.4
  folato_rda_ug_dfe: 400
  sodio_ai_mg: 1500
  sodio_cdrr_mg: 2300
  potassio_ai_mg_homem: 3400
  potassio_ai_mg_mulher: 2600
  magnesio_rda_mg_homem_19_30: 400
  magnesio_rda_mg_homem_31_50: 420
  magnesio_rda_mg_mulher_19_30: 310
  magnesio_rda_mg_mulher_31_50: 320
  zinco_rda_mg_homem: 11
  zinco_rda_mg_mulher: 8
  estimativa_b12: nao
  estimativa_vitamina_d: nao
  estimativa_folato: nao
exercicios:
---

# Os micronutrientes em miligramas, no Modo profissional

**Rascunho para revisão do CRN.** Não vale para o motor até `estado: aprovado` (DEC-051). É item do Modo profissional
(DEC-052): só aparece com a chave ligada pelo Jean **e** este protocolo aprovado.

## Para quem vale

- 18 anos ou mais, com o Modo profissional ligado.
- **Não vale** de 14 a 17 (DEC-012, DEC-052) nem na **gestação**, que fica só com os grupos até um CRN assinar o
  protocolo próprio ([gestacao.md](gestacao.md), DEC-064). Nem para quem tem `alerta_seguranca` de alimentação aberto
  ou sinal de controle excessivo.
- Os números de referência abaixo são de **19 a 50 anos**. Para 18 anos e para 51 anos ou mais, veja "Para o
  revisor": esses números não foram conferidos nesta rodada.

## As regras

### Os nutrientes e a marca da base

São dez (DEC-064, Q-145). Cada um sai com a marca **"base completa"** ou **"base incompleta"**. O CRN pode tirar
algum.

| Nutriente | Unidade | A base cobre? (TACO / OFF) | Marca hoje | Estimativa |
| --- | --- | --- | --- | --- |
| Ferro | mg | Sim / só fortificado | base completa, se a regra abaixo passar | Sim |
| Cálcio | mg | Sim / parcial (10% dos produtos) | base completa, se a regra passar | Sim |
| Sódio | mg | Sim / sim (48% dos produtos; obrigatório no rótulo) | base incompleta para comida de casa (o sal de adição não entra) | Sim, separando rótulo e casa |
| Potássio | mg | Sim / não | base completa, se a regra passar | Sim |
| Magnésio | mg | Sim / não | base completa, se a regra passar | Sim |
| Zinco | mg | Sim / não | base completa, se a regra passar | Sim |
| Fibra | g | Sim / sim | base completa, se a regra passar | Sim |
| B12 | µg | **Não** / parcial | base incompleta | **Não**, até a TBCA (Q-154) |
| Vitamina D | µg | **Não** / não | base incompleta | **Não**, até a TBCA (Q-154) |
| Folato | µg DFE | **Não** / parcial | base incompleta | **Não**, até a TBCA (Q-154) |

- A TACO traz cálcio, ferro, magnésio, manganês, fósforo, sódio, potássio, cobre e zinco; das vitaminas, só retinol,
  niacina, B1, B2, B6 e C. **Não traz** vitamina D, vitamina E, B12 nem folato [confirmado, TACO, p. 14].
- No Open Food Facts, dos **38.580** produtos com o país Brasil, **18.459** têm sódio (48%), **3.693** têm cálcio
  (10%) e **2.368** têm ferro (6%) [confirmado, API, 20/11/2026; o número muda todo dia].
- **B12, vitamina D e folato ficam sem estimativa** até a autorização da TBCA (DEC-064, Q-143, Q-154). A linha
  aparece com "base incompleta, sem estimativa".

### A regra "base completa"

- Cada nutriente de cada alimento guarda a **origem** (TACO, rótulo, outra) e se o valor é **medido, emprestado ou
  ausente**. **Ausente nunca vira zero** (`micronutrientes.md`, seção 1).
- O nutriente da semana é "base completa" quando pelo menos **80% dos gramas** registrados têm valor medido para ele
  (`base_completa_min_pct_gramas`, **proposta**). Abaixo disso, "base incompleta", e o total não aparece: só os dias
  com dado.

### A faixa de erro

- Toda estimativa sai com faixa, nunca como número exato ("ferro: 9 a 15 mg por dia, em média").
- Para o que veio da foto, a faixa é de **±40%** (`faixa_erro_foto_pct`, **proposta**), dentro dos 30 a 50% de erro
  da foto nas calorias (`tecnico.md`, seção 6; Fridolfsson e col. 2025: cerca de 36% no peso [confirmado, no resumo]).
  A foto **subestima mais** quanto maior a porção: a faixa não é simétrica na prática.
- Para o que veio do rótulo (código de barras), a faixa é a da porção que a pessoa informou (proposta: sem erro de
  composição, só o de quantidade).
- O **sódio** separa duas linhas: o do rótulo (confiável) e o da comida de casa (sem o sal de adição, sempre "base
  incompleta").

### As referências: DRIs, nunca o VDR

As metas por pessoa vêm das **DRIs** (NASEM), por idade, sexo e escolha vegetariana (DEC-064, Q-144). Valores de 19 a
50 anos [confirmado, NASEM 2019, Apêndice J]:

| Nutriente | Homem | Mulher | Tipo |
| --- | --- | --- | --- |
| Ferro (mg) | 8 | 18 | RDA; vegetarianos × 1,8 [confirmado, NASEM 2001] |
| Cálcio (mg) | 1.000 | 1.000 | RDA |
| Vitamina D (µg) | 15 (600 UI) | 15 | RDA |
| B12 (µg) | 2,4 | 2,4 | RDA |
| Folato (µg DFE) | 400 | 400 | RDA |
| Sódio (mg) | AI 1.500; CDRR 2.300 | igual | AI e redução de risco |
| Potássio (mg) | AI 3.400 | AI 2.600 | AI |
| Magnésio (mg) | 400 (19 a 30); 420 (31 a 50) | 310 (19 a 30); 320 (31 a 50) | RDA |
| Zinco (mg) | 11 | 8 | RDA |
| Fibra (g) | **[não confirmado]** | **[não confirmado]** | AI; não conferida nesta rodada |

- **Vegetarianos:** a necessidade de ferro é **1,8 vez** maior (absorção de cerca de 10% contra 18% na mistura)
  [confirmado, NASEM 2001, cap. 9] (`ferro_fator_vegetariano`).
- **Como ler a comparação:** a RDA é feita para grupos. Abaixo dela num dia não é "falta". Abaixo da **EAR** por
  semanas, com "base completa", é sinal para o profissional olhar (`micronutrientes.md`, seção 3). As EAR não foram
  conferidas nesta rodada **[não confirmado]**.
- **O VDR da IN 75** (ferro 14 mg, cálcio 1.000 mg, sódio 2.000 mg, vitamina D 15 µg [confirmado, IN 75, Anexo II])
  **só explica o rótulo**. Nunca é meta (DEC-064). Exemplo: uma mulher de 25 anos precisa de 18 mg de ferro pela DRI,
  não de 14.
- **Atletas:** não existe DRI própria para quem treina; o ACSM (2016) pede avaliação individual [confirmado, no
  resumo]. O protocolo não sobe nenhuma referência por causa do treino.

### O que a pessoa vê

- Na tela C10, abaixo dos grupos ([grupos-semana.md](grupos-semana.md)), uma linha por nutriente: a faixa da semana,
  a referência da DRI e a marca da base. Cada linha abre "Por que este número" com este protocolo e a versão.
- A Dani pode usar "plano alimentar" nos textos deste item (DEC-052). Ela não diz "você tem falta de", não diagnostica
  e não sugere suplemento por causa destes números: dose é do protocolo de suplementos (`nutricao/`), também
  assinado.

## Os limites fixos por cima

- **Limite 13** (teto de suplemento): os tetos estão em [tetos.md](tetos.md). O UL **não é meta** [confirmado, NASEM
  2011] e nunca aparece como alvo.
- **Limite 8** (sal): os miligramas de sódio nunca criam sugestão de sal.
- As mensagens fixas e o `alerta_seguranca` ficam por cima: com alerta de alimentação, a linha some.

## De 14 a 17 anos

Este protocolo **não vale** de 14 a 17. Com a chave ligada, nada muda nessa faixa: só os grupos, sem número (DEC-012,
DEC-052). Veja [adolescentes.md](adolescentes.md).

## Quando indica um profissional

- Qualquer nutriente abaixo da EAR por 4 semanas com "base completa": a Dani sugere levar ao nutricionista (proposta).
- Pressão alta ou doença renal: a meta de sódio e de potássio é do médico e do nutricionista; o app mostra a estimativa
  sem a referência da DRI (proposta).

## O que muda no Modo profissional

Este protocolo **é** o item do Modo profissional (`nutrientes_semana`, funcionalidades 15.09 e 15.10). Com a chave
desligada, ou com o protocolo em rascunho ou em revisão, a C10 mostra só os grupos (`cenarios.md`, cenário 15).

## Fontes

- NASEM 2019, Apêndice J (RDA, AI, UL e CDRR) [confirmado em 20/11/2026].
- NASEM 2001, ferro (fator vegetariano) [confirmado].
- TACO 4ª ed., p. 14 [confirmado]; Open Food Facts, API [confirmado, 20/11/2026].
- IN 75/2020, Anexo II [confirmado].
- Fridolfsson e col. 2025 [confirmado, no resumo]; ACSM 2016 [confirmado, no resumo].

## Para o revisor

1. **Fibra:** a AI de fibra não foi conferida nesta rodada **[não confirmado]**. O CRN fornece o número (e se usa g por
   dia ou g por 1.000 kcal).
2. **18 anos e 51 ou mais:** as DRIs de 14 a 18 e de 51 em diante não foram conferidas uma a uma para este protocolo.
   Aos 18, a NASEM usa a tabela de 14 a 18 (por exemplo, ferro 11 e 15 mg, cálcio 1.300 mg [confirmado]). O CRN
   decide se o protocolo usa a tabela de 14 a 18 aos 18 anos e fornece a de 51 ou mais **[não confirmado]**.
3. **EAR:** as EAR não foram conferidas **[não confirmado]**. O sinal "abaixo da EAR por 4 semanas" depende delas.
4. A regra "base completa" com 80% dos gramas e a faixa de ±40% da foto são **propostas**.
5. O CRN quer tirar algum dos dez nutrientes (DEC-064 permite)?
6. A ferritina e a inflamação, e o efeito de remédios na B12 (metformina, omeprazol), estão **[não confirmado]**
   (conhecimento prévio); entram só como texto do profissional, não como regra.
