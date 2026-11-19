# SQL

O banco (Postgres), em arquivos numerados `NNN_assunto.sql` (`001_perfil.sql`).

- Sempre o próximo número livre.
- **Um arquivo aplicado nunca é editado.** Para corrigir, crie outro.
- Cada arquivo começa com um cabeçalho: o que é, quem usa, se pode rodar de novo. Use `IF NOT EXISTS` e um comentário
  por coluna.
- Dados de saúde são sensíveis: veja o `CLAUDE.md`.

Ainda vazio: a Fase 1 não implementa nada. O rascunho das tabelas está em `docs/fluxo/arquitetura.md`.
