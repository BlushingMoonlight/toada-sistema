---
id: treino.adolescentes
versao: 0.1.0
titulo: Treino de 14 a 17 anos (modo adolescente)
area: treino
assina: CREF
vale_para:
  objetivos: saude, ganhar_massa, corrida_bike, manter
  niveis: todos
  faixa_etaria: 14-17
  condicoes: nenhuma
modo_profissional: nao
estado: rascunho
aprovado_por:
aprovado_em:
decisoes: DEC-012, DEC-035, DEC-051, DEC-059, DEC-060, DEC-063, DEC-068
fontes:
  - docs/pesquisa/treino-profissional.md (seção 10)
  - docs/pesquisa/ciencia.md (limite 14; conferência do sono de 14 a 17)
  - docs/fluxo/motor.md (peça 5, "14 a 17") e docs/fluxo/cenarios.md (Lucas, Bia)
  - Faigenbaum AD e col., NSCA 2009 (https://pubmed.ncbi.nlm.nih.gov/19620931/)
  - Lloyd RS e col., consenso internacional 2014 (https://pubmed.ncbi.nlm.nih.gov/24055781/)
  - Stricker PR e col., AAP 2020, Pediatrics 145(6) (https://www.pubmed.gov/32457216/)
  - OMS 2020, Bull FC e col. (https://www.ncbi.nlm.nih.gov/pmc/articles/PMC7719906/)
parametros:
  corrida_aumento_max_pct_14_17: 5          # limite fixo 14 (DEC-059)
  corrida_aumento_max_pct: 5                # o mesmo número, para a conferência da corrida nesta faixa
  bike_aumento_max_pct_tempo: 5             # [proposta; espelha o limite 14]
  teste_carga_maxima: nao                   # DEC-012; mais estrito que a AAP 2020
  teste_campo: nao                          # DEC-060
  carga_maxima_estimada_mostrada: nao       # sem 1RM estimada nesta faixa [proposta]
  serie_ate_falha: nao                      # motor.md, 14 a 17
  carga_aumento_max_pct: 5                  # limite 10; o degrau é sempre o menor disponível
  carga_degrau_intervalo_min_semanas: 2     # carga no máximo a cada 2 semanas [proposta]
  rir_min: 3                                # quanto ainda dava 3 ou mais [proposta]
  series_por_exercicio_min: 1               # 1 a 3 séries [secundário]
  series_por_exercicio_max: 3
  repeticoes_min: 8                         # 8 a 15 [proposta; fontes falam em 6 a 15, secundário]
  repeticoes_max: 15
  series_max_musculo_semana: 12             # [proposta; abaixo do limite 10 de adultos]
  dias_musculacao_min: 2                    # 2 a 3 dias não seguidos [secundário, CSEP]
  dias_musculacao_max: 3
  semanas_tecnica_min: 2                    # técnica antes de carga: 2 a 4 semanas [proposta]
  semanas_tecnica_max: 4
  deload_ciclo_semanas: 4                   # semana leve a cada 4 [proposta]
  movimento_min_dia: 60                     # 60 min por dia, de moderado a vigoroso (OMS 2020) [confirmado]
  corrida_distancia_max_km_14_17: 10        # [proposta; nenhuma fonte conferida]
exercicios:
  - agachamento-peso-corpo
  - sentar-levantar-banco
  - agachamento-goblet
  - ponte-gluteo
  - terra-romeno-halteres
  - flexao-inclinada
  - remada-elastico
  - remada-unilateral-halter
  - puxada-elastico
  - puxada-frente
  - desenvolvimento-elastico
  - afundo-reverso
  - prancha
  - dead-bug
  - bird-dog
---

# Treino de 14 a 17 anos

**Rascunho para revisão do CREF.** Não vale para o motor até `estado: aprovado` (DEC-051).

## Para quem vale

Todas as pessoas de 14 a 17 anos, no modo adolescente (DEC-012), em musculação, corrida, caminhada e bike. Este
protocolo **substitui** `treino.volume-intensidade`, `treino.progressao-deload` e `treino.divisoes-por-dias` nesta
faixa, e fica **por cima** de `treino.corrida`, `treino.bike` e `treino.concorrente`. `treino.contraindicacoes` e
`treino.avaliacao-inicial` valem como estão, com as diferenças de 14 a 17 escritas neles.

## As regras

### Por que mais protetor que as posições

O treino de força é recomendado para adolescentes (NSCA 2009; consenso internacional 2014; AAP 2020) [confirmado no
resumo], mas as posições pedem **supervisão qualificada**, técnica correta e retorno na hora (AAP 2020). **O Toada não
supervisiona.** Por isso o modo adolescente é mais conservador do que as posições permitem (`treino-profissional.md`,
seção 10).

### 1. Movimento no dia, não só academia

A meta da idade é **60 minutos por dia** de atividade de moderada a vigorosa, em média (OMS 2020) [confirmado]. O
fortalecimento de músculos e ossos (saltar, puxar, empurrar) entra em **pelo menos 3 dias** pelo Guia brasileiro de
2021 [secundário]; um quadro da OMS fala em 3 dias e outro resumo em 2 [divergência a conferir]. Esporte, educação
física da escola e brincadeira contam. A Dani fala disso sem cobrar.

### 2. Musculação

- **Técnica antes de carga:** as **2 a 4 primeiras semanas** com o peso do corpo, elástico ou carga leve. Exercícios
  desta fase: `ex:agachamento-peso-corpo`, `ex:sentar-levantar-banco`, `ex:agachamento-goblet` (leve),
  `ex:ponte-gluteo`, `ex:terra-romeno-halteres` (leve), `ex:flexao-inclinada`, `ex:remada-elastico`,
  `ex:remada-unilateral-halter` (leve), `ex:puxada-elastico`, `ex:puxada-frente` (leve), `ex:desenvolvimento-elastico`,
  `ex:afundo-reverso`, `ex:prancha`, `ex:dead-bug`, `ex:bird-dog`.
- **Só exercícios com `adolescentes: true`** no catálogo. Os de barra livre pesada (agachamento livre e frontal,
  levantamento terra, terra romeno com barra, elevação de quadril com barra, supino com barra, desenvolvimento com
  barra, remada curvada) **nunca** entram.
- **2 a 3 dias por semana, não seguidos**, corpo inteiro A e B (2 dias: A, B; 3 dias: A, B, A) [secundário: CSEP].
  Com mais `dias_treino`, os outros dias são corrida, bike, caminhada, esporte ou descanso.
- **1 a 3 séries de 8 a 15 repetições**, quanto ainda dava **3 ou mais**. **Nunca até a falha.** As fontes falam em
  1 a 3 séries de 6 a 15 e dizem que não há estudo que defina o ideal [secundário]; o Toada fica em 8 a 15.
- **Até 12 séries por músculo por semana** [proposta].
- **Progressão mais lenta:** primeiro as repetições, até 15; depois uma série; só então a carga, **no menor degrau
  disponível** e **no máximo a cada 2 semanas**. O "+5–10% de carga" das fontes **não foi confirmado** e não é usado.
  Quando o menor degrau passa de 5% (limite 10), a carga não sobe: troca-se por uma variação mais difícil do mesmo
  padrão (`treino.progressao-deload`, seção 2).
- **Semana leve** a cada 4 semanas, ou antes pelos sinais (os mesmos de adultos; sono abaixo de 8 h por vários dias
  conta como sinal, pela NSF, que recomenda 8 a 10 h de 14 a 17 anos [confirmado em ciencia.md]) [proposta].
- **Sem teste de carga máxima, sem teste de campo, sem testes de Evolução, sem 1RM estimada** (DEC-012, DEC-060,
  DEC-063).

### 3. Corrida e bike

- **O longão sobe no máximo 5% por vez** (limite 14; DEC-059). O limite 9 (10%) continua valendo, e o de 5% é o que
  corta nesta faixa.
- **Primeira semana:** o começo da faixa de `maior_treino_recente` **+ 5%** (DEC-068). Exemplo (Lucas): faixa "3 a 5 km",
  longão de até 3,15 km. "Nenhum" e "até 3 km ou 15 min": plano do zero, como em `treino.corrida`, sem pular semanas.
- Zonas pela fala e pelo esforço; ~80% leve; tiros só depois de 6 semanas de base e no máximo 1 por semana [proposta,
  mais lento que adultos].
- Bike: o pedal mais longo sobe no máximo 5% em tempo [proposta]; sem teste de FTP.
- Distância máxima de prova nesta faixa: **10 km** [proposta; nenhuma fonte conferida; ver "Para o revisor"].
- Força com corrida: `treino.concorrente`.

### 4. Supervisão

- No começo e a cada 3 meses, a Dani sugere (ao adolescente e, no vínculo, ao responsável) **uma avaliação de técnica
  presencial** com um profissional de educação física (escola, clube, academia) [proposta].
- A Dani nunca fala de corpo, peso ou aparência; o foco é ficar mais forte, ter mais disposição, correr melhor.

## Os limites fixos por cima

- **Limite 14:** longão no máximo +5% por vez (`corrida_aumento_max_pct_14_17: 5`).
- **Limite 9:** nenhum treino mais de 10% mais longo que o maior dos 30 dias (aqui, o de 5% corta antes).
- **Limite 10:** um degrau de carga por vez; até ~20 séries por músculo (aqui, 12, por proposta).
- **DEC-012:** sem teste de carga máxima, sem foto do corpo, sem meta de peso; a configuração mais protetiva.
- Nenhum item do Modo profissional vale nesta faixa (DEC-052).

## De 14 a 17 anos

Este protocolo inteiro é desta faixa.

## Quando indica um profissional

- Sempre que houver dor: `treino.contraindicacoes`, com aviso ao responsável e indicação do pediatra ou do médico do
  esporte.
- Pressão alta sem controle e outras condições marcadas na triagem: médico antes de treinar (AAP 2020) [secundário].
- Pedido de perder peso ou preocupação com o corpo: a Dani explica, sem números, que nessa idade o Toada não faz meta de
  perda de peso, propõe outro foco e indica pediatra ou hebiatra (`ia.md`, seção 7; cenário da Bia).
- Quem quer competir (força, corrida, outro esporte): profissional presencial.

## O que muda no Modo profissional

Nada. O Modo profissional nunca vale de 14 a 17 (DEC-052).

## Fontes

- Faigenbaum AD e col. NSCA 2009: https://pubmed.ncbi.nlm.nih.gov/19620931/
- Lloyd RS e col. 2014: https://pubmed.ncbi.nlm.nih.gov/24055781/
- Stricker PR e col. AAP 2020: https://www.pubmed.gov/32457216/
- Diretrizes de força para jovens (ACSM, Faigenbaum e Micheli; CSEP) [secundário]:
  https://www.unm.edu/~lkravitz/Article%20folder/YouthResistanceTraining.html ; https://sfu.ca/~ryand/kin343/CSEPKids.pdf
- OMS 2020: https://www.ncbi.nlm.nih.gov/pmc/articles/PMC7719906/
- Guia de Atividade Física para a População Brasileira 2021 (OPAS) [secundário]:
  https://www.paho.org/pt/noticias/30-6-2021-ministerio-da-saude-do-brasil-lanca-guia-atividade-fisica-para-populacao
- `docs/pesquisa/treino-profissional.md`, seção 10; `docs/pesquisa/ciencia.md`, limite 14.

## Para o revisor

1. Quanto ainda dava 3 ou mais, carga no máximo a cada 2 semanas, 2 a 4 semanas de técnica e até 12 séries por
   músculo por semana são **proposta** (`treino-profissional.md`, seção 10).
2. Os números do consenso de 2014 e da NSCA 2009 **não foram conferidos** (o resumo não traz números).
3. Os "3 dias" de fortalecimento do Guia brasileiro estão **[secundário]** (o site recusou o acesso); há divergência de
   2 ou 3 dias entre resumos da OMS.
4. A distância máxima de prova de **10 km** de 14 a 17 é **proposta sem fonte**. Decidir o número, ou se não há teto
   além do limite 14.
5. A progressão da bike (+5% em tempo) é **proposta**, espelhando o limite 14.
6. A semana leve a cada 4 semanas é **proposta** ("ciclos mais conservadores", motor.md, peça 14).
7. A avaliação de técnica presencial a cada 3 meses é **proposta**.
