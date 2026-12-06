#!/usr/bin/env node
// Toada — rodar_cenarios.mjs (docs/fluxo/cenarios.md, DEC-067).
// Roda as personas inventadas de cenarios/cenarios.json no motor do Começo (app/motor.js do toada) e confere os testes
// de cada uma ("O teste" e "Resultado esperado" de cenarios.md, com a tolerância de "Como ler"). Só pessoas
// inventadas: nenhum dado de pessoa real entra aqui nem nas amostras.
//
// Como rodar (na raiz do toada-sistema, com o toada ao lado):
//   node scripts/rodar_cenarios.mjs                          (o motor em ../toada/app/motor.js)
//   node scripts/rodar_cenarios.mjs --motor <arquivo>        (outro motor; o caminho é relativo a onde você está)
//   node scripts/rodar_cenarios.mjs --amostras <arquivo>     (grava também o JSON das amostras)
//   node scripts/rodar_cenarios.mjs --versao <sha>           (a versão das amostras; padrão: GITHUB_SHA ou git rev-parse HEAD)
//   node scripts/rodar_cenarios.mjs --publicar               (manda as amostras ao workflow 78, /webhook/amostras;
//                                                            só na main, pela Action, com N8N_URL, DEPLOY_TOKEN e a prova OIDC)
//
// Saída: um resumo por cenário (teste, esperado, obtido, ok). Sem --publicar, sai com 1 se algum teste falhar.
// Com --publicar, as amostras que falharam ("passou": false) também vão para o banco, para o profissional ver; depois
// de publicar, sai com 1 se um teste que não é pendente falhou (ou se a publicação falhou).
//
// O formato dos testes (cenarios/LEIA-ME.md): { texto, campo, o, ... , limite }. O campo é um caminho no resultado:
//   metas.<gasto|calorias|proteina|agua|refeicoes>, restricoes.<...> (o que o motor devolve), semana.<...> e conta.<...>
//   (contados aqui, a partir do que o motor devolve). O "o" é: "~" (esperado ± tol, número ou "2%"), "=", "<=", "<",
//   ">=", "entre" (valor [min, max], ou min e max), "nulo", "existe" e "contem" (os títulos da semana contêm cada texto).
// "pendente": "Q-NNN" marca um teste em que o motor e cenarios.md divergem à espera de uma decisão do Jean (DEC-158):
//   a falha aparece na amostra e no resumo, mas não derruba a Action. Um [limite] nunca fica pendente. O pendente que
//   passa avisa para tirar a marca.
import fs from 'node:fs'; import path from 'node:path'; import vm from 'node:vm';
import { execSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const RAIZ = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const args = process.argv.slice(2);
const opcao = nome => { const i = args.indexOf(nome); return i === -1 ? null : args[i + 1]; };

const ARQ_MOTOR = opcao('--motor') ? path.resolve(opcao('--motor')) : path.resolve(RAIZ, '..', 'toada', 'app', 'motor.js');
const ARQ_CENARIOS = path.join(RAIZ, 'cenarios', 'cenarios.json');

// O motor é um arquivo do navegador que também exporta no Node (module.exports). Roda isolado, sem tocar em nada daqui.
function carregarMotor(arquivo) {
  if (!fs.existsSync(arquivo)) { console.log(`::error::Não achei o motor em ${arquivo}. Use --motor <arquivo>.`); process.exit(1); }
  const modulo = { exports: {} };
  vm.runInNewContext(fs.readFileSync(arquivo, 'utf8'), { module: modulo, exports: modulo.exports, Math, Date, Number, String, Object, Array, JSON }, { filename: arquivo });
  const M = modulo.exports;
  for (const f of ['metas', 'semana', 'idade', 'restricoes']) {
    if (typeof M[f] !== 'function') { console.log(`::error::O motor não exporta ${f}().`); process.exit(1); }
  }
  return M;
}

// O fator da rotina e os números lidos da semana (cenarios.md, "Como ler"). O motor não devolve o gasto em repouso:
// ele sai do gasto sem treino dividido pelo fator.
const FATOR = { sentado: 1.2, em_pe: 1.3, bracal: 1.4 };
const numero = s => Number(String(s).replace(',', '.'));
function minutos(sub) {
  const h = /(\d+)\s*h/.exec(sub), m = /(\d+)\s*min/.exec(sub);
  return h || m ? (h ? Number(h[1]) * 60 : 0) + (m ? Number(m[1]) : 0) : null;
}

function contar(c, metas, semana) {
  const peso = (c.corpo || {}).peso_kg;
  const conta = {};
  if (metas.gasto !== null && metas.gasto !== undefined) {
    conta.repouso = metas.gasto / (FATOR[c.rotina_trabalho] || 1.2);
    if (metas.calorias !== null && metas.calorias !== undefined) {
      conta.deficit = Math.max(0, metas.gasto - metas.calorias);
      conta.superavit = Math.max(0, metas.calorias - metas.gasto);
      conta.perda_kg_semana = conta.deficit * 7 / 7700;
    }
  }
  if (metas.proteina && peso) conta.proteina_g_kg = metas.proteina / peso;
  const tipo = t => semana.filter(s => s.tipo === t);
  const km = tipo('corrida').map(s => /até ([\d,]+) km/.exec(s.sub)).filter(Boolean).map(x => numero(x[1]));
  const minCaminhada = tipo('caminhada').map(s => minutos(s.sub)).filter(x => x !== null);
  const minBike = tipo('bike').map(s => /até/.test(s.sub) ? minutos(s.sub) : null).filter(x => x !== null);
  const iLongo = semana.findIndex(s => /a mais long|o mais long/.test(s.titulo));
  const antes = iLongo > 0 ? semana[iLongo - 1] : null;
  const sem = {
    musculacao: tipo('musculacao').length, corrida: tipo('corrida').length,
    caminhada: tipo('caminhada').length, bike: tipo('bike').length,
    corrida_max_km: km.length ? Math.max(...km) : null,
    caminhada_min: minCaminhada.length ? Math.max(...minCaminhada) : null,
    bike_max_min: minBike.length ? Math.max(...minBike) : null,
    titulos: semana.map(s => s.titulo),
    perna_leve_antes_do_longo: !!(antes && antes.tipo === 'musculacao' && /perna leve/.test(antes.titulo)),
  };
  return { conta, semana: sem };
}

function ler(obj, caminho) {
  return caminho.split('.').reduce((o, k) => (o === null || o === undefined ? undefined : o[k]), obj);
}
const fmt = v => (v === null || v === undefined ? '—' : typeof v === 'number' ? String(Math.round(v * 100) / 100).replace('.', ',')
  : Array.isArray(v) ? v.join(' | ') : String(v));

// Confere um teste. Devolve { ok, esperado (texto), obtido }.
function conferir(t, alvo) {
  const v = ler(alvo, t.campo);
  const num = typeof v === 'number';
  switch (t.o) {
    case '~': {
      const tol = typeof t.tol === 'string' && t.tol.endsWith('%') ? t.esperado * Number(t.tol.slice(0, -1)) / 100 : Number(t.tol || 0);
      return { ok: num && Math.abs(v - t.esperado) <= tol + 1e-9, esperado: `${fmt(t.esperado)} ± ${t.tol}`, obtido: v };
    }
    case '=': return { ok: v === t.valor, esperado: fmt(t.valor), obtido: v };
    case '<=': return { ok: num && v <= t.valor + 1e-9, esperado: '≤ ' + fmt(t.valor), obtido: v };
    case '<': return { ok: num && v < t.valor, esperado: '< ' + fmt(t.valor), obtido: v };
    case '>=': return { ok: num && v >= t.valor - 1e-9, esperado: '≥ ' + fmt(t.valor), obtido: v };
    case 'entre': {
      const [min, max] = Array.isArray(t.valor) ? t.valor : [t.min, t.max];
      return { ok: num && v >= min - 1e-9 && v <= max + 1e-9, esperado: `${fmt(min)} a ${fmt(max)}`, obtido: v };
    }
    case 'nulo': return { ok: v === null || v === undefined, esperado: 'nenhum', obtido: v };
    case 'existe': return { ok: v !== null && v !== undefined, esperado: 'algum', obtido: v };
    case 'contem': {
      const lista = Array.isArray(v) ? v.join(' | ') : '';
      return { ok: t.valor.every(x => lista.includes(x)), esperado: 'contém ' + t.valor.join(', '), obtido: v };
    }
    default: return { ok: false, esperado: `operação desconhecida "${t.o}"`, obtido: v };
  }
}

function versao() {
  if (opcao('--versao')) return opcao('--versao');
  if (process.env.GITHUB_SHA) return process.env.GITHUB_SHA;
  try { return execSync('git rev-parse HEAD', { cwd: RAIZ, encoding: 'utf8', stdio: ['ignore', 'pipe', 'ignore'] }).trim(); } catch { return ''; }
}

const M = carregarMotor(ARQ_MOTOR);
const dados = JSON.parse(fs.readFileSync(ARQ_CENARIOS, 'utf8'));
const agora = new Date(dados.agora);
if (isNaN(agora)) { console.log('::error::cenarios.json sem uma data "agora" válida.'); process.exit(1); }

console.log(`Motor: ${path.relative(process.cwd(), ARQ_MOTOR) || ARQ_MOTOR}`);
console.log(`Agora (fixo): ${dados.agora}\n`);

const amostras = [];
let falhasTotal = 0, testesTotal = 0, pendentesTotal = 0;
// As questões em aberto (a seção "Em aberto" de docs/questoes-abertas.md).
const abertas = new Set((() => {
  try {
    const q = fs.readFileSync(path.join(RAIZ, 'docs/questoes-abertas.md'), 'utf8');
    const ini = q.indexOf('## Em aberto'); const fim = q.indexOf('\n## ', ini + 1);
    return ini < 0 ? [] : (q.slice(ini, fim < 0 ? undefined : fim).match(/\*\*Q-\d+\*\*/g) || []).map(x => x.replace(/\*/g, ''));
  } catch { return []; }
})());
const avisos = [];
for (const cen of dados.cenarios) {
  const c = cen.entrada;
  const falhas = [];
  const linhas = [];
  // A idade da data de nascimento é a do cenário (a data foi calculada a partir dela).
  const anos = M.idade(c.data_nascimento, agora);
  if (anos !== cen.idade) falhas.push(`idade: esperado ${cen.idade}, obtido ${anos} (data de nascimento ou "agora" errados)`);
  const metas = M.metas(c, agora);
  const semana = M.semana(c, agora);
  const extra = contar(c, metas, semana);
  const alvo = { metas, restricoes: metas.restricoes, semana: extra.semana, conta: extra.conta };
  for (let t of cen.testes) {
    testesTotal++;
    const r = conferir(t, alvo);
    if (t.pendente && t.limite) { r.ok = false; r.esperado += ' (um [limite] não pode ficar pendente)'; }
    // O pendente só vale com uma questão ainda aberta em docs/questoes-abertas.md.
    if (t.pendente && !t.limite && !(/^Q-\d+$/.test(t.pendente) && abertas.has(t.pendente))) {
      r.ok = false; r.esperado += ` (o pendente "${t.pendente}" não é uma questão aberta)`; t = { ...t, pendente: '' };
    }
    const pend = t.pendente && !t.limite ? ` (pendente, ${t.pendente})` : '';
    if (!r.ok) {
      falhas.push(`${t.limite ? '[limite] ' : ''}${t.texto}: esperado ${r.esperado}, obtido ${fmt(r.obtido)}${pend}`);
      if (pend) pendentesTotal++; else falhasTotal++;
    } else if (pend) avisos.push(`Cenário ${cen.cenario}: "${t.texto}" passou; tire a marca pendente (${t.pendente}).`);
    linhas.push({ ok: r.ok, texto: (t.limite ? '[limite] ' : '') + t.texto + pend, esperado: r.esperado, obtido: fmt(r.obtido) });
  }
  if (anos !== cen.idade) falhasTotal++;
  console.log(`${falhas.length ? '✗' : '✓'} Cenário ${cen.cenario}: ${cen.titulo}`);
  for (const l of linhas) console.log(`   ${l.ok ? 'ok   ' : 'FALHA'}  ${l.texto}\n          esperado: ${l.esperado} · obtido: ${l.obtido}`);
  if (anos !== cen.idade) console.log(`   FALHA  idade: esperado ${cen.idade}, obtido ${anos}`);
  if ((cen.fora || []).length) console.log(`   fora (o motor ainda não faz): ${cen.fora.length} item(ns)`);
  console.log('');
  amostras.push({ cenario: cen.cenario, titulo: cen.titulo, protocolos: cen.protocolos, resultado: { metas, semana }, passou: falhas.length === 0, falhas, fora: cen.fora || [] });
}

const passaram = amostras.filter(a => a.passou).length;
console.log(`${passaram} de ${amostras.length} cenário(s) passaram; ${testesTotal - falhasTotal - pendentesTotal} de ${testesTotal} teste(s) ok; ${pendentesTotal} pendente(s) de decisão.`);
for (const a of amostras.filter(x => !x.passou)) {
  const so = a.falhas.every(f => / \(pendente, Q-\d+\)$/.test(f));
  console.log(`::${so ? 'warning' : 'error'} title=Cenário ${a.cenario}::${a.falhas.join(' · ')}`);
}
for (const v of avisos) console.log(`::warning::${v}`);

const corpo = { versao: versao(), amostras };
if (opcao('--amostras')) {
  fs.writeFileSync(path.resolve(opcao('--amostras')), JSON.stringify(corpo, null, 2) + '\n');
  console.log(`Amostras gravadas em ${opcao('--amostras')}.`);
}

if (args.includes('--publicar')) {
  if (process.env.GITHUB_REF && process.env.GITHUB_REF !== 'refs/heads/main') {
    console.log(`::error::As amostras só são publicadas da main (aqui: ${process.env.GITHUB_REF}).`); process.exit(1);
  }
  if (!/^[0-9a-f]{40}$/.test(corpo.versao)) { console.log(`::error::Versão inválida para publicar: "${corpo.versao}" (precisa do sha de 40 letras).`); process.exit(1); }
  const { BASE, TOKEN, pedirWebhook } = await import('./n8n_00.mjs');
  if (!BASE || !TOKEN) { console.log('::error::Faltam os segredos N8N_URL e/ou DEPLOY_TOKEN.'); process.exit(1); }
  let r;
  try { r = await pedirWebhook('amostras', 'toada-amostras', corpo); } catch (e) { console.log('::error::' + e.message); process.exit(1); }
  if (!r.ok) {
    const txt = typeof r.j.erro === 'string' ? r.j.erro : JSON.stringify(r.j.erro || r.j.motivo || r.j.message || ('HTTP ' + r.status));
    console.log(`::error title=Amostras::${String(txt).replace(/\n/g, ' ')}`); process.exit(1);
  }
  console.log(`::notice title=Amostras::${amostras.length} amostra(s) da versão ${corpo.versao.slice(0, 7)} publicadas (${passaram} passaram).`);
  // Publicada, a falha que não é pendente (um motor do toada que mudou sem passar por esta Action) deixa o passo
  // vermelho, para ninguém deixar de ver.
  process.exit(falhasTotal ? 1 : 0);
}

process.exit(falhasTotal ? 1 : 0);
