# Motor: como os dados viram metas, planos e ajustes

Escrito em 19/11/2026. Sem visual. As fórmulas e as faixas estão em [ciencia.md](../pesquisa/ciencia.md); aqui fica
**o caminho dos dados** e **quem faz cada conta**: uma fórmula fixa (o servidor calcula, sempre igual) ou a IA (o
personal decide dentro de regras).

A regra principal: **número que afeta a saúde sai de fórmula fixa e passa pela conferência de segurança.** A IA
escolhe, explica e propõe, mas não inventa o número nem passa dos limites.

## O fluxograma

```mermaid
flowchart TD
    subgraph ENTRADAS["Entradas"]
        P1["Pessoa: perfil, corpo, objetivo,<br/>triagem, restrições"]
        P2["Registros do dia: comida, água,<br/>treino, peso, sono"]
        P3["Foto e código de barras"]
        P4["Integrações: Strava, Atalhos,<br/>clima"]
    end

    subgraph CALCULOS["Cálculos (fórmula fixa)"]
        K1["Gasto em repouso<br/>Mifflin-St Jeor ou Katch-McArdle"]
        K2["Gasto da rotina<br/>(fator baixo pela rotina_trabalho)"]
        K3["Gasto dos treinos<br/>MET líquido × peso × tempo"]
        K4["Gasto estimado do dia"]
        K5["Peso pela tendência"]
        K6["Gordura estimada<br/>(medidas)"]
    end

    subgraph SEG["Conferência de segurança (regra fixa)"]
        S1{"Alerta de segurança?<br/>Limites de ciencia.md"}
    end

    subgraph METAS["Metas (fórmula fixa)"]
        M1["Calorias: gasto ± ritmo<br/>do objetivo, com piso e teto"]
        M2["Proteína, carboidrato, gordura"]
        M3["Água: base + treino + calor"]
        M4["Sal: só se o treino, o calor<br/>e a saúde permitem"]
    end

    subgraph PLANOS["Planos (IA dentro de regras)"]
        L1["Musculação: divisão, exercícios,<br/>séries, carga sugerida"]
        L2["Corrida e bike: sessões da semana"]
    end

    PR["Plano aprovado: proposta para<br/>a pessoa aplicar (ou plano inicial)"]

    subgraph DIA["O dia"]
        D1["Foto → IA de visão → itens<br/>→ base de alimentos → números"]
        D2["Consumo do dia"]
        D3["O personal: mensagem do dia,<br/>avisos, conversa"]
    end

    subgraph SEMANA["Ajuste da semana"]
        A1["Gasto real estimado<br/>(peso × consumo, fórmula fixa)"]
        A2["Aderência e constância"]
        A3["Resumo e propostas<br/>(IA)"]
        A4{"A pessoa aplica?"}
    end

    P1 --> K1 & K2 & K6
    P1 --> S1
    P2 --> K3 & K5 & D2
    P3 --> D1 --> D2
    P4 --> K3 & M3
    K1 & K2 & K3 --> K4
    K4 --> S1
    S1 -- "não" --> M1 & M2 & M3 & M4
    S1 -- "sim" --> D3
    M1 & M2 --> D3
    M3 & M4 --> D3
    P1 --> L1 & L2
    L1 & L2 --> S1
    S1 -- "não (plano)" --> PR --> D3
    D2 --> D3
    K5 & D2 --> A1
    P2 --> A2
    A1 & A2 --> A3 --> A4
    A4 -- "sim" --> M1 & L1 & L2
    A4 -- "não" --> D3
```

## As peças

**Limites por idade (DEC-012).** Antes de qualquer conta, o motor olha a `faixa_etaria`. De 14 a 17 anos, valem as
regras marcadas "**14 a 17**" em cada peça abaixo; elas vencem qualquer outra regra e nenhuma proposta da IA passa por
cima delas.

### 1. Gasto em repouso — fórmula fixa

- Padrão: **Mifflin-St Jeor** (peso, altura, idade, `sexo_calculo`). Com "prefiro não dizer", a média das duas versões.
- Com `gordura_informada` de um exame confiável: **Katch-McArdle** (massa magra).
- A `gordura_estimada` pelas medidas **não** liga a Katch-McArdle: o erro dela é grande demais para isso.
- O resultado é **estimativa** e a tela diz isso ("estimado pela sua altura, peso e idade").
- **14 a 17:** Mifflin-St Jeor e Katch-McArdle **não** são usadas (foram feitas com adultos). Ver a peça 2.

### 2. Gasto do dia — fórmula fixa

- **Rotina:** repouso × um fator de **1,2 a 1,4**, pela `rotina_trabalho` (1,2 mais sentado, 1,3 mais em pé, 1,4
  trabalho braçal), corrigido depois pelo ajuste da semana (DEC-029).
