// Roda ANTES da cópia do n8n (Action "Cópia diária do n8n"). Base: o mesmo script do rxsync-sistema, sem o Telegram
// (o Toada não manda aviso por fora: a Action vermelha no GitHub é o aviso), e a regra da DEC-250 da Maria Luísa (DEC-127).
// Confere as execuções de "Publicar no banco e no n8n" na main desde a última cópia que terminou bem:
// - a que ainda não terminou para a cópia sempre;
// - a que falhou ou foi cancelada para a cópia só se nenhuma publicação verde (success; a pulada não conta) veio depois
//   dela. A verde de depois cobre a anterior: ela publica todo workflow que falta ou está diferente no n8n (DEC-108),
//   aplica os sql/ que faltam (o banco anota o que já rodou) e manda o conhecimento/ inteiro;
// - a exceção: a verde compara "o arquivo cabe no n8n" e não vê um parâmetro ou uma configuração TIRADOS de um workflow,
//   o nome mudado (ela acha o workflow pelo id) nem o arquivo renomeado ou apagado (só a publicação do próprio push
//   manda isso, pela lista dos mudados). A ruim cujo push fez uma dessas
//   continua parando a cópia, mesmo com uma verde depois, até o Claude conferir e alguém rodar "Copiar mesmo assim".
// Se parar, a cópia NÃO roda: ela gravaria na main as versões antigas do n8n por cima do PR que não chegou lá.
// "Copiar mesmo assim" (Run workflow, à mão) pula esta conferência.
// Uso: node scripts/conferir_publicacao.mjs (na Action) | node scripts/conferir_publicacao.mjs --testar (os casos de teste)
import { pathToFileURL } from 'node:url';
import assert from 'node:assert/strict';

const OK = ['success', 'skipped', 'neutral'];
const verde = r => r.status === 'completed' && OK.includes(r.conclusion);
const publicou = r => r.status === 'completed' && r.conclusion === 'success';
// A ordem é a da última tentativa: o "Re-run jobs" mantém o created_at e muda o run_started_at.
const quando = r => new Date(r.run_started_at || r.created_at).getTime();
const ehWorkflow = n => /^n8n\/.+\.json$/.test(n || '');

export function depois(execucoes, desde) {
  const lim = desde ? new Date(desde).getTime() : 0;
  return execucoes.filter(r => new Date(r.created_at).getTime() > lim || quando(r) > lim);
}

// As ruins (concluídas, não verdes) desde a última cópia com uma publicação verde depois delas, com o commit de antes
// do push de cada uma: o head_sha da execução anterior por push na main; sem ela na lista, base fica vazia e quem chama
// usa o primeiro pai do commit.
export function aConferir(execucoes, desde) {
  const todas = [...execucoes].sort((a, b) => quando(a) - quando(b));
  return depois(todas, desde)
    .filter(r => r.status === 'completed' && !verde(r) && todas.some(v => publicou(v) && quando(v) > quando(r)))
    .map(r => {
      // A anterior pela ordem dos pushes (created_at, que o Re-run não muda), não pela última tentativa.
      const criado = x => new Date(x.created_at).getTime();
      const ant = todas.filter(x => x.event === 'push' && criado(x) < criado(r)).sort((a, b) => criado(a) - criado(b)).pop();
      return { id: r.id, push: r.event === 'push', base: ant ? ant.head_sha : '', head: r.head_sha };
    });
}

// Os caminhos de chave que existem em "antes" e sumiram em "depois" (objeto por chave; lista por posição, só quando o
// tamanho é o mesmo: a lista que muda de tamanho a verde vê).
function caminhosSumidos(antes, dep, pre, out) {
  if (Array.isArray(antes)) {
    if (Array.isArray(dep) && dep.length === antes.length) antes.forEach((x, i) => caminhosSumidos(x, dep[i], `${pre}[${i}]`, out));
    return out;
  }
  if (!antes || typeof antes !== 'object' || !dep || typeof dep !== 'object' || Array.isArray(dep)) return out;
  for (const k of Object.keys(antes)) {
    if (!(k in dep)) out.push(`${pre}.${k}`);
    else caminhosSumidos(antes[k], dep[k], `${pre}.${k}`, out);
  }
  return out;
}

