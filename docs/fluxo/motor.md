# Motor: como os dados viram metas, planos e ajustes

Escrito em 19/11/2026. Atualizado em 20/11/2026 (frente profissional). Sem visual. As fórmulas e as faixas estão em
[ciencia.md](../pesquisa/ciencia.md); aqui fica **o caminho dos dados** e **quem faz cada conta**: uma fórmula fixa (o
servidor calcula, sempre igual) ou a IA (a Dani decide dentro de regras).

A regra principal: **número que afeta a saúde sai de fórmula fixa e passa pela conferência de segurança.** A IA
escolhe, explica e propõe, mas não inventa o número nem passa dos limites.

**De onde vem a fórmula (DEC-051, DEC-053):** os números e os planos saem dos **protocolos aprovados** da pasta
`conhecimento/`, por regra fixa. Sem protocolo aprovado para o assunto, valem as fórmulas deste documento, que ficam
guardadas como o protocolo "rascunho" e continuam valendo como hoje. Os limites fixos de
[ciencia.md](../pesquisa/ciencia.md) ("Limites que o app nunca ultrapassa") e as regras de 14 a 17 (DEC-012) ficam
**por cima de tudo**, inclusive dos protocolos aprovados.

## O fluxograma

```mermaid
flowchart TD
    subgraph ENTRADAS["Entradas"]
        P1["Pessoa: perfil, corpo, objetivo,<br/>triagem, restrições, suplementos"]
        P2["Registros do dia: comida, água,<br/>treino, esforço, peso, sono"]
        P3["Foto e código de barras"]
        P4["Integrações: Polar,<br/>clima"]
        P5["Medidas e exames confirmados<br/>pela pessoa"]
    end

    BASE["Protocolos aprovados<br/>(conhecimento/; sem aprovado,<br/>o rascunho)"]

    subgraph CALCULOS["Cálculos (fórmula fixa)"]
        K1["Gasto em repouso<br/>Mifflin-St Jeor ou Katch-McArdle"]
        K2["Gasto da rotina<br/>(fator baixo pela rotina_trabalho)"]
        K3["Gasto dos treinos: o do Toada<br/>(MET e dados reais) e o do relógio,<br/>combinados (peça 16)"]
        K4["Gasto estimado do dia"]
        K5["Peso pela tendência"]
        K6["Gordura estimada<br/>(medidas)"]
        K7["Carga da sessão<br/>(esforço × minutos)"]
        K8["Juntar treinos repetidos<br/>(peça 15)"]
    end

    subgraph SEG["Conferência de segurança (regra fixa, depois do protocolo)"]
        S1{"Passa dos limites fixos?<br/>Alerta de segurança?<br/>Padrão de risco do relógio?"}
    end

    subgraph METAS["Metas (fórmula fixa)"]
        M1["Calorias: gasto ± ritmo<br/>do objetivo, com piso e teto"]
        M2["Proteína, carboidrato, gordura"]
        M3["Água: base + treino + calor"]
        M4["Sal: só se o treino, o calor<br/>e a saúde permitem"]
        M5["Ideias de refeição e<br/>grupos da semana"]
    end

    subgraph PLANOS["Planos (estrutura por regra; IA escolhe dentro)"]
        L1["Musculação: divisão, exercícios,<br/>séries, carga sugerida, deload"]
        L2["Corrida e bike: sessões da semana"]
    end

    PR["Plano aprovado: proposta para<br/>a pessoa aplicar (ou plano inicial)"]

    subgraph DIA["O dia"]
        D1["Foto → IA de visão → itens<br/>→ base de alimentos → números"]
        D2["Consumo do dia"]
        D3["A Dani: mensagem do dia,<br/>avisos, conversa"]
    end

    subgraph SEMANA["Ajuste da semana"]
        A1["Gasto real estimado<br/>(sem os dias incompletos)"]
        A2["Aderência, constância<br/>e carga da semana"]
        A3["Resumo e propostas<br/>(IA)"]
        A4{"A pessoa aplica?"}
    end

    BASE --> CALCULOS & METAS & PLANOS
    P1 --> K1 & K2 & K6
    P1 --> S1
    P5 --> K1 & S1
    P2 --> K3 & K5 & K7 & D2
    P3 --> D1 --> D2
    P4 --> K8 --> K3 & K7
    P4 --> M3 & S1
    K1 & K2 & K3 --> K4
    K4 --> S1
    S1 -- "não" --> M1 & M2 & M3 & M4 & M5
    S1 -- "sim" --> D3
    M1 & M2 & M5 --> D3
    M3 & M4 --> D3
    P1 --> L1 & L2
    K7 --> L1 & L2
    L1 & L2 --> S1
    S1 -- "não (plano)" --> PR --> D3
    D2 --> D3
    K5 & D2 --> A1
    P2 --> A2
    A1 & A2 --> A3 --> A4
    A4 -- "sim" --> M1 & L1 & L2
    A4 -- "não" --> D3
```

## Os protocolos e onde cada um entra (DEC-051, DEC-053, DEC-058)

Cada protocolo de `conhecimento/` tem `id`, versão, para quem vale, as regras com os números, as fontes, `estado`
(rascunho, em revisão, aprovado), `aprovado_por` e `aprovado_em`. O workflow 04 grava os protocolos no banco quando a
pasta muda; **só o `estado: aprovado` passa a valer** para o motor. O CRN assina os de nutrição; o CREF, os de treino e
o catálogo (DEC-058).

