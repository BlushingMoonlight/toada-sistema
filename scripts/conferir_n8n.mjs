// Confere os arquivos de n8n/ e de sql/ antes de publicar (Action "Conferir n8n e SQL" em todo PR que mexe neles, e a
// "Publicar no banco e no n8n" antes de publicar). Sai com código 1 se algo não bate.
// Uso: node scripts/conferir_n8n.mjs
// O que confere:
//   n8n/: o nome "NN - Área - Nome" e o arquivo com o mesmo nome; "não guardar execuções que dão certo"
//   (saveDataSuccessExecution: none); o fuso de Brasília no próprio workflow (timezone: America/Sao_Paulo, DEC-123: vale
//   com ou sem o GENERIC_TIMEZONE do n8n); nunca "Available in MCP"; o 01 como workflow de erro (menos no próprio 01); nenhum
//   nó com cara de segredo (token, senha ou chave escritos no arquivo); toda credencial com o nome e o id de
//   scripts/credenciais.json e só no serviço dela (DEC-163); nenhum nó Postgres
//   com a consulta vinda de expressão (o n8n troca a expressão com String.replace e estraga o SQL; os valores vão nos
//   parâmetros, DEC-107); o "Criar o aplicador" do 00 com o mesmo texto do sql/001_sistema.sql; o "Conferir origem"
//   do 04 igual ao do 00, menos o destino da prova e o comentário do começo (DEC-124); todo e-mail pelo Resend que não
//   sai chega a um registro para o administrador, sem filtro pelo código HTTP (DEC-018, DEC-162); nenhum nó que fala com
//   a IA (a Anthropic) sem passar antes pelo portão toada.exigir_ia, e nenhum sinal da OpenAI (scripts/trava_ia.mjs,
//   DEC-172, DEC-186); nenhum nó Postgres cuja saída
//   de erro vá direto a uma resposta ao app: o erro do banco passa antes pelo registro da falha (DEC-189).
//   sql/: o nome NNN_assunto.sql, sem número repetido nem pulado; o cabeçalho (o que é, quem usa, pode rodar de novo);
//   os dois SET LOCAL do começo; nenhum BEGIN/COMMIT; nenhum $1, $2... (o arquivo roda pelo EXECUTE da toada.aplicar_sql,
//   sem parâmetros).
import fs from 'node:fs'; import path from 'node:path';
import { chamadasSemPortao, recursosGuardados, sinaisOpenAi } from './trava_ia.mjs';

const erros = [];
const erro = (onde, msg) => erros.push(`${onde}: ${msg}`);
const ERRO_DE_TODOS = 'nome:01 - Sistema - Falhas';

// Toda credencial pelo nome E pelo id de scripts/credenciais.json, e só no serviço dela (DEC-163). Sem o id, o n8n liga
// o nó à primeira credencial do mesmo tipo: o 16 mandou o "Token do deploy (GitHub)" ao Resend assim.
const CREDENCIAIS = JSON.parse(fs.readFileSync('scripts/credenciais.json', 'utf8')).credenciais;
// A credencial "pendente" (ainda não criada no n8n, o id "pendente" em scripts/credenciais.json, DEC-188) só vale num
// workflow desligado (active: false), com um aviso; o portão do ensaio (toada.exigir_ia com o cenário) só no 79.
const avisos = [];
function credencialCerta(f, n, tipo, c, w) {
  if (!c || !c.name) return erro(f, `o nó "${n.name}" usa uma credencial ${tipo} sem nome`);
  const conhecida = CREDENCIAIS.find(x => x.nome === c.name);
  if (!conhecida) return erro(f, `o nó "${n.name}" usa a credencial "${c.name}", que não está em scripts/credenciais.json`);
  if (conhecida.tipo !== tipo) return erro(f, `o nó "${n.name}" usa "${c.name}" como ${tipo}, mas ela é ${conhecida.tipo}`);
  if (!c.id) return erro(f, `o nó "${n.name}" cita "${c.name}" sem o id: o n8n pode ligar outra credencial do mesmo tipo (DEC-163)`);
  if (c.id !== conhecida.id) return erro(f, `o nó "${n.name}" cita "${c.name}" com um id que não é o da lista (scripts/credenciais.json)`);
  // A credencial que o Jean ainda não criou no n8n (DEC-188): o workflow fica desligado e a publicação o pula.
  if (conhecida.pendente) {
    if (w.active !== false) return erro(f, `o nó "${n.name}" usa "${c.name}", que ainda não existe no n8n (id "pendente" em scripts/credenciais.json): o workflow precisa ficar desligado (active: false) até o id de verdade entrar (DEC-188)`);
    if (!avisos.includes(f)) avisos.push(f);
  }
  const t = String(n.type || '');
  let onde = '';
  if (t === 'n8n-nodes-base.webhook') onde = 'webhook';
  else if (t === 'n8n-nodes-base.postgres') onde = 'postgres';
  else if (t === 'n8n-nodes-base.httpRequest') {
    const url = String(n.parameters?.url || '');
    const m = url.match(/^=?https:\/\/([a-z0-9.-]+)(\/|$)/i);
    onde = m ? 'http:' + m[1].toLowerCase() : 'http:(endereço por expressão)';
  } else onde = t;
  if (!(conhecida.onde || []).includes(onde)) erro(f, `o nó "${n.name}" usa "${c.name}" em ${onde}; ela só vale em ${(conhecida.onde || []).join(', ')} (DEC-163)`);
}