// O que mudou num workflow entre dois commits e que a verde de depois não vê: o nome do workflow (a verde acha o
// workflow pelo id e não compara o nome), um caminho tirado dos parâmetros de um nó que existe nos dois (pelo nome) ou
// uma chave tirada das configurações. O nó, a ligação e a credencial que saíram a verde vê (o número de nós, as
// ligações nos dois sentidos e as credenciais exatas).
export function tirouDoWorkflow(antes, dep) {
  const out = [];
  if ((antes && antes.name) !== (dep && dep.name)) out.push('name');
  const nos = new Map(((dep && dep.nodes) || []).map(n => [n.name, n]));
  for (const n of (antes && antes.nodes) || []) {
    const d = nos.get(n.name);
    if (d) caminhosSumidos(n.parameters || {}, d.parameters || {}, `"${n.name}"`, out);
  }
  const sd = (dep && dep.settings) || {};
  for (const k of Object.keys((antes && antes.settings) || {})) if (!(k in sd)) out.push('settings.' + k);
  return out;
}

// Os ids das ruins que uma verde posterior cobre. comparar(base, head) devolve os arquivos do compare do GitHub;
// ler(arquivo, sha) devolve o JSON do arquivo naquele commit ou null; pai(sha) devolve o primeiro pai do commit.
// Sem resposta, lista cortada em 300 arquivos ou arquivo que não deu para ler: a ruim conta (para a cópia).
export async function cobertasPorVerde(execucoes, desde, { comparar, ler, pai }) {
  const cobertas = new Set();
  for (const c of aConferir(execucoes, desde)) {
    if (!c.push) { cobertas.add(c.id); continue; }   // o "Run workflow" não tem diff próprio: a verde refaz tudo
    try {
      const base = c.base || await pai(c.head);
      if (!base) continue;
      const arquivos = await comparar(base, c.head);
      if (arquivos.length >= 300) continue;
      // Arquivo de workflow renomeado, apagado, copiado ou de outro status: a verde de depois não refaz (ela não arquiva
      // nem renomeia no n8n), então a ruim conta.
      let tirou = arquivos.some(x => (ehWorkflow(x.filename) || ehWorkflow(x.previous_filename)) && !['modified', 'added'].includes(x.status));
      for (const f of tirou ? [] : arquivos.filter(x => x.status === 'modified' && ehWorkflow(x.filename))) {
        const antes = await ler(f.filename, base), dep = await ler(f.filename, c.head);
        if (!antes || !dep || tirouDoWorkflow(antes, dep).length) { tirou = true; break; }
      }
      if (!tirou) cobertas.add(c.id);
    } catch (e) { /* conta como ruim */ }
  }
  return cobertas;
}

// As que param a cópia: desde a última cópia, as que não terminaram e as ruins que nenhuma verde cobriu.
export function travas(execucoes, desde, cobertas = new Set()) {
  return depois(execucoes, desde).filter(r => !verde(r) && !(r.status === 'completed' && cobertas.has(r.id)));
}

