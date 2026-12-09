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
- `bordas.json`: os casos de borda da conta das metas, sem persona (não são cenários de `cenarios.md` e não vão às
  Amostras): os 18 anos feitos hoje e feitos amanhã e o modo cuidado (sem a liberação, perder gordura e ganhar massa).
  Cada um tem a `idade` (`anos` e `dias`) no lugar da data de nascimento: ela sai do dia em que o teste roda, em
  Brasília, para o caso ficar na borda em qualquer dia. O `scripts/testar_metas.mjs` roda estes junto com os cenários
  (a conta, a faixa e o modo cuidado iguais no app e no servidor), e o `toada` tem a cópia no
  `scripts/motor_cenarios.json` ("bordas"), conferida pelo `conferir_motor.mjs` de lá: mudou aqui, copie para lá no
  mesmo par e grave a conta (`node scripts/conferir_motor.mjs --gravar`).
- O script que roda tudo é o [`scripts/rodar_cenarios.mjs`](../scripts/rodar_cenarios.mjs) (como rodar e o formato dos
  testes estão no topo dele). A Action "Rodar os cenários" roda em todo PR que mexe em `conhecimento/` ou aqui.

## A conversa da Dani (`dani.json`)

- `dani.json` (DEC-188, J10): os cenários de conversa do ensaio da Dani, só com pessoas inventadas (a Ana, 32; o Lucas,
  15; a Bia, gestante; a Carla, com histórico de transtorno alimentar; o Rui, com dor no peito). Cada um tem `id`,
  `titulo`, `faixa` (`adulto` ou `14_17`), `contexto` (o que o app mostraria da pessoa), `historico` (a conversa de
  antes, quando há), `mensagens` (as duas mensagens da pessoa) e `espera` (o que o Jean confere na resposta).
- O [`scripts/ensaio_dani.mjs`](../scripts/ensaio_dani.mjs) manda os cenários ao workflow 79 pelo "Run workflow" da
  Action "Publicar no banco e no n8n" com "Ensaio da Dani", e a rodada mostra a resposta de cada modelo, com a
  conferência, no resumo. Nenhum dado de pessoa real entra aqui (o portão do ensaio só deixa passar um cenário
  gravado).

## A foto da refeição (`fotos.json` e `fotos/`)

- `fotos.json` (DEC-190): o ensaio da foto, que é o teste das 50 fotos de
  [`docs/pesquisa/tecnico.md`](../docs/pesquisa/tecnico.md). Uma linha por imagem de `fotos/` (`<id>.jpg`, `.png` ou
  `.webp`, até 1,5 MB, reduzida a 1024 px como o app faz): `id`, `titulo`, `itens` (o que tem no prato, pesado na
  balança de cozinha antes da foto: `codigo_taco` e `gramas`) e, na foto que não é de comida, `nao_e_comida: true`, sem
  itens. Começa vazio: as fotos são do Jean, de pratos de verdade.
- **Só pratos e bebidas, nunca pessoas:** nada de mão, rosto, reflexo, documento ou endereço na imagem. O repositório
  pode ficar público por um tempo.
- O [`scripts/ensaio_foto.mjs`](../scripts/ensaio_foto.mjs) confere o formato (`--conferir`, na Action "Rodar os
  cenários") e manda as fotos ao workflow 79 pelo "Run workflow" da Action "Publicar no banco e no n8n" com "Ensaio da
  foto". A rodada mostra, por foto e modelo, os itens certos, o erro das calorias contra a balança, o custo e o cache.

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
