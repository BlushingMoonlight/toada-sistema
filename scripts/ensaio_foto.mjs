#!/usr/bin/env node
// Toada — ensaio_foto.mjs (DEC-190): o ensaio da foto da refeição com os dois modelos, antes de ligar a foto. É o teste
// das 50 fotos (docs/pesquisa/tecnico.md): pratos fotografados e pesados na balança de cozinha.
// Manda as fotos de cenarios/fotos/ (só pratos, nunca pessoas) e o que se espera de cada uma (cenarios/fotos.json) ao
// workflow 79 (/webhook/ensaio-dani, tipo "foto"), de 10 em 10. O 79 pergunta à API do Claude com as mesmas funções da
// foto (workflow 31) e o rascunho das instruções, e devolve, por foto e modelo, a conferência do 31, os itens certos, o
// erro das calorias contra a balança, o custo e o cache. Escreve a tabela no resumo da Action (GITHUB_STEP_SUMMARY).
//
// Como rodar:
//   node scripts/ensaio_foto.mjs --conferir   (só confere cenarios/fotos.json e as imagens; sem rede, roda em qualquer lugar)
//   node scripts/ensaio_foto.mjs              (o ensaio de verdade: só na main, pela Action "Publicar no banco e no n8n"
//                                              com "Ensaio da foto" marcado no Run workflow; precisa de N8N_URL,
//                                              DEPLOY_TOKEN e da prova OIDC, e da credencial da API do Claude no n8n)
// Escreve também no log da Action uma linha por resposta (a foto, o modelo, o status HTTP, a conferência, os tokens e
// o custo; nunca o texto da resposta), para ler sem abrir a página, como o ensaio da Dani (DEC-195).
// Sai com 1 se um pedido falhar ou se nenhuma chamada à API deu certo (todas sem status 200 ou sem tokens): a Action
// termina vermelha. Uma foto que o modelo erra não derruba o passo: ela aparece na tabela e no log.
import fs from 'node:fs'; import path from 'node:path';
import { fileURLToPath } from 'node:url';

const RAIZ = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const arq = JSON.parse(fs.readFileSync(path.join(RAIZ, 'cenarios', 'fotos.json'), 'utf8'));
const fotos = arq.fotos;
const PASTA = path.join(RAIZ, 'cenarios', 'fotos');
const TIPOS = { '.jpg': 'image/jpeg', '.jpeg': 'image/jpeg', '.png': 'image/png', '.webp': 'image/webp' };
const MAX = 1500000;   // o mesmo do workflow 31 e da ia_config.foto_bytes

