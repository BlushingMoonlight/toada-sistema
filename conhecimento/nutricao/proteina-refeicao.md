---
id: nutricao.proteina-refeicao
versao: 0.1.0
titulo: Proteína por refeição (Modo profissional)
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
decisoes: DEC-051, DEC-052, DEC-056, DEC-063
fontes:
  - docs/pesquisa/nutricao-profissional.md (seção 4)
  - docs/pesquisa/ciencia.md (seção 4)
  - docs/pesquisa/informacoes-uteis.md (tabela "Comida e água")
  - docs/fluxo/motor.md (peça 3)
  - Jäger R e col. ISSN, proteína e exercício, 2017. https://pubmed.ncbi.nlm.nih.gov/28642676/
  - Kerksick CM e col. ISSN, nutrient timing, 2017. https://jissn.biomedcentral.com/articles/10.1186/s12970-017-0189-4
  - Helms ER e col. JISSN 2014. https://pubmed.ncbi.nlm.nih.gov/24864135/
parametros:
  proteina_refeicao_g_kg: 0.25
  proteina_refeicao_g_min: 20
  proteina_refeicao_g_max: 40
  intervalo_refeicoes_h_min: 3
  intervalo_refeicoes_h_max: 4
  proteina_volta_treino_g_kg_min: 0.4
  proteina_volta_treino_g_kg_max: 0.5
  janela_depois_treino_h: 2
  proteina_max_g_kg: 2.4
exercicios:
---

# Proteína por refeição (Modo profissional)

**Rascunho para revisão do CRN.** Não vale para o motor até `estado: aprovado` (DEC-051). Só aparece com o Modo
profissional ligado **e** este protocolo aprovado (DEC-052). Sem os dois, vale o comentário da Dani de
`nutricao.distribuicao-refeicoes` (DEC-063).

## Para quem vale

- **18 anos ou mais**, com o Modo profissional ligado. Nunca de 14 a 17 (DEC-012, DEC-052).
- **Não vale** com doença renal marcada (sem meta de proteína nenhuma, DEC-056), com gestação ou lactação até o
  protocolo de condições especiais dizer o contrário, nem com `alerta_seguranca` de transtorno alimentar.

## As regras

1. **A meta da refeição** (`meta_proteina_refeicao`) = a meta de proteína do dia (de `nutricao.necessidades`)
   dividida pelas refeições do dia (`como_come_hoje`), com as refeições principais primeiro.
2. Cada refeição principal fica entre **20 e 40 g**, ou cerca de **0,25 g/kg** de proteína de boa qualidade (ISSN 2017
   [confirmado no resumo]). Se a divisão der menos de 20 g, o motor junta a proteína em menos refeições (as
   principais); se der mais de 40 g, sugere uma refeição a mais, se a pessoa costuma fazer.
3. As refeições com proteína ficam a cada **3 a 4 horas** (ISSN 2017 [confirmado no resumo]), pelos horários da pessoa.
4. **Em volta do treino:** cerca de **0,4 a 0,5 g/kg** antes e depois (Helms 2014 [confirmado]); a refeição depois do
   treino fica **até 2 horas** depois (ISSN 2017 [confirmado no resumo]).
5. **A soma do dia nunca muda:** as metas por refeição somam a meta do dia. Se a soma de 0,4 a 0,5 g/kg em volta do
   treino com as outras refeições passar da meta do dia, as outras refeições descem, nunca o total sobe.
6. A Dani pode usar "plano alimentar" nos textos deste item (DEC-052) e cita o protocolo e a versão. Ela não diz que
   um nutricionista aprovou aquela meta para aquela pessoa (`docs/fluxo/ia.md`, seção 8).

Exemplo (cenário 15, Rafael, 84 kg, 1,6 g/kg): 134 g ÷ 4 refeições ≈ **34 g** por refeição, dentro de 20 a 40 g; a
refeição depois do treino fica com 34 a 42 g (0,4 a 0,5 g/kg), e as outras descem para manter os 134 g.

## Os limites fixos por cima

- **Limite 5:** proteína do dia até 2,4 g/kg; com doença renal, sem meta. A meta por refeição nunca soma mais que a do
  dia.
- O Modo profissional não afrouxa nenhum limite (DEC-051).

## De 14 a 17 anos

Não existe. Item do Modo profissional nunca vale de 14 a 17 (DEC-012, DEC-052). Lá, só o comentário sem número de
`nutricao.distribuicao-refeicoes`.

## Quando indica um profissional

- Doença renal, diabetes com insulina, gestação, lactação: a meta por refeição não sai, e a Dani indica o
  nutricionista (e o nefrologista ou o médico).
- A pessoa quer mais de 40 g por refeição ou mais de 2,4 g/kg no dia: explica o limite e indica o nutricionista.

## O que muda no Modo profissional

Este protocolo **é** o item do Modo profissional. Com a chave desligada, ele some e volta o comentário da Dani; o que
a pessoa registrou fica.

## Fontes

As do cabeçalho. 20 a 40 g e 0,25 g/kg a cada 3 a 4 h (ISSN 2017) [confirmado no resumo]; 0,4 a 0,5 g/kg em volta do
treino (Helms 2014) [confirmado]; janela de 2 h (ISSN 2017) [confirmado no resumo].

## Para o revisor

1. Os **20 a 40 g** valem também para quem pesa pouco (ex.: 50 kg dá 12,5 g por 0,25 g/kg)? Qual vence: o g/kg ou os
   20 g?
2. Os **lanches** recebem meta de proteína, ou só as refeições principais?
3. **0,4 a 0,5 g/kg em volta do treino** (Helms 2014 é de fisiculturistas em preparação): vale para todos os objetivos?
4. Gestação e lactação: incluir aqui depois do protocolo de condições especiais aprovado, ou deixar sempre fora?
