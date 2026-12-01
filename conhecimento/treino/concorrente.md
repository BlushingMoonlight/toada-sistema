---
id: treino.concorrente
versao: 0.1.0
titulo: Força junto com corrida ou bike (treino concorrente)
area: treino
assina: CREF
vale_para:
  objetivos: todos
  niveis: todos
  faixa_etaria: 18+, 14-17
  condicoes: nenhuma
modo_profissional: nao
estado: rascunho
aprovado_por:
aprovado_em:
decisoes: DEC-051, DEC-053, DEC-059
fontes:
  - docs/pesquisa/treino-profissional.md (seção 8)
  - docs/fluxo/motor.md (peça 5) e docs/fluxo/cenarios.md (Ana, Camila, Lucas)
  - Schumann M e col., Sports Med 2022 (https://pubmed.ncbi.nlm.nih.gov/34757594/)
  - Ordem na sessão, Sports Med 2018 (https://pubmed.ncbi.nlm.nih.gov/28917030/) e J Sports Sci 2018 (https://pubmed.ncbi.nlm.nih.gov/28783467/)
parametros:
  intervalo_min_horas_mesmo_dia: 3          # [proposta; o "6 h" muito citado não foi confirmado]
  intervalo_ideal_horas_mesmo_dia: 6        # [não confirmado]
  perna_pesada_vespera_longao: nao          # regra fixa (treino-profissional.md, seção 8)
  perna_pesada_vespera_tiros: nao
  perna_pesada_dia_seguinte_longao: nao     # [proposta]
exercicios:
  - ponte-gluteo
  - afundo-reverso
---

# Força junto com corrida ou bike

**Rascunho para revisão do CREF.** Não vale para o motor até `estado: aprovado` (DEC-051).

## Para quem vale

Quem marca musculação **e** corrida, caminhada rápida ou bike na mesma semana, em qualquer idade do Toada. De 14 a
17, as regras são as mesmas, por cima das de `treino.adolescentes`.

## As regras

### O que as fontes dizem

- O treino concorrente **não atrapalha** a força máxima nem a hipertrofia, com corrida ou bike; pode atrapalhar a
  **força explosiva**, mais quando os dois estão na **mesma sessão** (Schumann 2022) [confirmado no resumo].
- Na mesma sessão, **força antes do aeróbio** deu mais força dinâmica de pernas (+6,91%; meta-análise de 2018) e
  +3,96 kg no 1RM de pernas (outra meta-análise de 2018), sem diferença em hipertrofia nem na capacidade aeróbia
  [confirmado no resumo].
- A perda de força explosiva só apareceu com menos de 3 h entre os treinos [secundário]. O intervalo de "6 horas"
  muito citado **não foi confirmado**.

### As regras fixas do plano

1. **Perna pesada nunca na véspera do longão nem dos tiros.** "Perna pesada" = sessão com agachamento ou dobradiça de
   quadril com quanto ainda dava 2 ou menos, ou com mais de 6 séries de perna.
2. **Perna pesada no dia seguinte ao longão, também não** [proposta]. Perna pesada depois de uma corrida leve é aceitável.
3. **Na mesma sessão:** força primeiro, salvo quando o objetivo é a prova (`evento_alvo` de corrida ou bike); aí o
   aeróbio vem primeiro.
4. **No mesmo dia, em sessões separadas:** pelo menos **3 horas** entre as duas; 6 horas se der [proposta].
5. A **semana leve** da musculação e a da corrida coincidem quando possível (`treino.progressao-deload`,
   `treino.corrida`).
6. Para saúde, o recado é simples: dá para fazer os dois, sem medo.

### Como encaixar a semana

| Musculação | Corrida ou bike | Semana modelo |
| --- | --- | --- |
| 3 dias | 1 dia (longão) | seg corpo inteiro A · qua B · sex A **com perna leve** · sáb longão (Ana) |
| 3 dias | 2 dias | seg A · ter leve · qua B · sex A com perna leve · sáb longão |
| 2 dias | 2 dias | seg A · ter leve · qui B · sáb longão (Lucas, com as regras de 14 a 17) |
| 2 dias | 3 dias | seg A · ter leve · qui B · sex leve · dom longão |
| 1 dia | 4 dias | ter leve · qua corpo inteiro · qui leve · sáb longão · dom leve; sem perna pesada na sexta (Camila) |
| 4 dias | 2 dias | seg Superior A · ter Inferior A · qua leve · qui Superior B · sex Inferior B **leve** · dom longão |

"Perna leve" na sessão antes do longão: os padrões de perna com 2 séries e quanto ainda dava 3 ou mais, ou trocados
por `ex:ponte-gluteo` e `ex:afundo-reverso` com o peso do corpo [proposta].

Com objetivo de prova perto (as últimas 2 semanas antes dela), a musculação de perna fica só em manutenção: metade das
séries, quanto ainda dava 3 ou mais [proposta].

## Os limites fixos por cima

- Limite 9 (corrida até 10% acima do maior dos 30 dias) e limite 10 (um degrau de carga; até ~20 séries por músculo
  por semana): somar as duas coisas na semana não muda nenhum dos dois.
- Limite 14: de 14 a 17, o longão sobe no máximo 5%.
- Dor: `treino.contraindicacoes` vence este protocolo.

## De 14 a 17 anos

Mesmas regras. Além disso, os dias de musculação não ficam seguidos e o total da semana segue `treino.adolescentes`.

## Quando indica um profissional

- Cansaço que não passa, queda de desempenho nas duas coisas ao mesmo tempo, sono ruim por semanas: a Dani propõe a
  semana leve e, se continuar, sugere um profissional e, se houver outros sinais, o médico.
- Quem prepara prova e competição de força ao mesmo tempo: profissional.

## O que muda no Modo profissional

Nada (DEC-052).

## Fontes

- Schumann M e col. 2022: https://pubmed.ncbi.nlm.nih.gov/34757594/
- Ordem na sessão, Sports Med 2018: https://pubmed.ncbi.nlm.nih.gov/28917030/ ; J Sports Sci 2018:
  https://pubmed.ncbi.nlm.nih.gov/28783467/
- Intervalo entre treinos (2022, [secundário]): https://pmc.ncbi.nlm.nih.gov/articles/PMC8053170
- Wilson JM e col. 2012 ([secundário]): https://pmc.ncbi.nlm.nih.gov/articles/PMC9474354
- `docs/pesquisa/treino-profissional.md`, seção 8.

## Para o revisor

1. A definição de "perna pesada" (quanto ainda dava 2 ou menos, ou mais de 6 séries de perna) é **proposta**.
2. "Nem no dia seguinte ao longão" é **proposta** a mais que a pesquisa.
3. O intervalo de 3 h é [secundário]; o de 6 h, **[não confirmado]**.
4. A manutenção de perna nas 2 últimas semanas antes da prova é **proposta**.
