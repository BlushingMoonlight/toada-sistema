# Decisões

Toda decisão do projeto, da mais nova para a mais antiga. O próximo número entra **no topo**. Decisão que muda outra
marca a antiga como "substituída por DEC-NNN". PRs e Issues citam o número.

Próximo número livre: **DEC-005**.

## DEC-004 — Fluxo e design são trabalhos separados

19/11/2026. O esqueleto (informações, telas, ações, fluxos e de onde cada dado vem e para onde vai) é escrito sem
nenhum visual. A pesquisa anda em paralelo. Juntar os dois (layout, UI, UX e UX writing) é a Fase 2, que só começa
quando o Jean aprovar a Fase 1. Na Fase 1 não se escreve código do app. Pedido do Jean.

## DEC-003 — Arquitetura inicial

19/11/2026. O site, que no começo é o próprio app em HTML, fica no GitHub Pages (`boora`). O servidor é o n8n
(webhooks) e o banco é Postgres. O detalhe e os riscos estão em `docs/pesquisa/tecnico.md`. Pedido do Jean.

## DEC-002 — Dois repositórios

19/11/2026. `BlushingMoonlight/boora-sistema` (privado): documentos, n8n, SQL e scripts; é o único com Issues.
`BlushingMoonlight/boora` (público, GitHub Pages): o site e o app; nada interno, nenhuma senha, token ou dado de
usuário. Pedido do Jean.

## DEC-001 — O nome é Boora

19/11/2026. O nome do app é Boora. A conferência de domínios, marcas e nomes parecidos está em
`docs/pesquisa/marca.md`. Decisão do Jean.