- **Treinos:** para corrida, caminhada e bike, **MET líquido (MET − 1) × peso × horas**, com os METs do Compendium
  2024 pela velocidade ou intensidade. Se a atividade veio de integração com calorias medidas, usa o número dela.
  Musculação: um valor por minuto de treino, marcado como a estimativa mais fraca.
- **Gasto estimado do dia** = repouso + rotina + treinos (`gasto_estimado`).
- **14 a 17:** o gasto do dia sai das equações para adolescentes do NASEM 2023 (idade, `sexo_calculo`, altura, peso e
  nível de atividade, com o custo do crescimento). Os coeficientes ainda precisam ser conferidos
  ([ciencia.md](../pesquisa/ciencia.md), seção 11; Q-032). Os treinos entram pelo nível de atividade, não somados por
  MET, para não contar duas vezes.

### 3. Metas — fórmula fixa, dentro dos limites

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
- **Calorias dos treinos:** volta para a meta do dia **50%** das calorias estimadas do treino (DEC-029), porque a
  estimativa por MET erra para mais.
- **Gravidez, doença renal e diabetes com insulina** (aceitos com funções limitadas, DEC-022): sem déficit, sem sal e
  sem proteína alta; as metas ficam no gasto estimado, e a IA lembra de falar com o médico.
- **14 a 17:** calorias = o gasto estimado (saúde, manter, corrida ou bike) ou o gasto mais um superávit pequeno
  (ganhar massa). **Nunca déficit**; não existem "perder gordura", `peso_alvo` nem `ritmo_objetivo`. Proteína dentro da
  faixa, com um teto menor que o de adultos (proposta; os números entram na segunda rodada de pesquisa, DEC-031).
- **Água** = base pelo peso + reposição pelo tempo de treino + acréscimo por calor (`clima_dia`), com um teto.
- **Sal:** a `sugestao_sal` só existe quando **todas** valem: treino longo ou calor (pela faixa de
  [ciencia.md](../pesquisa/ciencia.md)); `condicoes_saude` respondido e sem pressão alta, doença renal ou cardíaca;
  sem `gestacao`; sem alerta; **18 anos ou mais** (de 14 a 17, nunca há sugestão de sal, só de água; DEC-029).
  O `sodio_dia` estimado pode reforçar ("comeu pouco sal ontem"), nunca criar a sugestão sozinho.

### 4. Conferência de segurança — regra fixa

Roda **antes** de qualquer número ou plano chegar à pessoa, e **depois** de qualquer proposta da IA:

- confere a `faixa_etaria` e as regras de 14 a 17 (sem déficit, sem sal, sem peso-alvo, sem teste de carga máxima);
- confere o `alerta_seguranca`, a triagem, a gestação, as condições de saúde e as lesões;
- confere cada número contra os limites de [ciencia.md](../pesquisa/ciencia.md);
- confere o plano de treino: salto de volume na corrida, salto de carga, exercício para uma região com lesão;
- procura palavras de risco nas mensagens da pessoa (dor no peito, desmaio, vomitar, laxante, se machucar) por uma
  lista fixa, além do que a IA perceber.

Se algo falha, o número não sai: o personal recebe o motivo e usa a resposta da seção 7 de [ia.md](ia.md).

### 5. Planos — a IA, dentro de regras fixas

A IA monta e ajusta os planos; regras fixas limitam o que ela pode montar:

- **Musculação:** a divisão pelos `dias_treino` e pelo `tempo_por_treino`; os exercícios do catálogo que cabem no
  `local_treino` e nos `equipamentos`, sem os que pioram uma lesão registrada; séries por músculo por semana dentro da
  faixa; progressão por **dupla progressão** (primeiro as repetições, depois a carga, um degrau por vez). A carga
  sugerida da próxima série é uma regra fixa sobre o que foi feito.
- **Corrida e bike:** sessões pelos `dias_treino`, pela `experiencia` e pelo `evento_alvo`; nenhum treino mais longo
  que o limite em relação ao maior dos últimos 30 dias; a maior parte em intensidade leve.
- **14 a 17:** sem teste de carga máxima nem série até a falha; progressão mais lenta (repetições antes de carga,
  degraus menores); técnica antes de carga; na corrida, saltos menores que os de adultos.
- O plano sai da IA, passa pela conferência de segurança e só então vira `proposta`; aplicada, ele chega ao dia da
  pessoa (o nó "Plano aprovado" do fluxograma).
- **A primeira semana é a exceção:** no começo, antes da conta, o plano é um modelo pronto (sem IA), escolhido no
  próprio aparelho pelas `modalidades`, pelos `dias_treino` e pela `experiencia`, e as metas são calculadas ali mesmo
  ([entrada.md](entrada.md), passo 12). Depois da conta, a IA ajusta o modelo e o que mudar chega como `proposta`.

