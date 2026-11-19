# Visão do produto

Escrito em 19/11/2026, a partir do que o Jean descreveu. É a referência de "para que serve o Boora". O que ainda não
está decidido fica nas questões do fim.

## Em uma frase

O Boora é um acompanhamento com IA (um personal, no nome de trabalho; para o público, a IA tem um nome próprio,
DEC-008) que conhece a pessoa a fundo e acompanha o dia dela inteiro: o treino, a comida,
a água e o descanso, para ela evoluir na academia sem trabalho manual.

## Para quem é

Para quem quer evoluir na academia: começar, voltar, ganhar massa, perder gordura ou só ser mais saudável. **Todos
desde o lançamento**: iniciantes, quem está voltando e quem já treina (DEC-009). A partir de **14 anos**; de 14 a 17,
com o modo adolescente, sem perda de peso nem déficit (DEC-012). A pessoa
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

- Não é nutricionista nem profissional de educação física, e não se apresenta assim. O Boora vai ter profissionais
  por trás, mas a IA faz tudo dentro de limites e mensagens de segurança fixos (DEC-011). Estima, registra, sugere e
  acompanha; quando aparece um sinal de risco (dor no peito, lesão, gravidez, sinais de transtorno alimentar, déficit
  extremo), pausa as metas e indica um profissional. O detalhe está em `docs/pesquisa/regulacao.md`.
- Não promete resultado ("perca 10 kg em 30 dias").
- Não é rede social: não tem recurso social, nem treinar junto, nem ranking (DEC-017). O foco é a pessoa e a IA dela.

## Como se paga

- Assinatura com **teste grátis de 7 dias**, tudo liberado no teste: **R$ 19,90 por mês** ou **R$ 149,90 por ano**
  (DEC-013), cobrada pelo **Asaas** com Pix ou cartão recorrente (DEC-014). De 14 a 17 anos, quem paga é o
  responsável (DEC-024). O desenho está em `docs/fluxo/assinatura.md`.
- Sem página de venda: o site abre direto no começo do app (DEC-023).

## Como é feito

- O site é o próprio app, em HTML, usado no celular e no iPad e instalado na Tela de Início (repositório `boora`).
- O app fica no GitHub Pages (DEC-015). O servidor é o n8n e o banco é Postgres, no Dokploy da VPS do Jean (DEC-003); os workflows e o SQL ficam no
  repositório `boora-sistema` (DEC-005).
- A Fase 1 desenha o esqueleto **completo**: tudo o que o Boora faz fica desenhado agora, com a ordem de
  implementação (DEC-010). O visual vem na Fase 2, na direção "Painel do dia" com o tom do "Treinador silencioso"
  (DEC-006).

## Questões abertas para o Jean

1. ~~Público inicial~~ → todos desde o lançamento (DEC-009).
2. ~~Foco do lançamento~~ → tudo no esqueleto, com a ordem de implementação (DEC-010).
3. ~~Modelo de negócio~~ → assinatura com teste de 7 dias, R$ 19,90/mês ou R$ 149,90/ano (DEC-013).
4. ~~Idade mínima~~ → 14 anos, com o modo adolescente de 14 a 17 (DEC-012).
5. ~~Profissionais por trás~~ → sim, sem o desenho depender deles (DEC-011).
