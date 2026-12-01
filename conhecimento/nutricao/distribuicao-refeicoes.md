---
id: nutricao.distribuicao-refeicoes
versao: 0.1.0
titulo: Distribuição da meta do dia pelas refeições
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
decisoes: DEC-012, DEC-051, DEC-052, DEC-062, DEC-063
fontes:
  - docs/pesquisa/nutricao-profissional.md (seção 4)
  - docs/pesquisa/ciencia.md (seção 4)
  - docs/pesquisa/informacoes-uteis.md (seções 1 e 5, tabela "Comida e água")
  - docs/fluxo/motor.md (peças 3 e 8)
  - Jäger R e col. ISSN, proteína e exercício, 2017. https://pubmed.ncbi.nlm.nih.gov/28642676/
  - Kerksick CM e col. ISSN, nutrient timing, 2017. https://jissn.biomedcentral.com/articles/10.1186/s12970-017-0189-4
  - Thomas DT, Erdman KA, Burke LM. AND/DC/ACSM 2016. https://pubmed.ncbi.nlm.nih.gov/26917108/
parametros:
  refeicoes_dia_min: 3
  refeicoes_dia_max: 6
  refeicoes_dia_padrao: 4
  peso_refeicao_principal: 2
  peso_lanche: 1
  proteina_comentario_refeicao_g_min: 20
  proteina_comentario_refeicao_g_kg: 0.25
  janela_depois_treino_h: 2
  treino_min_para_carboidrato_durante_min: 60
exercicios:
---

# Distribuição da meta do dia pelas refeições

**Rascunho para revisão do CRN.** Não vale para o motor até `estado: aprovado` (DEC-051).

## Para quem vale

- Todas as pessoas, de 18 anos ou mais e de 14 a 17, fora do Modo profissional.
- Este protocolo só **reparte** o que outro protocolo já calculou (`nutricao.necessidades` ou `nutricao.adolescentes`).
  Ele não cria número novo de comida, não muda a meta do dia e não tem déficit.
- A divisão vira a base das ideias de refeição (`nutricao.ideias-refeicao`). A meta de proteína **por refeição** só
  existe no Modo profissional (`nutricao.proteina-refeicao`, DEC-063).

## As regras

### 1. Quantas refeições e em que horários

- Pelos horários de `como_come_hoje`, inferidos dos registros e confirmados com a pessoa (DEC-062). Até a confirmação,
  vale o que ela disse no começo.
- De **3 a 6** ocasiões no dia; sem informação, **4** (café da manhã, almoço, lanche, jantar) [proposta]. A ISSN
  sugere refeições a cada 3 a 4 horas [confirmado no resumo]; o total do dia pesa mais que o horário para quem treina
  até 1 hora (`nutricao-profissional.md`, seção 4 [opinião]).
- Jejum intermitente não supera a mesma restrição feita no dia todo (ISSN 2017 [confirmado no resumo]). O Toada não
  propõe jejum nem pular refeição. Se a pessoa já come assim, ele reparte nas refeições que ela faz.

### 2. Como a meta do dia se reparte

- Cada refeição principal (café da manhã, almoço, jantar) recebe **2 partes** e cada lanche **1 parte** [proposta].
  Ex.: café, almoço, lanche e jantar = 2 + 2 + 1 + 2 = 7 partes; o almoço fica com 2/7 da meta do dia.
- A proteína do dia é espalhada **entre todas as refeições**, sem deixar nenhuma refeição principal sem fonte de
  proteína. O carboidrato e a gordura seguem as partes.
- **Em volta do treino:** se a pessoa treina, a refeição que vem **até 2 horas depois** do treino é lembrada como
  "a refeição depois do treino", com uma fonte de proteína (ISSN 2017: a proteína de boa qualidade até 2 h depois
  estimula a síntese de músculo [confirmado no resumo]).
- **No dia de treino longo** (corrida ou bike de mais de 1 hora), a parte a mais do carboidrato vai para a refeição
  antes e para a depois do treino (`nutricao.periodizacao`).
