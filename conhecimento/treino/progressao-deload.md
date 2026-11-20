---
id: treino.progressao-deload
versao: 0.1.0
titulo: Progressão da carga e semana leve (deload)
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
decisoes: DEC-051, DEC-053, DEC-059, DEC-063
fontes:
  - docs/pesquisa/treino-profissional.md (seções 2 e 4, e a conferência de 19/11/2026)
  - docs/pesquisa/ciencia.md (seção 8; limite 10)
  - docs/fluxo/motor.md (peças 5, 13 e 14)
  - ACSM 2009, Progression models in resistance training (https://pubmed.ncbi.nlm.nih.gov/19204579/)
  - Bell L e col., Sports Med Open 2023 (deload, consenso Delphi) (https://pmc.ncbi.nlm.nih.gov/articles/PMC10511399/)
  - Rogerson D e col., Sports Med Open 2024;10:26 (deload na prática) (https://shura.shu.ac.uk/33446/1/s40798-024-00691-y.pdf)
  - Moesgaard L e col., Sports Med 2022 (periodização) (https://pubmed.ncbi.nlm.nih.gov/35044672/)
parametros:
  carga_aumento_max_pct: 5                  # limite fixo 10: um degrau de cada vez (~2,5 a 5%)
  carga_aumento_min_pct: 2.5
  degraus_por_vez: 1
  faixa_repeticoes_padrao_min: 8            # dupla progressão 8-12 (ciencia.md, seção 8)
  faixa_repeticoes_padrao_max: 12
  rir_min_para_subir: 1                     # fez o topo da faixa em todas as séries com quanto ainda dava 1 ou mais
  deload_ciclo_semanas: 6                   # a 6ª semana do ciclo é leve [proposta; Bell 2023: 4-6; Rogerson 2024: 5,6 ± 2,3]
  deload_duracao_dias: 7                    # Rogerson 2024: 6,4 ± 1,7 dias [confirmado no resumo]
  deload_series_pct: 50                     # metade das séries [proposta]
  deload_rir_min: 3                         # [proposta]
  deload_rir_max: 4
  sinal_queda_repeticoes_sessoes: 2         # queda de repetições com a mesma carga em 2 sessões seguidas [proposta]
  sinal_sono_disposicao_ruins_dias: 3       # [proposta]
  sinal_carga_semana_razao_4_semanas: 1.3   # carga da semana 30% acima da média das 4 anteriores [proposta; não confirmado]
  sinal_esforco_mesma_carga_sessoes: 2      # esforço da sessão 2 pontos maior com a mesma carga, 2 vezes [proposta]
exercicios:
  - flexao-inclinada
  - flexao
  - flexao-pes-elevados
  - sentar-levantar-banco
  - agachamento-peso-corpo
  - agachamento-bulgaro
  - ponte-gluteo
  - ponte-gluteo-unilateral
  - puxada-elastico
  - barra-fixa-negativa
  - barra-fixa
---

# Progressão da carga e semana leve (deload)

**Rascunho para revisão do CREF.** Não vale para o motor até `estado: aprovado` (DEC-051).

## Para quem vale

Adultos (18 ou mais) que fazem musculação. A semana leve da corrida e da bike está em `treino.corrida` e `treino.bike`.
De 14 a 17, a progressão é a de `treino.adolescentes` (mais lenta).

## As regras

### 1. Dupla progressão (o padrão)

O que as fontes dizem: o ACSM 2009 sugere subir **2–10%** da carga quando a pessoa faz **1–2 repetições a mais** que
o alvo [confirmado no resumo]. O Boora usa só a parte de baixo disso, pelo limite 10 (um degrau de ~2,5–5%).

A regra fixa da carga sugerida da próxima série (motor.md, peça 5):

1. Cada exercício tem uma faixa de repetições (padrão **8–12**; as outras em `treino.volume-intensidade`).
2. Primeiro sobem as **repetições**, com a mesma carga, até o topo da faixa.
3. Quando a pessoa faz o **topo da faixa em todas as séries**, com quanto ainda dava **1 ou mais**, a carga sobe **um
   degrau** na sessão seguinte e as repetições voltam ao início da faixa.
4. **Um degrau** = o menor aumento disponível que fique entre **2,5% e 5%** da carga. Exemplo: 40 kg → 41 ou 42 kg.
5. **Quando o menor aumento possível passa de 5%** (halter de 6 para 8 kg = 33%; máquina de placas de 5 kg com 20 kg):
   a carga **não** sobe. A pessoa continua com a mesma carga e passa do topo da faixa (até 15, depois até 20 repetições),
   ou ganha uma série. Só depois de chegar ao topo dessa faixa estendida a carga sobe, e as repetições voltam ao início
   [proposta; precisa de decisão do CREF, ver "Para o revisor"].
6. Se as repetições caem abaixo do início da faixa com a carga nova em 2 sessões seguidas, a carga volta ao degrau
   anterior.
7. A carga nunca sobe dois degraus de uma vez, nem por pedido da pessoa (limite 10).

### 2. Sem degrau de carga: em casa e ao ar livre

Com halter fixo, elástico ou peso do corpo, a progressão segue esta escada (`treino-profissional.md`, seção 4,
opinião):

1. mais repetições, até o topo da faixa estendida (20–30 no peso do corpo);
2. mais uma série (sem passar do teto de séries por músculo);
3. uma variação mais difícil do mesmo padrão, pelos substitutos do catálogo. Exemplos:
   - empurrar: `ex:flexao-inclinada` → `ex:flexao` → `ex:flexao-pes-elevados`;
   - agachar: `ex:sentar-levantar-banco` → `ex:agachamento-peso-corpo` → `ex:agachamento-bulgaro`;
   - dobrar o quadril: `ex:ponte-gluteo` → `ex:ponte-gluteo-unilateral`;
   - puxar: `ex:puxada-elastico` → `ex:barra-fixa-negativa` → `ex:barra-fixa`;
4. descida mais lenta (3 segundos), por último.

Ao trocar de variação, as repetições voltam ao início da faixa. A troca chega como `proposta`.

### 3. A periodização

- **Iniciante:** sem periodização formal. Só a dupla progressão e a semana leve.
- **Intermediário e avançado que escolheram força:** ondulatória simples, um dia mais pesado (3–6 repetições num
  básico) e outro mais leve (8–12) para o mesmo músculo. A ondulatória ganhou da linear na força (Moesgaard 2022,
  tamanho de efeito 0,31) e nenhuma ganhou na hipertrofia [confirmado no resumo].
- Os três modelos (progressão simples, ondulatória, blocos para prova) são fixos e assinados; a Dani não inventa
  outro (`treino-profissional.md`, seção 2).

### 4. A semana leve (deload): pelo calendário e pelos sinais (DEC-059)

O que as fontes dizem:

- Bell 2023 (consenso Delphi): deload é "um período de estresse menor para reduzir a fadiga física e mental, ajudar a
  recuperação e preparar o treino seguinte"; em geral **a cada 4 a 6 semanas, por ~7 dias**; o artigo também fala em
  deload pré-planejado **a cada 4–8 semanas**; reduz repetições por série, séries, ou os dois [confirmado no texto].
  Não há estudo que meça o efeito do deload em si [confirmado no resumo].
- Rogerson 2024 (246 atletas de força e físico): deload típico de **6,4 ± 1,7 dias**, a cada **5,6 ± 2,3 semanas**;
  reduz repetições e séries e **mantém a frequência** [confirmado no resumo]. É relato de prática, não ensaio.

A regra do Boora (o que vier primeiro):

| Gatilho | Regra |
| --- | --- |
| Calendário | O ciclo tem **6 semanas**; a **6ª é leve** (`fase_treino`) |
| Repetições caindo | Com a mesma carga, as repetições caem em **2 sessões seguidas** no mesmo exercício básico |
| Esforço subindo | O esforço da sessão sobe 2 pontos ou mais com a mesma carga, em 2 sessões seguidas |
| Carga da semana | A carga da semana (esforço × minutos, DEC-063) passa de **1,3 vez** a média das 4 semanas anteriores |
| Sono e disposição | `sono` ou `disposicao` ruins por **3 dias** ou mais na semana |

Dor **não** é sinal de deload: dor leva a `treino.contraindicacoes`.

Como é a semana leve:

- mesma carga, **metade das séries**, quanto ainda dava **3 a 4**, por **7 dias**;
- mantém os mesmos dias de treino (a frequência fica, como em Rogerson 2024);
- a corrida e a bike da mesma semana também ficam mais leves (`treino.corrida`);
- depois da semana leve, o ciclo recomeça na semana 1, com as cargas de antes.

A semana leve **sempre chega como `proposta`** (motor.md, peça 14). A pessoa pode recusar; recusada pelos sinais, a
Dani pergunta de novo só no próximo sinal. Se a semana leve vier pelos sinais, o calendário recomeça dali.

## Os limites fixos por cima

- **Limite 10:** um degrau de carga por vez (`carga_aumento_max_pct: 5`) e até ~20 séries por músculo por semana. Nem a
  escada de casa nem a ondulatória passam disso.
- Com `alerta_seguranca` ativo (incluindo valor crítico de exame, DEC-065), a progressão de treino pausa.
- De 14 a 17, `treino.adolescentes` vence este protocolo.

## De 14 a 17 anos

Não usa este protocolo. Em `treino.adolescentes`: repetições antes de carga, carga só no menor degrau e no máximo a
cada 2 semanas, sem série até a falha.

## Quando indica um profissional

- Não progride em 6 semanas seguidas em nenhum básico, ou volta degraus com frequência: a Dani sugere avaliação
  presencial com um profissional de educação física.
- Sinais de deload que voltam logo depois da semana leve (2 ciclos seguidos): sugere profissional e, se houver sono
  ruim e cansaço que não passa, médico.

## O que muda no Modo profissional

Nada. A progressão é a mesma com a chave ligada (DEC-052).

## Fontes

- ACSM 2009: https://pubmed.ncbi.nlm.nih.gov/19204579/
- Bell L e col. 2023: https://pmc.ncbi.nlm.nih.gov/articles/PMC10511399/ ; Bell L e col. 2025 (SCJ, [secundário]):
  https://shura.shu.ac.uk/35313/3/Bell-APracticalApproach(AM).pdf
- Rogerson D e col. 2024: https://shura.shu.ac.uk/33446/1/s40798-024-00691-y.pdf
- Moesgaard L e col. 2022: https://pubmed.ncbi.nlm.nih.gov/35044672/
- `docs/pesquisa/treino-profissional.md`, seções 2 e 4; `docs/pesquisa/ciencia.md`, seção 8; `docs/fluxo/motor.md`,
  peças 5, 13 e 14.

## Para o revisor

1. **O degrau maior que 5%** (halteres e placas): a proposta é estender a faixa de repetições antes de subir. Decidir se
   vale, e qual o teto da faixa estendida (15? 20?). O limite 10 diz "~2,5–5%"; o texto da pesquisa diz "ou o menor peso
   disponível". Os dois juntos podem conflitar; o motor hoje segue o mais protetor.
2. O ciclo de 6 semanas com a 6ª leve é **proposta** dentro das faixas de Bell (4–6 e 4–8) e de Rogerson (5,6 ± 2,3).
   Decidir se o iniciante tem um ciclo mais longo (ex.: 8).
3. Os sinais (2 sessões, 2 pontos de esforço, 1,3 vez a carga das 4 semanas, 3 dias de sono ruim) são **proposta**
   sem fonte. A razão de 1,3 lembra a "razão de carga aguda e crônica", que é controversa na literatura **[não
   confirmado]**.
4. A forma da semana leve (mesma carga, metade das séries, quanto ainda dava 3–4) é **proposta**; Bell e Rogerson só
   dizem "menos séries e repetições".
5. "Voltar um degrau depois de 2 sessões abaixo da faixa" é **proposta**.