// Os metadados de uma imagem (DEC-193). Na dúvida, recusa: só passa o arquivo que a conferência lê inteiro e que só
// tem os pedaços da própria imagem. JPEG: começa no SOI, cada segmento com o tamanho certo, só APP0 (JFIF) e os da
// imagem (nada de APP1 a APP15, que levam EXIF, XMP e IPTC, nem COM), e nada depois do EOI. PNG: a assinatura, só os
// pedaços da imagem (nada de eXIf, tEXt, iTXt, zTXt, tIME) e o IEND no fim. WebP: RIFF…WEBP, só VP8, VP8L, VP8X,
// ALPH e ICCP, com os tamanhos certos.
function temMetadados(b, ext) {
  try {
    if (ext === '.jpg' || ext === '.jpeg') return !jpegLimpo(b);
    if (ext === '.png') return !pngLimpo(b);
    if (ext === '.webp') return !webpLimpo(b);
  } catch (e) { return true; }
  return true;
}
function jpegLimpo(b) {
  if (b.length < 4 || b[0] !== 0xFF || b[1] !== 0xD8) return false;
  const DA_IMAGEM = new Set([0xE0, 0xDB, 0xC4, 0xDD, 0xC0, 0xC1, 0xC2]);
  let i = 2;
  for (;;) {
    if (i + 2 > b.length || b[i] !== 0xFF) return false;
    const m = b[i + 1];
    if (m === 0xD9) return i + 2 === b.length;                 // o EOI, e nada depois
    if (i + 4 > b.length) return false;
    if (!DA_IMAGEM.has(m) && m !== 0xDA) return false;          // APP1 a APP15, COM ou outro: recusa
    const tam = b.readUInt16BE(i + 2);
    if (tam < 2 || i + 2 + tam > b.length) return false;
    i += 2 + tam;
    if (m !== 0xDA) continue;
    // Os dados da imagem depois do SOS: FF00 e RST0 a RST7 fazem parte deles; outro marcador encerra.
    while (i + 1 < b.length && !(b[i] === 0xFF && b[i + 1] !== 0x00 && !(b[i + 1] >= 0xD0 && b[i + 1] <= 0xD7))) i++;
    if (i + 1 >= b.length) return false;
  }
}
function pngLimpo(b) {
  const ASSINATURA = '89504e470d0a1a0a';
  if (b.length < 8 || b.toString('hex', 0, 8) !== ASSINATURA) return false;
  const DA_IMAGEM = new Set(['IHDR', 'PLTE', 'IDAT', 'tRNS', 'gAMA', 'cHRM', 'sRGB', 'iCCP', 'sBIT', 'pHYs', 'bKGD']);
  for (let i = 8; ;) {
    if (i + 12 > b.length) return false;
    const tam = b.readUInt32BE(i), tipo = b.toString('latin1', i + 4, i + 8);
    if (i + 12 + tam > b.length) return false;
    if (tipo === 'IEND') return tam === 0 && i + 12 === b.length;
    if (!DA_IMAGEM.has(tipo)) return false;
    i += 12 + tam;
  }
}
function webpLimpo(b) {
  if (b.length < 12 || b.toString('latin1', 0, 4) !== 'RIFF' || b.toString('latin1', 8, 12) !== 'WEBP') return false;
  if (b.readUInt32LE(4) + 8 !== b.length) return false;
  const DA_IMAGEM = new Set(['VP8 ', 'VP8L', 'VP8X', 'ALPH', 'ICCP']);
  for (let i = 12; i < b.length;) {
    if (i + 8 > b.length) return false;
    const tipo = b.toString('latin1', i, i + 4), tam = b.readUInt32LE(i + 4);
    if (!DA_IMAGEM.has(tipo)) return false;
    i += 8 + tam + (tam % 2);
    if (i > b.length) return false;
  }
  return true;
}

// O formato (o 79 e a toada.gravar_ensaio_fotos conferem de novo).
const erros = [];
if (!Array.isArray(fotos) || fotos.length > 60) erros.push('fotos: uma lista de até 60');
const ids = new Set();
const prontas = [];
for (const f of fotos || []) {
  const onde = `foto "${f.id}"`;
  if (!/^[a-z0-9_]{1,40}$/.test(String(f.id || ''))) { erros.push(`${onde}: id fora do padrão (a-z, 0-9 e _)`); continue; }
  if (ids.has(f.id)) erros.push(`${onde}: id repetido`); ids.add(f.id);
  if (!f.titulo || String(f.titulo).length > 120) erros.push(`${onde}: título de 1 a 120 letras`);
  if (f.nao_e_comida !== undefined && typeof f.nao_e_comida !== 'boolean') erros.push(`${onde}: nao_e_comida é true ou false`);
  const itens = f.itens || [];
  if (!Array.isArray(itens) || itens.some(i => !Number.isInteger(i.codigo_taco) || i.codigo_taco < 1 || i.codigo_taco > 597 || !(i.gramas > 0 && i.gramas <= 3000)))
    erros.push(`${onde}: itens de { codigo_taco (1 a 597), gramas (até 3000) }`);
  if (f.nao_e_comida === true ? itens.length : !itens.length) erros.push(`${onde}: ${f.nao_e_comida ? 'a foto que não é comida não tem itens' : 'o prato precisa dos itens pesados'}`);
  // Só pratos inventados ou fotografados para o ensaio: nada com cara de e-mail ou telefone no texto.
  if (/@|\b\d{4,5}-?\d{4}\b/.test(JSON.stringify(f))) erros.push(`${onde}: parece ter e-mail ou telefone`);
  const ext = Object.keys(TIPOS).find(e => fs.existsSync(path.join(PASTA, f.id + e)));
  if (!ext) { erros.push(`${onde}: falta cenarios/fotos/${f.id}.jpg (ou .png, .webp)`); continue; }
  const dados = fs.readFileSync(path.join(PASTA, f.id + ext));
  if (dados.length > MAX) erros.push(`${onde}: a imagem passa de 1,5 MB (reduza a 1024 px, como o app)`);
  // O repositório é público (DEC-193): nenhuma imagem leva metadados. A foto do iPhone guarda no EXIF o lugar onde foi
  // tirada (o GPS da casa), o aparelho e a hora; o PR que traz as fotos as regrava sem eles.
  if (temMetadados(dados, ext)) erros.push(`${onde}: a imagem tem metadados (EXIF, XMP, IPTC, o lugar da foto) ou um formato que a conferência não lê inteiro: regrave sem eles (ImageMagick com -strip) antes do commit`);
  prontas.push({ id: f.id, titulo: String(f.titulo), nao_e_comida: f.nao_e_comida === true, itens, tipo: TIPOS[ext], imagem: dados.toString('base64') });
}
// Na pasta, só <id>.<jpg, jpeg, png ou webp em minúsculas> de uma linha de cenarios/fotos.json, um arquivo por id:
// qualquer outro arquivo (.JPG, .heic, .tif, uma segunda versão da mesma foto) nunca seria conferido (DEC-193).
if (fs.existsSync(PASTA)) {
  const porId = {};
  for (const nome of fs.readdirSync(PASTA)) {
    const ext = path.extname(nome), id = path.basename(nome, ext);
    if (!TIPOS[ext] || !ids.has(id)) { erros.push(`cenarios/fotos/${nome}: só entra <id>.jpg, .jpeg, .png ou .webp (minúsculas) de uma linha de cenarios/fotos.json`); continue; }
    porId[id] = (porId[id] || 0) + 1;
    if (porId[id] === 2) erros.push(`cenarios/fotos/${id}: mais de um arquivo para a mesma foto`);
  }
}
if (erros.length) { for (const e of erros) console.log('::error title=cenarios/fotos.json::' + e); process.exit(1); }
console.log(`cenarios/fotos.json: ${prontas.length} foto(s) no formato.`);
if (process.argv.includes('--conferir')) process.exit(0);