```mermaid
flowchart LR
    subgraph NUT["Nutrição (CRN)"]
        N1["Necessidades por<br/>objetivo e idade"]
        N2["Distribuição<br/>por refeição"]
        N3["Equivalentes e<br/>substituições"]
        N4["Dia de treino,<br/>descanso e prova"]
        N5["Hidratação e sódio"]
        N6["Suplementos"]
        N7["Condições especiais"]
        N8["Adolescentes<br/>(nutrição)"]
    end

    subgraph TRE["Treino (CREF)"]
        T1["Avaliação inicial"]
        T2["Divisões por dias"]
        T3["Volume e intensidade<br/>por nível"]
        T4["Progressão e deload"]
        T5["Corrida"]
        T6["Bike"]
        T7["Concorrente"]
        T8["Adolescentes<br/>(treino)"]
        T9["Contraindicações"]
        T10["Catálogo de exercícios"]
    end

    subgraph PECAS["Peças do motor"]
        G["1-2. Gasto"]
        M["3. Metas"]
        I["8. Ideias de refeição<br/>e grupos da semana"]
        E["9. Energia disponível"]
        U["10. Teto de suplemento"]
        P["5. Planos"]
        C["14. Ciclo e deload"]
    end

    SEG{"4. Conferência de segurança<br/>limites fixos 1 a 14<br/>e regras de 14 a 17"}
    SAI["Número ou plano<br/>com protocolo_usado"]
    COR["Corta: traz ao limite,<br/>ou não sai (alerta)"]

    N1 --> G & M
    N2 --> M & I
    N3 --> I
    N4 --> M & I
    N5 --> M
    N6 --> U
    N7 --> M & E
    N8 --> G & M & I
    T1 --> P
    T2 --> P
    T3 --> P & C
    T4 --> P & C
    T5 --> P
    T6 --> P
    T7 --> P
    T8 --> P & C
    T9 --> P
    T10 --> P
    G & M & I & E & U & P & C --> SEG
    SEG -- "dentro" --> SAI
    SEG -- "fora" --> COR
```

| Protocolo | Entra em | O que ele define |
| --- | --- | --- |
| Necessidades por objetivo e idade | Peças 1, 2 e 3 | A fórmula do gasto, o ritmo, a proteína, a gordura mínima, o que conta como gordura "confiável" |
| Distribuição por refeição | Peças 3 e 8 | Como a meta do dia se reparte pelas refeições e em volta do treino; a proteína por refeição (Modo profissional) |
| Equivalentes e substituições | Peça 8 | As famílias de troca das ideias; no Modo profissional, o plano de refeições com substituições |
| Dia de treino, descanso e prova | Peças 3 e 8 | Mais carboidrato no dia de treino longo e na véspera de prova, sempre dentro do piso e do teto |
| Hidratação e sódio | Peça 3 | A base de água, a reposição pelo treino e pelo calor, quando existe sugestão de sal |
| Suplementos | Peça 10 | A evidência de cada um; a dose, só no Modo profissional (DEC-056) |
| Condições especiais | Peças 3 e 9 | Gestação e lactação, doença renal, diabetes com insulina, pressão alta, remédio para emagrecer; a regra de energia disponível |
| Adolescentes (nutrição) | Peças 2, 3 e 8 | As equações do NASEM 2023, o superávit pequeno, o teto de proteína da faixa |
| Avaliação inicial | Peça 5 | O primeiro plano pelo começo e o teste de campo opcional depois de 2 semanas, só 18 ou mais (DEC-060) |
| Divisões por dias | Peça 5 | A divisão pelos `dias_treino` (de corpo inteiro a empurrar, puxar e pernas) |
| Volume e intensidade por nível | Peças 5 e 14 | As séries por músculo por semana pela `experiencia`, a faixa de repetições e de esforço |
| Progressão e deload | Peças 5 e 14 | A dupla progressão, os degraus de carga, a semana leve por calendário e por sinais (DEC-059) |
| Corrida | Peça 5 | As zonas pela fala e pelo esforço, os planos até 21 km, o longão (DEC-059) |
| Bike | Peça 5 | As zonas e as sessões, pelo mesmo jeito da corrida |
| Análise de corrida e bike | Peças 15 a 18 | As sessões parecidas, a menor mudança que importa de cada dado, a regra do gasto com os dois números, os números dos padrões de risco do relógio (DEC-081, DEC-082, DEC-088). Rascunho para o CREF; os padrões de risco também passam pela revisão médica (DEC-058) |
| Concorrente | Peça 5 | Força junto com corrida ou bike: a perna pesada longe do longão e dos tiros |
| Adolescentes (treino) | Peças 5 e 14 | Sem carga máxima nem falha, degraus menores, o longão no máximo +5% (limite 14) |
| Contraindicações | Peça 5 | O que sai do plano por lesão, triagem, gestação ou condição de saúde |
| Catálogo de exercícios | Peça 5 | Cada exercício com `padrao_movimento`, `regiao_carga`, equipamento e substitutos (DEC-059) |

**As regras de qual protocolo vale:**

1. **Aprovado vale.** Com mais de uma versão aprovada, vale a mais nova. O número guarda o `protocolo_usado` (id e
   versão) em `meta_*`, `plano_*`, `proposta` e `historico_metas`, e é isso que a tela de passo "Por que este número"
   mostra (DEC-063).
2. **Sem aprovado, o rascunho**, que são as fórmulas de hoje (as peças abaixo). "Por que este número" diz "regra fixa".
   O rascunho e o "em revisão" ficam guardados para o administrador ver, sem valer para ninguém.
3. **O que só existe no Modo profissional** (o plano de refeições com substituições, a proteína por refeição, a dose de
   suplemento, os nutrientes em miligramas, maratona e ultra, as dobras uma a uma, a sugestão por exame, o acréscimo da
   gestação) só aparece com a chave ligada **e** o protocolo do item aprovado. Sem os dois, o item fica escondido e
   vale o comportamento de fora do Modo profissional (DEC-052).
4. **Os limites fixos e as regras de 14 a 17 vencem o protocolo.** Um protocolo aprovado nunca passa por cima deles; a
   conferência de segurança (peça 4) corta (DEC-051).
5. **Mudou o protocolo, rodam os cenários** de [cenarios.md](cenarios.md) antes do Merge (DEC-067).

## As peças

**Limites por idade (DEC-012).** Antes de qualquer conta, o motor olha a `faixa_etaria`. De 14 a 17 anos, valem as
regras marcadas "**14 a 17**" em cada peça abaixo; elas vencem qualquer outra regra e nenhuma proposta da IA nem
protocolo passa por cima delas.