async function principal() {
  if (process.env.IGNORAR === 'true') { console.log('"Copiar mesmo assim" marcado: conferência das publicações pulada.'); return; }
  const repo = process.env.GITHUB_REPOSITORY;
  const gh = async caminho => {
    const r = await fetch(`https://api.github.com/repos/${repo}/${caminho}`, {
      headers: { Authorization: `Bearer ${process.env.GITHUB_TOKEN}`, Accept: 'application/vnd.github+json' },
    });
    if (!r.ok) throw new Error('HTTP ' + r.status);
    return r.json();
  };
  const fontes = {
    comparar: async (base, head) => (await gh(`compare/${base}...${head}`)).files || [],
    ler: async (arquivo, sha) => {
      try {
        const j = await gh(`contents/${arquivo.split('/').map(encodeURIComponent).join('/')}?ref=${sha}`);
        return JSON.parse(Buffer.from(j.content || '', 'base64').toString('utf8'));
      } catch (e) { return null; }
    },
    pai: async sha => (((await gh(`commits/${sha}`)).parents || [])[0] || {}).sha || '',
  };
  let execucoes, desde, cobertas;
  try {
    desde = ((await gh('actions/workflows/backup.yml/runs?status=success&per_page=1')).workflow_runs || [])[0]?.created_at || '';
    // Todas as páginas até passar da última cópia, e mais uma (uma antiga refeita depois da cópia); no máximo 10 de 100:
    // se ainda faltar, para por segurança.
    execucoes = [];
    const lim = desde ? new Date(desde).getTime() : 0;
    let passou = false;
    for (let pag = 1; ; pag++) {
      const lote = (await gh(`actions/workflows/publicar.yml/runs?branch=main&per_page=100&page=${pag}`)).workflow_runs || [];
      execucoes.push(...lote);
      if (lote.length < 100 || passou) break;
      passou = new Date(lote[lote.length - 1].created_at).getTime() <= lim;
      if (pag === 10) throw new Error('mais de 1000 publicações desde a última cópia');
    }
    cobertas = await cobertasPorVerde(execucoes, desde, fontes);
  } catch (e) {
    console.log(`::error title=Cópia parada::Não consegui conferir as publicações no GitHub (${e.message}). Por segurança, a cópia não gravou nada; ela tenta de novo na próxima vez.`);
    process.exit(1);
  }
  const ruins = travas(execucoes, desde, cobertas);
  console.log(`Publicações desde a última cópia (${desde || 'nenhuma cópia achada'}): ${depois(execucoes, desde).length}; cobertas por uma verde depois: ${cobertas.size}; com problema: ${ruins.length}.`);
  if (!ruins.length) return;
  for (const r of ruins) console.log(`::error title=Cópia parada::"${String(r.display_title || '').slice(0, 90)}" ${r.status !== 'completed' ? 'ainda não terminou' : r.conclusion === 'cancelled' ? 'foi cancelada' : 'falhou'}: ${r.html_url}`);
  console.log('A cópia não gravou nada na main, para não desfazer o que não chegou ao n8n. Se a publicação mais nova ficar verde (Re-run jobs), a próxima cópia volta a funcionar. Numa publicação que tirou um parâmetro ou uma configuração de um workflow, NÃO use Re-run numa antiga: peça ao Claude para conferir e depois rode a cópia com "Copiar mesmo assim".');
  process.exit(1);
}

