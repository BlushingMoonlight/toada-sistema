# SQL

O banco (o Postgres do Supabase, DEC-093), em arquivos numerados `NNN_assunto.sql` (`001_perfil.sql`). As tabelas do
app ficam no esquema `boora`, nunca no `public` (DEC-098). O usuário do n8n é o dono do esquema e aplica os arquivos
pelo workflow 00 (DEC-101).

- Sempre o próximo número livre.
- **Um arquivo aplicado nunca é editado.** Para corrigir, crie outro.
- Cada arquivo começa com um cabeçalho: o que é, quem usa, se pode rodar de novo. Use `IF NOT EXISTS` e um comentário
  por coluna.
- Dados de saúde são sensíveis: veja o `CLAUDE.md`.

Ainda vazio: o primeiro arquivo (`001_sistema.sql`) vem na entrega 1 da Fase 3 (`docs/fase3/plano.md`). No Merge, a
Action "Publicar no banco e no n8n" manda os arquivos novos ao workflow 00, que os aplica no banco (DEC-005). O
rascunho das tabelas está em `docs/fluxo/arquitetura.md`.
