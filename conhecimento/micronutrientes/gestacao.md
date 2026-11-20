---
id: micronutrientes.gestacao
versao: 0.1.0
titulo: Micronutrientes na gestação e na lactação
area: micronutrientes
assina: CRN
vale_para:
  objetivos: todos
  niveis: todos
  faixa_etaria: 18+
  condicoes: gestacao, lactacao
modo_profissional: nao
estado: rascunho
aprovado_por:
aprovado_em:
decisoes: DEC-022, DEC-051, DEC-054, DEC-056, DEC-064
fontes:
  - docs/pesquisa/micronutrientes.md (conferência de 20/11/2026, seções 3, 5 e 9)
  - docs/fluxo/ia.md (seções 7 e 9.4)
  - docs/fluxo/motor.md (seções 3 e 8)
  - docs/fluxo/cenarios.md (cenário da gestação)
  - NASEM 2019, Apêndice J (https://nap.nationalacademies.org/read/25353/chapter/28)
  - Fiocruz, Programa Nacional de Suplementação de Ferro (https://portaldeboaspraticas.iff.fiocruz.br/biblioteca/programa-nacional-de-suplementacao-de-ferro-manual-de-condutas-gerais/)
  - Fiocruz, nota técnica conjunta 251/2024 (https://portaldeboaspraticas.iff.fiocruz.br/wp-content/uploads/2025/02/nota-tecnica-conjunta-no-251-2024-coemm-cgesmu-dgci-saps-ms-e-cgan-deppros-saps-ms.pdf)
parametros:
  mostrar_mg: nao
  mensagem_pre_natal_vezes: 1
  dose_suplemento: nao
  sugestao_sal: nao
exercicios:
---

# Micronutrientes na gestação e na lactação

**Rascunho para revisão do CRN.** Não vale para o motor até `estado: aprovado` (DEC-051).

## Para quem vale

Quem marcou `gestacao` (grávida, amamentando ou no pós-parto), 18 anos ou mais. Vale com o Modo profissional ligado ou
desligado: **nesta versão, nenhum número de micronutriente aparece**, até um CRN assinar uma versão com números
(DEC-064, Q-150).

## As regras

### O que aparece

1. **Os grupos da semana**, como para todos ([grupos-semana.md](grupos-semana.md)), sem miligramas
   (`mostrar_mg: nao`).
2. **Uma vez**, o texto fixo do pré-natal (`ia.md`, 9.4; `mensagem_pre_natal_vezes: 1`): "Na gestação, quem cuida do
   ferro, do ácido fólico e do cálcio é o seu pré-natal. Aqui eu mostro os grupos de alimentos da semana, sem número,
   e não faço meta de calorias. Para a comida, um nutricionista pode ajudar."
3. As ideias de refeição priorizam fontes de ferro, de cálcio, feijão, frutas e verduras, sem número.

### O que não aparece

- Nenhuma meta ou estimativa de ferro, folato, cálcio, B12 ou outro nutriente, nem no Modo profissional nesta versão
  ([nutrientes-profissional.md](nutrientes-profissional.md) não vale na gestação).
- Nenhuma dose de suplemento (`dose_suplemento: nao`). O ácido fólico, o ferro e o cálcio são do pré-natal.
- Nenhuma sugestão de sal (limite 8; `sugestao_sal: nao`).
- Nenhuma meta de calorias fora do Modo profissional (DEC-054; é do protocolo de condições especiais, pasta
  `nutricao/`).

### Por que o app faz menos aqui

- A gestação muda as necessidades: ferro 27 mg, folato 600 µg DFE, B12 2,6 µg [confirmado, NASEM 2019, Apêndice J].
- O SUS já dá **40 mg de ferro e 400 µg de ácido fólico** por dia às gestantes [secundário, Fiocruz] e, desde 2024,
  **1.000 mg de cálcio** a partir da 12ª semana [secundário; número da portaria não confirmado]. O ácido fólico
  começa pelo menos 30 dias antes da concepção planejada e vai até a 12ª semana [secundário].
- O app não conhece a prescrição do pré-natal. Um número do app ao lado dela confunde e pode levar a dose dobrada.

## Os limites fixos por cima

- **Limite 11:** nunca déficit na gestação e na lactação.
- **Limite 8:** nunca sal.
- **Limite 13:** suplemento registrado acima do teto gera o aviso de [tetos.md](tetos.md). Atenção: o ferro do
  pré-natal do SUS (40 mg) fica abaixo do UL de 45 mg, mas a soma com um polivitamínico pode passar. O aviso indica o
  médico do pré-natal, sem dizer para parar nada.

## De 14 a 17 anos

Este protocolo **não vale** de 14 a 17. Uma adolescente que marca gestação fica com as regras de
[adolescentes.md](adolescentes.md) (só grupos, sem número, sem suplemento) e com o texto fixo 9.4, com a indicação do
pré-natal e do pediatra ou hebiatra (proposta; ver "Para o revisor").

## Quando indica um profissional

Sempre: o pré-natal (obstetra) e o nutricionista. Na lactação, o mesmo.

## O que muda no Modo profissional

**Nada nesta versão.** Uma versão futura, assinada por um CRN, pode trazer as referências da gestação e da lactação
(abaixo) com a faixa de erro. Até lá, com a chave ligada, a gestação continua só com os grupos (`cenarios.md`: "C10
só com grupos, sem miligramas, mesmo na variante B").

Referências para essa versão futura, **não usadas agora** [confirmado, NASEM 2019, Apêndice J]: ferro 27 mg; folato
600 µg DFE; B12 2,6 µg; cálcio e vitamina D iguais aos da idade; zinco 11 a 12 mg; magnésio 350 a 360 mg (400 de 14
a 18); potássio 2.900 mg (2.600 de 14 a 18).

## Fontes

- NASEM 2019, Apêndice J [confirmado em 20/11/2026].
- Ministério da Saúde, via Fiocruz: ferro e ácido fólico às gestantes [secundário]; cálcio desde 2024 [secundário].

## Para o revisor

1. O texto fixo 9.4 precisa da revisão e da assinatura do CRN.
2. A lactação usa as mesmas regras (só grupos e o texto do pré-natal adaptado)? A proposta é sim; o texto 9.4 fala
   só de gestação.
3. O cálcio do SUS desde 2024 e o número da portaria estão **[secundário; não confirmado]**.
4. A gestação de 14 a 17: quem a Dani indica (pré-natal, pediatra, hebiatra) é proposta.
5. Quando o CRN quiser números, a versão 1 com os números da gestação vira um protocolo novo, também do Modo
   profissional.
