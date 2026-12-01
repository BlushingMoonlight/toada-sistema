# toada-sistema

Sistema do **Toada**: documentos, workflows do n8n, SQL e scripts. Repositório privado.

O Toada é um app para quem quer evoluir na academia, com uma IA que age como personal trainer o tempo todo:
musculação, corrida, caminhada e bike, alimentação sem trabalho manual, água e sal ajustados ao dia. O site e o app
ficam no repositório público `BlushingMoonlight/toada` (GitHub Pages).

## Onde está cada coisa

| Pasta | O que tem |
| --- | --- |
| `docs/produto/` | O que é o Toada ([visao.md](docs/produto/visao.md)) |
| `docs/fluxo/` | O esqueleto, sem visual: dados, entrada, árvore, jornadas, IA, motor e arquitetura |
| `docs/pesquisa/` | Design, concorrentes, ciência, técnica, regulação e marca |
| `docs/decisoes.md` | As decisões (`DEC-NNN`) |
| `docs/questoes-abertas.md` | O que falta o Jean decidir |
| `n8n/` | Os workflows do n8n (`NN - Área - Nome`) |
| `sql/` | O banco, em arquivos numerados (`NNN_assunto.sql`) |
| `scripts/` | Scripts de apoio |

## Como se trabalha aqui

Tudo entra por pull request em português, lido por um revisor independente. O Merge é do orquestrador (a sessão do
`saas-standards`), com a CI verde (DEC-094). As regras estão no [CLAUDE.md](CLAUDE.md), que começa pelo bloco do
`saas-standards`. A regra principal: **primeiro o fluxo, depois o design**.

## Fases

1. **Fase 1** (fechada): estrutura, pesquisa e esqueleto.
2. **Fase 2** (fechada, DEC-092): fluxo e design juntos (layout, UI, UX e UX writing).
3. **Fase 3** (a próxima): o app, o servidor (n8n) e o banco (o Postgres do Dokploy, DEC-110), pelo
   [plano](docs/fase3/plano.md).
