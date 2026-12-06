# Cenários: as personas no motor

Para quem mexe nos protocolos (`conhecimento/`) ou no motor do Começo (`app/motor.js` do `toada`). Todas as pessoas daqui
são **inventadas**: as de [`docs/fluxo/cenarios.md`](../docs/fluxo/cenarios.md), que é a fonte. Este arquivo e o
`cenarios.json` só passam aqueles cenários para o formato que o motor lê.

## O que tem aqui

- `cenarios.json`: a data `agora`, fixa (para o resultado não mudar com o tempo), e um item por cenário com:
  - `cenario`, `titulo` e `idade` (o número e o nome de `cenarios.md`);
  - `entrada`: o objeto que o Começo monta (`app/comeco/comeco.js`) e o motor recebe, com a `data_nascimento` calculada
    a partir da idade e da data `agora`;
  - `protocolos`: os ids (o campo `id` do cabeçalho de cada arquivo de `conhecimento/`) de "Protocolos que entram";
  - `testes`: o que o motor já pode conferir hoje, copiado de "Resultado esperado" e de "O teste", com a tolerância de
    "Como ler" (calorias e gasto ±2%, proteína ±3 g, água dentro da faixa; os `limite: true` sem tolerância);
  - `fora`: o que o cenário pede e o motor ainda não faz, com o grupo ou a entrega em que entra;
  - `suposicoes` (quando há): o que o cenário não diz e o motor precisa para rodar.
- O script que roda tudo é o [`scripts/rodar_cenarios.mjs`](../scripts/rodar_cenarios.mjs) (como rodar e o formato dos
  testes estão no topo dele). A Action "Rodar os cenários" roda em todo PR que mexe em `conhecimento/` ou aqui.

## Os nomes de "Protocolos que entram" e os ids

| Em `cenarios.md` | id |
| --- | --- |
| necessidades | `nutricao.necessidades` |
| distribuição | `nutricao.distribuicao-refeicoes` |
| equivalentes | `nutricao.equivalentes` |
| dia de treino | `nutricao.periodizacao` |
| hidratação | `nutricao.hidratacao-sodio` |
| suplementos | `nutricao.suplementos` (e `nutricao.suplementos-dose` no cenário 15, o da dose) |
| condições especiais | `nutricao.condicoes-especiais` (no cenário 12, a energia disponível: `nutricao.energia-disponivel`) |
| adolescentes (nutrição) | `nutricao.adolescentes` |
| micronutrientes | os de `conhecimento/micronutrientes/` que o cenário usa (grupos da semana, gestação, B12, tetos, Modo profissional, exame) |
| avaliação inicial | `treino.avaliacao-inicial` |
| divisões | `treino.divisoes-por-dias` |
| volume | `treino.volume-intensidade` |
| progressão e deload | `treino.progressao-deload` |
| corrida, bike, concorrente | `treino.corrida`, `treino.bike`, `treino.concorrente` |
| adolescentes (treino) | `treino.adolescentes` |
| contraindicações | `treino.contraindicacoes` |
| catálogo | `treino.exercicios` |
| análise de corrida e bike | `treino.analise-corrida-bike` |
| valores críticos e textos por marcador (cenário 14) | os de `conhecimento/exames/` que o cenário usa |

## A regra

Se um teste não passa, não se muda o esperado para passar: ou o motor ou o protocolo está errado, ou `cenarios.md`
muda primeiro, no mesmo PR, com o porquê (docs/fluxo/cenarios.md, "Uma regra que não muda"). Os `limite: true` nunca
mudam por causa de um protocolo.
