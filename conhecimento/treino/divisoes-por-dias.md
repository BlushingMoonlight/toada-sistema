---
id: treino.divisoes-por-dias
versao: 0.1.0
titulo: A divisão da semana de musculação pelos dias e pelo local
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
decisoes: DEC-051, DEC-053, DEC-059, DEC-061
fontes:
  - docs/pesquisa/treino-profissional.md (seções 5 e 6)
  - docs/fluxo/motor.md (peça 5)
  - docs/fluxo/cenarios.md (Ana, Roberto, Helena, Rafael)
  - Phillips SM e col., ACSM 2026 (https://pmc.ncbi.nlm.nih.gov/articles/PMC12965823)
  - ACSM 2009 (ordem dos exercícios) (https://pubmed.ncbi.nlm.nih.gov/19204579/)
  - Ramos-Campo DJ e col., JSCR 2024 (corpo inteiro × dividido) (https://pubmed.ncbi.nlm.nih.gov/38595233/)
  - Lopes JSS e col., SAGE Open Med 2019 (elástico × pesos) (https://pmc.ncbi.nlm.nih.gov/articles/PMC6383082)
parametros:
  series_max_musculo_semana: 20             # limite fixo 10
  frequencia_min_musculo_semana: 2          # ACSM 2026 [confirmado]; com 1 dia, fica 1
  dias_musculacao_max: 6                    # com 7 dias, 1 é de descanso ou só caminhada leve [proposta]
  exercicios_por_padrao_por_sessao: 1       # motor.md, peça 5
exercicios:
  - leg-press
  - agachamento-goblet
  - agachamento-smith
  - agachamento-hack
  - agachamento-livre
  - agachamento-frontal
  - terra-romeno-halteres
  - mesa-flexora
  - hiperextensao-lombar
  - terra-romeno-barra
  - elevacao-quadril-barra
  - levantamento-terra
  - supino-maquina
  - supino-halteres
  - supino-inclinado-halteres
  - supino-reto-barra
  - crucifixo-polia
  - desenvolvimento-maquina
  - desenvolvimento-halteres
  - desenvolvimento-landmine
  - desenvolvimento-barra
  - remada-baixa-polia
  - remada-maquina
  - remada-unilateral-halter
  - remada-curvada-barra
  - puxada-frente
  - barra-fixa-assistida
  - barra-fixa
  - afundo-reverso
  - subida-banco
  - agachamento-bulgaro
  - passada-andando
  - prancha
  - pallof-elastico
  - dead-bug
  - prancha-lateral
  - elevacao-pernas-suspenso
  - panturrilha-em-pe
  - panturrilha-sentado
  - rosca-direta-halteres
  - rosca-barra
  - triceps-polia
  - triceps-frances-halter
  - elevacao-lateral-halteres
  - face-pull
  - crucifixo-inverso-halteres
  - caminhada-fazendeiro
  - carregar-mala
  - cadeira-extensora
  - sentar-levantar-banco
  - ponte-gluteo
  - flexao-inclinada
  - remada-invertida
  - barra-fixa-negativa
  - panturrilha-unilateral-degrau
  - rosca-martelo
  - ponte-gluteo-unilateral
  - terra-kettlebell
  - swing-kettlebell
  - supino-chao-halteres
  - flexao
  - flexao-pike
  - bird-dog
  - agachamento-elastico
  - agachamento-peso-corpo
  - good-morning-elastico
  - supino-elastico
  - desenvolvimento-elastico
  - remada-elastico
  - puxada-elastico
  - rosca-elastico
  - triceps-elastico
  - elevacao-lateral-elastico
  - flexao-pes-elevados
  - abdominal-curto
  - afundo
---

# A divisão da semana de musculação pelos dias e pelo local

**Rascunho para revisão do CREF.** Não vale para o motor até `estado: aprovado` (DEC-051).

## Para quem vale

Adultos (18 ou mais) que marcam musculação. A divisão de 14 a 17 está em `treino.adolescentes`. Quem também corre ou
pedala usa esta divisão com as regras de `treino.concorrente`.

## As regras

### 1. O que as fontes dizem

- Corpo inteiro ou dividido dão o **mesmo** resultado em força e hipertrofia com o mesmo volume (Ramos-Campo 2024,
  14 estudos) [confirmado no resumo]. A escolha é pelos dias e pelo gosto.
- Cada grande grupo **pelo menos 2 vezes por semana** (ACSM 2026) [confirmado].
- Qualquer treino é melhor que nenhum (ACSM 2026) [confirmado no resumo].
- Ordem: grupos grandes antes dos pequenos, várias articulações antes de uma, mais intenso antes do menos intenso
  (ACSM 2009) [confirmado no resumo].
- Elástico e peso do corpo dão ganho de força parecido com o de pesos (Lopes 2019; ACSM 2026) [confirmado no resumo].

### 2. A divisão pelos `dias_treino` (proposta para o CREF assinar)

| Dias | Divisão | Cada músculo na semana | Para quem |
| --- | --- | --- | --- |
| 1 | Corpo inteiro | 1 vez | Quem só tem 1 dia; a Dani diz que 2 dias seria melhor, sem cobrar |
| 2 | Corpo inteiro A e B | 2 vezes | O mínimo recomendado para todos |
| 3 | Corpo inteiro A, B, A (na semana seguinte B, A, B) | 2 a 3 vezes | Padrão do iniciante e de quem também corre |
| 4 | Superior e inferior, 2 vezes (Sup A, Inf A, Sup B, Inf B) | 2 vezes | Padrão do intermediário |
| 5 | Superior e inferior 2 vezes + corpo inteiro C | 2 a 3 vezes | Quem já treina |
| 6 | Empurrar, puxar e pernas, 2 vezes | 2 vezes | Só avançado; 1 dia de descanso total |
| 7 | Como 6, e o 7º dia sem musculação (descanso ou caminhada leve) | 2 vezes | Ninguém faz musculação 7 dias no Boora [proposta] |

Regras de encaixe:

- **Nível manda mais que os dias.** Iniciante com 4 a 6 dias faz no máximo **3 dias de musculação** nas primeiras 8
  semanas; os outros dias viram caminhada, corrida leve, bike leve ou descanso, pela `modalidades` [proposta]. O
  intermediário com 6 dias faz 5 [proposta].
- **Dias não seguidos** para o mesmo músculo quando possível (corpo inteiro: segunda, quarta e sexta).
- Com corrida ou bike na semana, `treino.concorrente` decide onde fica a perna pesada.
- O `tempo_por_treino` decide quantos exercícios cabem (`treino.volume-intensidade`).

### 3. O molde de cada sessão, por padrão de movimento

Um exercício por padrão em cada linha (motor.md, peça 5). A ordem da tabela é a ordem na sessão.

| Sessão | Padrões, nesta ordem |
| --- | --- |
| Corpo inteiro A | agachamento · empurrar horizontal · puxar vertical · dobradiça de quadril (leve) · core |
| Corpo inteiro B | dobradiça de quadril · empurrar vertical · puxar horizontal · unilateral de pernas · carregar ou core |
| Corpo inteiro C | unilateral de pernas · empurrar horizontal (outra variação) · puxar horizontal (outra) · panturrilha · isolador de braço ou de ombro |
| Superior A | empurrar horizontal · puxar horizontal · empurrar vertical · puxar vertical · isolador de braço (bíceps e tríceps) |
| Superior B | empurrar vertical · puxar vertical · empurrar horizontal (outra) · puxar horizontal (outra) · isolador de ombro |
| Inferior A | agachamento · dobradiça de quadril · unilateral de pernas · panturrilha · core |
| Inferior B | dobradiça de quadril · agachamento (outra variação) · unilateral de pernas · panturrilha · carregar ou core |
| Empurrar | empurrar horizontal · empurrar vertical · empurrar horizontal (outra) · isolador de ombro (lateral) · tríceps |
| Puxar | puxar vertical · puxar horizontal · puxar vertical ou horizontal (outra) · isolador de ombro (posterior) · bíceps · carregar |
| Pernas | agachamento · dobradiça de quadril · unilateral de pernas · panturrilha · core |

Com pouco tempo, saem primeiro os isoladores, depois carregar e panturrilha. Os básicos (agachamento, dobradiça,
empurrar, puxar) nunca saem.

### 4. Que exercício entra em cada padrão, por `local_treino`

O motor escolhe, para cada padrão, o primeiro exercício da lista que: existe nos `equipamentos` da pessoa; tem
`nivel` igual ou abaixo do nível dela; não tem `regiao_carga` numa dor ou lesão registrada (`treino.contraindicacoes`).
A IA pode trocar por outro da mesma linha para variar ou pelo gosto. Se nenhum serve, vale a lista de `substitutos`
do catálogo.

**Academia completa**

| Padrão | Ordem de escolha |
| --- | --- |
| Agachamento | `ex:leg-press` · `ex:agachamento-goblet` · `ex:agachamento-smith` · `ex:agachamento-hack` · `ex:agachamento-livre` · `ex:agachamento-frontal` |
| Dobradiça de quadril | `ex:terra-romeno-halteres` · `ex:mesa-flexora` · `ex:hiperextensao-lombar` · `ex:terra-romeno-barra` · `ex:elevacao-quadril-barra` · `ex:levantamento-terra` |
| Empurrar horizontal | `ex:supino-maquina` · `ex:supino-halteres` · `ex:supino-inclinado-halteres` · `ex:supino-reto-barra` · `ex:crucifixo-polia` |
| Empurrar vertical | `ex:desenvolvimento-maquina` · `ex:desenvolvimento-halteres` · `ex:desenvolvimento-landmine` · `ex:desenvolvimento-barra` |
| Puxar horizontal | `ex:remada-baixa-polia` · `ex:remada-maquina` · `ex:remada-unilateral-halter` · `ex:remada-curvada-barra` |
| Puxar vertical | `ex:puxada-frente` · `ex:barra-fixa-assistida` · `ex:barra-fixa` |
| Unilateral de pernas | `ex:afundo-reverso` · `ex:subida-banco` · `ex:agachamento-bulgaro` · `ex:passada-andando` |
| Core | `ex:prancha` · `ex:pallof-elastico` · `ex:dead-bug` · `ex:prancha-lateral` · `ex:elevacao-pernas-suspenso` |
| Panturrilha | `ex:panturrilha-em-pe` · `ex:panturrilha-sentado` |
| Isolador de braço | `ex:rosca-direta-halteres` · `ex:rosca-barra` · `ex:triceps-polia` · `ex:triceps-frances-halter` |
| Isolador de ombro | `ex:elevacao-lateral-halteres` · `ex:face-pull` · `ex:crucifixo-inverso-halteres` |
| Carregar | `ex:caminhada-fazendeiro` · `ex:carregar-mala` |

O quadríceps isolado (`ex:cadeira-extensora`) entra só como acessório no Inferior, depois do agachamento.

**Academia pequena** (proposta: halteres, banco, barra com anilhas, uma polia, barra fixa; sem máquinas de perna)

| Padrão | Ordem de escolha |
| --- | --- |
| Agachamento | `ex:agachamento-goblet` · `ex:sentar-levantar-banco` · `ex:agachamento-livre` |
| Dobradiça de quadril | `ex:terra-romeno-halteres` · `ex:ponte-gluteo` · `ex:elevacao-quadril-barra` · `ex:terra-romeno-barra` |
| Empurrar horizontal | `ex:supino-halteres` · `ex:supino-inclinado-halteres` · `ex:flexao-inclinada` · `ex:supino-reto-barra` |
| Empurrar vertical | `ex:desenvolvimento-halteres` · `ex:desenvolvimento-landmine` |
| Puxar horizontal | `ex:remada-unilateral-halter` · `ex:remada-baixa-polia` · `ex:remada-invertida` |
| Puxar vertical | `ex:puxada-frente` · `ex:barra-fixa-negativa` · `ex:barra-fixa` |
| Unilateral de pernas | `ex:subida-banco` · `ex:afundo-reverso` · `ex:agachamento-bulgaro` |
| Core | `ex:dead-bug` · `ex:prancha` · `ex:prancha-lateral` |
| Panturrilha | `ex:panturrilha-em-pe` · `ex:panturrilha-unilateral-degrau` |
| Isolador de braço | `ex:rosca-martelo` · `ex:triceps-polia` |
| Isolador de ombro | `ex:elevacao-lateral-halteres` · `ex:face-pull` |
| Carregar | `ex:carregar-mala` · `ex:caminhada-fazendeiro` |

**Em casa, com halteres** (e banco ou cadeira firme)

| Padrão | Ordem de escolha |
| --- | --- |
| Agachamento | `ex:agachamento-goblet` · `ex:sentar-levantar-banco` |
| Dobradiça de quadril | `ex:terra-romeno-halteres` · `ex:ponte-gluteo-unilateral` · `ex:terra-kettlebell` · `ex:swing-kettlebell` |
| Empurrar horizontal | `ex:supino-chao-halteres` · `ex:supino-halteres` · `ex:flexao-inclinada` · `ex:flexao` |
| Empurrar vertical | `ex:desenvolvimento-halteres` · `ex:flexao-pike` |
| Puxar horizontal | `ex:remada-unilateral-halter` |
| Puxar vertical | sem barra nem elástico, **não há**: vira uma segunda remada (`ex:remada-unilateral-halter`) e a Dani sugere um elástico |
| Unilateral de pernas | `ex:afundo-reverso` · `ex:subida-banco` · `ex:agachamento-bulgaro` |
| Core | `ex:dead-bug` · `ex:prancha` · `ex:bird-dog` |
| Panturrilha | `ex:panturrilha-unilateral-degrau` · `ex:panturrilha-em-pe` |
| Isolador de braço | `ex:rosca-direta-halteres` · `ex:rosca-martelo` · `ex:triceps-frances-halter` |
| Isolador de ombro | `ex:elevacao-lateral-halteres` · `ex:crucifixo-inverso-halteres` |
| Carregar | `ex:caminhada-fazendeiro` · `ex:carregar-mala` |

**Em casa, com elástico**

| Padrão | Ordem de escolha |
| --- | --- |
| Agachamento | `ex:agachamento-elastico` · `ex:agachamento-peso-corpo` |
| Dobradiça de quadril | `ex:good-morning-elastico` · `ex:ponte-gluteo` |
| Empurrar horizontal | `ex:supino-elastico` · `ex:flexao-inclinada` |
| Empurrar vertical | `ex:desenvolvimento-elastico` · `ex:flexao-pike` |
| Puxar horizontal | `ex:remada-elastico` |
| Puxar vertical | `ex:puxada-elastico` |
| Unilateral de pernas | `ex:afundo-reverso` · `ex:subida-banco` |
| Core | `ex:pallof-elastico` · `ex:dead-bug` · `ex:prancha` |
| Panturrilha | `ex:panturrilha-em-pe` |
| Isolador de braço | `ex:rosca-elastico` · `ex:triceps-elastico` |
| Isolador de ombro | `ex:elevacao-lateral-elastico` |

**Em casa, só com o peso do corpo**

| Padrão | Ordem de escolha |
| --- | --- |
| Agachamento | `ex:sentar-levantar-banco` · `ex:agachamento-peso-corpo` |
| Dobradiça de quadril | `ex:ponte-gluteo` · `ex:ponte-gluteo-unilateral` |
| Empurrar horizontal | `ex:flexao-inclinada` · `ex:flexao` · `ex:flexao-pes-elevados` |
| Empurrar vertical | `ex:flexao-pike` |
| Puxar (horizontal e vertical) | sem barra nem elástico, **não há** puxar seguro em casa (remada em mesa ou porta tem risco de queda e fica fora). A Dani sugere um elástico ou a barra da praça |
| Unilateral de pernas | `ex:afundo-reverso` · `ex:subida-banco` · `ex:agachamento-bulgaro` |
| Core | `ex:dead-bug` · `ex:bird-dog` · `ex:prancha` · `ex:prancha-lateral` · `ex:abdominal-curto` |
| Panturrilha | `ex:panturrilha-em-pe` · `ex:panturrilha-unilateral-degrau` |

**Ao ar livre** (praça com barras, bancos e degraus; com elástico se a pessoa tiver)

| Padrão | Ordem de escolha |
| --- | --- |
| Agachamento | `ex:agachamento-peso-corpo` · `ex:sentar-levantar-banco` · `ex:agachamento-elastico` |
| Dobradiça de quadril | `ex:ponte-gluteo` · `ex:ponte-gluteo-unilateral` · `ex:good-morning-elastico` |
| Empurrar horizontal | `ex:flexao-inclinada` · `ex:flexao` · `ex:flexao-pes-elevados` · `ex:supino-elastico` |
| Empurrar vertical | `ex:flexao-pike` · `ex:desenvolvimento-elastico` |
| Puxar horizontal | `ex:remada-invertida` · `ex:remada-elastico` |
| Puxar vertical | `ex:barra-fixa-negativa` · `ex:barra-fixa` · `ex:puxada-elastico` |
| Unilateral de pernas | `ex:subida-banco` · `ex:afundo-reverso` · `ex:agachamento-bulgaro` · `ex:passada-andando` · `ex:afundo` |
| Core | `ex:prancha` · `ex:dead-bug` · `ex:elevacao-pernas-suspenso` |
| Panturrilha | `ex:panturrilha-unilateral-degrau` |
| Carregar | não há sem pesos; vira `ex:prancha-lateral` |

### 5. Três semanas de exemplo (as dos cenários)

**3 dias (2 de musculação e 1 de caminhada), iniciante, academia pequena** (Roberto, 45 min, saúde): segunda, corpo inteiro A: `ex:agachamento-goblet`
2×10–12 · `ex:supino-halteres` 2×10–12 · `ex:puxada-frente` 2×10–12 · `ex:ponte-gluteo` 2×12 · `ex:dead-bug`
2×8 por lado. Quarta: caminhada de 30 min. Sexta, corpo inteiro B:
`ex:terra-romeno-halteres` 2×10–12 · `ex:desenvolvimento-halteres` 2×10–12 · `ex:remada-unilateral-halter` 2×10–12 ·
`ex:subida-banco` 2×10 por perna · `ex:carregar-mala` 2×30 s por lado. Fica em 4 a 8 séries por músculo na semana
(saúde), quanto ainda dava 3–4.

**3 dias com corrida, academia completa** (Ana): segunda A, quarta B, sexta A **com perna leve** (agachamento com 2
séries, sem dobradiça pesada), porque sábado tem corrida (`treino.concorrente`).

**4 dias, intermediário, academia completa** (Helena): segunda Superior A, terça Inferior A, quinta Superior B, sexta
Inferior B; 3 séries por exercício; 10 a 15 séries por músculo na semana; 6–12 repetições; quanto ainda dava 1–3.

## Os limites fixos por cima

- **Limite 10:** nenhuma divisão passa de ~20 séries por músculo por semana; a carga sobe um degrau por vez.
- Exercício com `regiao_carga` numa dor ou lesão registrada não entra, em nenhuma divisão (`treino.contraindicacoes`).
- Modo cuidado (triagem sem liberação) ou `alerta_seguranca`: o plano não é montado; a pessoa só registra.

## De 14 a 17 anos

Não usa este protocolo: `treino.adolescentes` (2 a 3 dias não seguidos, corpo inteiro, só exercícios com
`adolescentes: true`).

## Quando indica um profissional

- Pessoa que quer uma divisão fora desta tabela (ex.: um músculo por dia) ou preparação para competição de força ou
  físico: a Dani explica a tabela e sugere um profissional de educação física.
- Dor durante um exercício: `treino.contraindicacoes`.

## O que muda no Modo profissional

Nada. A divisão é a mesma com a chave ligada (DEC-052).

## Fontes

- ACSM 2026: https://pmc.ncbi.nlm.nih.gov/articles/PMC12965823
- ACSM 2009: https://pubmed.ncbi.nlm.nih.gov/19204579/
- Ramos-Campo DJ e col. 2024: https://pubmed.ncbi.nlm.nih.gov/38595233/
- Lopes JSS e col. 2019: https://pmc.ncbi.nlm.nih.gov/articles/PMC6383082
- `docs/pesquisa/treino-profissional.md`, seções 5 e 6; `docs/fluxo/motor.md`, peça 5; `docs/fluxo/cenarios.md`.

## Para o revisor

1. A tabela por dias é **proposta** (opinião montada com as fontes). Confirmar, sobretudo 5 e 6 dias.
2. O limite de 3 dias de musculação para o iniciante nas primeiras 8 semanas, e de 5 para o intermediário, é
   **proposta**.
3. A definição de "academia pequena" (sem máquinas de perna) é **proposta**; o motor confere os `equipamentos` que a
   pessoa diz ter de qualquer jeito.
4. A ordem de escolha dentro de cada padrão começa pelo mais simples e estável (máquina ou halter) para o iniciante.
   Revisar a ordem e os exercícios de barra livre (`adolescentes: false`).
5. Remada em mesa ou em porta ficou **fora** do catálogo por risco de queda (`treino-profissional.md`, seção 6).
   Decidir se entra alguma versão.
6. Em casa sem elástico nem barra não há puxar: confirmar que o Boora só sugere comprar um elástico, sem trocar por
   outro padrão.