if (!prontas.length) { console.log('::error title=Ensaio da foto::Sem fotos em cenarios/fotos.json (o teste das 50 fotos é do Jean: pratos pesados na balança).'); process.exit(1); }
if (process.env.GITHUB_REF && process.env.GITHUB_REF !== 'refs/heads/main') { console.log(`::error::O ensaio só roda da main (aqui: ${process.env.GITHUB_REF}).`); process.exit(1); }
const versao = process.env.GITHUB_SHA || '';
if (!/^[0-9a-f]{40}$/.test(versao)) { console.log('::error::Sem o commit da main (GITHUB_SHA).'); process.exit(1); }
const { BASE, TOKEN, pedirWebhook } = await import('./n8n_00.mjs');
if (!BASE || !TOKEN) { console.log('::error::Faltam os segredos N8N_URL e/ou DEPLOY_TOKEN.'); process.exit(1); }

const linhas = [];
const chamadas = new Map();
const porModelo = {};
for (let i = 0; i < prontas.length; i += 10) {
  let r;
  try { r = await pedirWebhook('ensaio-dani', 'toada-ensaio-dani', { tipo: 'foto', versao, fotos: prontas.slice(i, i + 10) }); }
  catch (e) { console.log('::error title=Ensaio da foto::' + e.message); process.exit(1); }
  if (!r.ok || !r.j.linhas) {
    const txt = typeof r.j.erro === 'string' ? r.j.erro : JSON.stringify(r.j.erro || r.j.motivo || ('HTTP ' + r.status));
    console.log(`::error title=Ensaio da foto::${String(txt).replace(/\n/g, ' ')} (o 79 está ligado? a credencial da API do Claude existe no n8n?)`);
    process.exit(1);
  }
  linhas.push(...r.j.linhas);
  for (const c of Array.isArray(r.j.chamadas) ? r.j.chamadas : []) chamadas.set(c.id + '|' + c.modelo, c);
  for (const [m, v] of Object.entries(r.j.por_modelo || {})) {
    const s = porModelo[m] ??= { fotos: 0, tipo_certo: 0, itens_certos: 0, itens_esperados: 0, custo_usd: 0, com_cache: 0, erros: [] };
    for (const k of ['fotos', 'tipo_certo', 'itens_certos', 'itens_esperados', 'custo_usd', 'com_cache']) s[k] += Number(v[k]) || 0;
  }
}
for (const l of linhas) if (l.erro_kcal_pct !== null && l.erro_kcal_pct !== undefined && porModelo[l.modelo]) porModelo[l.modelo].erros.push(Number(l.erro_kcal_pct));

