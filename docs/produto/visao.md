# Visão do produto

Escrito em 19/11/2026, a partir do que o Jean descreveu. É a referência de "para que serve o Toada". O que ainda não
está decidido fica nas questões do fim.

## Em uma frase

O Toada é um acompanhamento com IA, a **Dani** (DEC-041), que conhece a pessoa a fundo e acompanha o dia dela inteiro: o treino, a comida,
a água e o descanso, para ela evoluir na academia sem trabalho manual.

## Para quem é

Para quem quer evoluir na academia: começar, voltar, ganhar massa, perder gordura ou só ser mais saudável. **Os amigos
do Jean, por convite** (DEC-150, DEC-203): iniciantes, quem está voltando e quem já treina (DEC-009). O Toada não é
vendido nem lançado: fica no endereço do GitHub Pages, sem marca, sem @ e sem domínio. A partir de **14 anos**; de 14 a 17,
com o modo adolescente, sem perda de peso nem déficit (DEC-012). A pessoa
treina musculação, corre ou caminha, pedala, ou mistura tudo. Ela não quer preencher planilha nem pesar cada grão de
arroz. Quer alguém que diga o que fazer hoje e que perceba quando ela sumiu.

## O que o Toada faz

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

## O que o Toada não é

- Não é nutricionista nem profissional de educação física, e não se apresenta assim. O Toada vai ter profissionais
  por trás, mas a IA faz tudo dentro de limites e mensagens de segurança fixos (DEC-011). Estima, registra, sugere e
  acompanha; quando aparece um sinal de risco (dor no peito, lesão, gravidez, sinais de transtorno alimentar, déficit
  extremo), pausa as metas e indica um profissional. O detalhe está em `docs/pesquisa/regulacao.md`.
- Não promete resultado ("perca 10 kg em 30 dias").
- Não é rede social: não tem recurso social, nem treinar junto, nem ranking (DEC-017). O foco é a pessoa e a IA dela.

## Gratuito e só por convite

- O Toada é **gratuito**, sem assinatura, preço nem plano pago (DEC-150). É **só por convite:** quem chega pelo site
  toca em "Pedir para entrar"; o Jean aceita ou recusa no administrador; aceita, a pessoa recebe o e-mail e entra
  pelo começo do app. O desenho está em `docs/fluxo/acesso.md`.
- Um site público de apresentação diz tudo o que o Toada faz, para quem, como funciona e por quê, sem preço (DEC-151).

## Como é feito

- O app é em HTML, usado no celular e no iPad e instalado na Tela de Início (repositório `toada`).
- O app fica no GitHub Pages (DEC-015). O servidor é o n8n, no Dokploy da VPS do Jean (DEC-003), e o banco é o Postgres do mesmo projeto no Dokploy (DEC-110); os workflows e o SQL ficam no
  repositório `toada-sistema` (DEC-005).
- A Fase 1 desenha o esqueleto **completo**: tudo o que o Toada faz fica desenhado agora, com a ordem de
  implementação (DEC-010). O visual vem na Fase 2, na direção "Painel do dia" com o tom do "Treinador silencioso"
  (DEC-006).

## Questões abertas para o Jean

1. ~~Público inicial~~ → todos os níveis (DEC-009), só os amigos do Jean, por convite (DEC-203).
2. ~~Foco do lançamento~~ → tudo no esqueleto, com a ordem de implementação (DEC-010); não há lançamento (DEC-203).
3. ~~Modelo de negócio~~ → gratuito e só por convite (DEC-150, substitui a DEC-013).
4. ~~Idade mínima~~ → 14 anos, com o modo adolescente de 14 a 17 (DEC-012).
5. ~~Profissionais por trás~~ → sim, sem o desenho depender deles (DEC-011).