### 1. Gasto em repouso — fórmula fixa

- Padrão: **Mifflin-St Jeor** (peso, altura, idade, `sexo_calculo`). Com "prefiro não dizer", a média das duas versões.
- Com `gordura_informada` de um exame confiável: **Katch-McArdle** (massa magra).
- A `gordura_estimada` pelas medidas **não** liga a Katch-McArdle: o erro dela é grande demais para isso.
- A bioimpedância importada e as dobras (DEC-066) entram em `gordura_informada` com o tipo. Qual tipo conta como
  "confiável" é do protocolo de necessidades; no rascunho, nenhum dos dois liga a Katch-McArdle (DEC-068).
- O resultado é **estimativa** e a tela diz isso ("estimado pela sua altura, peso e idade").
- **14 a 17:** Mifflin-St Jeor e Katch-McArdle **não** são usadas (foram feitas com adultos). Ver a peça 2.

### 2. Gasto do dia — fórmula fixa

- **Rotina:** repouso × um fator de **1,2 a 1,4**, pela `rotina_trabalho` (1,2 mais sentado, 1,3 mais em pé, 1,4
  trabalho braçal), corrigido depois pelo ajuste da semana (DEC-029).
- **Treinos:** para corrida, caminhada e bike, **MET líquido (MET − 1) × peso × horas**, com os METs do Compendium
  2024 pela velocidade ou intensidade. **Com relógio (DEC-081):** o Toada calcula com os dados reais (o ritmo e a
  subida medidos; a potência na bike; a FC pela equação do protocolo) e combina com o número do relógio pela peça 16.
  Musculação: um valor por minuto de treino, marcado como a estimativa mais fraca.
- **Gasto estimado do dia** = repouso + rotina + treinos (`gasto_estimado`).
- **O gasto fica visível (DEC-063):** a pessoa vê o gasto estimado em C8, com a linha das semanas e o porquê de cada
  mudança. Ele abre "Por que este número" como qualquer outro número.
- **14 a 17:** o gasto do dia sai das equações para adolescentes do NASEM 2023 (idade, `sexo_calculo`, altura, peso e
  nível de atividade, com o custo do crescimento). Os coeficientes ainda precisam ser conferidos
  ([ciencia.md](../pesquisa/ciencia.md), seção 11; Q-032). Os treinos entram pelo nível de atividade, não somados por
  MET, para não contar duas vezes.

### 3. Metas — fórmula fixa, dentro dos limites

Pelos protocolos de necessidades, distribuição, dia de treino e hidratação, quando aprovados (workflow 34).

- **No servidor (DEC-174):** o `sql/021` faz a conta do Começo (`app/motor.js`): o ritmo "devagar", sem os treinos,
  o carboidrato e a gordura, que entram com os PRs deles; no modo cuidado, sem déficit. A Action "Testar o SQL" confere
  que dá o mesmo número que o app nos cenários.
- **Mudar uma meta (C8, DEC-174):** fora destes limites, não aceita e diz qual regra:
  - calorias: no mínimo o piso (abaixo) e o déficit máximo (o menor entre 25% do gasto, 750 kcal e 1% do peso por
    semana); sem déficit (limite 11, modo cuidado), no mínimo o gasto; no máximo o ganho de 0,5% do peso por semana;
  - proteína: de 0,8 g/kg a 2,4 g/kg; sem proteína alta, até 1,6 g/kg; de 14 a 17, de 0,85 a 1,8 g/kg (até 1,2 sem
    proteína alta);
  - água: a faixa do sexo de hidratacao-sodio.md (2,0 a 2,7 L; masculino, 2,5 a 3,7 L);
  - a escolha passa todo dia pelos limites de novo; o corte vale só no dia e entra em `historico_metas`.

- **Calorias** = gasto estimado ± o `ritmo_objetivo`:
  - perder gordura: um déficit que dá a perda semanal do `ritmo_objetivo`, dentro da faixa segura;
  - ganhar massa: um superávit pequeno;
  - saúde ou manter: o gasto;
  - melhorar na corrida ou na bike: o gasto, com mais carboidrato nos dias de treino longo.
- **Piso e teto** de [ciencia.md](../pesquisa/ciencia.md) ("Limites que o app nunca ultrapassa"): o piso é o **maior**
  entre 1.200 kcal (feminino) ou 1.500 kcal (masculino; com "prefiro não dizer", 1.500) e o gasto em repouso estimado
  (DEC-029); déficit nunca acima do máximo.
- **Sem peso informado** ("não sei agora" no começo, DEC-027): não há meta de calorias nem de proteína até o primeiro
  peso; a água usa uma base sem o peso.
- **Proteína** em g/kg (faixa pelo objetivo); **gordura** com um mínimo da energia; **carboidrato** é o resto.
- **Proteína por refeição (DEC-063):** meta só no Modo profissional, pelo protocolo de distribuição
  (`meta_proteina_refeicao`); fora dele, a Dani só comenta ("o café da manhã ficou com pouca proteína").
- **Calorias dos treinos:** volta para a meta do dia **50%** das calorias estimadas do treino (DEC-029), porque a
  estimativa por MET erra para mais.
- **Gestação e lactação (DEC-054, muda o que estava aqui):** com o Modo profissional desligado, **não há meta de
  calorias**; o app indica o nutricionista e mostra os grupos de micronutrientes (DEC-064). Com ele ligado e o
  protocolo de condições especiais aprovado, a meta é o gasto estimado **mais o acréscimo por regra fixa** (pelo
  trimestre ou pela lactação). Nos dois casos: nunca déficit, sem sal, sem proteína alta.
- **Doença renal (DEC-056, muda o que estava aqui):** **não há meta de proteína** (`meta_proteina` não sai); o app
  indica o nefrologista e o nutricionista. Sem déficit e sem sal, como antes. **Sem meta de água** fora do Modo
  profissional: a água segue o nefrologista (DEC-068). A doença renal é item da triagem (passo 12), conhecida antes da
  proposta.