- A divisão é interna: a pessoa vê as **ideias de refeição** por grupos, não "o almoço tem X kcal".

### 3. A proteína por refeição, como comentário

- Fora do Modo profissional, **não há meta por refeição** (DEC-063). A Dani pode **comentar**, olhando o que foi
  registrado: "o café da manhã ficou com pouca proteína" ou "o almoço fechou bem a proteína".
- O comentário usa por dentro a referência da ISSN: cerca de **0,25 g/kg ou 20 g ou mais** de proteína de boa
  qualidade por refeição principal [confirmado no resumo]. Abaixo disso, a refeição conta como "pouca proteína".
- O comentário **não mostra o número** e não cobra. No máximo um comentário de proteína por dia [proposta], dentro do
  limite de avisos (DEC-028).
- Sem comentário de proteína: com doença renal marcada (sem meta de proteína, DEC-056); com `alerta_seguranca` de
  transtorno alimentar; com remédio para emagrecer, a Dani não cobra comer a refeição inteira (refeições menores são
  normais).

### 4. Carboidrato durante o treino, só como informação

- Para corrida ou bike de **mais de 60 minutos**, a Dani pode explicar que um pouco de carboidrato durante o treino
  ajuda (ISSN 2017: 30 a 60 g/h em exercício intenso de mais de 60 min [confirmado no resumo]).
- **Sem número por hora** fora do Modo profissional. O número em g/h fica em `nutricao.periodizacao`, na parte do
  Modo profissional.

## Os limites fixos por cima

- Este protocolo não muda o total do dia: o piso (limite 1), o déficit (limite 2), a proteína até 2,4 g/kg (limite 5)
  e a gordura mínima (limite 6) já foram conferidos no protocolo de necessidades e são conferidos de novo depois.
- **De 14 a 17** (DEC-012): sem déficit, sem calorias no Hoje (DEC-063). Este protocolo não tem nenhum parâmetro de
  déficit, peso-alvo, sal ou suplemento.

## De 14 a 17 anos

- A divisão é a mesma, sobre a meta de `nutricao.adolescentes`.
- O Hoje mostra **proteína, refeições feitas e água**, nunca calorias (DEC-063). "Refeições feitas por horário" ganha
  destaque: a pediatria pede para não pular refeição na adolescência (AAP 2016 [secundário]).
- O comentário de proteína é **sem número**: "leite, ovo e feijão ajudam na proteína".
- Treino de mais de 1 hora: "leve água e uma fruta" [proposta], sem gramas.

## Quando indica um profissional

- A pessoa pede quantidades exatas por refeição ou em volta do treino: a Dani explica que isso é do nutricionista
  (ou do Modo profissional, quando ligado) e indica um.
- Diabetes com insulina: a distribuição do carboidrato pelas refeições é do médico e do nutricionista; a Dani não
  sugere mudar a distribuição e lembra de falar com o médico (`nutricao.condicoes-especiais`).

## O que muda no Modo profissional

- A proteína por refeição vira **meta** (`meta_proteina_refeicao`), por `nutricao.proteina-refeicao`.
- As ideias viram o plano de refeições com substituições, por `nutricao.equivalentes`.
- O carboidrato em g/h no treino longo e na prova, por `nutricao.periodizacao`.

## Fontes

As do cabeçalho. ISSN: proteína por refeição e a cada 3 a 4 h [confirmado no resumo]; janela de 2 h depois do treino
[confirmado no resumo]; carboidrato de 30 a 60 g/h [confirmado no resumo]; jejum intermitente [confirmado no resumo].
As "partes" por refeição são proposta, sem fonte.

## Para o revisor

1. **As partes (2 por refeição principal, 1 por lanche):** fazem sentido como divisão padrão? Outra proporção?
2. **O corte do comentário de proteína** (20 g ou 0,25 g/kg por refeição principal): de acordo? Vale também para os
   lanches?
3. **De 14 a 17:** "leve água e uma fruta" no treino de mais de 1 hora (proposta) é suficiente?
4. **Um comentário de proteína por dia, no máximo** (proposta): de acordo?
