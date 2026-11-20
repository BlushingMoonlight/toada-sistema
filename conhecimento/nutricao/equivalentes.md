---
id: nutricao.equivalentes
versao: 0.1.0
titulo: Grupos de equivalentes e substituições (Modo profissional)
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
decisoes: DEC-051, DEC-052, DEC-063, DEC-064
fontes:
  - docs/pesquisa/nutricao-profissional.md (seção 5)
  - docs/pesquisa/informacoes-uteis.md (seção 1)
  - docs/fluxo/motor.md (peças 6 e 8)
  - NEPA/Unicamp. Tabela Brasileira de Composição de Alimentos (TACO), 4ª edição, 2011.
  - Philippi ST e col. Pirâmide alimentar adaptada, 1999. https://typeset.io/pdf/piramide-alimentar-adaptada-guia-para-escolha-dos-alimentos-2wctqcvmb7.pdf
  - Khan e col. Listas de substituição, 2017. https://www.ncbi.nlm.nih.gov/pmc/articles/PMC5673747/
  - FAPESP, TBCA. https://agencia.fapesp.br/tabela-brasileira-de-composicao-de-alimentos-se-transforma-em-ecossistema-digital-de-pesquisa/59305
parametros:
  porcao_cereais_kcal: 150
  porcao_verduras_legumes_kcal: 15
  porcao_frutas_kcal: 35
  porcao_leite_derivados_kcal: 120
  porcao_carnes_ovos_kcal: 190
  porcao_oleos_gorduras_kcal: 73
  porcao_acucares_kcal: 110
  troca_tolerancia_energia_pct: 10
  troca_tolerancia_proteina_g: 5
  arredondamento_porcao: 0.5
exercicios:
---

# Grupos de equivalentes e substituições (Modo profissional)

**Rascunho para revisão do CRN.** Não vale para o motor até `estado: aprovado` (DEC-051). Só aparece com o Modo
profissional ligado **e** este protocolo aprovado (DEC-052). Sem os dois, valem as ideias por grupos de
`nutricao.ideias-refeicao`.

## Para quem vale

- **18 anos ou mais**, com o Modo profissional ligado. Nunca de 14 a 17 (DEC-012, DEC-052).
- Não vale com doença renal, diabetes com insulina, gestação ou lactação até o protocolo de condições especiais dizer
  o contrário: nesses casos, o plano alimentar com quantidades é do nutricionista que acompanha a pessoa.

## As regras

### 1. O plano de refeições com substituições

- Com a chave ligada, a tela C9 vira o **plano de refeições com substituições** (`plano_refeicoes`): para cada
  refeição, as **porções por grupo** e, para cada porção, a lista de alimentos que a substituem.
- As porções saem da meta do dia (`nutricao.necessidades`), da divisão por refeição
  (`nutricao.distribuicao-refeicoes`) e da meta de proteína por refeição (`nutricao.proteina-refeicao`).
- Neste item, "plano alimentar" e "cardápio" podem aparecer (DEC-052). "Prescrição", nunca.

### 2. Os grupos e a energia por porção

Referência: pirâmide alimentar adaptada (Philippi 1999), numa versão de 2.000 kcal [secundário; material de
divulgação, conferir no livro]:

| Grupo | kcal por porção |
| --- | --- |
| Cereais, pães, raízes e tubérculos | 150 |
| Verduras e legumes | 15 |
| Frutas | 35 (há versões com 70) |
| Leite e derivados | 120 |
| Carnes e ovos | 190 |
| Óleos e gorduras | 73 |
| Açúcares e doces | 110 |
| Feijões e leguminosas | [não confirmado: a pirâmide tem o grupo; o número não está nas pesquisas] |

### 3. A lista de substituição, pela TACO

- Para cada grupo, os alimentos e a **quantidade em gramas e em medida caseira** que dá uma porção vêm da **TACO**
  (NEPA/Unicamp, 4ª edição, 597 alimentos [secundário]), a mesma base do registro (`motor.md`, peça 6).
- Um alimento entra como substituto de uma porção quando a energia fica a **±10%** da porção do grupo e, nos grupos com
  proteína (carnes e ovos, leite, leguminosas), a proteína fica a **±5 g** [proposta].
- A quantidade é arredondada para meia medida caseira (ex.: "1 e 1/2 colher de sopa") [proposta].
- Preparações prontas (receitas brasileiras): pela TBCA, quando a autorização de uso existir (Q-154, DEC-064). Até lá,
  só os alimentos da TACO.
- As restrições, escolhas e o que a pessoa não gosta saem da lista como em `nutricao.ideias-refeicao`, regra 4.

### 4. Como a pessoa usa

- Ela troca um item por outro **da mesma lista**, sem conta. Trocar entre grupos (ex.: fruta por pão) não é
  substituição: é outra refeição, e o registro mostra a diferença.
- A complexidade atrapalha a adesão (Khan 2017 [secundário]): a lista mostra primeiro os alimentos frequentes da
  pessoa, e no máximo 6 substitutos por porção [proposta].

## Os limites fixos por cima

- A soma das porções do dia é a meta do dia, já conferida: piso (limite 1), déficit (limite 2), proteína até 2,4 g/kg
  (limite 5), gordura mínima de 20% (limite 6). Se o arredondamento das porções passar de um limite, a conferência de
  segurança corta a porção, nunca o limite (DEC-051).
- A soma das porções precisa ficar a ±5% da meta do dia [proposta]; fora disso, o motor refaz as porções.

## De 14 a 17 anos

Não existe. De 14 a 17, só as ideias por grupos sem número (`nutricao.ideias-refeicao`).

## Quando indica um profissional

- Doença com orientação de comida (renal, diabetes com insulina, pressão alta), gestação e lactação: o plano com
  quantidades não sai; a Dani indica o nutricionista que acompanha a pessoa.
- A pessoa quer mudar o plano fora das trocas: indica o nutricionista.

## O que muda no Modo profissional

Este protocolo **é** o item do Modo profissional ("plano de refeições com substituições", Q-111). Com a chave
desligada, voltam as ideias por grupos; o que a pessoa registrou fica.

## Fontes

As do cabeçalho. Energia por porção da pirâmide adaptada [secundário]; TACO, 4ª edição [secundário: contagem de
itens]; listas de substituição (Khan 2017) [secundário].

## Para o revisor

1. **A tabela de porções:** a versão de 2.000 kcal da pirâmide adaptada serve, ou o CRN prefere outra lista de
   equivalentes brasileira? Conferir os números no livro (frutas: 35 ou 70 kcal?).
2. **O grupo das leguminosas:** qual a energia por porção? [não confirmado]
3. **As tolerâncias da troca** (±10% de energia; ±5 g de proteína) e a soma do dia a ±5%: de acordo?
4. **No máximo 6 substitutos por porção** (proposta): de acordo?
5. Quais **condições** podem ter o plano com quantidades depois que o protocolo de condições especiais for aprovado?