- **Diabetes com insulina** (DEC-022): sem déficit, sem jejum, sem sal e sem proteína alta; as metas ficam no gasto
  estimado, e a IA lembra de falar com o médico.
- **Remédio para emagrecer (DEC-062, DEC-134):** segue com meta, **sem déficit do app** por cima do que o remédio faz
  (DEC-022; `condicoes-especiais.md`), e indica o médico que receitou.
- **Problema no coração** (triagem 3, DEC-134): sem déficit e sem proteína alta, **mesmo com a liberação médica**: a
  liberação só tira o modo cuidado; o bloqueio geral de déficit (limite 11) continua.
- **IMC abaixo de 18,5** (adultos, DEC-134): sem déficit.
- **Exame fora da faixa, não crítico (DEC-065, Q-126):** com TFG abaixo de 30, glicemia de 126 ou mais ou HbA1c de
  6,5% ou mais sem diabetes marcado, o motor tira o déficit e o app pergunta de novo `condicoes_saude`, até a pessoa
  dizer que falou com o médico. O resto segue.
- **14 a 17:** calorias = o gasto estimado (saúde, manter, corrida ou bike) ou o gasto mais um superávit pequeno
  (ganhar massa). **Nunca déficit**; não existem "perder gordura", `peso_alvo` nem `ritmo_objetivo`. Proteína dentro da
  faixa, com um teto menor que o de adultos (pelo protocolo de adolescentes; DEC-031). A `meta_calorias` existe para o
  motor, mas **nunca é mostrada no Hoje** dessa faixa: lá aparecem proteína, refeições feitas e água (DEC-063).
- **Água** = base pelo peso + reposição pelo tempo de treino + acréscimo por calor (`clima_dia`), com um teto.
- **Sal:** a `sugestao_sal` só existe quando **todas** valem: treino longo ou calor (pela faixa de
  [ciencia.md](../pesquisa/ciencia.md)); `condicoes_saude` respondido e sem pressão alta, doença renal ou cardíaca;
  sem `gestacao`; sem alerta; **18 anos ou mais** (de 14 a 17, nunca há sugestão de sal, só de água; DEC-029).
  O `sodio_dia` estimado pode reforçar ("comeu pouco sal ontem"), nunca criar a sugestão sozinho. Fora do Modo
  profissional, o sódio dos industrializados aparece só pela lupa, com o aviso de que o sal de casa não entra; o
  número fica no Modo profissional (DEC-064).

### 4. Conferência de segurança — regra fixa

Roda **depois do protocolo** e **antes** de qualquer número ou plano chegar à pessoa, e **depois** de qualquer
proposta da IA. A ordem é sempre: o protocolo (ou o rascunho) faz a conta; a conferência **corta** o que passa dos
limites fixos (DEC-051).

- confere a `faixa_etaria` e as regras de 14 a 17 (sem déficit, sem sal, sem peso-alvo, sem teste de carga máxima,
  longão no máximo +5%);
- confere o `alerta_seguranca`, a triagem, a gestação, as condições de saúde e as lesões;
- confere cada número contra os limites de [ciencia.md](../pesquisa/ciencia.md), de 1 a 14, incluindo os três novos:
  **12** energia disponível (abaixo de ~30 kcal/kg de massa magra, peça 9; DEC-055), **13** teto de suplemento (ferro
  45 mg, vitamina D 100 µg, zinco 40 mg, peça 10; DEC-056) e **14** longão de 14 a 17 no máximo +5% por vez (DEC-059);
- confere o plano de treino: salto de volume na corrida, salto de carga, exercício que carrega uma região com lesão
  (`regiao_carga`), distância acima de 21 km fora do Modo profissional (DEC-059);
- confere o último exame confirmado contra a lista fixa de valores críticos (peça 11; DEC-065);
- confere o IMC por idade de 14 a 17 (peça 12; DEC-066);
- confere os padrões de risco do relógio (peça 17; DEC-082): nunca é diagnóstico, vira mensagem fixa indicando o médico;
- confere se o item do Modo profissional tem a chave ligada e o protocolo aprovado (DEC-052);
- procura palavras de risco nas mensagens da pessoa (dor no peito, desmaio, vomitar, laxante, se machucar; e, pela
  DEC-070, dor muscular muito forte com urina escura, "cor de chá", "cor de coca", fraqueza grande depois do treino)
  por uma lista fixa, além do que a IA perceber. A rabdomiólise também dispara pelo exame (CK muito alta, peça 11).

**O que "cortar" quer dizer:** um número fora do limite é trazido para o limite (o piso, o teto, o salto máximo), e
"Por que este número" diz "limitado pela regra fixa". Com alerta de segurança, o número não sai: a Dani recebe o
motivo e usa a resposta da seção 7 de [ia.md](ia.md). A conferência nunca afrouxa um limite por causa de um
protocolo.

### 5. Planos — estrutura por regra, a IA escolhe dentro

Pelos protocolos de treino, quando aprovados (workflows 40 e 44). A **estrutura** do plano (a divisão, as séries por
músculo, a progressão, o deload, as zonas, o tamanho das sessões) sai do protocolo por regra fixa (DEC-053). A IA
escolhe os exercícios dentro de cada padrão de movimento, ajusta ao que a pessoa conta e escreve o porquê. Regras fixas
limitam o que ela pode montar:

- **Musculação:** a divisão pelos `dias_treino` e pelo `tempo_por_treino` (protocolo de divisões); os exercícios do
  catálogo que cabem no `local_treino` (agora perguntado no começo, DEC-061) e nos `equipamentos`, um por
  `padrao_movimento`, sem os que têm `regiao_carga` numa lesão registrada (protocolo de contraindicações; DEC-059);
  séries por músculo por semana dentro da faixa do nível (protocolo de volume); progressão por **dupla progressão**
  (primeiro as repetições, depois a carga, um degrau por vez). A carga sugerida da próxima série é uma regra fixa sobre
  o que foi feito.
