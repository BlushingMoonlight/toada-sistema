#!/usr/bin/env node
// Toada — contar_fontes.mjs (DEC-295).
// Conta as fontes que o Toada usou: os links de toda a pesquisa (docs/pesquisa/), do motor e da IA
// (docs/fluxo/motor.md e ia.md) e dos protocolos (conhecimento/, a fonte do que o banco recebe na publicação).
// Uma fonte é um link único, depois de normalizado (sem "www.", sem a barra e a pontuação do fim, sem a parte depois
// do "#", sem os parâmetros de campanha). Os links do próprio Toada e do GitHub dele não contam. Citação sem link
// (um livro citado só pelo nome) também não conta: o número é o mínimo que dá para conferir, nunca arredondado para
// cima.
//
// Como rodar (na raiz do toada-sistema):
//   node scripts/contar_fontes.mjs           → mostra os números
//   node scripts/contar_fontes.mjs --gravar  → grava docs/pesquisa/fontes.md (os números e a lista inteira)
//   node scripts/contar_fontes.mjs --conferir → sai com 1 se o fontes.md gravado não bate com a contagem de agora
//   node scripts/contar_fontes.mjs --conferir --toada ../toada → também confere os números da página inicial do site:
//     cada <span data-fontes="total|estudo|diretriz|outra|ciencia|treino|nutricao|seguranca|regulacao|design|tecnica">
//     do index.html tem de trazer o número contado aqui (DEC-296). Sem nenhum desses no site, só avisa.
import fs from 'node:fs';
import path from 'node:path';

const RAIZ = process.cwd();
const SAIDA = 'docs/pesquisa/fontes.md';