### 6. Registro do dia

- **Foto:** a IA de visão diz os itens e as porções em medida caseira; o servidor converte em gramas e números pela
  base de alimentos (Tabela TACO para comida brasileira, ver [tecnico.md](../pesquisa/tecnico.md)). A IA **não dá** as
  calorias direto: ela reconhece, a base calcula. Isso deixa a conta igual para o mesmo prato e permite corrigir um
  item.
- **Código de barras:** a tabela do produto (Open Food Facts ou a base própria) × a porção.
- **Conversa:** a IA entende "comi um pão com ovo" e devolve os itens; o caminho é o mesmo da foto.
- **Água, treino, peso, sono:** a pessoa registra; as integrações trazem o que puderem.
- **Consumo do dia** e o restante das metas são somas fixas.

### 7. Ajuste da semana

Todo domingo (e quando a pessoa muda algo grande):

1. **Peso pela tendência** (média que suaviza o dia a dia) — fórmula fixa.
2. **Gasto real estimado** — fórmula fixa: compara o que a pessoa comeu (o registrado) com o que o peso pela tendência
   fez. Só começa a valer depois de **3 semanas** de registros e pesagens, e muda a meta em **no máximo 150 kcal por
   semana** (DEC-029). Com poucos registros, não ajusta. É a ideia do "gasto adaptativo" de [ciencia.md](../pesquisa/ciencia.md).
3. **Aderência e constância** — fórmula fixa.
4. **Resumo e propostas** — IA: escreve o `resumo_semana` (o que andou, o que travou, o que muda) e, se for o caso,
   uma `proposta` (nova meta de calorias pelo gasto real, mais volume, uma semana mais leve).
5. **Conferência de segurança** sobre a proposta.
6. **A pessoa aplica ou não.** Aplicada, vira as metas e os planos da semana seguinte e entra em `historico_metas`.

**14 a 17:** ganhar peso é esperado no crescimento. O ajuste da semana nunca propõe calorias abaixo do gasto estimado
para a idade; se o peso cai, o motor não comemora e a IA olha os sinais da seção 7 de [ia.md](ia.md).

## Fórmula fixa ou IA

| Cálculo | Quem faz | Por quê |
| --- | --- | --- |
| Idade, IMC, relação cintura/altura | Fórmula fixa | Conta simples |
| Faixa etária e as regras de 14 a 17 | Fórmula fixa | Vencem qualquer outra regra (DEC-012) |
| Gasto em repouso | Fórmula fixa | Fórmula com fonte (de 14 a 17, as equações do NASEM 2023) |
| Gasto da rotina e dos treinos | Fórmula fixa | Fatores e METs com fonte |
| Gordura estimada | Fórmula fixa | Fórmula da Marinha (estimativa) |
| Peso pela tendência | Fórmula fixa | Média móvel |
| Metas de calorias, macros e água | Fórmula fixa | Afeta a saúde: precisa ser igual e conferível |
| Sugestão de sal (se existe e quanto) | Fórmula fixa decide; IA explica | Afeta a saúde |
| Limites e alertas de segurança | Fórmula fixa (e lista de palavras) + IA percebe | A IA pode perceber mais, mas nunca tira um alerta |
| Carga sugerida da próxima série | Fórmula fixa | Dupla progressão |
| Itens e porções da foto | IA de visão | Só a IA reconhece comida numa foto |
| Números da refeição | Fórmula fixa (base de alimentos) | Igual para o mesmo prato; corrigível |
| Montar e ajustar os planos de treino | IA, dentro de regras fixas | Precisa juntar muita coisa; as regras seguram os limites |
| Gasto real pela semana | Fórmula fixa | Balanço de energia com o peso real |
| Resumo da semana e propostas | IA | Texto e julgamento; números vêm das fórmulas |
| Mensagens, tom, quando falar | IA, dentro dos limites de [ia.md](ia.md) | Conversa |
| Mensagens de segurança | Texto fixo | Não pode variar |

## Questões abertas para o Jean

Todas respondidas:

1. ~~Calorias do treino~~ → 50% (DEC-029).
2. ~~Fator da rotina~~ → 1,2 a 1,4, corrigido pelo ajuste da semana (DEC-029).
3. ~~Gasto real~~ → depois de 3 semanas, no máximo 150 kcal por semana (DEC-029).
4. ~~Calorias da foto~~ → a IA só reconhece; a base calcula (DEC-029).
5. ~~Lista de palavras de risco~~ → quem revisa é tarefa do advogado (Q-016, DEC-031); publicada pela área do
   administrador ([administrador.md](administrador.md)).
6. ~~Segunda rodada~~ → sim, como tarefa (Q-032, DEC-031).
7. ~~Adolescentes~~ → sem sal (DEC-029); a proteína e o NASEM 2023 entram na segunda rodada (DEC-031).