- **Corrida e bike:** sessões pelos `dias_treino`, pela `experiencia` da modalidade, pelo `maior_treino_recente`
  (DEC-061) e pelo `evento_alvo`; nenhum treino mais longo que o limite em relação ao maior dos últimos 30 dias (com
  relógio, pela distância e pela duração **medidas**, depois da peça 15); a
  maior parte em intensidade leve. Na primeira semana, o "maior dos últimos 30 dias" é **o começo da faixa** do
  `maior_treino_recente`, até o primeiro registro (DEC-068). As zonas são pela fala e pelo esforço percebido; a frequência cardíaca por fórmula
  é opcional, com aviso (`zonas_corrida`; DEC-059). O Toada vai sozinho **até 21 km**; maratona e ultra só no Modo
  profissional, com plano assinado.
- **Concorrente:** com força e corrida (ou bike) na mesma semana, a perna pesada fica longe do longão e dos tiros.
- **Teste de campo (DEC-060):** depois de 2 semanas, só 18 ou mais, uma oferta única e opcional; o resultado ajusta o
  nível do protocolo de volume. Os testes repetidos de Evolução (E9, a cada 4 semanas) só comparam; não mudam o plano
  sozinhos (DEC-063).
- **14 a 17:** sem teste de carga máxima nem série até a falha; progressão mais lenta (repetições antes de carga,
  degraus menores); técnica antes de carga; na corrida, o longão sobe no máximo **5% por vez** (limite 14; DEC-059);
  sem teste de campo.
- O plano sai do protocolo e da IA, passa pela conferência de segurança e só então vira `proposta`; aplicada, ele chega
  ao dia da pessoa (o nó "Plano aprovado" do fluxograma).
- **A primeira semana é a exceção:** no começo, antes da conta, o plano é um modelo pronto (sem IA), escolhido no
  próprio aparelho pelas `modalidades`, pelos `dias_treino`, pela `experiencia` de cada modalidade, pelo `local_treino`
  e pelo `maior_treino_recente`, e as metas são calculadas ali mesmo ([entrada.md](entrada.md), passo 14). Depois da
  conta, a IA ajusta o modelo e o que mudar chega como `proposta`.

### 6. Registro do dia

- **Foto:** a IA de visão diz os itens e as porções em medida caseira; o servidor converte em gramas e números pela
  base de alimentos (Tabela TACO para comida brasileira, ver [tecnico.md](../pesquisa/tecnico.md)). A IA **não dá** as
  calorias direto: ela reconhece, a base calcula. Isso deixa a conta igual para o mesmo prato e permite corrigir um
  item.
- **Código de barras:** a tabela do produto (Open Food Facts ou a base própria) × a porção.
- **Conversa:** a IA entende "comi um pão com ovo" e devolve os itens; o caminho é o mesmo da foto.
- **Água, treino, peso, sono:** a pessoa registra; com a Polar conectada, o treino, o sono, a FC de repouso
  e o resto da seção 15 de [dados.md](dados.md) chegam sozinhos, cada um com a `fonte` (DEC-085), e passam pela peça
  15. No treino, a pessoa dá o esforço da sessão (já preenchido, se ela deu no relógio), que vira a carga da sessão
  (peça 13).
- **Suplementos:** com a dose que a pessoa usa (`suplementos`), para o teto (peça 10).
- **Medidas, bioimpedância e exames (workflows 64 e 65):** a IA lê o relatório ou o laudo, a pessoa confere e confirma
  cada número, e o arquivo é apagado. **Só o número confirmado entra no motor** (DEC-065, DEC-066). A foto do corpo
  nunca vai à IA.
- **Consumo do dia** e o restante das metas são somas fixas.

### 7. Ajuste da semana

Todo domingo (e quando a pessoa muda algo grande):

1. **Peso pela tendência** (média que suaviza o dia a dia) — fórmula fixa: a cada pesagem, 1 − 0,9 elevado aos dias desde a anterior, com teto em 30 dias (DEC-270).
2. **Gasto real estimado** — fórmula fixa: compara o que a pessoa comeu (o registrado) com o que o peso pela tendência
   fez. **Os dias incompletos ficam fora da conta** (DEC-062): contar um dia sem registro como zero faria o gasto real
   parecer menor do que é. A regra do que é "incompleto" fica no protocolo de necessidades; no rascunho, é o dia sem
   nenhuma refeição registrada. Só começa a valer depois de **3 semanas** de registros e pesagens, e muda a meta em
   **no máximo 150 kcal por semana** (DEC-029). Com poucos dias completos, não ajusta. É a ideia do "gasto adaptativo"
   de [ciencia.md](../pesquisa/ciencia.md) (workflow 61).
3. **Aderência, constância e carga da semana** — fórmula fixa (peça 13).
4. **Energia disponível** da semana — fórmula fixa (peça 9).
5. **Resumo e propostas** — IA: escreve o `resumo_semana` (o que andou, o que travou, o que muda) e, se for o caso,
   uma `proposta` (nova meta de calorias pelo gasto real, mais volume, a semana leve do ciclo).
6. **Conferência de segurança** sobre a proposta.
7. **A pessoa aplica ou não.** Aplicada, vira as metas e os planos da semana seguinte e entra em `historico_metas`, com
   o `protocolo_usado`.

**Uma vez por mês**, o retorno do mês (E8, workflow 66; DEC-063) junta o começo e o fim do mês e pode trazer uma
proposta, que passa pela mesma conferência.

**14 a 17:** ganhar peso é esperado no crescimento. O ajuste da semana nunca propõe calorias abaixo do gasto estimado
para a idade; se o peso cai, o motor não comemora e a IA olha os sinais da seção 7 de [ia.md](ia.md) e o IMC por idade
(peça 12).

### 8. Ideias de refeição e grupos da semana — fórmula fixa, a IA escreve (DEC-063, DEC-064)