// Todo envio pelo Resend avisa o administrador quando não sai (DEC-018): o nó segue pela saída de erro, e todo caminho
// de falha (a saída de erro e o "não" do "O e-mail saiu?") chega a um registro, sem filtro pelo código HTTP. Um 401 da
// chave ou um 403 do domínio é uma recusa e precisa aparecer (o 16 escondia a recusa 4xx, DEC-162).
const REGISTRA = /registrar_falha|admin_aviso_nao_saiu|admin_aceite_nao_saiu/;
function emailNaoSaiu(f, w, n) {
  const by = Object.fromEntries((w.nodes || []).map(x => [x.name, x]));
  const saidas = (nome, i) => (((w.connections || {})[nome]?.main || [])[i] || []).map(c => c.node).filter(x => by[x]);
  const chega = (nome, vistos) => {
    if (REGISTRA.test(JSON.stringify(by[nome].parameters || {}))) return true;
    if (vistos.has(nome)) return true;
    vistos.add(nome);
    const qtas = by[nome].type === 'n8n-nodes-base.if' ? 2 : Math.max(((w.connections || {})[nome]?.main || []).length, 1);
    for (let i = 0; i < qtas; i++) {
      const d = saidas(nome, i);
      if (!d.length || !d.every(x => chega(x, new Set(vistos)))) return false;
    }
    return true;
  };
  if (n.onError !== 'continueErrorOutput') { erro(f, `o nó "${n.name}" manda e-mail sem a saída de erro (onError: continueErrorOutput)`); return; }
  // O "O e-mail saiu?" pode vir direto ou depois de nós de código ("Ver a resposta do Resend"): o "não" dele é falha.
  const ifs = []; const fila = [...saidas(n.name, 0)]; const vistos = new Set();
  while (fila.length) {
    const x = fila.shift(); if (vistos.has(x)) continue; vistos.add(x);
    if (by[x].type === 'n8n-nodes-base.if') ifs.push(x);
    else if (by[x].type === 'n8n-nodes-base.code') fila.push(...saidas(x, 0));
  }
  const inicio = [...saidas(n.name, 1), ...ifs.flatMap(x => saidas(x, 1))];
  if (!inicio.length || !inicio.every(x => chega(x, new Set())))
    erro(f, `o nó "${n.name}" tem um caminho em que o e-mail não sai e nada vai ao administrador (DEC-018)`);
}

