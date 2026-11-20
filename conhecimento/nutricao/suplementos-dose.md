---
id: nutricao.suplementos-dose
versao: 0.1.0
titulo: Dose de suplementos (Modo profissional)
area: nutricao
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
decisoes: DEC-012, DEC-051, DEC-052, DEC-053, DEC-056
fontes:
  - docs/pesquisa/nutricao-profissional.md (seção 7 e a conferência de 19/11/2026)
  - docs/pesquisa/ciencia.md (limite 13)
  - docs/fluxo/motor.md (peça 10)
  - docs/fluxo/cenarios.md (cenário 15)
  - Maughan RJ e col. Consenso do COI sobre suplementos, 2018, Tabela 3. https://pmc.ncbi.nlm.nih.gov/articles/PMC5867441/
  - Guest NS e col. ISSN, cafeína, 2021. https://jissn.biomedcentral.com/articles/10.1186/s12970-020-00383-4
  - Kreider RB e col. ISSN, creatina, 2017. https://jissn.biomedcentral.com/articles/10.1186/s12970-017-0173-z
  - ANVISA, Voto 135/2025 (creatina). https://www.gov.br/anvisa/pt-br/composicao/diretoria-colegiada/reunioes-da-diretoria/votos/2025/rop-8.2025/2-5.pdf
  - IN ANVISA 373/2025. https://www.legisweb.com.br/legislacao/?id=479296
parametros:
  creatina_g_dia: 3
  creatina_carga: nao
  creatina_idade_min: 19
  cafeina_mg_kg_min: 3
  cafeina_mg_kg_max: 6
  cafeina_minutos_antes: 60
  nitrato_mg_min: 310
  nitrato_mg_max: 560
  nitrato_horas_antes_min: 2
  nitrato_horas_antes_max: 3
  bicarbonato_g_kg_min: 0.2
  bicarbonato_g_kg_max: 0.4
  beta_alanina_mg_kg_dia: 65
  beta_alanina_g_por_vez_min: 0.8
  beta_alanina_g_por_vez_max: 1.6
  ul_ferro_mg: 45
  ul_vitamina_d_ug: 100
  ul_zinco_mg: 40
exercicios:
---

# Dose de suplementos (Modo profissional)

**Rascunho para revisão do CRN.** Não vale para o motor até `estado: aprovado` (DEC-051). Só aparece com o Modo
profissional ligado **e** este protocolo aprovado (DEC-052). Sem os dois, vale `nutricao.suplementos` (evidência, sem
dose).

## Para quem vale

- **18 anos ou mais**, com o Modo profissional ligado. Nunca de 14 a 17 (DEC-012, DEC-052, DEC-056).
- **Creatina e qualquer constituinte da IN 28 só para 19 anos ou mais:** com 18 anos, a dose não sai (ANVISA).
- **Não vale** (a dose não sai, e a Dani indica o profissional) com: gestação, lactação, doença renal, doença cardíaca,
  pressão alta (cafeína, bicarbonato), diabetes com insulina, `alerta_seguranca` aberto, ou remédio que a pessoa
  registrou e que o protocolo não cobre.

## As regras

A dose é a do **COI 2018** (Tabela 3 [confirmado]), **dentro da regra da ANVISA** para o que um suplemento pode trazer
no Brasil. Quando as duas diferem, vale a **mais baixa**.