// Os casos de teste (rodam no "Conferir n8n e SQL"), sem rede: o GitHub é simulado.
async function testar() {
  const hora = min => `2026-12-01T10:${String(min).padStart(2, '0')}:00Z`;
  const ex = (id, ev, st, co, min, sha, inicio) => ({ id, event: ev, status: st, conclusion: co, created_at: hora(min), run_started_at: hora(inicio ?? min), head_sha: sha });
  const wf = (params, settings = { timezone: 'America/Sao_Paulo' }) => ({ nodes: [{ name: 'Ler', parameters: params }], settings });
  const repo = {
    a: { 'n8n/x.json': wf({ q: 1, opcoes: { t: 5 } }) },
    b: { 'n8n/x.json': wf({ q: 2, opcoes: { t: 5 } }) },          // só mudou um valor
    c: { 'n8n/x.json': wf({ q: 2, opcoes: {} }) },                // tirou opcoes.t
    d: { 'n8n/x.json': wf({ q: 2, opcoes: {} }, {}) },            // tirou settings.timezone
    e: { 'n8n/x.json': { ...wf({ q: 2, opcoes: {} }, {}), name: 'novo' } },   // mudou o nome do workflow
    f: { 'n8n/y.json': { ...wf({ q: 2, opcoes: {} }, {}), name: 'novo' } },   // renomeou o arquivo
  };
  const mudou = (base, head) => head === 'f' ? [{ filename: 'n8n/y.json', previous_filename: 'n8n/x.json', status: 'renamed' }]
    : Object.keys(repo[head]).filter(f => JSON.stringify(repo[base]?.[f]) !== JSON.stringify(repo[head][f])).map(f => ({ filename: f, status: repo[base]?.[f] ? 'modified' : 'added' }));
  const fontes = { comparar: async (b, h) => mudou(b, h), ler: async (f, s) => repo[s]?.[f] || null, pai: async s => ({ b: 'a', c: 'b', d: 'c', e: 'd', f: 'e' })[s] || '' };
  const casos = [
    // [nome, execuções, desde, quantas travam]
    ['ruim antiga (o primeiro push, base pelo pai) coberta por verde depois', [ex(1, 'push', 'completed', 'failure', 0, 'b'), ex(2, 'push', 'completed', 'success', 5, 'c')], '', 0],
    ['ruim sem verde depois', [ex(1, 'push', 'completed', 'success', 0, 'a'), ex(2, 'push', 'completed', 'failure', 5, 'b')], '', 1],
    ['ruim que só mudou um valor, verde depois', [ex(1, 'push', 'completed', 'success', 0, 'a'), ex(2, 'push', 'completed', 'failure', 5, 'b'), ex(3, 'push', 'completed', 'success', 9, 'b')], '', 0],
    ['ruim que tirou um parâmetro, verde depois', [ex(1, 'push', 'completed', 'success', 0, 'b'), ex(2, 'push', 'completed', 'cancelled', 5, 'c'), ex(3, 'push', 'completed', 'success', 9, 'c')], '', 1],
    ['ruim que tirou uma configuração, sem a anterior na lista (usa o pai)', [ex(2, 'push', 'completed', 'failure', 5, 'd'), ex(3, 'push', 'completed', 'success', 9, 'd')], '', 1],
    ['a pulada não cobre', [ex(1, 'push', 'completed', 'success', 0, 'a'), ex(2, 'push', 'completed', 'failure', 5, 'b'), ex(3, 'push', 'completed', 'skipped', 9, 'b')], '', 1],
    ['a que não terminou trava sempre', [ex(1, 'push', 'in_progress', null, 0, 'a'), ex(2, 'push', 'completed', 'success', 5, 'b')], '', 1],
    ['Run workflow que falhou, verde depois', [ex(1, 'workflow_dispatch', 'completed', 'failure', 0, 'a'), ex(2, 'push', 'completed', 'success', 5, 'b')], '', 0],
    ['ruim que mudou o nome do workflow, verde depois', [ex(1, 'push', 'completed', 'success', 0, 'd'), ex(2, 'push', 'completed', 'failure', 5, 'e'), ex(3, 'push', 'completed', 'success', 9, 'e')], '', 1],
    ['ruim que renomeou o arquivo, verde depois', [ex(1, 'push', 'completed', 'success', 0, 'e'), ex(2, 'push', 'completed', 'failure', 5, 'f'), ex(3, 'push', 'completed', 'success', 9, 'f')], '', 1],
    ['ruim refeita (Re-run) depois da verde não fica coberta', [ex(1, 'push', 'completed', 'success', 0, 'a'), ex(2, 'push', 'completed', 'failure', 5, 'b', 20), ex(3, 'push', 'completed', 'success', 9, 'b')], '', 1],
    ['ruim refeita depois de uma verde mais nova: a base é o push de antes dela', [ex(1, 'push', 'completed', 'success', 0, 'b'), ex(2, 'push', 'completed', 'failure', 5, 'c', 15), ex(3, 'push', 'completed', 'success', 9, 'd'), ex(4, 'push', 'completed', 'success', 20, 'd')], '', 1],
    ['ruim antes da última cópia não conta', [ex(1, 'push', 'completed', 'failure', 0, 'a')], '2026-12-01T10:03:00Z', 0],
  ];
  for (const [nome, execs, desde, esperado] of casos) {
    const cob = await cobertasPorVerde(execs, desde, fontes);
    assert.equal(travas(execs, desde, cob).length, esperado, nome);
    console.log(`✓ ${nome}`);
  }
  // Sem resposta do GitHub: a ruim conta.
  const falho = { comparar: async () => { throw new Error('HTTP 500'); }, ler: async () => null, pai: async () => 'a' };
  const execs = [ex(1, 'push', 'completed', 'success', 0, 'a'), ex(2, 'push', 'completed', 'failure', 5, 'b'), ex(3, 'push', 'completed', 'success', 9, 'b')];
  assert.equal(travas(execs, '', await cobertasPorVerde(execs, '', falho)).length, 1, 'sem resposta');
  console.log('✓ sem resposta do GitHub, a ruim conta');
}

if (import.meta.url === pathToFileURL(process.argv[1] || '').href) {
  if (process.argv.includes('--testar')) await testar(); else await principal();
}
