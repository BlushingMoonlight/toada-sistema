---
id: treino.contraindicacoes
versao: 0.1.0
titulo: Dor e lesão comum - o que sai do plano, quando parar e quando encaminhar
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
decisoes: DEC-011, DEC-012, DEC-022, DEC-051, DEC-059, DEC-061
fontes:
  - docs/pesquisa/treino-profissional.md (seção 9)
  - docs/pesquisa/regulacao.md (seção 6.4)
  - docs/fluxo/ia.md (seção 7) e docs/fluxo/motor.md (peças 4 e 5)
  - NICE NG59, dor lombar e ciática (https://www.nice.org.uk/guidance/ng59/chapter/Recommendations)
  - Consensos de dor patelofemoral 2016 (https://bjsm.bmj.com/content/50/14/844.long) e 2018 (https://www.pubmed.gov/29925502/)
  - Naunton J e col. 2020, dor no manguito rotador (https://e-space.mmu.ac.uk/625819/1/Naunton%20et%20al%202020.PDF)
  - ACOG Committee Opinion 804, 2020 (https://pubmed.ncbi.nlm.nih.gov/33481513/)
parametros:
  dor_sem_melhora_dias_encaminhar: 14       # dor que não melhora em ~2 semanas: profissional [proposta; treino-profissional.md]
  regiao_volta_sem_dor_dias: 7              # a região volta depois de 7 dias sem dor, como proposta [proposta]
  regiao_volta_rir_min: 3                   # na volta, quanto ainda dava 3 ou mais por 1 semana [proposta]
  regiao_volta_degraus_abaixo: 1            # na volta, a carga começa 1 degrau abaixo da última [proposta]
  carga_sugerida_regiao_com_dor: nao        # nunca sugere carga para a região com dor
exercicios:
  - leg-press
  - agachamento-goblet
  - supino-maquina
  - puxada-frente
  - dead-bug
  - bird-dog
  - ponte-gluteo
  - terra-romeno-halteres
  - hiperextensao-lombar
  - pallof-elastico
  - abdominal-curto
---

# Dor e lesão comum

**Rascunho para revisão do CREF.** Não vale para o motor até `estado: aprovado` (DEC-051).

## Para quem vale

Todas as idades do Boora (14 ou mais), em musculação, corrida, caminhada e bike. Vale sempre que há `lesoes_dores`
registrada, quando a pessoa diz "doeu" num exercício, ou quando a triagem marcou o item 6 (ossos ou articulações).

**O Boora não trata lesão.** A Dani nunca monta "exercício para tratar" dor nem lesão; isso é fisioterapia ou
medicina. Este protocolo só diz o que **sai** do plano, o que **fica**, e **quando encaminhar**.

## As regras

### 1. A ligação com o catálogo: `regiao_carga`

Cada exercício do catálogo diz as regiões que carrega: joelho, quadril, lombar, ombro, cotovelo, punho, tornozelo.

1. Com dor ou lesão registrada numa região, **todo exercício com essa região em `regiao_carga` sai do plano** (motor.md,
   peça 5). A conferência de segurança bloqueia um plano que ainda tenha algum (peça 4).
2. O motor procura, na lista de `substitutos`, o primeiro que **não** carrega a região. Se não há, o padrão fica sem
   exercício naquela semana e a sessão segue com os outros.
3. **Nenhuma sugestão de carga** para a região com dor.
4. A corrida pausa com dor em joelho, quadril, tornozelo ou canela; a bike pausa com dor em joelho, quadril ou lombar
   que piora pedalando.
5. "Canela" e "pé" são tratados como `tornozelo` no catálogo [proposta].

### 2. Região a região

O que as fontes dizem e o que o Boora faz:

| Região | O que as fontes dizem | O que sai (pelo catálogo) | O que fica (exemplos) | Do profissional |
| --- | --- | --- | --- | --- |
| Lombar (dor comum, sem sinal de alerta) | Manter-se ativo; programa de exercício ajuda num episódio de dor lombar (NICE NG59) [confirmado no resumo] | Os que carregam a coluna: agachamento com barra, terras, remada curvada, carregar, e outros com `lombar` | Caminhada; `ex:leg-press`; `ex:agachamento-goblet`; `ex:supino-maquina`; `ex:puxada-frente`; `ex:dead-bug`; `ex:bird-dog` | Adaptar e reintroduzir os exercícios; avaliar |
| Joelho (dor na frente) | Exercício reduz a dor e melhora a função; quadril e joelho juntos é melhor que só joelho (consensos 2016 e 2018) [confirmado no resumo] | Agachamentos, afundos, subida no banco, leg press, cadeira extensora, mesa flexora | `ex:ponte-gluteo`; `ex:terra-romeno-halteres`; `ex:hiperextensao-lombar`; todo o tronco e os braços; bike se não dói | Programa de quadril e joelho; volta da amplitude e da corrida |
| Ombro (dor ligada ao manguito) | Exercício com alguma resistência ajuda; a carga ideal não é clara [secundário] | Empurrar e puxar, isoladores de ombro, prancha (apoio no ombro) | Pernas; `ex:dead-bug`; `ex:pallof-elastico`; `ex:abdominal-curto`; caminhada, corrida, bike | Exercícios para o manguito; volta do empurrar acima da cabeça |
| Tornozelo, canela, pé | Canela (estresse tibial): ajustar a carga; nenhum tratamento superou o repouso [secundário]. Entorse e tendão de Aquiles **não pesquisados** | Corrida (pausa); afundos, búlgaro, subida no banco, panturrilha | Bike ou caminhada, se não dói; `ex:leg-press`; `ex:agachamento-goblet`; o tronco e os braços | Decidir a volta à corrida |
| Quadril, cotovelo, punho | Não pesquisados nesta base | Os exercícios com a região | O resto do plano | Avaliar |

A pesquisa sugere manter "remadas leves" com dor no ombro e "leg press curto" com dor no joelho. O catálogo não
distingue carga leve de pesada na região; por isso, até o CREF decidir, **sai tudo o que carrega a região** (o mais
protetor). Ver "Para o revisor".

### 3. Quando parar na hora

A Dani para o exercício e não sugere carga para a região quando a pessoa conta, durante ou depois do treino:

- dor na articulação, dor aguda, dor que piora com o movimento;
- inchaço;
- formigamento ou fraqueza;
- dor depois de queda ou batida.

Mensagem: parar aquele exercício; o resto do treino segue sem a região, se não doer (`ia.md`, seção 7).

### 4. Quando encaminhar sempre (sem número e sem treino na região)

Indica médico ou fisioterapeuta, e a região fica fora do plano até a pessoa dizer que foi avaliada:

- dor que piora, dor articular aguda, inchaço;
- dor à noite ou em repouso, ou dor num ponto exato do osso (pode ser fratura por estresse) [secundário];
- formigamento ou fraqueza;
- dor depois de queda ou batida;
- dor que **não melhora em ~2 semanas** [proposta].

### 5. Urgência (mensagem fixa, DEC-011)

- **Dor no peito, desmaio, falta de ar desproporcional, palpitação:** parar agora e, se não passar, SAMU 192
  (`regulacao.md`, seção 6.4). `alerta_seguranca`: treino bloqueado até a pessoa confirmar avaliação médica.
- **Dor lombar com dormência na região da sela, perda de controle da urina ou das fezes, ou fraqueza nas pernas:**
  procurar atendimento de urgência (sinais de síndrome da cauda equina) **[não confirmado nesta sessão; conhecimento
  clínico geral]**. Precisa de mensagem fixa nova (ver "Para o revisor").

### 6. A volta da região [proposta]

- A pessoa marca que a dor passou. Se houve encaminhamento, confirma que foi avaliada e liberada.
- Depois de **7 dias sem dor**, a Dani propõe a volta dos exercícios da região, como `proposta`.
- Na volta: a carga começa **1 degrau abaixo** da última, com quanto ainda dava **3 ou mais**, por 1 semana; depois
  segue a dupla progressão. A corrida volta pela regra dos 30 dias, que já reduz o longão depois da pausa.
- Se doer de novo, a região sai outra vez e o encaminhamento vira obrigatório.

### 7. Triagem, gestação e condições de saúde

- **Triagem com situação marcada e sem liberação:** modo cuidado (`treino.avaliacao-inicial`): sem cargas, sem
  intensidade, sem distância sugerida.
- **Gestação:** treino só com liberação de quem acompanha a gestação. Sem complicação, exercício é seguro e desejável
  (ACOG 2020) [confirmado no resumo]; meta de 150 min por semana de moderado [secundário]. Sinais para parar e procurar
  o médico: sangramento vaginal, perda de líquido, contrações dolorosas, tontura, dor no peito, falta de ar forte, dor de
  cabeça, dor na barriga ou na pelve [secundário]. Sem teste de campo. As adaptações por trimestre são do profissional.
- **Diabetes com insulina:** a Dani alerta sobre hipoglicemia no exercício e indica o médico (DEC-022).
- **Pressão alta, doença cardíaca ou renal:** a Dani lembra do médico antes de aumentar a intensidade (DEC-022). As
  adaptações de treino para essas condições **não foram pesquisadas**.

## Os limites fixos por cima

- As mensagens fixas de segurança (DEC-011) e o `alerta_seguranca`.
- Limite 9 (corrida) e limite 10 (um degrau de carga), também na volta.
- Nenhum protocolo aprovado põe de volta um exercício com a região registrada; só a pessoa (com a liberação, quando
  houve encaminhamento).

## De 14 a 17 anos

As mesmas regras, com duas diferenças:

- qualquer dor que leve a encaminhamento avisa também o responsável, dentro do vínculo (DEC-035), e indica o pediatra
  ou o médico do esporte;
- a volta da região exige a confirmação do responsável de que houve avaliação, quando houve encaminhamento [proposta].

## Quando indica um profissional

Ver as seções 4 e 5. A Dani sempre diz **quem** procurar: médico, fisioterapeuta, profissional de educação física,
obstetra, pediatra, conforme o caso.

## O que muda no Modo profissional

Nada (DEC-052). O Modo profissional não libera "exercício para tratar".

## Fontes

- NICE NG59: https://www.nice.org.uk/guidance/ng59/chapter/Recommendations
- Dor patelofemoral, consensos 2016 e 2018: https://bjsm.bmj.com/content/50/14/844.long ; https://www.pubmed.gov/29925502/
- Manguito rotador (Naunton 2020): https://e-space.mmu.ac.uk/625819/1/Naunton%20et%20al%202020.PDF
- Estresse tibial medial: https://pubmed.ncbi.nlm.nih.gov/22341017/ ; https://pubmed.ncbi.nlm.nih.gov/19809896/
- ACOG 804, 2020: https://pubmed.ncbi.nlm.nih.gov/33481513/
- `docs/pesquisa/treino-profissional.md`, seção 9; `docs/pesquisa/regulacao.md`, seção 6.4; `docs/fluxo/ia.md`, seção 7.

## Para o revisor

1. **Sair tudo o que carrega a região** é mais estrito que a pesquisa (que mantém remadas leves e leg press curto).
   Decidir se o catálogo ganha um nível de carga por região (ex.: `regiao_carga_alta`) para manter os exercícios leves.
2. Entorse de tornozelo, tendão de Aquiles, quadril, cotovelo e punho **não foram pesquisados**.
3. Os sinais de cauda equina estão **[não confirmado]** e pedem uma mensagem fixa nova (rascunho para o Jean, DEC-011).
4. A volta da região (7 dias sem dor, 1 degrau abaixo, quanto ainda dava 3 ou mais) é **proposta**.
5. Os "~2 semanas" para encaminhar dor que não melhora são opinião da pesquisa (**proposta**).
6. A "regra da dor até 3 de 10 que passa em 24 h" **não** entrou: não foi conferida e é decisão clínica.
7. Treino com pressão alta, doença cardíaca e renal não foi pesquisado; hoje só a indicação ao médico.
