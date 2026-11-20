---
id: micronutrientes.adolescentes
versao: 0.1.0
titulo: Micronutrientes de 14 a 17 anos
area: micronutrientes
assina: CRN
vale_para:
  objetivos: todos
  niveis: todos
  faixa_etaria: 14-17
  condicoes: nenhuma, gestacao
modo_profissional: nao
estado: rascunho
aprovado_por:
aprovado_em:
decisoes: DEC-012, DEC-029, DEC-035, DEC-051, DEC-056, DEC-064, DEC-065, DEC-068
fontes:
  - docs/pesquisa/micronutrientes.md (conferência de 20/11/2026, seções 3, 6 e 9)
  - docs/pesquisa/ciencia.md (limites 8 e 13)
  - docs/fluxo/ia.md (seções 8, 9.3, 9.5 e 9.7)
  - docs/fluxo/arvore.md (C10, "De 14 a 17")
  - docs/fluxo/cenarios.md (cenário 4)
  - NASEM 2019, Apêndice J (https://nap.nationalacademies.org/read/25353/chapter/28)
  - POF 2017-2018, IBGE, p. 97-107 (https://biblioteca.ibge.gov.br/visualizacao/livros/liv101742.pdf)
parametros:
  mostrar_mg: nao
  responsavel_ve_grupos: so_se_o_adolescente_quiser
  leitura_exame_dani: nao
  dose_suplemento: nao
  sugestao_sal: nao
  ul_ferro_mg: 45
  ul_vitamina_d_ug: 100
  ul_zinco_mg_14_17: 34
  ul_folato_ug_14_17: 800
  ul_calcio_mg_14_17: 3000
exercicios:
---

# Micronutrientes de 14 a 17 anos

**Rascunho para revisão do CRN.** Não vale para o motor até `estado: aprovado` (DEC-051).

## Para quem vale

Todo adolescente de 14 a 17 anos (modo adolescente, DEC-012), com o Modo profissional ligado ou desligado: nessa faixa,
a chave não muda nada (DEC-052).

## As regras

### Só grupos, sem número

- O adolescente vê os grupos da semana ([grupos-semana.md](grupos-semana.md)): fontes de ferro, de cálcio, feijão,
  frutas e verduras, como frase de incentivo. **Sem miligramas** (`mostrar_mg: nao`), sem meta por nutriente, sem
  "falta" e sem a referência da semana.
- Nada sobre corpo ou peso nas frases (DEC-012).
- As ideias de refeição priorizam **cálcio** e **ferro**, sem número:
  - cálcio de 14 a 18: 1.300 mg [confirmado, NASEM 2019, Apêndice J], e mais de 85% dos adolescentes comem menos que o
    necessário de cálcio, vitamina D e vitamina E [confirmado, POF 2017-2018, IBGE, p. 100 e 107];
  - ferro das meninas sobe para 15 mg aos 14 anos [confirmado, NASEM 2019] por causa da menstruação [secundário]; nas
    meninas de 10 a 18 anos, a inadequação de ferro foi de 20,3% em 2017-2018 [confirmado, POF, Tabela 16].
  - Esses números orientam a escolha das ideias por dentro. **Nunca aparecem** para o adolescente.

### O responsável

- O responsável **não vê** os grupos, a comida nem as mensagens de micronutrientes, salvo se o adolescente quiser
  (`responsavel_ve_grupos: so_se_o_adolescente_quiser`; DEC-064, Q-149). O vínculo vale de 14 a 17 (DEC-035).

### Exames

- **A Dani não lê exame** nessa faixa (`leitura_exame_dani: nao`; DEC-064, Q-149). A área de exames de 14 a 17 fica
  fora da primeira entrega; só o responsável envia, com indicação ao pediatra ou hebiatra, sem hormônios (DEC-065,
  Q-123). Nenhum grupo aparece "ao lado" de um exame com texto da Dani.

### Suplementos

- **Sem dose de suplemento**, nunca (`dose_suplemento: nao`; DEC-012, DEC-056). Pergunta sobre suplemento leva ao
  texto fixo 9.7: "Sobre suplemento na sua idade, quem pode orientar é o seu pediatra ou um nutricionista. Comida, água
  e sono fazem a maior parte do trabalho agora."
- **Aviso de teto** (limite 13, DEC-068): se o adolescente registra um suplemento acima do teto da faixa, aparece um
  aviso, sem número e sem dose, que indica o pediatra. Os tetos de 14 a 18 [confirmado, NASEM 2019, Apêndice J]:

| Nutriente | Teto por dia | Parâmetro |
| --- | --- | --- |
| Zinco | 34 mg | `ul_zinco_mg_14_17` |
| Folato (ácido fólico) | 800 µg | `ul_folato_ug_14_17` |
| Cálcio | 3.000 mg | `ul_calcio_mg_14_17` |
| Ferro | 45 mg | `ul_ferro_mg` |
| Vitamina D | 100 µg | `ul_vitamina_d_ug` |

  Rascunho do texto (para o CRN): "O [suplemento] que você registrou passa do limite seguro para a sua idade. Vale
  conversar com o seu pediatra antes de continuar." A regra completa do aviso está em [tetos.md](tetos.md).

### Sódio

- **Só a lupa explicada**, sem número, e **nunca sugestão de sal** (`sugestao_sal: nao`; DEC-029, DEC-064).
  Detalhe em [sodio-lupa.md](sodio-lupa.md).

### Vegetarianos e gestação

- Vegetariano ou vegano: o texto fixo da B12 com o final do pediatra, uma vez, sem dose
  ([vegetarianos-b12.md](vegetarianos-b12.md)).
- Gestação de 14 a 17: só os grupos e o texto fixo do pré-natal (9.4), com o pré-natal e o pediatra ou hebiatra
  (proposta). Sem número, sem suplemento.

## Os limites fixos por cima

- **Limite 8** e DEC-029: nunca sal de 14 a 17.
- **Limite 13** (DEC-068): os tetos da faixa (zinco 34 mg, folato 800 µg, cálcio 3.000 mg; ferro e vitamina D como os
  de adulto).
- DEC-012: sem dose de suplemento, sem leitura de exame pela Dani, sem foto do corpo, sem nada sobre peso.

## De 14 a 17 anos

Este protocolo inteiro é de 14 a 17.

## Quando indica um profissional

- Sempre o **pediatra** (ou hebiatra): exame, suplemento, B12, cansaço repetido, gestação.
- Um nutricionista, quando o adolescente pergunta sobre comida além das ideias do app.

## O que muda no Modo profissional

**Nada.** As regras de 14 a 17 ficam por cima do Modo profissional (DEC-012, DEC-052): sem miligramas, sem dose, sem
leitura de exame.

## Fontes

- NASEM 2019, Apêndice J (RDA e UL de 14 a 18) [confirmado em 20/11/2026].
- POF 2017-2018, IBGE [confirmado; o IBGE não separa 14 a 18, só 10 a 18 nas meninas].
- ERICA e J Pediatr 2024 (cerca de 20% com vitamina D abaixo de 20 ng/mL) [secundário], só como contexto.

## Para o revisor

1. Tirar a referência da semana dos grupos nessa faixa (proposta): o CRN concorda, ou a contagem de dias também deve
   sumir?
2. O aviso de teto de 14 a 17 (rascunho acima) precisa de revisão e de publicação como texto fixo (DEC-011).
3. A gestação de 14 a 17: quem indicar é proposta.
4. O IBGE não separa 14 a 18 (só 10 a 18): o dado de ferro das meninas é da faixa mais larga.
