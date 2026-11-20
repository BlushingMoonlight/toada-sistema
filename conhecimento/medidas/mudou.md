---
id: medidas.mudou
versao: 0.1.0
titulo: Quando a Dani diz que uma medida mudou
area: medidas
assina: CREF, CRN
vale_para:
  objetivos: todos
  niveis: todos
  faixa_etaria: 18+
  condicoes: nenhuma
modo_profissional: nao
estado: rascunho
aprovado_por:
aprovado_em:
decisoes: DEC-051, DEC-066, DEC-012
fontes:
  - docs/pesquisa/medidas-corporais.md (seções 2, 4, 5 e 6)
  - docs/fluxo/arvore.md (Medidas do corpo, E6)
  - Barrios 2016 https://www.pubmed.gov/27145829/
  - Nowitz 2017 (DEXA, menor mudança significativa) https://www.hologic.com/sites/default/files/Scientific%20Publications/Nowitz_JMIRO_2017.pdf
parametros:
  medidas_na_tendencia: 3
  mudou_fita_min_cm: 2
  mudou_bioimpedancia_min_pontos: 2
  mudou_dobras_min_pontos: 2
  mudou_gordura_estimada_min_pontos: 2
exercicios:
---

# Quando a Dani diz que uma medida mudou

**Rascunho para revisão do CREF e do CRN.** Não vale para o motor até `estado: aprovado` (DEC-051).

## Para quem vale

Pessoas de 18 anos ou mais, para as medidas de fita, a bioimpedância, as dobras e a gordura estimada. De 14 a 17, não
há medidas do corpo além da altura (DEC-066). O peso tem regra própria (tendência do peso, `docs/fluxo/motor.md`).

## As regras

### A regra (DEC-066, Q-133)

- A Dani só diz **"mudou"** quando a **tendência de 3 medidas** passa de:
  - **2 cm** na fita (qualquer medida de fita);
  - **2 pontos** de % de gordura na bioimpedância **do mesmo aparelho**.
- Abaixo disso, diz **"ficou igual"**. Nunca "melhorou" ou "piorou" abaixo do corte.
- Com menos de 3 medidas na série, mostra só os números, sem "mudou" nem "ficou igual" (proposta).

### Como se calcula a tendência (proposta)

1. Pega as **3 últimas** medidas da mesma série.
2. Passa uma reta pelas 3 (mínimos quadrados, pela data).
3. A mudança é a diferença da reta entre a data da primeira e a data da última.
4. Se a mudança passa do corte (em valor absoluto), "mudou", com o sentido ("caiu 2,5 cm", "subiu 2 cm"). Se não,
   "ficou igual".

A reta das 3 evita que uma medida ruim sozinha vire "mudou". A pesquisa recomenda a tendência de 3 ou mais medidas em
8 ou mais semanas (opinião, `medidas-corporais.md`, seção 6).

### O que é uma "série"

Uma série só junta medidas **comparáveis**:

- **Fita:** a mesma medida, o mesmo ponto (a cintura no ponto médio não se mistura com a cintura antiga no umbigo) e o
  mesmo lado (`lado_medida`). Trocar o ponto ou o lado começa uma série nova.
- **Bioimpedância:** o mesmo aparelho (marca e modelo). Trocar de aparelho começa uma série nova (DEC-066).
- **Dobras:** a mesma equação e o mesmo avaliador ([dobras.md](dobras.md)).
- **Gordura estimada:** a mesma fórmula e o mesmo `sexo_calculo`.
- Nunca se compara um tipo com outro (bioimpedância com DEXA, dobras com Marinha) [secundário].

### Por que 2 cm e 2 pontos

- Quem mede sozinho com o guia repete a cintura dentro de cerca de 1 a 2 cm (opinião montada com Barrios 2016
  [confirmado no resumo]). O erro técnico das medidas duplas nesse estudo ficou entre cerca de 0,2 e 1,9 cm
  [secundário].
- A bioimpedância muda com água, comida e treino; 1 a 2 pontos são ruído [não confirmado como corte].
- Até o DEXA precisa passar da "menor mudança significativa" (2,77 × erro de precisão) para dizer que mudou
  [secundário].
- Para as dobras e a gordura estimada, o mesmo corte de 2 pontos é **proposta** (não está na DEC-066).

### Como a Dani fala

- "A cintura caiu 2,5 cm nas últimas 3 medidas." · "O braço contraído ficou igual: a diferença está dentro do erro da
  fita."
- Junta com o peso quando ajuda: "Peso parado e cintura caindo: sinal de que você está trocando gordura por músculo"
  (só quando a cintura mudou).
- Os números saem arredondados: cintura em meio centímetro, gordura em ponto inteiro.

## Os limites fixos por cima

- Nenhum dos limites 1 a 14 usa esta regra. "Mudou" nunca muda meta sozinho: o ajuste da semana segue a tendência do
  peso (DEC-029, até 150 kcal por semana).
- Com `alerta_seguranca` de transtorno alimentar, nem "mudou" nem "ficou igual": os números ficam fechados.
- De 14 a 17 (DEC-012, DEC-066): não vale.

## De 14 a 17 anos

Não vale. A altura de 14 a 17 é acompanhada para o crescimento, sem "mudou" ([adolescentes.md](adolescentes.md)).

## Quando indica um profissional

- Quando uma medida cai muito sem a pessoa querer (por exemplo, o braço e a coxa caindo junto com o peso): os sinais de
  `docs/fluxo/ia.md`, seção 7.

## O que muda no Modo profissional

Nada. O profissional pode registrar dobras uma a uma, e a série delas segue a mesma regra.

## Fontes

- `medidas-corporais.md`, seções 2 (erro da automedição), 4 (bioimpedância), 5 (DEXA) e 6 (o que é ruído).
- DEC-066 (Q-133).

## Para o revisor

1. O método da tendência (a reta pelas 3 últimas medidas) é proposta. Confirme, ou prefira "a média das 3 últimas
   contra a média das 3 anteriores".
2. Um só corte de **2 cm** para todas as medidas de fita: num braço de 30 cm, 2 cm é quase 7%. Diga se braço,
   antebraço e panturrilha precisam de corte menor (por exemplo, 1 cm).
3. O corte de 2 pontos para as dobras e a gordura estimada é proposta; para a Marinha, que erra 3 a 4 pontos, talvez
   precise ser maior.
4. O corte de 2 pontos da bioimpedância está [não confirmado] como valor de ciência; é decisão do Jean (DEC-066).