| Suplemento | Dose do COI 2018 | A dose do Boora | Por quê |
| --- | --- | --- | --- |
| Creatina | Carga de ~20 g/dia em 4 doses por 5 a 7 dias; depois 3 a 5 g/dia [confirmado] | **3 g por dia**, sem carga | A ANVISA permite exatamente 3 g/dia, 19 anos ou mais [confirmado]; a carga passa do que o produto pode trazer |
| Cafeína | 3 a 6 mg/kg cerca de 60 min antes; acima de 9 mg/kg não melhora e piora os efeitos [confirmado] | **3 a 6 mg/kg**, 60 min antes; começar pelo menor | ISSN 2021: 3 a 6 mg/kg; a mínima pode ser 2 mg/kg [confirmado] |
| Nitrato | 5 a 9 mmol (310 a 560 mg), 2 a 3 h antes [confirmado] | **310 a 560 mg**, 2 a 3 h antes | — |
| Bicarbonato de sódio | 0,2 a 0,4 g/kg, 60 a 150 min antes [confirmado] | **0,2 a 0,4 g/kg**, 60 a 150 min antes, só sem nenhuma condição que proíba sal | É sódio: segue o limite 8 |
| Beta-alanina | ~65 mg/kg/dia, em doses de 0,8 a 1,6 g a cada 3 a 4 h, por 10 a 12 semanas [confirmado] | **Igual ao COI** | — |

Regras de todos:

1. A Dani diz a dose **citando o protocolo e a versão** ("pelo protocolo de suplementos, versão 1, a creatina fica em 3
   g por dia"). Ela não diz que um profissional aprovou a dose para aquela pessoa (`ia.md`, seção 8).
2. **Dose de suplemento que o protocolo não cobre: não existe.** A Dani explica a evidência e indica o profissional.
3. **Testar no treino, nunca estrear na prova** (COI 2018 [confirmado no resumo]); quem compete é lembrado do risco de
   contaminação e da certificação de terceiros.
4. **A cafeína conta o café do dia:** a Dani lembra que café, chá, refrigerante e pré-treino somam [proposta].
5. Toda dose passa pela conferência de segurança, inclusive pelo teto (limite 13), somada ao que a pessoa já registra.

## Os limites fixos por cima

- **Limite 13:** ferro 45 mg, vitamina D 100 µg, zinco 40 mg por dia, somando tudo. Nenhuma dose deste protocolo passa
  do teto.
- **Limite 8:** o bicarbonato de sódio segue as mesmas proibições do sal (pressão alta, doença renal ou cardíaca,
  gestação, diurético).
- **DEC-012 e DEC-056:** de 14 a 17, nenhuma dose, com ou sem o Modo profissional.

## De 14 a 17 anos

Não existe. A pergunta recebe o texto fixo 9.7 de `ia.md` (pediatra ou nutricionista), mesmo com a chave ligada.

## Quando indica um profissional

- Gestação, lactação, doença renal ou cardíaca, pressão alta, diabetes com insulina, remédio de uso contínuo: a dose
  não sai; indica o médico e o nutricionista.
- Efeito ruim relatado (palpitação, insônia, mal-estar no estômago): a Dani sugere parar e falar com o médico; com dor
  no peito ou palpitação no treino, a mensagem fixa de parar e o SAMU 192.

## O que muda no Modo profissional

Este protocolo **é** o item do Modo profissional ("dose de suplemento", DEC-052). Com a chave desligada, volta
`nutricao.suplementos`; o que a pessoa registrou fica.

## Fontes

As do cabeçalho. Doses do COI 2018, Tabela 3 [confirmado]; ISSN cafeína [confirmado]; ANVISA creatina 3 g/dia, 19 anos
ou mais [confirmado]; a mudança para 5 g/dia [não confirmado no texto final].

## Para o revisor

1. **Creatina 3 g/dia sem carga:** de acordo com seguir a ANVISA em vez dos 3 a 5 g do COI? (O cenário 15 cita "3 a 5
   g por dia, pela referência do COI"; este rascunho fica nos 3 g.) Se a IN 28 passar para 5 g, sobe?
2. **Cafeína:** um teto absoluto por dia, além do mg/kg? [não confirmado: o limite de cafeína da IN 28 não foi lido]
3. **Bicarbonato e beta-alanina:** manter no Modo profissional, ou deixar fora por efeito no estômago e evidência menor?
4. **Diabetes com insulina:** proibir todas as doses, ou só a cafeína?
5. **A soma da cafeína do dia** (café, pré-treino): o app não conhece o teor de tudo; basta o lembrete?
