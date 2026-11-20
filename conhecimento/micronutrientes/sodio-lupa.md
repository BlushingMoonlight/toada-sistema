---
id: micronutrientes.sodio-lupa
versao: 0.1.0
titulo: O sódio pela lupa dos industrializados
area: micronutrientes
assina: CRN
vale_para:
  objetivos: todos
  niveis: todos
  faixa_etaria: 18+, 14-17
  condicoes: nenhuma, pressao_alta, doenca_renal, gestacao
modo_profissional: nao
estado: rascunho
aprovado_por:
aprovado_em:
decisoes: DEC-029, DEC-051, DEC-064
fontes:
  - docs/pesquisa/micronutrientes.md (conferência de 20/11/2026, seções 2, 4 e 6)
  - docs/pesquisa/ciencia.md (limite 8)
  - docs/fluxo/motor.md (seção 3, "Sal")
  - ANVISA. IN 75/2020, Anexos II e XV (texto compilado; https://anvisalegis.datalegis.net)
  - ANVISA. RDC 429/2020, arts. 5º, 6º e 18 (texto compilado; https://anvisalegis.datalegis.net)
  - POF 2017-2018, IBGE (https://biblioteca.ibge.gov.br/visualizacao/livros/liv101742.pdf)
  - Sarno F e col. Rev Saúde Pública 2013 (https://scielosp.org/pdf/rsp/2013.v47n3/571-578/en)
parametros:
  lupa_sodio_min_mg_100g: 600
  lupa_sodio_min_mg_100ml: 300
  lupa_comparacao: maior_ou_igual
  vdr_sodio_rotulo_mg: 2000
  mostrar_sodio_mg: nao
exercicios:
---

# O sódio pela lupa dos industrializados

**Rascunho para revisão do CRN.** Não vale para o motor até `estado: aprovado` (DEC-051).

## Para quem vale

Para todos, de 14 anos em diante, **fora do Modo profissional** (DEC-064, Q-142). Vale também para quem tem pressão
alta, doença renal ou está na gestação: para essas pessoas, a lupa é a única informação de sódio, e o sal nunca é
sugerido (limite 8).

Este protocolo **não sugere sal**, para ninguém. A sugestão de sal no treino é de outro protocolo (hidratação e sódio,
pasta `nutricao/`), só de 18 anos ou mais e pelas regras do limite 8.

## As regras

### Por que só a lupa

- A foto **não vê** o sal de adição nem o tempero pronto. Na POF 2008-2009, **74,4% do sódio disponível em casa**
  vinha de sal e de temperos à base de sal [secundário, Sarno e col. 2013]. Mesmo o recordatório de 24 h da POF teve
  correlação de só 0,30 com o sódio da urina (`nutricao-profissional.md`, seção 2).
- O **rótulo** é a fonte mais confiável de sódio de um industrializado: o sódio é obrigatório na tabela nutricional
  [confirmado, RDC 429, art. 5º].
- Por isso, fora do Modo profissional, o app **não mostra o número** de sódio do dia (`mostrar_sodio_mg: nao`). O
  `sodio_dia` continua sendo calculado por dentro, para o Modo profissional e para o protocolo de hidratação.

### A lupa

- A lupa frontal aparece quando o produto tem **600 mg ou mais de sódio por 100 g**, ou **300 mg ou mais por 100 ml**
  nos líquidos [confirmado, IN 75, Anexo XV; RDC 429, art. 18]. O corte é **"maior ou igual"**
  (`lupa_comparacao: maior_ou_igual`).
- O app usa a lupa **como está no rótulo**. Quando o rótulo não foi fotografado, mas a tabela tem o sódio por 100 g
  (ou por 100 ml), o app calcula a lupa com o mesmo corte (proposta). Sem o dado de sódio, o produto não entra na
  conta: nunca vira "sem lupa".
- A lupa também avisa açúcar adicionado (15 g ou mais por 100 g; 7,5 g por 100 ml) e gordura saturada (6 g; 3 g)
  [confirmado, IN 75, Anexo XV]. Este protocolo trata só do sódio; a Dani pode explicar as outras duas do mesmo jeito.

### O que a pessoa vê

1. Os **industrializados com lupa de sódio** da semana, pelo nome ("biscoito salgado, 3 vezes").
2. Sempre junto, o aviso fixo de que **o sal de casa não entra**. Rascunho do texto: "Aqui entram só os produtos com
   rótulo. O sal que você põe na comida de casa não entra nesta conta."
3. A Dani pode explicar a lupa em linguagem simples, sem julgar o alimento: "Esse biscoito tem a lupa de sódio alto.
   Quer ver outra ideia de lanche?" (`cenarios.md`, cenário 8).

### O que a pessoa não vê

- O número de miligramas de sódio do dia ou da semana.
- O %VD de sódio como meta. O VDR de sódio do rótulo é **2.000 mg** [confirmado, IN 75, Anexo II]
  (`vdr_sodio_rotulo_mg`), um número igual para todos, que **só explica o rótulo** e nunca é meta pessoal (DEC-064,
  Q-144).
- Uma pergunta nova sobre o sal de adição (proposta da pesquisa, mantida).

## Os limites fixos por cima

- **Limite 8** (`ciencia.md`): nunca sugerir sal extra para pressão alta, doença renal, doença cardíaca, gestação ou
  diurético; para os demais, só em treino de mais de 2 h ou calor, e só de 18 anos ou mais. Este protocolo não tem
  parâmetro de sugestão de sal.
- O `sodio_dia` estimado pode reforçar uma sugestão de sal do protocolo de hidratação, nunca criá-la sozinho
  (`motor.md`, seção 3).
- As regras de 14 a 17 (DEC-012, DEC-029): nunca sugestão de sal.

## De 14 a 17 anos

- **Só a lupa explicada**, sem nenhum número: nem miligramas, nem %VD, nem os cortes de 600 mg e 300 mg.
- A Dani explica o que é a lupa ("este símbolo avisa que o produto tem muito sódio para o tamanho"), sem julgar o
  alimento e sem falar de corpo ou peso.
- **Nunca há sugestão de sal** (DEC-029). O responsável não vê a lista de produtos, salvo se o adolescente quiser
  (DEC-064, Q-149).

## Quando indica um profissional

- Pressão alta, doença renal ou doença cardíaca marcadas: a meta de sódio é do médico e do nutricionista. A Dani diz
  isso uma vez quando a pessoa pergunta sobre sódio.
- De 14 a 17: o pediatra, se o adolescente perguntar sobre sal ou pressão.

## O que muda no Modo profissional

O sódio em miligramas (`sodio_dia` e a semana), com a faixa de erro e separando **rótulo** de **comida de casa**,
entra pelo protocolo [nutrientes-profissional.md](nutrientes-profissional.md). A lupa e o aviso continuam aparecendo.

## Fontes

- IN 75/2020, Anexo II (VDR) e Anexo XV (lupa) [confirmado na conferência de 20/11/2026].
- RDC 429/2020, art. 5º (sódio obrigatório) e art. 18 (lupa) [confirmado].
- POF 2017-2018, IBGE: 53,5% acima do limite de sódio [confirmado, p. 100].
- Sarno e col. 2013: 74,4% do sódio de casa vem do sal e de temperos [secundário].
- Revisão da rotulagem aberta pela ANVISA em 2025 [secundário; situação em novembro de 2026 não confirmada].

## Para o revisor

1. Calcular a lupa pela tabela quando o rótulo não foi fotografado: o CRN concorda?
2. O texto fixo "o sal de casa não entra" (rascunho acima) precisa da revisão do CRN e da publicação pela área do
   administrador (DEC-011).
3. A ANVISA abriu revisão da rotulagem em 2025 **[secundário; situação atual não confirmada]**. Se os cortes da lupa
   mudarem, este protocolo muda junto.
4. Para pressão alta e doença renal, a Dani só indica o profissional. O CRN quer algum texto fixo a mais?
