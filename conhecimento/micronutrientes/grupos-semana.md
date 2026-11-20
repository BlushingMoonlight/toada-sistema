---
id: micronutrientes.grupos-semana
versao: 0.1.0
titulo: Os grupos de alimentos da semana
area: micronutrientes
assina: CRN
vale_para:
  objetivos: todos
  niveis: todos
  faixa_etaria: 18+, 14-17
  condicoes: nenhuma, gestacao
modo_profissional: nao
estado: rascunho
aprovado_por:
aprovado_em:
decisoes: DEC-051, DEC-053, DEC-054, DEC-064, DEC-065
fontes:
  - docs/pesquisa/micronutrientes.md (conferência de 20/11/2026, seções 4, 6, 8 e 9)
  - docs/fluxo/motor.md (seção 8, "Grupos da semana")
  - docs/fluxo/arvore.md (C10, Nutrientes da semana)
  - docs/fluxo/dados.md (grupos_semana)
  - Ministério da Saúde. Guia Alimentar para a População Brasileira, 2ª ed., 2014 (lido por fontes secundárias; Senado 2015 e Idec)
  - TACO 4ª ed., NEPA/UNICAMP, 2011 (https://nepa.unicamp.br/wp-content/uploads/sites/27/2023/10/taco_4_edicao_ampliada_e_revisada.pdf)
  - POF 2017-2018, IBGE, Análise do consumo alimentar pessoal (https://biblioteca.ibge.gov.br/visualizacao/livros/liv101742.pdf)
parametros:
  janela_dias: 7
  janela_exame_semanas: 4
  grupos_dia_conta_min_refeicoes: 1
  referencia_frutas_verduras_porcoes_dia: 5
  referencia_dias_fonte_ferro_semana: 7
  referencia_dias_fonte_calcio_semana: 7
  referencia_dias_feijao_semana: 5
  mostrar_mg: nao
  entra_na_aderencia: nao
exercicios:
---

# Os grupos de alimentos da semana

**Rascunho para revisão do CRN.** Não vale para o motor até `estado: aprovado` (DEC-051).

## Para quem vale

Para todos, de 14 anos em diante, com o Modo profissional ligado ou desligado. É o que a pessoa vê sobre vitaminas e
minerais fora do Modo profissional (DEC-064): **grupos de alimentos, nunca miligramas**. Também vale na gestação
(DEC-054), onde é a única coisa que aparece ([gestacao.md](gestacao.md)).

Não recebe os grupos quem tem um `alerta_seguranca` de alimentação aberto ou um sinal de controle excessivo
(`docs/pesquisa/regulacao.md`, seção 6; `micronutrientes.md`, seção 8). Para essa pessoa, a tela C10 não mostra
contagens.

## As regras

### Por que grupos e não miligramas

- A foto erra a porção em **30 a 50%**, e o erro passa inteiro para cada vitamina e mineral (`micronutrientes.md`,
  seção 4). Errar o item (lentilha por feijão, couve por alface) pode errar o micronutriente em mais de 100%.
- A foto **vê** o grupo: teve feijão, carne, leite, fruta, verdura. Isso é mais estável que miligramas.
- No Brasil, o que mais falta é **cálcio** (mais de 50% de ingestão abaixo da necessidade; em adolescentes, mais de
  85%), e o que sobra é **sódio** (53,5% acima do limite) [confirmado, POF 2017-2018, IBGE, p. 100-101 e p. 107].
  Os grupos dão conta dos dois: fontes de cálcio aqui; sódio pela lupa ([sodio-lupa.md](sodio-lupa.md)).

### Os grupos que o app conta

Base: os grupos do Guia Alimentar de 2014 e a TACO. A lista exata de alimentos do Guia está **[não confirmado]** na
fonte primária (o PDF não abriu na conferência de 20/11/2026).

| O que a pessoa vê | Como é contado | Nutriente que representa | Referência da semana (proposta) |
| --- | --- | --- | --- |
| Dias com fonte de ferro | Dia com feijão, lentilha, grão-de-bico, ervilha seca, carne, frango, peixe, ovo ou folha verde-escura (couve, espinafre, rúcula) | Ferro | Todos os dias com registro |
| Dias com fonte de cálcio | Dia com leite, iogurte, queijo ou bebida vegetal com cálcio declarado no rótulo | Cálcio | Todos os dias com registro |
| Dias com feijão | Dia com feijão, lentilha, grão-de-bico ou ervilha seca | Ferro, fibra, folato, magnésio | 5 dias na semana |
| Porções de frutas e verduras por dia | Cada item de fruta, legume ou verdura numa refeição conta uma porção | Potássio, folato, vitamina C, fibra | 5 por dia |
| Comida de verdade no dia | Parte das refeições com alimentos in natura ou minimamente processados, ou preparações feitas com eles | Qualidade geral (a "regra de ouro" do Guia) | Sem número; frase de incentivo |

- **A referência de 5 porções de frutas e verduras** é proposta, ligada à recomendação da OMS de cerca de 400 g por
  dia **[não confirmado; conhecimento prévio]**. O Guia de 2014 não traz número de porções **[não confirmado]**.
- **A referência de feijão em 5 dias** é proposta **[não confirmado]**: o Guia valoriza o arroz com feijão, mas o
  número de dias não foi conferido.
- **Ferro e cálcio "todos os dias com registro"** é proposta: as duas fontes são comuns no prato brasileiro, e o
  objetivo é uma frase de incentivo, não uma meta.

### Como cada registro conta

- **Foto (jornada 2):** conta o grupo dos itens que a pessoa **confirmou** na conferência. A conferência corrige o
  grupo; o app não pede gramas para isso.
- **Código de barras (jornada 3):** conta pelo tipo do produto. Bebida vegetal, cereal e outros fortificados só contam
  como fonte de cálcio (ou de ferro) quando **o rótulo declara** o nutriente. Campo vazio no rótulo nunca conta.
- **Busca, texto, conversa e "repetir":** contam como a foto, pelo item registrado.
- **Tempero e enfeite não contam.** Salsinha, cebolinha e uma folha de alface de enfeite não fazem um "dia com
  verdura" nem um "dia com fonte de ferro". A IA marca o item como tempero na conferência (proposta).
- **Dia sem registro não é dia sem o grupo.** A frase usa os dias com registro ("feijão em 4 dos 5 dias que você
  registrou"). Um dia entra na conta com pelo menos 1 refeição registrada (`grupos_dia_conta_min_refeicoes`,
  proposta). Ausente nunca vira zero (`micronutrientes.md`, seção 1).

### Como mostra

- Uma linha por grupo, **sem miligramas** e **sem "falta"** de nutriente (`mostrar_mg: nao`).
- A frase é sempre de incentivo: "teve feijão em 5 dias, boa base de ferro". Quando o grupo ficou baixo, a frase
  convida, sem cobrar: "as frutas apareceram em 2 dias. Quer uma ideia de lanche com fruta?"
- Os grupos **não entram** na `aderencia` nem no ajuste da semana (`entra_na_aderencia: nao`). Não viram cobrança.
- As ideias de refeição da Dani (C9) priorizam o que mais falta no Brasil: fontes de cálcio, feijão, frutas e
  verduras (`micronutrientes.md`, seção 6).
- Para mulheres que treinam muito ou correm, a Dani pode lembrar de fontes de ferro com vitamina C na mesma refeição,
  como ideia de refeição, sem número.

### Ao lado de um exame

Quando há um exame confirmado (E7), a janela é de **4 semanas** (`janela_exame_semanas`). As regras estão em
[exame-e-grupos.md](exame-e-grupos.md).

## Os limites fixos por cima

- Nenhum limite fixo de `docs/pesquisa/ciencia.md` corta diretamente este protocolo, porque ele não gera número de
  comida. As regras de segurança que valem: sem miligramas fora do Modo profissional, sem meta por nutriente, sem
  sugestão de suplemento (DEC-064, DEC-056).
- Com `alerta_seguranca` de alimentação ou sinal de controle excessivo, os grupos não aparecem.
- As regras de 14 a 17 (DEC-012) ficam por cima: veja abaixo e [adolescentes.md](adolescentes.md).

## De 14 a 17 anos

- O adolescente vê os mesmos grupos, **sem nenhum número de nutriente** e **sem a referência da semana**: só a frase
  de incentivo ("teve feijão em quase todos os dias"). A proposta tira a referência para não virar meta.
- O **responsável não vê** os grupos, salvo se o adolescente quiser (DEC-064, Q-149).
- As ideias de refeição priorizam cálcio: de 14 a 18, a necessidade é de 1.300 mg [confirmado, NASEM 2019, Apêndice
  J], e mais de 85% dos adolescentes comem menos que o necessário [confirmado, POF]. O número nunca aparece.

## Quando indica um profissional

- Exame fora da faixa: médico ou nutricionista ([exame-e-grupos.md](exame-e-grupos.md)); de 14 a 17, o pediatra.
- Gestação: o pré-natal ([gestacao.md](gestacao.md)).
- Grupos muito baixos por semanas (por exemplo, quase nenhuma fonte de ferro em 4 semanas) com cansaço repetido: a
  Dani sugere conversar com um nutricionista, sem diagnosticar (proposta).

## O que muda no Modo profissional

Nada neste protocolo. Os grupos continuam aparecendo. Os miligramas entram **ao lado**, pelo protocolo
[nutrientes-profissional.md](nutrientes-profissional.md), quando ele estiver aprovado.

## Fontes

- `docs/pesquisa/micronutrientes.md`, conferência de 20/11/2026: POF e TACO [confirmado]; Guia Alimentar 2014
  [secundário].
- Guia Alimentar para a População Brasileira, 2ª ed., 2014 (via Senado e Idec).
- TACO 4ª ed., 2011, p. 14 (lista de minerais e vitaminas).
- POF 2017-2018, IBGE, p. 100-101 e 107, Tabela 16.

## Para o revisor

1. A lista de alimentos de cada grupo (ferro, cálcio, feijão) está boa? Falta algum alimento comum no Brasil?
2. As referências da semana (frutas e verduras 5 por dia; feijão 5 dias; ferro e cálcio todos os dias) são
   **propostas**. O CRN confirma, troca ou tira.
3. A OMS (400 g por dia) e a ausência de porções no Guia de 2014 estão **[não confirmado]**.
4. Tempero e enfeite não contam: o CRN concorda? Precisa de uma porção mínima?
5. Um dia com 1 refeição registrada entra na conta (proposta). Precisa de mais?
6. De 14 a 17, a proposta tira a referência da semana. O CRN concorda?