for (const f of fs.existsSync('n8n') ? fs.readdirSync('n8n').filter(x => x.endsWith('.json')).sort() : []) {
  let w; try { w = JSON.parse(fs.readFileSync(path.join('n8n', f), 'utf8')); } catch (e) { erro(f, 'JSON inválido'); continue; }
  if (!/^\d{2} - [A-ZÁÉÍÓÚÂÊÔÃÕÇ][^-]* - .+$/.test(w.name || '')) erro(f, `nome fora do padrão "NN - Área - Nome": "${w.name}"`);
  if (f !== String(w.name).replace(/[\/\\:*?"<>|]/g, '_') + '.json') erro(f, `o arquivo não tem o nome do workflow ("${w.name}")`);
  const s = w.settings || {};
  if (s.saveDataSuccessExecution !== 'none') erro(f, 'precisa de "não guardar execuções que dão certo" (saveDataSuccessExecution: none)');
  if (s.timezone !== 'America/Sao_Paulo') erro(f, 'precisa do fuso de Brasília no próprio workflow (timezone: America/Sao_Paulo, DEC-123)');
  if (s.availableInMCP === true) erro(f, 'não pode ter "Available in MCP"');
  const ehErro = /^01 - /.test(w.name || '');
  if (!ehErro && !s.errorWorkflow) erro(f, `sem workflow de erro (errorWorkflow: "${ERRO_DE_TODOS}")`);
  if (ehErro && s.errorWorkflow) erro(f, 'o 01 não aponta para si mesmo como workflow de erro');
  for (const n of w.nodes || []) {
    for (const [tipo, c] of Object.entries(n.credentials || {})) credencialCerta(f, n, tipo, c, w);
    // O portão do ensaio (toada.exigir_ia com o cenário, sql/031) deixa passar sem pessoa: só o ensaio (79) o usa.
    if (/toada\.exigir_ia\s*\([^()]*,/.test(JSON.stringify(n.parameters || {})) && !/^79 - /.test(w.name || ''))
      erro(f, `o nó "${n.name}" usa o portão do ensaio (toada.exigir_ia com o cenário): fora do 79, só o portão da pessoa (DEC-188)`);
    if (n.type === 'n8n-nodes-base.postgres' && /^=/.test(String(n.parameters?.query || '')))
      erro(f, `o nó "${n.name}" monta a consulta por expressão: passe os valores em "Query Parameters" (DEC-107)`);
    if (n.type === 'n8n-nodes-base.postgres' && /\{\{/.test(String(n.parameters?.query || '')))
      erro(f, `o nó "${n.name}" tem chaves duplas na consulta: o n8n as trata como expressão`);
    if (n.name === 'Criar o aplicador' && fs.existsSync('sql/001_sistema.sql')) {
      const s001 = fs.readFileSync('sql/001_sistema.sql', 'utf8');
      const trecho = (ini, fim) => { const i = s001.indexOf(ini), j = s001.indexOf('\n', s001.indexOf(fim, i)); return i < 0 ? null : s001.slice(i, j + 1); };
      for (const [ini, fim] of [['CREATE TABLE IF NOT EXISTS toada.sql_aplicados', 'COMMENT ON COLUMN toada.sql_aplicados.aplicado_em'], ['CREATE OR REPLACE FUNCTION toada.aplicar_sql', 'COMMENT ON FUNCTION toada.aplicar_sql']]) {
        const t = trecho(ini, fim);
        if (!t || !String(n.parameters?.query || '').includes(t)) erro(f, `o "Criar o aplicador" não tem o mesmo texto do 001 (${ini.split(' ').slice(-1)[0]})`);
      }
    }
    // O erro de verdade do banco (a saída de erro) chega ao administrador antes da resposta "erro" à pessoa (DEC-018,
    // DEC-189); as recusas das funções voltam pela saída normal. O próprio registro da falha pode responder direto, e o 00
    // devolve o erro à Action que o chamou, que fica vermelha (DEC-107).
    if (!/^00 - /.test(w.name || '') && n.type === 'n8n-nodes-base.postgres' && n.onError === 'continueErrorOutput' && !REGISTRA.test(JSON.stringify(n.parameters || {}))) {
      const porErro = (((w.connections || {})[n.name]?.main || [])[1] || []).map(c => (w.nodes || []).find(x => x.name === c.node)).filter(Boolean);
      if (porErro.some(x => x.type === 'n8n-nodes-base.respondToWebhook'))
        erro(f, `o nó "${n.name}" responde o erro do banco sem registrar a falha: ligue a saída de erro ao "Registrar falha do banco" (DEC-189)`);
    }
    const txt = JSON.stringify(n.parameters || {});
    if (/api\.resend\.com/.test(JSON.stringify(n.parameters || {}))) emailNaoSaiu(f, w, n);
    if (/(sk-[A-Za-z0-9]{20,}|ghp_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,}|re_[A-Za-z0-9_]{20,}|eyJ[A-Za-z0-9_-]{20,}\.[A-Za-z0-9_-]{20,}|password["']?\s*[:=]\s*["'][^"']{6,})/i.test(txt)) erro(f, `o nó "${n.name}" parece ter um segredo escrito`);
  }
  for (const nome of sinaisOpenAi(w)) erro(f, `o nó "${nome}" cita a OpenAI: a IA do Toada é só o Claude (DEC-186)`);
  for (const nome of recursosGuardados(w)) erro(f, `o nó "${nome}" usa um recurso que a Anthropic guarda até alguém apagar (/v1/files, /v1/messages/batches, /v1/agents, /v1/sessions, /v1/environments, /v1/skills, memory_stores, o campo thread) ou o fallbacks (DEC-186)`);
  for (const nome of chamadasSemPortao(w)) erro(f, `o nó "${nome}" fala com a IA sem passar antes pelo portão toada.exigir_ia: nada vai à IA sem o consentimento do art. 33, VIII (DEC-172, DEC-186)`);
}

// O 04 confere a origem do pedido como o 00: o mesmo código, só com outro destino na prova (DEC-124).
{
  const ler = f => { try { return JSON.parse(fs.readFileSync(path.join('n8n', f), 'utf8')); } catch (e) { return null; } };
  const w00 = ler('00 - Sistema - Aplicar SQL (GitHub).json'), w04 = ler('04 - Sistema - Publicar conhecimento.json');
  const codigo = w => { const n = w && (w.nodes || []).find(x => x.name === 'Conferir origem'); return n ? String(n.parameters?.jsCode || '') : null; };
  const sem = (c, destino) => c && c.slice(c.indexOf('const REPO =')).replace(`const DESTINO = '${destino}';`, 'const DESTINO = X;');
  if (w00 && w04) {
    const a = sem(codigo(w00), 'toada-aplicar-sql'), b = sem(codigo(w04), 'toada-publicar-conhecimento');
    if (!a || !b || !a.includes('const DESTINO = X;') || !b.includes('const DESTINO = X;') || a !== b)
      erro('04 - Sistema - Publicar conhecimento.json', 'o "Conferir origem" precisa ser o do 00, só com o destino toada-publicar-conhecimento');
  }
  // O 79 (o ensaio da Dani, DEC-188) também, com o destino toada-ensaio-dani.
  const w79 = ler('79 - Admin - Ensaio da Dani.json');
  if (w00 && w79) {
    const a = sem(codigo(w00), 'toada-aplicar-sql'), c = sem(codigo(w79), 'toada-ensaio-dani');
    if (!a || !c || !c.includes('const DESTINO = X;') || a !== c)
      erro('79 - Admin - Ensaio da Dani.json', 'o "Conferir origem" precisa ser o do 00, só com o destino toada-ensaio-dani');
  }
  // O 78 (as Amostras, DEC-158) usa a mesma conferência, com o destino toada-amostras.
  const w78 = ler('78 - Admin - Protocolos.json');
  if (w00 && w78) {
    const a = sem(codigo(w00), 'toada-aplicar-sql'), c = sem(codigo(w78), 'toada-amostras');
    if (!a || !c || !c.includes('const DESTINO = X;') || a !== c)
      erro('78 - Admin - Protocolos.json', 'o "Conferir origem" precisa ser o do 00, só com o destino toada-amostras');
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
for (const f of avisos) console.log(`::warning title=Credencial pendente::${f}: usa uma credencial que ainda não existe no n8n (id "pendente" em scripts/credenciais.json). Fica desligado e a publicação o pula até o id de verdade entrar (DEC-188).`);
console.log(`OK n8n e SQL conferidos: ${fs.existsSync('n8n') ? fs.readdirSync('n8n').filter(x => x.endsWith('.json')).length : 0} workflow(s), ${sqls.length} arquivo(s) SQL.`);
