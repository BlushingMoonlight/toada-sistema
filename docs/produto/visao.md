# Visão do produto

Escrito em 19/11/2026, a partir do que o Jean descreveu. É a referência de "para que serve o Boora". O que ainda não
está decidido fica nas questões do fim.

## Em uma frase

O Boora é um personal trainer com IA que conhece a pessoa a fundo e acompanha o dia dela inteiro: o treino, a comida,
a água e o descanso, para ela evoluir na academia sem trabalho manual.

## Para quem é

Para quem quer evoluir na academia: começar, voltar, ganhar massa, perder gordura ou só ser mais saudável. A pessoa
treina musculação, corre ou caminha, pedala, ou mistura tudo. Ela não quer preencher planilha nem pesar cada grão de
arroz. Quer alguém que diga o que fazer hoje e que perceba quando ela sumiu.

## O que o Boora faz

1. **Conhece a pessoa.** Biotipo, altura, idade, peso, composição corporal, o que ela come hoje, o que pode e o que não
   pode comer, a rotina, os objetivos (ser saudável, ganhar massa, perder gordura etc.). Com isso, estima quanto ela
   gasta por dia e monta metas.
2. **Cobre o treino por completo.** Musculação, corrida ou caminhada e bike: o plano, o registro, a progressão.
3. **Registra a comida sem trabalho.** Foto do prato, e a IA estima as calorias e o que foi comido. Código de barras, e
   o app puxa a tabela nutricional. Água em um toque.
4. **Ajusta o dia.** Em dia de corrida, mais água. Sal antes de treinar quando a pessoa comeu pouco sal. Mais
   carboidrato antes de um treino longo. E assim por diante.
5. **Puxa conversa.** Se a pessoa some do app, o personal manda mensagem perguntando como estão as coisas, sem cobrança.
6. **Mostra a evolução.** Peso, medidas, cargas, distâncias, constância: a pessoa vê que está andando.

## O princípio: completo e simples ao mesmo tempo

- O app **mostra e deixa editar tudo**: cada número, cada meta, cada registro.
- Mas **o centro é o personal**: a pessoa não precisa ir atrás das coisas; o personal traz o que importa hoje.
- O começo é curto (o mínimo para começar, em uns 2 minutos). O resto o personal pergunta aos poucos, nos dias
  seguintes, quando a pergunta faz sentido.
- Cada número que o app calcula diz de onde veio ("estimado pela sua altura, peso e idade") e pode ser corrigido.

## O que o Boora não é

- Não é nutricionista nem profissional de educação física, e não se apresenta assim. Estima, registra, sugere e
  acompanha; quando aparece um sinal de risco (dor no peito, lesão, gravidez, sinais de transtorno alimentar, déficit
  extremo), pausa as metas e indica um profissional. O detalhe está em `docs/pesquisa/regulacao.md`.
- Não promete resultado ("perca 10 kg em 30 dias").
- Não é rede social. O foco é a pessoa e o personal dela.

## Como é feito

- O site é o próprio app, em HTML, usado no celular e no iPad e instalado na Tela de Início (repositório `boora`).
- O servidor é o n8n e o banco é Postgres, no Dokploy da VPS do Jean (DEC-003); os workflows e o SQL ficam no
  repositório `boora-sistema` (DEC-005).
- A Fase 1 desenha o esqueleto e faz a pesquisa. O visual vem na Fase 2.

## Questões abertas para o Jean

1. **Público inicial:** iniciantes, quem já treina, ou os dois desde o começo? Muda o tom e a primeira pergunta.
2. **Foco do lançamento:** tudo junto (treino, corrida, bike, comida, água) ou começar por uma parte e abrir o resto
   depois?
3. **Modelo de negócio:** grátis com assinatura? Teste grátis? Quanto? (Ver `docs/pesquisa/concorrentes.md`.)
4. **Idade mínima:** só maiores de 18 anos no começo? (Ver `docs/pesquisa/regulacao.md`.)
5. **Profissionais por trás:** o Boora vai ter um nutricionista e um profissional de educação física responsáveis, ou
   só a IA com limites claros?