- **Ideias de refeição do dia (C9, workflow 35):** a meta do dia repartida pelos horários de quem come
  (`como_come_hoje`), em **grupos** de alimentos, com trocas da mesma família, respeitando `restricoes`,
  `escolhas_alimentares` e `nao_gosta`. Pelos protocolos de distribuição, de equivalentes e de dia de treino. A IA
  escolhe os pratos dentro dos grupos e escreve; os números vêm da base de alimentos.
- **No Modo profissional**, com os protocolos aprovados, vira o **plano de refeições com substituições**
  (`plano_refeicoes`), com a proteína por refeição.
- **Grupos da semana (C10, workflow 36):** fórmula fixa sobre os registros: "dias com fonte de ferro", "porções de
  frutas e verduras" e os grupos do Guia Alimentar de 2014 (`grupos_semana`). Para todos, sem miligramas.
- **No Modo profissional**, com o protocolo aprovado, os miligramas com a faixa de erro e a marca "base completa" ou
  "base incompleta" (`nutrientes_semana`; DEC-064). B12, vitamina D e folato ficam sem estimativa enquanto a TBCA não
  estiver autorizada (Q-154).
- **Gestação:** só os grupos, sem número (DEC-064). **14 a 17:** só os grupos, sem número.
- Nunca sugere comida nem suplemento **por causa de um exame** fora do Modo profissional; o exame e os grupos aparecem
  lado a lado (DEC-065).

### 9. Energia disponível — fórmula fixa, vira alerta (DEC-055, limite 12)

- **Energia disponível** = (o que a pessoa comeu − o gasto do exercício) ÷ massa magra, em kcal por kg por dia
  (`energia_disponivel`). Só nos dias completos (peça 7), e só depois de **2 semanas** de registro.
- A massa magra vem da `gordura_informada`; sem ela, da `gordura_estimada` (é um sinal, não um número mostrado). Sem
  nenhuma das duas, vale a regra substituta: consumo menos o gasto dos treinos abaixo do gasto em repouso estimado,
  várias vezes na semana (DEC-068).
- O corte vem do protocolo de condições especiais; o limite fixo 12 de [ciencia.md](../pesquisa/ciencia.md) (~30
  kcal/kg de massa magra) fica por cima: nenhum protocolo afrouxa.
- **Abaixo do corte:** `alerta_seguranca` (motivo "energia baixa"), sem déficit, e o texto fixo de energia baixa
  ([ia.md](ia.md), seção 9). A pessoa nunca vê o número da energia disponível.
- Também entram como sinal, pela IA: o ciclo menstrual registrado que some, cansaço e lesões repetidas.
- **14 a 17:** qualquer sinal leva ao responsável e ao pediatra (dentro do vínculo, DEC-035), sem número.

### 10. Teto de suplemento — regra fixa, vira aviso (DEC-056, limite 13)

- Soma a dose diária registrada em `suplementos` de cada nutriente com teto (UL): **ferro 45 mg, vitamina D 100 µg,
  zinco 40 mg** (limite 13 de [ciencia.md](../pesquisa/ciencia.md)).
- **Acima do teto:** um aviso, com o texto fixo de teto ([ia.md](ia.md), seção 9) e a indicação do médico ou do
  nutricionista. Não pausa metas.
- A dose sugerida só existe no Modo profissional, com o protocolo de suplementos aprovado, e também passa pelo teto.
- **14 a 17:** nenhuma sugestão de suplemento (resposta fixa que indica pediatra ou nutricionista; DEC-056); o aviso
  de teto vale do mesmo jeito para o que a pessoa já registra, com o teto da faixa: zinco **34 mg** de 14 a 18 anos
  (DEC-068).

### 11. Valor crítico de exame — regra fixa, vira alerta (DEC-065)

- Roda quando a pessoa confirma um exame (workflow 65, que chama o 21). Compara cada resultado confirmado com a
  **lista fixa de valores críticos** (o corte mais protetor das fontes, revisada por um médico, DEC-058) e com a marca
  de crítico do próprio laudo.
- **Crítico:** um pedido de conferência a mais ("confira este número no papel"); confirmado, `alerta_seguranca`
  (motivo "exame crítico"), mensagem fixa de valor crítico, e pausa de calorias, déficit, sal e progressão de treino. O
  alerta sai quando a pessoa diz que foi atendida, ou com um exame novo, confirmado, sem o valor crítico.
- **Fora da faixa, não crítico:** não pausa; mostra e indica o profissional (os casos da peça 3 tiram o déficit).
- **14 a 17:** só o responsável envia, e a Dani não conversa sobre o exame (DEC-065); o laudo é lido pela IA como o de
  adulto, só para tirar os valores que o responsável confere (DEC-209).

### 12. IMC por idade — fórmula fixa, só de 14 a 17 (DEC-066)

- Calculado pela referência da OMS de 5 a 19 anos (2007), com o peso e a altura (medida a cada 3 meses) (`imc_idade`).
- **Nunca é mostrado** ao adolescente. Serve só à segurança.
- **Abaixo de −2 desvios-padrão:** `alerta_seguranca`, que pausa as propostas de treino e de metas (o treino segue
  sem aumentar; as metas ficam no gasto da idade), o texto fixo de IMC por idade baixo ([ia.md](ia.md), seção 9) e a
  indicação do pediatra; o responsável é avisado dentro do vínculo (DEC-035).
- Para 18 ou mais, continua o IMC comum (abaixo de 18,5: sem meta de perda).

### 13. Carga da sessão e da semana — fórmula fixa (DEC-063)

- **Carga da sessão** = esforço que a pessoa dá (1 a 10) × minutos (`carga_sessao`), de todas as modalidades.
- **Carga da semana** = a soma (`carga_semana`), comparada com a média das 4 semanas anteriores (E4). Mostra
  "semana mais pesada" ou "mais leve"; nunca vira um número de "risco de lesão".
- Entra nos sinais do deload (peça 14) e no resumo da semana.

### 14. O ciclo do treino e o deload — fórmula fixa (DEC-059)

- Pelo protocolo de progressão e deload (workflow 44): a `fase_treino` (a fase, a semana do ciclo, a próxima semana
  leve, a data da troca), mostrada em T10.
