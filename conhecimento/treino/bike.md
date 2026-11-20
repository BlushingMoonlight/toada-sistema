---
id: treino.bike
versao: 0.1.0
titulo: Bike (zonas, primeira semana e progressão)
area: treino
assina: CREF
vale_para:
  objetivos: todos
  niveis: todos
  faixa_etaria: 18+
  condicoes: nenhuma
modo_profissional: nao
estado: rascunho
aprovado_por:
aprovado_em:
decisoes: DEC-051, DEC-053, DEC-059, DEC-061, DEC-068
fontes:
  - docs/pesquisa/treino-profissional.md (seção 7)
  - docs/fluxo/motor.md (peça 5) e docs/fluxo/dados.md (maior_treino_recente da bike)
  - Zonas de potência de Coggan (https://www.trainingpeaks.com/coach-blog/power-training-levels)
  - Foster C e col. 2018 (teste da fala) (https://www.unm.edu/~lkravitz/Article%20folder/talktest.html)
  - Oliveira PS e col., Sports Med 2024 (https://pmc.ncbi.nlm.nih.gov/articles/PMC11329428)
parametros:
  bike_aumento_max_pct_tempo: 10            # pedal até 10% mais longo (em tempo) que o maior dos 30 dias [proposta; espelha o limite 9]
  primeira_semana_base: inicio_da_faixa     # começo da faixa de maior_treino_recente da bike (DEC-068)
  bike_leve_pct_tempo_min: 80               # [proposta]
  sessoes_fortes_semana_max: 2              # [proposta]
  tiros_semanas_base_min: 4                 # [proposta]
  semana_leve_bike_a_cada_semanas: 4        # [proposta]
  ftp_pct_teste_20_min: 95                  # FTP ≈ 95% da potência média de 20 min [secundário]
  fc_maxima_formula: tanaka                 # opcional, com aviso [secundário]
exercicios:
---

# Bike

**Rascunho para revisão do CREF.** Não vale para o motor até `estado: aprovado` (DEC-051).

## Para quem vale

Adultos (18 ou mais) que marcam bike (rua, estrada, mountain bike ou bicicleta parada). De 14 a 17:
`treino.adolescentes`. Com musculação ou corrida na mesma semana: `treino.concorrente`.

## As regras

### 1. As zonas: pela fala e pelo esforço

A maioria das pessoas não tem medidor de potência. Por isso a bike usa as **mesmas zonas da corrida** (`treino.corrida`):

| Zona | Como sente (1 a 10) | Teste da fala | % do FTP (só com medidor de potência) |
| --- | --- | --- | --- |
| Leve | 2 a 4 | Conversa fácil | abaixo de ~75% |
| Moderada | 5 a 6 | Frases curtas | ~76 a 90% |
| Forte | 7 a 9 | Poucas palavras | acima de ~90% |

- **Com medidor de potência:** as 7 zonas de Coggan (Z1 abaixo de 55%; Z2 56–75%; Z3 76–90%; Z4 91–105%; Z5 106–120%;
  Z6 121–150%; Z7 acima de 150% do FTP), com FTP ≈ 95% da potência média de um teste de 20 min [secundário]. Outras
  plataformas cortam as zonas de outro jeito. O teste de FTP é forte; só é oferecido a quem já pedala, 18 ou mais,
  sem triagem positiva e sem `alerta_seguranca` [proposta].
- **Frequência cardíaca:** opcional, por fórmula (Tanaka), com o mesmo aviso de erro da corrida.

### 2. A distribuição da semana

- ~80% do tempo em leve; no máximo 1 a 2 sessões fortes por semana; tiros só depois de 4 a 6 semanas de base
  [proposta, pela mesma base da corrida; Oliveira 2024 confirmado no resumo].
- Um pedal mais longo por semana.
- Uma semana mais leve a cada 3 a 4 semanas (~25% menos tempo) [proposta].

### 3. A progressão

**Não há limite fixo da bike** em `ciencia.md`. A regra de Frandsen 2025 é da corrida. **Proposta:** usar a mesma
lógica, em **tempo**: nenhum pedal mais de 10% mais longo que o maior dos últimos 30 dias. A bike tem menos impacto que
a corrida, e o CREF pode afrouxar este número (ver "Para o revisor"); o motor usa 10% até a assinatura.

### 4. A primeira semana: o começo da faixa (DEC-061, DEC-068)

O `maior_treino_recente` da bike é em tempo. A primeira semana parte do **começo da faixa**:

| `maior_treino_recente` (bike) | Base | Pedal mais longo da primeira semana |
| --- | --- | --- |
| Nenhum | — | 20 a 30 min, leve [proposta] |
| Até 30 min | — | 20 a 30 min, leve [proposta] |
| 30 min a 1 h | 30 min | até 33 min |
| 1 a 2 h | 1 h | até 66 min |
| 2 a 3 h | 2 h | até 2 h 12 min |
| Mais de 3 h | 3 h | até 3 h 18 min |

Na primeira semana, tudo leve.

### 5. Provas e passeios longos

- O `evento_alvo` de bike usa a mesma conta do "dá tempo?" da corrida, em tempo de pedal.
- Pedal de mais de 2 horas ou no calor: a água e o sal são dos protocolos do CRN (limites 7 e 8).
- Segurança na rua (capacete, sinalização) entra como texto fixo da Dani, não como número [proposta].

## Os limites fixos por cima

- Não há limite fixo próprio da bike; os limites 7 (água) e 8 (sal), as mensagens fixas e o `alerta_seguranca` valem.
- Se a pessoa também corre, o limite 9 vale para a corrida, e a bike não conta como corrida na regra dos 30 dias
  [proposta].

## De 14 a 17 anos

Não usa este protocolo: `treino.adolescentes` (pedal mais longo no máximo +5% em tempo [proposta], sem teste de FTP).

## Quando indica um profissional

- Dor no joelho, no quadril ou na lombar que piora pedalando: `treino.contraindicacoes` e, se continuar, profissional
  (a regulagem da bicicleta é avaliação presencial).
- Dor no peito, desmaio, falta de ar fora do normal: parar; mensagem fixa; SAMU 192.
- Formigamento nas mãos ou nos pés que não passa ao parar: médico.

## O que muda no Modo profissional

Nada neste protocolo (DEC-052). Provas de bike muito longas não têm item próprio no Modo profissional hoje (ver "Para
o revisor").

## Fontes

- `docs/pesquisa/treino-profissional.md`, seção 7 (zonas de Coggan, tabela de zonas, teste da fala).
- Coggan: https://www.trainingpeaks.com/coach-blog/power-training-levels ; https://cycling.favero.com/en/blog/power-training-zones-cycling
- Teste da fala: https://www.unm.edu/~lkravitz/Article%20folder/talktest.html
- Oliveira PS e col. 2024: https://pmc.ncbi.nlm.nih.gov/articles/PMC11329428

## Para o revisor

1. **A progressão de 10% em tempo é proposta**, sem fonte para a bike. Decidir o número (pode ser maior que o da
   corrida, pelo impacto menor).
2. A tabela da primeira semana por faixa é **proposta** (DEC-068 pede o começo da faixa; "nenhum" e "até 30 min" não
   têm começo, e a proposta é 20 a 30 min leves).
3. As zonas de Coggan e o FTP de 95% são [secundário].
4. Falta decidir se há um teto de duração da bike fora do Modo profissional, como os 21 km da corrida (DEC-059 só fala
   da corrida). Proposta: não há teto; vale a progressão.
