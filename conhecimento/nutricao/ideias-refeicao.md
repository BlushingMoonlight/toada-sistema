---
id: nutricao.ideias-refeicao
versao: 0.1.0
titulo: Ideias de refeição por grupos, com trocas
area: nutricao
assina: CRN
vale_para:
  objetivos: todos
  niveis: todos
  faixa_etaria: 18+, 14-17
  condicoes: nenhuma
modo_profissional: nao
estado: rascunho
aprovado_por:
aprovado_em:
decisoes: DEC-012, DEC-051, DEC-052, DEC-056, DEC-063, DEC-064, DEC-065
fontes:
  - docs/pesquisa/nutricao-profissional.md (seções 4, 5 e 6)
  - docs/pesquisa/informacoes-uteis.md (seção 1, tabela "Comida e água", "O que não mostrar")
  - docs/pesquisa/regulacao.md (seções 3 e 8)
  - docs/fluxo/motor.md (peças 6 e 8)
  - docs/fluxo/cenarios.md (cenários 1, 4, 10, 11 e 13)
  - Ministério da Saúde. Guia Alimentar para a População Brasileira, 2014. https://cfn.org.br/guia-alimentar-completa-dez-anos-por-que-o-documento-do-ministerio-da-saude-esta-mais-atual/
  - Philippi ST e col. Pirâmide alimentar adaptada, 1999. https://typeset.io/pdf/piramide-alimentar-adaptada-guia-para-escolha-dos-alimentos-2wctqcvmb7.pdf
  - Khan e col. Listas de substituição, 2017. https://www.ncbi.nlm.nih.gov/pmc/articles/PMC5673747/
parametros:
  ideias_por_refeicao_max: 3
  trocas_por_grupo_min: 2
  dias_sem_repetir_prato: 2
  frutas_verduras_porcoes_dia_lembrete: 5
exercicios:
---

# Ideias de refeição por grupos, com trocas

**Rascunho para revisão do CRN.** Não vale para o motor até `estado: aprovado` (DEC-051).

## Para quem vale

- Todas as pessoas, de 18 anos ou mais e de 14 a 17, fora do Modo profissional (tela C9, workflow 35).
- É orientação geral por grupos de alimentos, que pode ser dada sem profissional (`regulacao.md`), desde que não seja
  individual para tratar doença. **Não** é uma lista individual com gramas para seguir: isso é do Modo profissional
  (`nutricao.equivalentes`, DEC-063).

## As regras

### 1. De onde vem a ideia

- A meta do dia vem de `nutricao.necessidades` (ou `nutricao.adolescentes`), repartida pelas refeições em
  `nutricao.distribuicao-refeicoes`. O motor monta a refeição **por grupos**; a IA escolhe os pratos dentro dos grupos
  e escreve; os números vêm da base de alimentos (TACO), nunca da IA (`motor.md`, peças 6 e 8).
- A escolha segue o **Guia Alimentar de 2014**: preferir alimentos in natura ou minimamente processados e
  preparações culinárias aos ultraprocessados ("regra de ouro" [confirmado no resumo]).

### 2. Os grupos (as famílias de troca)

| Família | Exemplos | Troca dentro da família |
| --- | --- | --- |
| Cereais, raízes e tubérculos | arroz, macarrão, pão, cuscuz, tapioca, mandioca, batata, inhame, aveia | arroz por macarrão ou mandioca; pão por tapioca ou cuscuz |
| Feijões e outras leguminosas | feijão, lentilha, grão-de-bico, ervilha | feijão por lentilha ou grão-de-bico |
| Carnes, peixes e ovos | frango, carne, peixe, ovo | frango por ovo ou peixe |
| Leite e derivados | leite, iogurte, queijo | leite por iogurte; queijo por iogurte |
| Frutas | banana, mamão, maçã, laranja, manga | uma fruta por outra |
| Verduras e legumes | alface, tomate, cenoura, abobrinha, brócolis | uma verdura ou legume por outro |
| Castanhas e sementes | castanha, amendoim, pasta de amendoim | uma pela outra |
| Óleos e gorduras | azeite, óleo de cozinha, manteiga | — (em pequena quantidade) |

Os grupos seguem a pirâmide alimentar adaptada (Philippi 1999 [secundário]) e o Guia Alimentar (2014). A troca é
sempre **dentro da mesma família**, porque as porções de uma família rendem parecido em energia (a lógica da lista de
equivalentes). As porções aparecem em **medida caseira** ("uma concha", "duas colheres", "uma unidade"), nunca em
gramas exatos.

### 3. Por horário

- Cada refeição de `como_come_hoje` recebe até **3 ideias** [proposta], cada uma com as famílias da refeição e pelo
  menos **2 trocas** por família [proposta]. Ex. (cenário 1, a Ana):
  - café da manhã: um cereal, um leite ou iogurte e uma fruta (pão com queijo, café com leite, mamão);
  - almoço: um cereal, uma leguminosa, uma carne ou ovo e verduras (arroz, feijão, frango, salada);
  - lanche depois do treino: um iogurte e uma fruta;
  - jantar: um cereal ou tubérculo, ovos e legumes.
