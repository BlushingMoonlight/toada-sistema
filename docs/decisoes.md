# Decisões

Toda decisão do projeto, da mais nova para a mais antiga. O próximo número entra **no topo**. Decisão que muda outra
marca a antiga como "substituída por DEC-NNN". PRs e Issues citam o número.

Próximo número livre: **DEC-006**.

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