- **Deload pelo calendário e pelos sinais** (os dois): a semana leve vem na data do ciclo, ou antes, quando os sinais
  aparecem (carga da semana bem acima das 4 anteriores, esforço subindo com a mesma carga, sono e disposição caindo,
  dor; com relógio, também a VFC da noite abaixo da linha de base na média de 7 dias, a FC de repouso subindo e a FC
  maior no mesmo ritmo, pelo protocolo de análise). A semana leve chega como `proposta`. A carga do relógio aparece ao
  lado, mas a que vale é a do Toada (peça 13).
- As séries por músculo na semana são comparadas com a faixa do nível.
- **14 a 17:** o protocolo de adolescentes (treino) define ciclos mais conservadores.

### 15. Juntar os treinos repetidos — regra fixa (DEC-087)

O mesmo treino pode chegar duas vezes: digitado e importado, ou de dois relógios. Antes de qualquer conta:

1. **É o mesmo treino** quando a modalidade é a mesma (corrida e caminhada; bike; musculação e outros) e os horários se
   cruzam em **pelo menos metade** do treino mais curto. Os números ficam no protocolo de análise.
2. **Cruzam pouco** (de 20% até a metade): a Dani pergunta, uma vez ("O pedal das 7h que chegou da Polar é o mesmo que
   você registrou?"). Até a resposta, conta só um.
3. **Quem vale em cada campo:**
   - o relógio, para o que ele mede (distância, duração, FC, amostras, rota);
   - a pessoa, para o que ela diz (esforço, tipo do treino, observação) e para **todo número que ela corrigiu** (o valor
     dela passa a valer, como em todo o Toada);
   - na musculação, as séries, as repetições e as cargas vêm do registro da pessoa; a duração e a FC, do relógio.
4. **Dois relógios conectados:** vale o que tem as amostras de FC; empatados, o que chegou primeiro. O outro fica
   guardado, sem contar.
5. **Nunca soma duas vezes** na carga, no gasto, no volume da semana nem no maior treino dos últimos 30 dias.

### 16. O gasto do treino com os dois números — fórmula fixa (DEC-081)

- **O do Toada** (`gasto_atividade_toada`): sem relógio, o MET da peça 2. Com relógio, pelos dados reais:
  - na corrida e na caminhada, o MET pelo ritmo e pela subida **medidos**;
  - na bike com potenciômetro, pelo trabalho (kJ);
  - com FC, pela equação do protocolo de análise (a escolher pelo CREF).
- **O do relógio** (`gasto_atividade_relogio`): o número que a Polar mandou, com a fonte.
- **O combinado** (`gasto_atividade`), pela regra do protocolo. A proposta do rascunho:
  - com os dois perto (a diferença até 25% do menor), a média;
  - com os dois longe, **o menor**, e a Dani explica a diferença. O menor protege a meta e a energia disponível (limite
    12) de um número inflado.
- O combinado segue as regras de sempre: volta **50%** para a meta do dia (DEC-029) e entra na energia disponível (peça
  9).
- **Na tela**, os dois números aparecem juntos, cada um com a fonte ("Polar", "Toada"); o PQ mostra a conta.
- **De 14 a 17**, nenhum número de caloria aparece (DEC-063); a conta existe só por dentro, pelo nível de atividade
  (peça 2).

### 17. Padrões de risco do relógio — regra fixa, vira mensagem fixa (DEC-082)

A Dani nunca diagnostica pelos dados do relógio. Três padrões viram uma **mensagem fixa indicando o médico, sem
alarme** (`padrao_risco_relogio`; textos em [ia.md](ia.md), seção 9). O treino não é pausado sozinho; se a pessoa contar
um sintoma de risco (dor no peito, falta de ar, desmaio), vale a resposta da seção 7 de [ia.md](ia.md) (DEC-071).

| Padrão | Quando dispara (números do protocolo, para a revisão médica) |
| --- | --- |
| SpO2 baixa repetida | Pelo menos **2 testes válidos** em **7 dias** com a classe "baixa" ou "muito baixa" dada pelo **próprio relógio**, abaixo de 1.500 m de altitude. O Toada não cria um corte próprio de SpO2 |
| FC de repouso alta | A FC de repouso da noite **10 bpm ou mais** acima da linha de base (a mediana das 4 semanas anteriores) por **3 noites seguidas** |
| Ritmo irregular | Só quando o **próprio relógio** indicar ritmo irregular. A Polar não classifica o ritmo do ECG, e o Toada não lê o traçado; só a Zepp poderia mandar isso, e ela saiu (DEC-203): a regra fica para o dia em que a Polar indicar |

- Cada padrão aparece no máximo uma vez a cada 14 dias, salvo se piorar.
- **De 14 a 17**, a mesma regra; a mensagem indica o pediatra ou o hebiatra e sugere contar ao responsável (DEC-069). O
  responsável não recebe os dados do relógio (DEC-083).

### 18. A análise da sessão — fórmula fixa escolhe e mede; a IA escreve (DEC-088)

1. **As sessões parecidas**, por regra fixa: a mesma modalidade e o mesmo tipo de treino; o ritmo médio (ou a potência,
   na bike) dentro da faixa do protocolo; a distância parecida; o mesmo percurso quando a rota mostrar.
2. **As diferenças**, por regra fixa: a FC no mesmo ritmo, a cadência, a passada, a potência, a oscilação vertical e o
   tempo de contato, quando existirem. Só passa adiante o que for maior que a **menor mudança que importa** de cada dado
   (protocolo) e, para falar em tendência, o que aparecer em várias sessões.
3. **O contexto**, por regra fixa: o sono das duas noites antes, a VFC e a FC de repouso contra a linha de base, a carga
   da semana, o calor (`clima_dia`).
4. **A IA escreve** (`analise_sessao`) só com o que as regras passaram, com o "por quê", a fonte de cada número e o
   `protocolo_usado` ([ia.md](ia.md), seção 10). Sem sessões parecidas, ela descreve a sessão e não compara.

## Fórmula fixa ou IA

| Cálculo | Quem faz | Por quê |
| --- | --- | --- |
| Idade, IMC, relação cintura/altura | Fórmula fixa | Conta simples |
| Faixa etária e as regras de 14 a 17 | Fórmula fixa | Vencem qualquer outra regra (DEC-012) |
| Qual protocolo vale (aprovado ou rascunho) | Fórmula fixa | Só o aprovado vale (DEC-051) |
| Gasto em repouso | Fórmula fixa | Fórmula com fonte (de 14 a 17, as equações do NASEM 2023) |
| Gasto da rotina e dos treinos | Fórmula fixa | Fatores e METs com fonte |
| Gordura estimada | Fórmula fixa | Fórmula da Marinha (estimativa; DEC-066) |
| Peso pela tendência | Fórmula fixa | Média móvel |
| Metas de calorias, macros e água | Fórmula fixa | Afeta a saúde: precisa ser igual e conferível |
| Sugestão de sal (se existe e quanto) | Fórmula fixa decide; IA explica | Afeta a saúde |
| Limites e alertas de segurança | Fórmula fixa (e lista de palavras) + IA percebe | A IA pode perceber mais, mas nunca tira um alerta |
| Energia disponível | Fórmula fixa | Vira alerta (DEC-055) |
| Teto de suplemento | Fórmula fixa | Vira aviso (DEC-056) |
| Valor crítico de exame | Fórmula fixa (lista revisada por médico) | Vira alerta (DEC-065) |
| IMC por idade (14 a 17) | Fórmula fixa | Só segurança, nunca mostrado (DEC-066) |
| Carga sugerida da próxima série | Fórmula fixa | Dupla progressão |
| Carga da sessão e da semana | Fórmula fixa | Esforço × minutos (DEC-063) |
| Ciclo e deload | Fórmula fixa decide; IA explica | Calendário e sinais (DEC-059) |
| Juntar treinos repetidos | Fórmula fixa; a Dani pergunta na dúvida | Nunca contar duas vezes (DEC-087) |
| Gasto do treino com relógio | Fórmula fixa combina os dois; IA explica a diferença | Os dois números com a fonte (DEC-081) |
| Padrões de risco do relógio | Fórmula fixa | Mensagem fixa indicando o médico; nunca diagnóstico (DEC-082) |
| Análise da sessão | Fórmula fixa escolhe as parecidas e mede; IA escreve | Só o que passou da menor mudança que importa (DEC-088) |
| Associações entre os dados do relógio | IA, pela tabela de [ia.md](ia.md), seção 11 | Explica; nunca diagnostica (DEC-082) |
| Itens e porções da foto | IA de visão | Só a IA reconhece comida numa foto |
| Números lidos de laudo e de bioimpedância | IA lê; a pessoa confirma | Só o confirmado entra (DEC-065, DEC-066) |
| Números da refeição | Fórmula fixa (base de alimentos) | Igual para o mesmo prato; corrigível |
| Grupos da semana | Fórmula fixa | Contagem sobre os registros (DEC-064) |
| Ideias de refeição | Fórmula fixa reparte; IA escolhe os pratos | Dentro dos grupos e das restrições (DEC-063) |
| Estrutura dos planos de treino | Fórmula fixa (protocolo) | Divisão, volume, progressão, zonas (DEC-053) |
| Escolher os exercícios e ajustar | IA, dentro da estrutura | Precisa juntar muita coisa; as regras seguram os limites |
| Gasto real pela semana | Fórmula fixa | Balanço de energia com o peso real, sem dias incompletos (DEC-062) |
| Resumo da semana e propostas | IA | Texto e julgamento; números vêm das fórmulas |
| Mensagens, tom, quando falar | IA, dentro dos limites de [ia.md](ia.md) | Conversa |
| Mensagens de segurança e textos fixos | Texto fixo | Não pode variar |

## Questões abertas para o Jean

Respondidas:

1. ~~Calorias do treino~~ → 50% (DEC-029).
2. ~~Fator da rotina~~ → 1,2 a 1,4, corrigido pelo ajuste da semana (DEC-029).
3. ~~Gasto real~~ → depois de 3 semanas, no máximo 150 kcal por semana (DEC-029).
4. ~~Calorias da foto~~ → a IA só reconhece; a base calcula (DEC-029).
5. ~~Lista de palavras de risco~~ → o Jean revisa, e o advogado confere na revisão geral (DEC-201); publicada pela área do
   administrador ([administrador.md](administrador.md)).
6. ~~Segunda rodada~~ → sim, como tarefa (Q-032, DEC-031).
7. ~~Adolescentes~~ → sem sal (DEC-029); a proteína e o NASEM 2023 entram na segunda rodada (DEC-031).
8. ~~Gestação e lactação~~ → sem meta de calorias fora do Modo profissional; acréscimo por regra dentro dele (DEC-054).
9. ~~Energia disponível~~ → vira `alerta_seguranca` (DEC-055).
10. ~~Doença renal e suplementos~~ → sem meta de proteína; teto vira aviso; dose só no Modo profissional (DEC-056).
11. ~~Dias sem registro~~ → fora do gasto real; a regra fica no protocolo (DEC-062).
12. ~~Deload e longão de 14 a 17~~ → calendário e sinais; no máximo +5% (DEC-059).

Em aberto:

13. ~~Q-159 Energia disponível sem gordura medida~~ → gordura estimada e, sem ela, a regra substituta (DEC-068).
14. ~~Q-160 Teto de suplemento de 14 a 17~~ → zinco 34 mg (DEC-068).
15. ~~Q-161 Bioimpedância e dobras no gasto em repouso~~ → não ligam a Katch-McArdle (DEC-068).

Da comida (DEC-182):

16. ~~O piso da gordura~~ → a gordura de C8 é 25% das calorias, nunca abaixo de 0,5 g/kg; o piso fica, porque só
    aumenta a gordura, e o CRN confirma ou troca na revisão dos protocolos (DEC-198).