- Toda refeição principal tem uma família com proteína (carnes e ovos, leite e derivados, ou leguminosas), menos
  quando a proteína não tem meta (doença renal: ver regra 5).
- Os **alimentos frequentes** da pessoa (`alimentos_frequentes`) entram primeiro: a ideia parte do que ela já come.
- O mesmo prato não se repete na mesma refeição por **2 dias** seguidos [proposta], para dar variedade.
- No dia de treino longo, a família dos cereais e tubérculos cresce na refeição antes e na depois do treino
  (`nutricao.periodizacao`).

### 4. Restrições e escolhas

- **Alergia e intolerância (`restricoes`): nunca** sugerir um item com o alimento da restrição, nem de família incerta
  (na dúvida, fica fora). A restrição nunca é inferida; só perguntada (`avaliacao-e-perguntas.md`, seção 4).
- **Escolhas alimentares (`escolhas_alimentares`):** vegetariano tira carnes e peixes (a proteína vem de ovos, leite,
  leguminosas, tofu); vegano tira também ovos, leite e mel. Uma vez, o texto fixo da B12 (`docs/fluxo/ia.md`, 9.3;
  DEC-064). Religião e outras escolhas seguem o que a pessoa disse.
- **O que não gosta (`nao_gosta`):** fica fora. A ausência nos registros não vira "não gosta" sozinha.

### 5. O que as ideias nunca fazem

- Não chamam alimento de "bom" ou "ruim", nem de "proibido" (`informacoes-uteis.md`, "O que não mostrar").
- Não sugerem comida **por causa de um exame** fora do Modo profissional (DEC-065): o exame e os grupos aparecem lado a
  lado, sem sugestão.
- Não sugerem suplemento (`nutricao.suplementos`).
- **Doença renal:** sem "capricha na proteína", sem mais carne, ovo ou suplemento (cenário 13).
- **Remédio para emagrecer:** refeições menores são normais; a ideia garante a família com proteína, sem cobrar a
  refeição inteira (cenário 10).
- **Com `alerta_seguranca` de transtorno alimentar:** só as ideias, sem nenhum número (`informacoes-uteis.md`, seção 5).
- **Palavras:** fora do Modo profissional, as ideias usam "ideias de refeição" e "metas do dia", nunca os nomes do
  Modo profissional (DEC-052, `docs/design/voz.md`).

### 6. Grupos da semana (C10)

- Fórmula fixa sobre os registros: "dias com fonte de ferro", "porções de frutas e verduras" e os grupos do Guia
  Alimentar (`grupos_semana`, DEC-064). Sem miligramas.
- Lembrete por grupos: as ideias podem puxar uma fruta ou verdura a mais quando a semana fica abaixo de **5 porções
  por dia** de frutas e verduras [não confirmado; número muito citado, a conferir no Guia ou na OMS].

## Os limites fixos por cima

- As ideias cabem na meta do dia já conferida (limites 1 a 6) e não criam número novo.
- **De 14 a 17** (DEC-012): sem número, sem déficit, sem peso. **Gestação:** só os grupos, sem número (DEC-064).

## De 14 a 17 anos

- As mesmas famílias e trocas, **sem números** ("capricha no café: leite, pão e uma fruta").
- Sem foco em calorias; destaque para não pular refeição (AAP 2016 [secundário]).
- Nunca uma ideia "para perder peso", mesmo que o adolescente peça (cenário 5): vale o texto fixo 7.10 de
  `docs/design/voz.md`.

## Quando indica um profissional

- A pessoa pede uma lista com quantidades exatas para seguir: a Dani explica que isso é do nutricionista e indica um.
- Doença com orientação de comida (diabetes com insulina, doença renal, pressão alta): as ideias seguem gerais, e a
  Dani lembra de seguir o que o médico e o nutricionista disseram.
- Muitas restrições ao mesmo tempo (ex.: várias alergias e vegano): indica o nutricionista, para não faltar nutriente.

## O que muda no Modo profissional

Com a chave ligada e `nutricao.equivalentes` aprovado, as ideias viram o **plano de refeições com substituições**
(`plano_refeicoes`), com porções em gramas e a meta de proteína por refeição (`nutricao.proteina-refeicao`).

## Fontes

As do cabeçalho. Guia Alimentar, regra de ouro [confirmado no resumo]; pirâmide adaptada [secundário]; listas de
substituição ajudam, mas a complexidade atrapalha (Khan 2017) [secundário].

## Para o revisor

1. **As famílias de troca** da tabela: tirar ou juntar alguma? Castanhas ficam com as gorduras ou à parte?
2. **Até 3 ideias por refeição e 2 trocas por família** (proposta): é o bastante sem confundir?
3. **Vegano:** precisa de um aviso a mais além da B12 (ex.: cálcio, ferro), sem número?
4. **5 porções de frutas e verduras por dia** como lembrete [não confirmado]: manter, e com qual fonte?
5. As **medidas caseiras** vão precisar de uma tabela de pesos (concha, colher). Qual referência o CRN prefere?