const num = (x, d = 4) => (x === null || x === undefined ? '—' : Number(x).toFixed(d));
const cel = s => String(s ?? '').replace(/\|/g, '/').replace(/\s+/g, ' ').slice(0, 300);
const mediana = a => { if (!a.length) return null; const s = [...a].sort((x, y) => x - y); const m = s.length >> 1; return s.length % 2 ? s[m] : (s[m - 1] + s[m]) / 2; };
const md = [];
md.push('## Ensaio da foto', '', `Versão ${versao.slice(0, 7)}, ${prontas.length} foto(s) de pratos pesados na balança. Instruções em rascunho (J8).`, '');
md.push('### Por modelo', '', '| Modelo | Fotos | Tipo certo (comida ou não) | Itens certos | Erro das calorias (mediana) | Custo (US$) | Com cache |', '| --- | ---: | ---: | ---: | ---: | ---: | ---: |');
for (const [m, v] of Object.entries(porModelo)) md.push(`| ${m} | ${v.fotos} | ${v.tipo_certo} | ${v.itens_certos} de ${v.itens_esperados} | ${v.erros.length ? num(mediana(v.erros), 1) + '%' : '—'} | ${num(v.custo_usd)} | ${v.com_cache} |`);
md.push('', '### Cada foto', '', '| Foto | Modelo | Conferência | Itens que vieram | Itens certos | Calorias (balança / foto) | Erro | Custo (US$) | Cache lido |',
  '| --- | --- | --- | --- | ---: | --- | ---: | ---: | ---: |');
for (const l of linhas) md.push(`| ${cel(l.titulo)} | ${cel(l.modelo)} | ${cel(l.conferencia)} | ${cel((l.itens || []).join(', '))} | ${l.itens_certos} de ${l.itens_esperados} | ${l.kcal_esperada ?? '—'} / ${l.kcal_veio ?? '—'} | ${l.erro_kcal_pct ?? '—'}${l.erro_kcal_pct !== null && l.erro_kcal_pct !== undefined ? '%' : ''} | ${num(l.custo_usd, 5)} | ${l.cache_leitura} |`);
md.push('', 'Como decidir (tecnico.md, o teste das 50 fotos): o modelo mais barato que não for pior em itens certos e em erro das calorias por mais de 5 pontos percentuais. Sem leitura do cache da 2ª foto em diante, algo que muda entrou antes da marca do cache (toada.corpo_foto).');
const texto = md.join('\n') + '\n';
if (process.env.GITHUB_STEP_SUMMARY) fs.appendFileSync(process.env.GITHUB_STEP_SUMMARY, texto); else console.log(texto);
// O log da Action: uma linha por resposta. O status HTTP e o erro da API vêm do 79 ("chamadas"); sem eles (um 79
// antigo), o status sai como "?".
const tokens = u => ['entrada', 'cache_leitura', 'cache_escrita', 'saida'].reduce((s, k) => s + (Number((u || {})[k]) || 0), 0);
let deram = 0;
for (const l of linhas) {
  const c = chamadas.get(l.id + '|' + l.modelo) || {};
  const u = l.uso || {};
  if (tokens(u) > 0 && (c.status_http === undefined || (c.status_http === 200 && !c.tipo))) deram++;
  const erro = c.erro ? ` erro=${JSON.stringify(String(c.erro).slice(0, 200))}` : '';
  console.log(`ensaio ${l.id} | ${l.modelo} | http ${c.status_http ?? '?'}${c.tipo ? ' ' + c.tipo : ''} | ${l.conferencia} | `
    + `tokens ${u.entrada ?? 0}/${u.cache_leitura ?? 0}/${u.cache_escrita ?? 0}/${u.saida ?? 0} | US$ ${num(l.custo_usd, 5)}${erro}`);
}
if (!linhas.length || deram === 0) {
  console.log(`::error title=Ensaio da foto::Nenhuma das ${linhas.length} chamada(s) à API do Claude deu certo (veja o status HTTP e o erro de cada linha acima).`);
  process.exit(1);
}
console.log(`::notice title=Ensaio da foto::${linhas.length} resposta(s), ${deram} com a API respondendo; a tabela está no resumo da Action.`);
