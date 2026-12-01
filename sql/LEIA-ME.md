# SQL

O banco (o Postgres do Supabase, DEC-093), em arquivos numerados `NNN_assunto.sql` (`001_sistema.sql`). As tabelas do
app ficam no esquema `toada`, nunca no `public` (DEC-098, DEC-104). O usuário do n8n é o dono do esquema e aplica os
arquivos pelo workflow 00 (DEC-101).

- Sempre o próximo número livre.
- **Um arquivo aplicado nunca é editado.** Para corrigir, crie outro.
- Cada arquivo começa com um cabeçalho: o que é, quem usa, se pode rodar de novo. Use `IF NOT EXISTS` e um comentário
  por coluna.
- Os dois primeiros comandos são `SET LOCAL lock_timeout = '5s';` e `SET LOCAL statement_timeout = '60s';`: o arquivo
  falha rápido em vez de travar o banco.
- Sem `BEGIN`/`COMMIT`: o arquivo inteiro já roda numa transação (a Action tira os que sobrarem).
- Nada de `$1`, `$2`... fora de um corpo de função com nome nos parâmetros: o arquivo roda pelo `EXECUTE` da
  `toada.aplicar_sql`, que não recebe parâmetros. Use `$fn$` para o corpo das funções.
- Dados de saúde são sensíveis: veja o `CLAUDE.md`.

## Como um arquivo chega ao banco (DEC-005, DEC-106)

```mermaid
flowchart LR
    M["Merge na main<br/>com sql/ novo"] --> A["Action: Publicar no banco e no n8n"]
    A -->|"o token e a prova do GitHub"| W["Workflow 00<br/>Aplicar SQL (GitHub)"]
    W --> F["toada.aplicar_sql<br/>uma transação, uma vez só"]
    F --> T[("toada.sql_aplicados")]
```

1. No Merge, a Action manda ao 00, em ordem, cada arquivo que ainda não está em `toada.sql_aplicados`, com o resumo
   (SHA-256) do texto.
2. O 00 confere o token (a credencial "Token do deploy (GitHub)") e a prova do GitHub (OIDC) de que o pedido vem da
   Action na `main`, e chama `toada.aplicar_sql`: o arquivo roda inteiro ou nada, e fica anotado.
3. Arquivo já aplicado não roda de novo. Se ele mudou depois de aplicado, a Action avisa (amarelo) e não roda.
4. O limite de tempo de cada arquivo é de 60 segundos (o `SET LOCAL statement_timeout` do nó "Aplicar no banco" do 00);
   o `lock_timeout` do próprio arquivo também vale.

**O primeiro arquivo (DEC-107):** o `001_sistema.sql` cria a própria `toada.aplicar_sql`. Enquanto ela não existe, o
00 aceita só o `001_sistema.sql`: primeiro cria só a `toada.sql_aplicados` e a `toada.aplicar_sql`, com o mesmo texto
deste arquivo (nó "Criar o aplicador"; o `scripts/conferir_n8n.mjs` confere que o texto é igual), e depois manda o 001
por ela, como todos os outros. O 001 pode rodar de novo sem estragar nada. Se o 001 falhar, a `sql_aplicados` (vazia)
e a `aplicar_sql` podem ficar no banco: é esperado, e a próxima publicação manda o 001 de novo pela `aplicar_sql`.

**O SQL nunca vai dentro do texto da consulta por expressão** (DEC-107): o nó Postgres do n8n troca a expressão pelo
valor com o `String.replace` do JavaScript, e um `$'` do SQL (o fim de uma regex, por exemplo) some. O SQL vai sempre
como parâmetro (`$1`, `$2`... nas "Query Parameters"), e o conferidor barra consulta montada por expressão.

## Passo zero: o usuário e o esquema (feito em 01/12/2026, fora dos `sql/`)

O workflow 00 precisa de um usuário para entrar no banco antes de existir qualquer arquivo aplicado. Por isso o usuário
`toada_n8n` e o esquema `toada` foram criados pelo orquestrador, direto no projeto `toada` do Supabase (São Paulo,
plano grátis, DEC-095), com o usuário `postgres`. O SQL abaixo é o que rodou (conferido pelo orquestrador; os `ALTER DEFAULT PRIVILEGES` rodaram logo depois, no mesmo dia), e dá o resultado conferido no banco
(o dono do esquema, o `search_path` e nenhuma permissão para `anon`, `authenticated` e `PUBLIC`), com a senha trocada
por `<senha>`: a senha fica só na credencial "Banco do Toada (Supabase)" do n8n.

```sql
-- O usuário do n8n: não é o postgres nem o dono do projeto (DEC-101).
CREATE ROLE toada_n8n LOGIN PASSWORD '<senha>' NOSUPERUSER NOCREATEDB NOCREATEROLE;
-- O postgres do Supabase não é superusuário: precisa ser membro do toada_n8n para criar o esquema com ele como dono.
GRANT toada_n8n TO postgres;
-- O esquema do app, com o toada_n8n como dono (DEC-098, DEC-101, DEC-104).
CREATE SCHEMA toada AUTHORIZATION toada_n8n;
ALTER ROLE toada_n8n SET search_path = toada, public;
-- Ninguém de fora no esquema: o app só chega ao banco pelo n8n (DEC-098).
REVOKE ALL ON SCHEMA toada FROM PUBLIC, anon, authenticated;
ALTER DEFAULT PRIVILEGES FOR ROLE toada_n8n IN SCHEMA toada REVOKE ALL ON TABLES FROM PUBLIC, anon, authenticated;
ALTER DEFAULT PRIVILEGES FOR ROLE toada_n8n IN SCHEMA toada REVOKE ALL ON SEQUENCES FROM PUBLIC, anon, authenticated;
ALTER DEFAULT PRIVILEGES FOR ROLE toada_n8n IN SCHEMA toada REVOKE ALL ON FUNCTIONS FROM anon, authenticated;
-- O EXECUTE para PUBLIC é um padrão global: só sai sem o IN SCHEMA (o 001_sistema.sql repete isto como toada_n8n).
ALTER DEFAULT PRIVILEGES FOR ROLE toada_n8n REVOKE EXECUTE ON FUNCTIONS FROM PUBLIC;
```

E no painel do Supabase (não é SQL): a "Data API" desligada ("Enable Data API" desligado, DEC-098).

O n8n entra pelo pooler em modo sessão (DEC-098), com o usuário `toada_n8n.uswkzmlrlhialtynklfw` (o nome do usuário
seguido do código do projeto), porta 5432 e SSL.

## Os arquivos

| Arquivo | O que cria |
| --- | --- |
| [001_sistema.sql](001_sistema.sql) | `sql_aplicados`, `estado_workflows`, `falhas`, `textos_fixos` e as funções dos workflows 00 a 03 (`aplicar_sql`, `registrar_falha`, `marcar_rodada`, `limpeza_diaria`, `porteiro`) |
| [002_falha_webcrypto_resolvida.sql](002_falha_webcrypto_resolvida.sql) | Nenhuma tabela: marca como resolvida a falha "prova_nao_conferida:sem_webcrypto" do primeiro deploy (DEC-108) |

O rascunho das outras tabelas está em `docs/fluxo/arquitetura.md`. A próxima é a `002_conta.sql` (entrega 1, item 2),
que também troca a `toada.porteiro` pela que confere a sessão e acrescenta à `toada.limpeza_diaria` as sessões vencidas
e os códigos usados.
