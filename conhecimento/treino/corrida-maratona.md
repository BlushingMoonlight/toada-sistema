---
id: treino.corrida-maratona
versao: 0.1.0
titulo: Maratona e ultra (Modo profissional)
area: treino
assina: CREF
vale_para:
  objetivos: corrida_bike
  niveis: ja_treina
  faixa_etaria: 18+
  condicoes: nenhuma
modo_profissional: sim
estado: rascunho
aprovado_por:
aprovado_em:
decisoes: DEC-051, DEC-052, DEC-053, DEC-058, DEC-059
fontes:
  - docs/pesquisa/treino-profissional.md (seção 7 e "Da academia para o app")
  - docs/pesquisa/ciencia.md (seção 8; limites 7, 8 e 9)
  - docs/fluxo/ia.md (seção 8, Modo profissional)
  - Frandsen JSB e col., BJSM 2025 (https://pmc.ncbi.nlm.nih.gov/articles/PMC12421110)
parametros:
  corrida_aumento_max_pct: 10               # limite fixo 9 continua valendo na maratona e na ultra
  idade_min_anos: 18                        # DEC-052, DEC-059
  maior_treino_recente_min_km: 16           # pré-requisito para começar o plano de maratona [proposta]
  maratona_semanas_min: 16                  # [proposta; não confirmado]
  maratona_dias_corrida_semana_min: 4       # [proposta; não confirmado]
  longao_max_maratona_km: 32                # [proposta; não confirmado]
  semana_leve_corrida_a_cada_semanas: 4     # [proposta]
  polimento_semanas_max: 3                  # [proposta; não confirmado]
  sessoes_fortes_semana_max: 2              # igual ao protocolo de corrida [proposta]
exercicios:
---

# Maratona e ultra (Modo profissional)

**Rascunho para revisão do CREF.** Não vale para o motor até `estado: aprovado` (DEC-051). Só aparece com o Modo
profissional ligado pelo Jean **e** este protocolo aprovado (DEC-052).

## Para quem vale

Adultos (18 ou mais) que já correm e querem uma prova acima de 21,1 km (maratona, 42,2 km; ultra, acima disso). O
Boora vai sozinho só até 21 km; maratona e ultra só existem aqui, com plano assinado (DEC-059). **Nunca de 14 a 17.**

## As regras

Este protocolo é o **esqueleto** que o profissional com CREF completa e assina. A pesquisa do Boora **não conferiu**
nenhum plano de maratona nem de ultra (`treino-profissional.md`, "Não consultados"). Por isso, todo número abaixo é
**proposta** para o CREF decidir, e não sai para ninguém antes da assinatura.

### 1. Quem pode começar

- 18 ou mais; triagem sem situação marcada, ou com liberação registrada; sem `alerta_seguranca`; sem dor registrada
  em joelho, quadril, tornozelo ou canela; sem gestação.
- Já completou o plano de 21 km do Boora, ou o maior treino dos últimos 30 dias é de **16 km ou mais**
  [proposta].
- Sem prova na data pedida que caiba na conta do "dá tempo?" (abaixo): a Dani diz que não dá e propõe outra data ou
  outra distância.

### 2. A estrutura do plano de maratona [proposta, para o CREF]

- **16 semanas ou mais**, **4 a 5 dias** de corrida por semana; ~80% do tempo leve (como em `treino.corrida`).
- Blocos: base (volume leve), específico (ritmo de prova no longão e um treino forte por semana), polimento.
- **Longão** até **~32 km** [proposta; não confirmado], subindo de 10% em 10% sobre o maior dos 30 dias (limite 9).
- **Semana mais leve** a cada 3 a 4 semanas.
- **Polimento** de 2 a 3 semanas antes da prova [proposta; não confirmado].
- Tiros e ritmo de prova: no máximo 2 sessões fortes por semana, nunca no dia seguinte ao longão.
- Com musculação: `treino.concorrente` (sem perna pesada na véspera do longão; na fase final, só manutenção).

### 3. Ultra (acima de 42,2 km) [proposta, para o CREF]

- Só para quem já completou uma maratona.
- O plano é **individual**, montado e assinado pelo profissional para aquela pessoa; o Boora não gera plano de ultra
  por regra fixa. O app só registra, aplica os limites e mostra a semana que o profissional fez.

### 4. "Dá tempo?"

A mesma conta de `treino.corrida`: passos de 10% do maior treino dos 30 dias até o longão alvo, mais as semanas leves
e o polimento. Exemplo: de 21 km a 32 km são 5 passos (23,1 → 25,4 → 28,0 → 30,7 → 32 km arredondado para baixo do
limite); com uma semana leve a cada 3 a 4 e o polimento, ao menos ~9 a 10 semanas só para o longão, dentro das 16 do
plano.

### 5. Comida, água e sal nos treinos longos

Ficam nos protocolos do CRN (dia de treino e prova, hidratação e sódio). Os limites 7 (água até ~1 L por hora) e 8
(sal só em treino de mais de 2 h ou calor, nunca com as condições de risco) valem igual.

## Os limites fixos por cima

- **Limite 9:** nenhum treino mais de 10% mais longo que o maior dos últimos 30 dias, também na maratona e na ultra.
- Limites 7 e 8 (água e sal), as mensagens fixas de segurança e o `alerta_seguranca`.
- O Modo profissional nunca vale de 14 a 17 (DEC-052, DEC-012).
- A Dani continua a Dani: não se apresenta como profissional de educação física, não diz que um profissional aprovou
  o plano para aquela pessoa e não promete tempo de prova (`ia.md`, seção 8).

## De 14 a 17 anos

Não existe nesta faixa.

## Quando indica um profissional

- Sempre: o plano de maratona e de ultra é assinado por um profissional com CREF, e a Dani lembra de uma avaliação
  médica antes de começar [proposta].
- Dor que não passa, dor num ponto do osso, dor em repouso: médico (`treino.contraindicacoes`).
- Dor no peito, desmaio, confusão, falta de ar fora do normal em treino longo: parar; mensagem fixa; SAMU 192.

## O que muda no Modo profissional

Este protocolo **é** do Modo profissional. Com a chave desligada, a prova acima de 21,1 km não aparece e a Dani
explica que precisa de um plano com profissional.

## Fontes

- `docs/pesquisa/treino-profissional.md`, seção 7 e "Da academia para o app".
- `docs/pesquisa/ciencia.md`, seção 8 e limites 7, 8 e 9.
- Frandsen JSB e col. 2025: https://pmc.ncbi.nlm.nih.gov/articles/PMC12421110
- `docs/fluxo/ia.md`, seção 8; `docs/decisoes.md`, DEC-052 e DEC-059.

## Para o revisor

1. **Nenhum número deste protocolo foi conferido** em fonte: 16 semanas, 4 a 5 dias, longão de ~32 km, polimento de 2
   a 3 semanas e o pré-requisito de 16 km são **proposta**. O CREF define todos.
2. Decidir se a ultra tem regra fixa ou só plano individual (proposta: só individual).
3. Decidir se a avaliação médica antes da maratona é obrigatória (bloqueia) ou só indicada.
4. O limite 9 pode tornar a preparação longa para quem parte de 21 km; confirmar que a conta do "dá tempo?" basta.
