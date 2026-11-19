# boora-sistema

Sistema do **Boora**: documentos, workflows do n8n, SQL e scripts. Repositório privado.

O Boora é um app para quem quer evoluir na academia, com uma IA que age como personal trainer o tempo todo:
musculação, corrida, caminhada e bike, alimentação sem trabalho manual, água e sal ajustados ao dia. O site e o app
ficam no repositório público `BlushingMoonlight/boora` (GitHub Pages).

## Onde está cada coisa

| Pasta | O que tem |
| --- | --- |
| `docs/produto/` | O que é o Boora ([visao.md](docs/produto/visao.md)) |
| `docs/fluxo/` | O esqueleto, sem visual: dados, entrada, árvore, jornadas, IA, motor e arquitetura |
| `docs/pesquisa/` | Design, concorrentes, ciência, técnica, regulação e marca |
| `docs/decisoes.md` | As decisões (`DEC-NNN`) |
| `docs/questoes-abertas.md` | O que falta o Jean decidir |
| `n8n/` | Os workflows do n8n (`NN - Área - Nome`) |
| `sql/` | O banco, em arquivos numerados (`NNN_assunto.sql`) |
| `scripts/` | Scripts de apoio |

## Como se trabalha aqui

Tudo entra por pull request em português, lido pelo revisor e pelo Jean antes do Merge. As regras estão no
[CLAUDE.md](CLAUDE.md). A regra principal: **primeiro o fluxo, depois o design**.

## Fases

1. **Fase 1**: estrutura, pesquisa e esqueleto (agora).
2. **Fase 2**: fluxo e design juntos (layout, UI, UX e UX writing).
3. Depois: o app, o servidor e o banco.
