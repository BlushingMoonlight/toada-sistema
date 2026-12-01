---
id: treino.avaliacao-inicial
versao: 0.1.0
titulo: Avaliação inicial para o treino (triagem, primeiras sessões e teste de campo)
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
decisoes: DEC-011, DEC-012, DEC-051, DEC-060, DEC-061, DEC-062, DEC-063
fontes:
  - docs/pesquisa/treino-profissional.md (seção 1 e a conferência de 19/11/2026)
  - docs/pesquisa/ciencia.md (seção 8)
  - docs/fluxo/entrada.md (passos 7, 8, 12 e o teste de campo)
  - docs/pesquisa/regulacao.md (seção 6.4)
  - ACSM 2009, Progression models in resistance training (https://pubmed.ncbi.nlm.nih.gov/19204579/)
  - Zourdos MC e col., JSCR 2016;30(1):267-75 (escala de RPE por repetições na reserva)
  - PAR-Q+ 2025 e termos de uso (https://eparmedx.com/about/terms-and-conditions/), citados só para explicar por que não é usada
parametros:
  teste_carga_maxima: nao                   # nunca, em nenhuma idade, nas primeiras semanas; de 14 a 17, nunca (DEC-012)
  primeira_carga_repeticoes: 12             # "uma carga que você faria 12 vezes, parando com folga" [proposta]
  primeira_carga_rir_min: 3                 # [proposta; treino-profissional.md, seção 1]
  semanas_observacao: 2                     # as primeiras sessões que servem de avaliação (DEC-060)
  carga_maxima_estimada_repeticoes_max: 10  # 1RM estimada só de séries de até 10 repetições [secundário]
  teste_campo_semana_min: 2                 # oferta única depois de 2 semanas (DEC-060)
  teste_campo_idade_min_anos: 18            # (DEC-060)
  teste_campo_distancia_km: 1               # caminhar ou correr 1 km em ritmo confortável (entrada.md)
exercicios:
---

# Avaliação inicial para o treino

**Rascunho para revisão do CREF.** Não vale para o motor até `estado: aprovado` (DEC-051).

## Para quem vale

Todas as pessoas que marcam musculação, corrida, caminhada ou bike, de 14 anos ou mais. A triagem e a leitura das
primeiras sessões valem para todas as idades. O teste de campo vale **só para 18 ou mais** (DEC-060). As regras
próprias de 14 a 17 estão em `treino.adolescentes`.

Este protocolo **não** é uma avaliação física presencial. O Toada não vê o movimento, não mede e não diagnostica
(DEC-011). Ele pergunta pouco, observa os registros e só então propõe.

## As regras

### 1. A triagem (passo 12 do começo)

A triagem é a **lista própria do Toada** (DEC-061). Ela **não se chama PAR-Q+** e não copia o texto nem a ordem da
PAR-Q+: os termos da PAR-Q+ Collaboration pedem autorização prévia por escrito para uso em aplicativo ou em triagem
automática, e pode haver taxa [confirmado, conferência de 19/11/2026]. Pedir a licença é tarefa do Jean (Q-152); com
ela, a triagem passa para a PAR-Q+ brasileira completa e este protocolo muda.

As situações, nesta ordem (`entrada.md`, passo 12):

1. Dor no peito.
2. Tontura ou desmaio.
3. Problema no coração.
4. Pressão alta sem controle.
5. Médico já disse para evitar exercício.
6. Problema nos ossos ou nas articulações que piora com exercício.
7. Outra doença crônica diagnosticada (DEC-061).
8. Remédio para doença crônica (DEC-061).
9. Só se `sexo_calculo` for feminino ou "prefiro não dizer": grávida, amamentando ou no pós-parto (`gestacao`).

O que acontece:

| Resposta | O que o motor faz com o treino | Indica |
| --- | --- | --- |
| "Nenhuma destas" | Segue para o modelo pronto da primeira semana (`treino.divisoes-por-dias`, `treino.corrida`, `treino.bike`) | — |
| Alguma de 1 a 8, com "Já tenho liberação" | Segue normal, com a resposta registrada | — |
| Alguma de 1 a 8, com "Ainda não" | **Modo cuidado**: a pessoa registra o que faz, mas a Dani não sugere cargas, intensidade nem distância. Sem teste de campo | Médico |
| Item 6 (ossos ou articulações) | Além do acima, a região entra em `lesoes_dores` e vale `treino.contraindicacoes` | Médico ou fisioterapeuta |
| Item 9 (gestação) | Treino só com liberação de quem acompanha a gestação; sem teste de campo; os sinais de parada aparecem | Obstetra |
| Dor no peito ou desmaio **agora** | Mensagem fixa: parar e procurar atendimento (SAMU 192); `alerta_seguranca` | SAMU 192; médico |

A triagem vale até a pessoa mudar uma resposta (Você › Saúde e segurança, V6). **Proposta:** perguntar de novo uma vez
por ano, como a PAR-Q+ faz com a liberação de 12 meses [confirmado na PAR-Q+ 2025; a aplicação ao Toada é proposta].

### 2. O histórico que já vem do começo

O Toada não repete o que já perguntou. Para o treino, usa:

- `modalidades` e `experiencia` por modalidade (começando, voltando depois de um tempo, já treino; DEC-061);
- `maior_treino_recente` para corrida e bike, por faixa (DEC-061);
- `local_treino` (academia completa, academia pequena, em casa, ao ar livre; DEC-061) e `dias_treino`;
- antes do primeiro treino: `equipamentos` (fora da academia completa), `tempo_por_treino` e `lesoes_dores`.

**O nível de partida** (o protocolo de volume usa) sai da `experiencia` [proposta, com as definições do ACSM 2009,
confirmado no resumo]:

| `experiencia` | Nível de partida | Por quê |
| --- | --- | --- |
| começando | iniciante | Sem experiência (ACSM 2009) |
| voltando depois de um tempo | iniciante | Parado há tempo volta como iniciante (ACSM 2009); sobe mais rápido se progredir (seção 3) |
| já treino | intermediário | ~6 meses ou mais de treino regular (ACSM 2009) |

O nível **avançado** nunca sai do começo. Proposta: só depois de 12 semanas no Toada, com registros que mostrem
progresso lento (a carga sobe menos de uma vez por mês nos básicos), ou quando a pessoa disser em V5 que treina há
mais de 2 anos sem parar. O corte de ~2 anos é opinião (`treino-profissional.md`, seção 3).

### 3. O que se infere das primeiras sessões (as 2 primeiras semanas)

Nada de teste máximo no começo. As primeiras sessões **são** a avaliação. A Dani deduz e confirma com a pessoa
(DEC-062); nada inferido é usado sem a pessoa confirmar ou corrigir.

| O que observa | Como | O que muda |
| --- | --- | --- |
| A carga de trabalho de cada exercício | A primeira série de cada exercício é com "uma carga que você faria 12 vezes, parando com folga" (quanto ainda dava 3 ou mais) | Vira a carga inicial da dupla progressão (`treino.progressao-deload`) |
| Quanto ainda dava (RIR) | A pessoa diz, de 0 a 4, depois de cada série (escala de Zourdos 2016, confirmada) | Serve de **freio**: um leigo erra ~2 repetições perto da falha e mais longe dela [secundário]. Não é medida exata |
| A técnica percebida | A pessoa diz se o movimento foi "tranquilo", "estranho" ou "doeu" | "Estranho" duas vezes: a Dani oferece o substituto mais simples do catálogo. "Doeu": `treino.contraindicacoes` |
| O tempo real de cada treino | Início e fim do registro | Ajusta o número de exercícios ao `tempo_por_treino` |
| Os dias e horários reais | As sessões registradas | Confirmados no resumo da semana (DEC-062) |
| O esforço da sessão | Nota de 1 a 10 no fim × minutos (carga da sessão, DEC-063) | É o ponto de partida da carga da semana e dos sinais de deload |
| Corrida e bike | Distância e tempo de cada sessão, e a fala ("dava para conversar?") | O maior treino dos últimos 30 dias passa a vir dos registros; confirma a zona leve |

**A carga máxima estimada** (1RM, Epley ou Brzycki) só sai de séries de **até 10 repetições**, sempre marcada como
"Estimativa" (`ciencia.md`, seção 8, [secundário]). Ela é um número de apoio para quem já treina; o plano não depende
dela. De 14 a 17, não é calculada nem mostrada [proposta mais protetora que a AAP 2020].

**Subir de nível depois das 2 semanas** [proposta]: quem marcou "voltando" e fez a dupla progressão subir em todos os
básicos nas 2 semanas, com quanto ainda dava 2 ou mais, pode passar a intermediário. Chega como `proposta`, nunca
sozinho.

### 4. O teste de campo opcional (DEC-060)

- **Quando:** uma oferta única, no dia 15 (depois de 2 semanas de treino), só para **18 ou mais**.
- **Qual:** caminhar ou correr **1 km em ritmo confortável**, nunca no máximo, e anotar o tempo (`entrada.md`). É
  submáximo de propósito: testes máximos (Cooper, repetições até a falha) não servem para o primeiro contato
  (`treino-profissional.md`, seção 1).
- **Não é oferecido:** a quem marcou alguma situação na triagem sem liberação; com `alerta_seguranca` ativo; na
  gestação; com dor registrada em joelho, quadril ou tornozelo; de 14 a 17.
- **O que faz com o resultado:** grava em `teste_fisico` e vira o primeiro ponto dos testes repetidos (Evolução ›
  Testes, E9, a cada 4 semanas: flexões, prancha, caminhada de 1 km e cintura; DEC-063). **Proposta:** o resultado
  só confirma ou segura o nível; nunca sobe o volume sozinho. Se a pessoa não conseguiu terminar 1 km sem parar
  correndo, a corrida começa (ou continua) no plano do zero (`treino.corrida`).
- "Agora não" e "Prefiro não dizer" valem como em qualquer pergunta; o teste continua em E9.

A validade dos testes de campo é limitada: uma revisão de 2021 achou evidência moderada só para o vaivém de 20 m
[secundário]. Por isso o teste **compara a pessoa com ela mesma**, nunca com tabelas de população.

## Os limites fixos por cima

- **Limite 9** (corrida até 10% acima do maior treino dos últimos 30 dias) e **limite 10** (um degrau de carga por vez;
  até ~20 séries por músculo por semana): a avaliação não autoriza nada acima deles.
- **Limite 14** e as regras de 14 a 17 (DEC-012): sem teste de carga máxima, sem teste de campo, sem 1RM mostrada.
- A triagem com situação marcada e sem liberação bloqueia os números de treino (modo cuidado), em qualquer idade.
- As mensagens fixas de segurança (DEC-011) são usadas como estão; a Dani não as reescreve.

## De 14 a 17 anos

- A triagem é a mesma, com a pergunta de gestação (feminino ou "prefiro não dizer").
- As primeiras sessões são lidas do mesmo jeito, mas a carga de partida segue `treino.adolescentes` (técnica antes de
  carga, quanto ainda dava 3 ou mais).
- Sem teste de campo, sem 1RM estimada, sem testes de Evolução (DEC-060, DEC-063).
- Com situação marcada na triagem, o aviso vai também ao responsável, dentro do vínculo (DEC-035).

## Quando indica um profissional

- Triagem com situação marcada: médico (liberação).
- Dor na articulação, inchaço, formigamento, dor que piora: médico ou fisioterapeuta (`treino.contraindicacoes`).
- Dor no peito, desmaio, falta de ar fora do normal: parar e SAMU 192 (mensagem fixa).
- Sempre que a pessoa quiser avaliação de técnica: um profissional de educação física presencial. A Dani só descreve
  o movimento em texto (`como_fazer` do catálogo).

## O que muda no Modo profissional

Nada neste protocolo. A triagem e o teste de campo são os mesmos com a chave ligada (DEC-052).

## Fontes

- `docs/pesquisa/treino-profissional.md`, seção 1 e conferência de 19/11/2026 (PAR-Q+ e licença; RIR; testes de campo).
- ACSM 2009 (definições de nível; 8 a 12 RM no iniciante): https://pubmed.ncbi.nlm.nih.gov/19204579/
- Zourdos MC e col. 2016 (RIR): https://openrepository.aut.ac.nz/items/efef3b25-6701-4fb5-bb82-55fcd2a26027
- Validade de testes de campo em adultos (2021): https://pmc.ncbi.nlm.nih.gov/articles/PMC8397016
- PAR-Q+ 2025 e termos: https://eparmedx.com/about/terms-and-conditions/
- `docs/fluxo/entrada.md` (passos 7, 8, 12; teste de campo) e `docs/fluxo/dados.md` (`teste_fisico`).

## Para o revisor

1. A carga de partida "12 repetições com folga, quanto ainda dava 3 ou mais" é **proposta**. Confirmar ou trocar.
2. O mapa `experiencia` → nível (voltando = iniciante) e a regra para chegar a avançado são **proposta**.
3. O teste de 1 km confortável não tem validação como estimativa de aptidão; ele só compara a pessoa com ela mesma.
   Confirmar que basta, e se o resultado deve mexer no nível (hoje: só confirma ou segura).
4. Perguntar a triagem de novo uma vez por ano: **proposta** inspirada na PAR-Q+.
5. "Estranho duas vezes, troca pelo substituto mais simples": **proposta**.
6. O ACSM 2026 não traz faixa de repetições própria; as definições de nível vêm do ACSM 2009 [confirmado no resumo].
