# Decisões

Toda decisão do projeto, da mais nova para a mais antiga. O próximo número entra **no topo**. Decisão que muda outra
marca a antiga como "substituída por DEC-NNN". PRs e Issues citam o número.

Próximo número livre: **DEC-013**.

## DEC-012 — Idade mínima: 14 anos, com regras próprias de 14 a 17

19/11/2026. Responde a Q-012. O Boora aceita pessoas a partir de **14 anos**. Abaixo de 14, o app não segue e não
guarda nada. De **14 a 17 anos**, a conta fica no **modo adolescente**:

- sem meta de perda de peso e sem déficit calórico; sem peso-alvo; sem fotos do corpo; sem ranking nem comparação;
- as metas de energia usam equações próprias para adolescentes, não as de adultos (ver `docs/fluxo/motor.md`);
- tom e avisos adequados à idade: menos avisos, silêncio à noite mais longo, nada sobre corpo ou peso nas mensagens;
- **ECA Digital** (Lei 15.211/2025 e Decreto 12.880/2026): a configuração padrão é a mais protetiva; há ferramentas
  de supervisão para o responsável; nada de perfilamento para publicidade; contas de até 16 anos ficam vinculadas a
  um responsável legal (o alcance dessa regra fora das redes sociais ainda precisa ser confirmado);
- a idade não fica só na autodeclaração: o método de aferição está em aberto (Q-064).

O detalhe está em `docs/pesquisa/regulacao.md` (seção 5) e nos documentos de `docs/fluxo/`. O revisor recomenda
fortemente levar este ponto ao advogado (Q-006). Decisão do Jean.

## DEC-011 — Profissionais responsáveis: sim, mas o desenho não depende deles

19/11/2026. Responde a Q-005. O Boora vai ter profissionais (nutricionista e profissional de educação física), mas o
desenho não depende deles: a IA faz tudo. Os **limites de segurança e as mensagens de segurança continuam como regra e
texto fixos, conferidos pelo servidor** (`docs/fluxo/motor.md` e `docs/fluxo/ia.md`, seção 7); a IA opera dentro deles
e não os substitui. Decisão do Jean, com a nota do revisor.

## DEC-010 — Escopo: tudo no esqueleto, com a ordem de implementação

19/11/2026. Responde a Q-002. **Tudo** entra no esqueleto completo agora: musculação, corrida e caminhada, bike,
comida por foto, código de barras, texto e voz, água e sal, evolução, avisos e integrações. O fluxo inteiro fica fechado
antes da implementação, sem adaptação depois: nos documentos de fluxo não existe "fica para depois". A implementação vem
por PRs, na ordem marcada em `docs/fluxo/arvore.md` ("Ordem de implementação"); o que não for na primeira entrega fica
desenhado do mesmo jeito. Responde também a Q-025, a Q-026 e a Q-043 (o que entra "no lançamento"): tudo está desenhado,
e a ordem proposta está na árvore. Decisão do Jean.

## DEC-009 — Público: todos, desde o lançamento

19/11/2026. Responde a Q-001. O Boora é para iniciantes, para quem está voltando e para quem já treina, desde o
lançamento. O tom e o nível de detalhe se ajustam pela `experiencia` (ver `docs/fluxo/ia.md`). Decisão do Jean.

## DEC-008 — A IA tem um nome próprio

19/11/2026. Responde a Q-008. A IA do Boora tem um **nome próprio**, ainda a escolher (Q-063; pode virar uma pesquisa
curta de nomes). No que a pessoa lê, ela nunca é apresentada como "personal trainer" nem "treinador"
(`docs/pesquisa/regulacao.md`, seção 8). Nos documentos, "personal" continua como nome de trabalho. Decisão do Jean.

## DEC-007 — O app abre no Hoje; a conversa fica a 1 toque

19/11/2026. Responde a Q-034. A primeira tela é o **Hoje**. A conversa com a IA fica a 1 toque de qualquer tela e não é
uma seção (`docs/fluxo/arvore.md`). Decisão do Jean.

## DEC-006 — Direção de design: Painel do dia, com o tom do Treinador silencioso

