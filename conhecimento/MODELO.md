---
# Modelo de protocolo. Copie para conhecimento/<area>/<nome>.md e troque tudo. O verificador ignora este arquivo.
id: area.nome                 # igual ao caminho: nutricao/necessidades.md → nutricao.necessidades
versao: 0.1.0                 # rascunho começa em 0.x; aprovado começa em 1.0.0
titulo: O nome do protocolo, em português simples
area: nutricao                # nutricao | treino | exames | medidas | micronutrientes (igual à pasta)
assina: CRN                   # CRN, CREF ou CRM; mais de um separados por vírgula (ex.: CRN, CRM)
vale_para:
  objetivos: todos            # todos, ou a lista: saude, perder_gordura, ganhar_massa, corrida_bike, manter
  niveis: todos               # todos, ou: comecando, voltando, ja_treina
  faixa_etaria: 18+, 14-17    # 18+ e/ou 14-17
  condicoes: nenhuma          # nenhuma, ou: gestacao, lactacao, diabetes_insulina, pressao_alta, doenca_renal, glp1...
modo_profissional: nao        # sim: só aparece com a chave ligada e o protocolo aprovado (DEC-052); nunca de 14 a 17
estado: rascunho              # rascunho | em revisão | aprovado
aprovado_por:                 # só quando aprovado: nome e registro (ex.: Maria Souza, CRN-3 12345)
aprovado_em:                  # só quando aprovado: AAAA-MM-DD
decisoes: DEC-051             # as DEC que sustentam o protocolo
fontes:
  - docs/pesquisa/ciencia.md  # pesquisa do repositório e fontes primárias (com link)
parametros:                   # os números que o motor usa; os que têm limite fixo são conferidos pelo verificador
  deficit_max_pct_gasto: 20
exercicios:                   # ids de conhecimento/exercicios.json citados (ou `ex:id` no texto)
---

# O nome do protocolo

**Rascunho para revisão do CRN.** Não vale para o motor até `estado: aprovado` (DEC-051).

## Para quem vale

## As regras

Em linguagem clara, com os números. Cada número com a fonte. O que é proposta (opinião) fica marcado.

## Os limites fixos por cima

Quais limites de `docs/pesquisa/ciencia.md` ("Limites que o app nunca ultrapassa") cortam este protocolo, e as regras
de 14 a 17 (DEC-012).

## De 14 a 17 anos

## Quando indica um profissional

## O que muda no Modo profissional

## Fontes

## Para o revisor

O que o profissional precisa conferir ou decidir neste protocolo.