// Cada arquivo entra numa área (a primeira regra que casa). A ordem importa.
const AREAS = [
  ['treino', 'Ciência do treino e do corpo', [/^docs\/pesquisa\/(ciencia|treino-profissional|avaliacao-e-perguntas|medidas-corporais|informacoes-uteis)\.md$/, /^docs\/fluxo\/motor\.md$/, /^conhecimento\/(treino|medidas)\//, /^conhecimento\/exercicios\.json$/]],
  ['nutricao', 'Nutrição', [/^docs\/pesquisa\/(nutricao-profissional|micronutrientes)\.md$/, /^conhecimento\/(nutricao|micronutrientes)\//]],
  ['seguranca', 'Saúde, exames e segurança', [/^docs\/pesquisa\/exames-laboratoriais\.md$/, /^docs\/fluxo\/ia\.md$/, /^conhecimento\/exames\//]],
  ['regulacao', 'Regulação e privacidade', [/^docs\/pesquisa\/regulacao\.md$/]],
  ['design', 'Design e produto', [/^docs\/pesquisa\/(design|design-visual|concorrentes|site|site-3d|nome-ia|nome-app|marca)\.md$/]],
  ['tecnica', 'Técnica (servidor, IA e integrações)', [/^docs\/pesquisa\/(tecnico|ia-servidor|integracoes-relogios)\.md$/]],
];

// O tipo de cada fonte, pelo endereço. "Estudo": periódico científico, PubMed, preprint. "Diretriz": órgão de
// governo, conselho profissional, sociedade científica, norma ou lei. "Outra": empresa, documentação técnica, app,
// imprensa, blog.
const ESTUDO = /(^|\.)(pubmed\.ncbi\.nlm\.nih\.gov|pubmed\.gov|pmc\.ncbi\.nlm\.nih\.gov|ncbi\.nlm\.nih\.gov|doi\.org|jissn\.biomedcentral\.com|biomedcentral\.com|frontiersin\.org|cambridge\.org|scielo\.br|scielosp\.org|scielo\.org|nature\.com|sciencedirect\.com|springer\.com|link\.springer\.com|onlinelibrary\.wiley\.com|wiley\.com|bmj\.com|bjsm\.bmj\.com|thelancet\.com|jamanetwork\.com|nejm\.org|mdpi\.com|journals\.lww\.com|academic\.oup\.com|tandfonline\.com|journals\.sagepub\.com|sagepub\.com|arxiv\.org|journals\.physiology\.org|physiology\.org|plos\.org|journals\.plos\.org|ahajournals\.org|diabetesjournals\.org|karger\.com|thieme-connect\.com|cell\.com|science\.org|pnas\.org|researchgate\.net|semanticscholar\.org|jamda\.com|ajcn\.nutrition\.org|nutrition\.org|clinicalnutritionjournal\.com|shura\.shu\.ac\.uk|edisciplinas\.usp\.br|repositorio\.[a-z.]+|lume\.ufrgs\.br|teses\.usp\.br|europepmc\.org|cochranelibrary\.com|jospt\.org|human-kinetics\.[a-z.]+|bjbms\.org|rbme\.org\.br|ijes\.[a-z.]+|digitalcommons\.[a-z.]+|elifesciences\.org|biorxiv\.org|medrxiv\.org|peerj\.com|hindawi\.com|dovepress\.com|e-century\.us|scielo\.[a-z.]+|doaj\.org|periodicos\.[a-z.]+|bvsalud\.org|pesquisa\.bvsalud\.org|openrepository\.[a-z.]+|acuresearchbank\.acu\.edu\.au|germanjournalsportsmedicine\.com|vbn\.aau\.dk|sportrxiv\.org|pureportal\.[a-z.]+|researchonline\.[a-z.]+|redalyc\.org|rbafs\.org\.br|search\.pedro\.org\.au|hfjc\.library\.ubc\.ca|apps\.dtic\.mil|pacompendium\.com|springermedicine\.com)$/;
const DIRETRIZ = /(^|\.)(gov\.br|planalto\.gov\.br|who\.int|nice\.org\.uk|nationalacademies\.org|nap\.nationalacademies\.org|efsa\.europa\.eu|europa\.eu|kdigo\.org|cfn\.org\.br|confef\.org\.br|cref[a-z0-9]*\.org\.br|crn[0-9]*\.org\.br|cfm\.org\.br|portal\.cfm\.org\.br|nih\.gov|cdc\.gov|fda\.gov|usda\.gov|health\.gov|dietaryguidelines\.gov|acsm\.org|diabetes\.org|diretriz\.diabetes\.org\.br|sbd\.org\.br|cardiol\.br|portal\.cardiol\.br|sbp\.com\.br|sbem\.org\.br|abeso\.org\.br|aape\.org\.br|fiocruz\.br|iff\.fiocruz\.br|ibge\.gov\.br|anvisa\.gov\.br|camara\.leg\.br|senado\.leg\.br|leg\.br|w3\.org|iso\.org|abnt\.org\.br|anpd\.gov\.br|statcan\.gc\.ca|canada\.ca|nhs\.uk|gov\.uk|heart\.org|eatright\.org|issn\.net|sportsnutritionsociety\.org|uptodate\.com|aap\.org|publications\.aap\.org|eparmedx\.com|unicef\.org|paho\.org|iom\.edu|ods\.od\.nih\.gov|nccih\.nih\.gov|nhlbi\.nih\.gov|nlm\.nih\.gov|medlineplus\.gov|redcross\.org|ilo\.org|oecd\.org|un\.org|legisweb\.com\.br|in\.gov\.br|stf\.jus\.br|stj\.jus\.br|tjsp\.jus\.br|jus\.br|ama-assn\.org|anvisalegis\.datalegis\.net|eatrightpro\.org|sbpc\.org\.br|sbac\.org\.br|obesity\.org|healthit\.gov|aafp\.org|endocrine\.org|easd\.org|escardio\.org|idf\.org|kidney\.org|eular\.org|nsca\.com|acog\.org|rcog\.org\.uk|fifa\.com|wada-ama\.org|unm\.edu)$/;

const PROPRIO = /(^|\.)(blushingmoonlight\.github\.io|sslip\.io|nip\.io|localhost|example\.(com|org)|duartecavalheiro\.com)$|^github\.com\/blushingmoonlight\b/i;

function normalizar(bruto) {
  // O parêntese do fim só sai quando sobra (o link do Markdown); o do próprio endereço fica: ".../Critical_(Panic)".
  let u = bruto.trim().replace(/&amp;/g, '&');
  for (;;) {
    const antes = u;
    u = u.replace(/[\].,;:*_>'"`]+$/, '');
    if (u.endsWith(')') && (u.match(/\(/g) || []).length < (u.match(/\)/g) || []).length) u = u.slice(0, -1);
    if (u === antes) break;
  }
  let url;
  try { url = new URL(u); } catch (e) { return null; }
  if (!/^https?:$/.test(url.protocol)) return null;
  url.hash = '';
  for (const k of [...url.searchParams.keys()]) if (/^utm_|^fbclid$|^gclid$/.test(k)) url.searchParams.delete(k);
  const host = url.hostname.toLowerCase().replace(/^www\./, '');
  let caminho = decodeURIComponent(url.pathname).replace(/\/+$/, '');
  // O PubMed tem dois endereços para o mesmo artigo (pubmed.gov e pubmed.ncbi.nlm.nih.gov)
  let h = host === 'pubmed.gov' ? 'pubmed.ncbi.nlm.nih.gov' : host;
  if (h === 'ncbi.nlm.nih.gov' && /^\/pubmed\/\d+/.test(caminho)) { h = 'pubmed.ncbi.nlm.nih.gov'; caminho = caminho.replace(/^\/pubmed/, ''); }
  if (h === 'ncbi.nlm.nih.gov' && /^\/pmc\/articles\/PMC\d+/i.test(caminho)) { h = 'pmc.ncbi.nlm.nih.gov'; caminho = caminho.replace(/^\/pmc/, '').replace(/^(\/articles\/PMC\d+).*/i, '$1'); }
  if (h === 'pmc.ncbi.nlm.nih.gov') caminho = caminho.replace(/^(\/articles\/PMC\d+).*/i, '$1');
  const busca = url.searchParams.toString();
  const chave = h + caminho + (busca ? '?' + busca : '');
  if (PROPRIO.test(h) || PROPRIO.test(chave)) return null;
  return { chave, host: h, url: 'https://' + chave };
}

function listar(dir) {
  const out = [];
  const andar = (d) => {
    if (!fs.existsSync(path.join(RAIZ, d))) return;
    for (const e of fs.readdirSync(path.join(RAIZ, d), { withFileTypes: true })) {
      const rel = path.posix.join(d, e.name);
      if (e.isDirectory()) andar(rel);
      else if (/\.(md|json)$/.test(e.name) && rel !== SAIDA && !/(MODELO|LEIA-ME)\.md$/.test(rel)) out.push(rel);
    }
  };
  andar(dir);
  return out;
}

const arquivos = [...listar('docs/pesquisa'), 'docs/fluxo/motor.md', 'docs/fluxo/ia.md', ...listar('conhecimento')].filter((f) => fs.existsSync(path.join(RAIZ, f)));
const fontes = new Map(); // chave → { url, host, tipo, areas:Set, arquivos:Set }
const semArea = [];
for (const arq of arquivos) {
  const area = (AREAS.find(([, , res]) => res.some((r) => r.test(arq))) || [null])[0];
  if (!area) { semArea.push(arq); continue; }
  const txt = fs.readFileSync(path.join(RAIZ, arq), 'utf8');
  for (const m of txt.matchAll(/https?:\/\/[^\s<>"'`|\]]+/g)) {
    const n = normalizar(m[0]);
    if (!n) continue;
    if (!fontes.has(n.chave)) {
      const tipo = ESTUDO.test(n.host) ? 'estudo' : DIRETRIZ.test(n.host) ? 'diretriz' : 'outra';
      fontes.set(n.chave, { ...n, tipo, areas: new Set(), arquivos: new Set() });
    }
    fontes.get(n.chave).areas.add(area);
    fontes.get(n.chave).arquivos.add(arq);
  }
}

const todas = [...fontes.values()];
const conta = (lista) => ({ total: lista.length, estudo: lista.filter((f) => f.tipo === 'estudo').length, diretriz: lista.filter((f) => f.tipo === 'diretriz').length, outra: lista.filter((f) => f.tipo === 'outra').length });
const geral = conta(todas);
const porArea = AREAS.map(([id, nome]) => ({ id, nome, ...conta(todas.filter((f) => f.areas.has(id))) }));
// A ciência (o que o motor, a Dani e os protocolos seguem): as áreas de treino, nutrição e saúde.
const ciencia = conta(todas.filter((f) => ['treino', 'nutricao', 'seguranca'].some((a) => f.areas.has(a))));

function texto() {
  const linhas = [];
  linhas.push('# As fontes do Toada, contadas');
  linhas.push('');
  linhas.push('Gerado pelo `scripts/contar_fontes.mjs` (DEC-295); não edite à mão. Depois de mexer na pesquisa, no `motor.md`, no');
  linhas.push('`ia.md` ou em `conhecimento/`, rode `node scripts/contar_fontes.mjs --gravar`. O site cita os números daqui.');
  linhas.push('');
  linhas.push('**Como conta:** uma fonte é um link único (sem "www.", sem a barra do fim, sem o "#" e sem os parâmetros de campanha;');
  linhas.push('os dois endereços do PubMed contam como um). Os links do próprio Toada não contam. Citação sem link (um livro citado');
  linhas.push('só pelo nome) também não: o número é o mínimo que dá para conferir. O tipo vem do endereço: **estudo** (periódico');
  linhas.push('científico, PubMed, repositório de universidade, preprint), **diretriz** (governo, conselho profissional, sociedade');
  linhas.push('científica, norma ou lei) e **outra** (empresa, documentação técnica, app, imprensa). Um link citado em duas áreas');
  linhas.push('conta uma vez no total e uma vez em cada área.');
  linhas.push('');
  linhas.push(`Arquivos lidos: ${arquivos.length - semArea.length} (docs/pesquisa/, docs/fluxo/motor.md, docs/fluxo/ia.md e conhecimento/).`);
  linhas.push('');
  linhas.push('| Área | Fontes | Estudos | Diretrizes | Outras |');
  linhas.push('| --- | --- | --- | --- | --- |');
  for (const a of porArea) linhas.push(`| ${a.nome} | ${a.total} | ${a.estudo} | ${a.diretriz} | ${a.outra} |`);
  linhas.push(`| **A ciência (treino, nutrição e saúde, sem repetir)** | **${ciencia.total}** | **${ciencia.estudo}** | **${ciencia.diretriz}** | **${ciencia.outra}** |`);
  linhas.push(`| **Todas, sem repetir** | **${geral.total}** | **${geral.estudo}** | **${geral.diretriz}** | **${geral.outra}** |`);
  linhas.push('');
  for (const [id, nome] of AREAS) {
    const lista = todas.filter((f) => f.areas.has(id)).sort((x, y) => x.tipo.localeCompare(y.tipo) || x.chave.localeCompare(y.chave));
    linhas.push(`## ${nome} (${lista.length})`);
    linhas.push('');
    for (const f of lista) linhas.push(`- ${f.tipo}: <${f.url}> (${[...f.arquivos].map((a) => '`' + a + '`').join(', ')})`);
    linhas.push('');
  }
  return linhas.join('\n');
}

if (semArea.length) { console.log('Arquivos sem área (acrescente em AREAS):\n  ' + semArea.join('\n  ')); process.exit(1); }
const novo = texto();
if (process.argv.includes('--gravar')) { fs.writeFileSync(path.join(RAIZ, SAIDA), novo); console.log(`Gravado o ${SAIDA}.`); }
if (process.argv.includes('--conferir')) {
  const gravado = fs.existsSync(path.join(RAIZ, SAIDA)) ? fs.readFileSync(path.join(RAIZ, SAIDA), 'utf8') : '';
  if (gravado !== novo) { console.log(`::error::O ${SAIDA} não bate com a contagem de agora: rode node scripts/contar_fontes.mjs --gravar`); process.exit(1); }
}
const iToada = process.argv.indexOf('--toada');
if (process.argv.includes('--conferir') && iToada > 0) {
  const dir = process.argv[iToada + 1];
  if (!dir || dir.startsWith('--')) { console.log('::error::--toada pede a pasta do toada (ex.: --toada ../toada).'); process.exit(1); }
  const pagina = path.join(dir, 'index.html');
  const html = fs.existsSync(pagina) ? fs.readFileSync(pagina, 'utf8') : '';
  const esperado = { total: geral.total, estudo: geral.estudo, diretriz: geral.diretriz, outra: geral.outra, ciencia: ciencia.total };
  for (const a of porArea) esperado[a.id] = a.total;
  const achados = [...html.matchAll(/data-fontes="([a-z]+)"[^>]*>([^<]*)</g)];
  if (!achados.length) console.log(`Aviso: o ${pagina} não cita os números das fontes (data-fontes).`);
  let erros = 0;
  for (const [, chave, valor] of achados) {
    const numero = Number(valor.replace(/\D/g, ''));
    if (!(chave in esperado)) { console.log(`::error::data-fontes="${chave}" no site: chave que o contar_fontes.mjs não conhece.`); erros++; }
    else if (numero !== esperado[chave]) { console.log(`::error::O site diz ${valor} em data-fontes="${chave}", e a contagem dá ${esperado[chave]}.`); erros++; }
  }
  if (erros) process.exit(1);
  if (achados.length) console.log(`Os ${achados.length} números das fontes no site batem com a contagem.`);
}
console.log(`Fontes, sem repetir: ${geral.total} (estudos ${geral.estudo}, diretrizes ${geral.diretriz}, outras ${geral.outra}).`);
console.log(`A ciência (treino, nutrição e saúde): ${ciencia.total} (estudos ${ciencia.estudo}, diretrizes ${ciencia.diretriz}).`);
for (const a of porArea) console.log(`  ${a.nome}: ${a.total} (estudos ${a.estudo}, diretrizes ${a.diretriz}, outras ${a.outra})`);
