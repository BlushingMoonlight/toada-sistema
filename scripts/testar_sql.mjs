// Testa o SQL num Postgres de verdade (Action "Testar o SQL", DEC-172): cria um banco vazio, aplica todos os sql/NNN_*.sql
// em ordem, como o usuário toada_n8n (o mesmo dono da produção, DEC-110), e roda cada testes/sql/*.sql numa transação que
// volta atrás no fim. Um ASSERT que falha para tudo, com a mensagem.
// Uso: node scripts/testar_sql.mjs (lê PGHOST, PGPORT, PGUSER e PGPASSWORD do ambiente; o PGUSER precisa poder criar
// banco e papel). Nunca rode contra o banco de produção: o script apaga e recria o banco "toada_teste".
import fs from 'node:fs'; import path from 'node:path'; import { execFileSync } from 'node:child_process';

const BANCO = 'toada_teste';
// Os avisos (NOTICE) dos próprios arquivos ficam de fora; os dos testes ("ok: ...") aparecem.
const psql = (banco, args, avisos = false) => execFileSync('psql', ['-X', '-q', '-v', 'ON_ERROR_STOP=1', '-d', banco, ...args],
  { stdio: ['ignore', 'inherit', 'inherit'], env: { ...process.env, PGOPTIONS: avisos ? '' : '-c client_min_messages=warning' } });
try {
  psql('postgres', ['-c', `DROP DATABASE IF EXISTS ${BANCO}`,
    // O toada_n8n é o dono, como na produção; o anon e o authenticated são citados pelo REVOKE do sql/001 (da época do
    // Supabase) e existem no banco de produção, sem login nem permissão.
    '-c', "DO $$ DECLARE r text; BEGIN FOREACH r IN ARRAY ARRAY['toada_n8n', 'anon', 'authenticated'] LOOP IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = r) THEN EXECUTE format('CREATE ROLE %I', r); END IF; END LOOP; END $$",
    '-c', `CREATE DATABASE ${BANCO} OWNER toada_n8n`]);
  psql(BANCO, ['-c', 'CREATE SCHEMA toada AUTHORIZATION toada_n8n']);
  const sqls = fs.readdirSync('sql').filter(f => /^\d{3}_[a-z0-9_]+\.sql$/.test(f)).sort();
  for (const f of sqls) { psql(BANCO, ['-1', '-c', 'SET ROLE toada_n8n', '-f', path.join('sql', f)]); console.log(`• ${f} aplicado`); }
  const testes = fs.existsSync('testes/sql') ? fs.readdirSync('testes/sql').filter(f => f.endsWith('.sql')).sort() : [];
  if (!testes.length) { console.log('::error::Nenhum teste em testes/sql/.'); process.exit(1); }
  for (const f of testes) { psql(BANCO, ['-c', 'BEGIN', '-f', path.join('testes/sql', f), '-c', 'ROLLBACK'], true); console.log(`✓ ${f}`); }
} catch (e) { console.log(`::error::O teste do SQL falhou (veja a mensagem acima).`); process.exit(1); }
console.log('O SQL passou em todos os testes.');
