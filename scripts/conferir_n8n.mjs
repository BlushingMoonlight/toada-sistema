// Confere os arquivos de n8n/ e de sql/ antes de publicar (Action "Conferir n8n e SQL" em todo PR que mexe neles, e a
// "Publicar no banco e no n8n" antes de publicar). Sai com código 1 se algo não bate.
// Uso: node scripts/conferir_n8n.mjs
// O que confere:
//   n8n/: o nome "NN - Área - Nome" e o arquivo com o mesmo nome; "não guardar execuções que dão certo"
//   (saveDataSuccessExecution: none); nunca "Available in MCP"; o 01 como workflow de erro (menos no próprio 01); nenhum
//   nó com cara de segredo (token, senha ou chave escritos no arquivo); toda credencial com nome.
//   sql/: o nome NNN_assunto.sql, sem número repetido nem pulado; o cabeçalho (o que é, quem usa, pode rodar de novo);
//   os dois SET LOCAL do começo; nenhum BEGIN/COMMIT; nenhum $1, $2... (o primeiro arquivo vai direto ao banco).
import fs from 'node:fs'; import path from 'node:path';

const erros = [];
const erro = (onde, msg) => erros.push(`${onde}: ${msg}`);
const ERRO_DE_TODOS = 'nome:01 - Sistema - Falhas';

for (const f of fs.existsSync('n8n') ? fs.readdirSync('n8n').filter(x => x.endsWith('.json')).sort() : []) {
  let w; try { w = JSON.parse(fs.readFileSync(path.join('n8n', f), 'utf8')); } catch (e) { erro(f, 'JSON inválido'); continue; }
  if (!/^\d{2} - [A-ZÁÉÍÓÚÂÊÔÃÕÇ][^-]* - .+$/.test(w.name || '')) erro(f, `nome fora do padrão "NN - Área - Nome": "${w.name}"`);
  if (f !== String(w.name).replace(/[\/\\:*?"<>|]/g, '_') + '.json') erro(f, `o arquivo não tem o nome do workflow ("${w.name}")`);
  const s = w.settings || {};
  if (s.saveDataSuccessExecution !== 'none') erro(f, 'precisa de "não guardar execuções que dão certo" (saveDataSuccessExecution: none)');
  if (s.availableInMCP === true) erro(f, 'não pode ter "Available in MCP"');
  const ehErro = /^01 - /.test(w.name || '');
  if (!ehErro && !s.errorWorkflow) erro(f, `sem workflow de erro (errorWorkflow: "${ERRO_DE_TODOS}")`);
  if (ehErro && s.errorWorkflow) erro(f, 'o 01 não aponta para si mesmo como workflow de erro');
  for (const n of w.nodes || []) {
    for (const [tipo, c] of Object.entries(n.credentials || {})) if (!c || !c.name) erro(f, `o nó "${n.name}" usa uma credencial ${tipo} sem nome`);
    const txt = JSON.stringify(n.parameters || {});
    if (/(sk-[A-Za-z0-9]{20,}|ghp_[A-Za-z0-9]{20,}|eyJ[A-Za-z0-9_-]{20,}\.[A-Za-z0-9_-]{20,}|password["']?\s*[:=]\s*["'][^"']{6,})/i.test(txt)) erro(f, `o nó "${n.name}" parece ter um segredo escrito`);
  }
}

const sqls = fs.existsSync('sql') ? fs.readdirSync('sql').filter(x => x.endsWith('.sql')).sort() : [];
sqls.forEach((f, i) => {
  if (!/^\d{3}_[a-z0-9_]+\.sql$/.test(f)) { erro(f, 'nome fora do padrão NNN_assunto.sql'); return; }
  if (Number(f.slice(0, 3)) !== i + 1) erro(f, `número fora de ordem (esperado ${String(i + 1).padStart(3, '0')})`);
  const t = fs.readFileSync(path.join('sql', f), 'utf8');
  const cab = t.split('\n').slice(0, 15).join('\n');
  for (const [r, o] of [[/O que é:/, 'o que é'], [/Quem usa:/, 'quem usa'], [/Pode rodar de novo:/, 'se pode rodar de novo']]) if (!r.test(cab)) erro(f, `o cabeçalho não diz ${o}`);
  const comandos = t.split('\n').filter(l => l.trim() && !l.trim().startsWith('--'));
  if (!/^SET LOCAL lock_timeout/i.test(comandos[0] || '') || !/^SET LOCAL statement_timeout/i.test(comandos[1] || '')) erro(f, 'os dois primeiros comandos são SET LOCAL lock_timeout e SET LOCAL statement_timeout');
  if (/^\s*(BEGIN|COMMIT)\s*;/im.test(t)) erro(f, 'sem BEGIN/COMMIT: o arquivo já roda numa transação');
  if (/\$\d/.test(t.replace(/--.*$/gm, ''))) erro(f, 'tem $1, $2...: use parâmetros com nome dentro das funções');
});

if (erros.length) { for (const e of erros) console.log('::error::' + e); console.log(`\n${erros.length} problema(s).`); process.exit(1); }
console.log(`OK n8n e SQL conferidos: ${fs.existsSync('n8n') ? fs.readdirSync('n8n').filter(x => x.endsWith('.json')).length : 0} workflow(s), ${sqls.length} arquivo(s) SQL.`);