19/11/2026. Responde a Q-033. A direção da Fase 2 é o **Painel do dia** (`docs/pesquisa/design.md`, seção 8) com o tom
do **Treinador silencioso**: o Início é o Hoje, a IA aparece em propostas confirmáveis, a conversa fica a 1 toque,
poucos avisos e nenhuma culpa. Decisão do Jean.

## DEC-005 — Ligação do n8n com o GitHub, igual à da RXSync

19/11/2026. Os workflows do n8n e o banco ficam guardados e são publicados por este repositório, do mesmo jeito
que no `rxsync-sistema` (referência: `.github/workflows/backup.yml`, `publicar.yml` e `scripts/backup_n8n.mjs` de
lá). São três peças:

1. **Action "Cópia diária do n8n"**: todo dia, e quando o Claude pede uma cópia nova antes de editar um workflow,
   lê todos os workflows pela API do n8n e grava um arquivo por workflow em `n8n/` (`id`, `name`, `active`, `nodes`,
   `connections`, `settings`), num commit `[backup]` na `main`. Se o n8n devolver a lista vazia, para sem apagar nada.
   Antes de copiar, confere se a última publicação ficou verde, para não gravar uma versão velha por cima de um PR.
2. **Action "Publicar no banco e no n8n"**: no Merge que muda `n8n/` ou `sql/`, confere os arquivos, publica
   primeiro o workflow que aplica os SQL (se mudou), aplica os `sql/` novos em ordem e publica os outros workflows
   alterados. Só lê o repositório.
3. **Workflow "00 - Sistema - Aplicar SQL (GitHub)"** no n8n: recebe cada SQL da Action, confere o token de
   publicação e a prova do GitHub (OIDC) de que o pedido vem da Action rodando na `main`, aplica o arquivo numa
   transação e anota no banco o que já rodou (um arquivo aplicado não roda de novo).

Segredos no GitHub: `N8N_URL`, `N8N_API_KEY` e `DEPLOY_TOKEN`. É implantada junto com o n8n, antes do primeiro
workflow de verdade. O workflow 00 fica com o número 00, e o porteiro passa para o 03 (ver `docs/fluxo/arquitetura.md`).
Pedido do Jean.

## DEC-004 — Fluxo e design são trabalhos separados

19/11/2026. O esqueleto (informações, telas, ações, fluxos e de onde cada dado vem e para onde vai) é escrito sem
nenhum visual. A pesquisa anda em paralelo. Juntar os dois (layout, UI, UX e UX writing) é a Fase 2, que só começa
quando o Jean aprovar a Fase 1. Na Fase 1 não se escreve código do app. Pedido do Jean.

## DEC-003 — Arquitetura inicial

19/11/2026. O app é um site (HTML, JS e CSS) usado no celular e no iPad e instalado na Tela de Início; o repositório
dele é o `boora`. O servidor é o n8n (webhooks) e o banco é Postgres.

**Infraestrutura:** a VPS do Jean na Hostinger, com o **Dokploy**. Lá fica um projeto novo do Boora com o n8n, o
Postgres e o Adminer. O proxy com HTTPS é o Traefik do próprio Dokploy. O Adminer fica desligado quando não está em
uso. Falta conferir em que país está a VPS, por causa da LGPD (Q-061).

**Onde o app é servido:** por enquanto, no GitHub Pages. A pesquisa recomenda servir pelo Dokploy, na mesma VPS, a
partir do próprio repositório `boora` (ver `docs/pesquisa/tecnico.md`). O Jean decide depois (Q-053).

O detalhe e os riscos estão em `docs/pesquisa/tecnico.md` e o rascunho em `docs/fluxo/arquitetura.md`. Pedido do Jean.

## DEC-002 — Dois repositórios

19/11/2026. `BlushingMoonlight/boora-sistema` (privado): documentos, n8n, SQL e scripts; é o único com Issues.
`BlushingMoonlight/boora` (público, GitHub Pages): o site e o app; nada interno, nenhuma senha, token ou dado de
usuário. Pedido do Jean.

## DEC-001 — O nome é Boora

19/11/2026. O nome do app é Boora. A conferência de domínios, marcas e nomes parecidos está em
`docs/pesquisa/marca.md`. Decisão do Jean.
