#!/usr/bin/env node
// Toada — verificar_conhecimento.mjs (DEC-051, DEC-052, DEC-058).
// Confere a base técnica em conhecimento/: os protocolos (Markdown com cabeçalho) e o catálogo de exercícios.
// Sai com código 1 se achar um erro. Não precisa de nada instalado além do Node 18 ou mais.
//
// Como rodar (na raiz do toada-sistema):
//   node scripts/verificar_conhecimento.mjs
//
// O que confere:
//   1. o cabeçalho de cada protocolo (conhecimento/<pasta>/*.md, menos LEIA-ME.md e MODELO.md): os campos
//      obrigatórios, o `id` igual ao caminho do arquivo, a versão, o estado e a assinatura de quem aprovou;
//   2. que nenhum número de `parametros` passe dos limites fixos de docs/pesquisa/ciencia.md ("Limites que o app nunca
//      ultrapassa", 1 a 14). Os limites ficam por cima de tudo, inclusive dos protocolos (DEC-051);
//   3. as regras de 14 a 17 (DEC-012): protocolo que vale para 14 a 17 não tem déficit, peso-alvo, sugestão de sal,
//      foto do corpo, teste de carga máxima, dose de suplemento nem leitura de exame pela Dani;
//   4. que o item do Modo profissional (`modo_profissional: sim`) seja só para 18 ou mais e nunca saia sem protocolo
//      aprovado (aviso enquanto for rascunho);
//   5. que todo exercício citado (lista `exercicios` e `ex:id` no texto) exista em conhecimento/exercicios.json, e que o
//      catálogo esteja completo (campos, substitutos que existem, ids únicos).

import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const RAIZ = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const BASE = path.join(RAIZ, 'conhecimento');
const erros = [];
const avisos = [];
const erro = (arq, msg) => erros.push(`${arq}: ${msg}`);
const aviso = (arq, msg) => avisos.push(`${arq}: ${msg}`);

// ---------- Os limites fixos (ciencia.md, "Limites que o app nunca ultrapassa") ----------
// min: o parâmetro não pode ficar abaixo; max: não pode passar. A coluna `limite` diz de onde vem.
export const LIMITES = {
  calorias_min_feminino: { min: 1200, limite: '1 (piso, feminino)' },
  calorias_min_masculino: { min: 1500, limite: '1 (piso, masculino)' },
  calorias_min_absoluto: { min: 801, limite: '1 (nunca 800 ou menos)' },
  deficit_max_pct_gasto: { max: 25, limite: '2 (déficit até 25% do gasto)' },
  deficit_max_kcal: { max: 750, limite: '2 (déficit até 750 kcal)' },
  perda_max_pct_peso_semana: { max: 1, limite: '3 (perda até 1% do peso por semana)' },
  ganho_max_pct_peso_semana: { max: 0.5, limite: '4 (ganho até 0,5% por semana)' },
  proteina_max_g_kg: { max: 2.4, limite: '5 (proteína até 2,4 g/kg)' },
  gordura_min_pct_calorias: { min: 20, limite: '6 (gordura nunca abaixo de 20%)' },
  agua_max_l_hora: { max: 1, limite: '7 (água até ~1 L/h no treino)' },
  sal_treino_min_horas: { min: 2, limite: '8 (sal só em treino de mais de 2 h ou calor)' },
  corrida_aumento_max_pct: { max: 10, limite: '9 (corrida até 10% acima do maior dos últimos 30 dias)' },
  carga_aumento_max_pct: { max: 5, limite: '10 (um degrau de carga, ~2,5 a 5%)' },
  series_max_musculo_semana: { max: 20, limite: '10 (até ~20 séries por músculo por semana)' },
  energia_disponivel_corte_kcal_kg_mm: { min: 30, limite: '12 (energia disponível, ~30 kcal/kg de massa magra)' },
  ul_ferro_mg: { max: 45, limite: '13 (teto do ferro)' },
  ul_vitamina_d_ug: { max: 100, limite: '13 (teto da vitamina D)' },
  ul_zinco_mg: { max: 40, limite: '13 (teto do zinco, adultos)' },
  ul_zinco_mg_14_17: { max: 34, limite: '13 (teto do zinco, 14 a 18 anos, DEC-068)' },
  ul_folato_ug: { max: 1000, limite: '13 (teto do folato, adultos)' },
  ul_folato_ug_14_17: { max: 800, limite: '13 (teto do folato, 14 a 18 anos)' },
  ul_calcio_mg_14_17: { max: 3000, limite: '13 (teto do cálcio, 14 a 18 anos)' },
  corrida_aumento_max_pct_14_17: { max: 5, limite: '14 (longão de 14 a 17 até +5%)' },
  retorno_gasto_treino_pct: { max: 50, limite: 'DEC-029 (volta 50% das calorias do treino)' },
  ajuste_semana_max_kcal: { max: 150, limite: 'DEC-029 (ajuste de até 150 kcal por semana)' },
};

// O que não existe de 14 a 17 (DEC-012, DEC-056, DEC-065, DEC-066): parâmetro com estes nomes tem de ser 0 ou "nao".
const PROIBIDO_14_17 = [/^deficit/, /^peso_alvo/, /^ritmo_perda/, /^sugestao_sal/, /^foto_corpo/, /^teste_carga_maxima/,
  /^dose_suplemento/, /^leitura_exame_dani/, /^bioimpedancia/, /^dobras/];

const AREAS = ['nutricao', 'treino', 'exames', 'medidas', 'micronutrientes'];
const ESTADOS = ['rascunho', 'em revisão', 'aprovado'];
const ASSINATURAS = { CRN: /CRN[- ]?\d/i, CREF: /CREF[- ]?\d/i, CRM: /CRM[- ]?\d|CRM\/[A-Z]{2}/i };
const OBRIGATORIOS = ['id', 'versao', 'titulo', 'area', 'assina', 'vale_para', 'modo_profissional', 'estado',
  'aprovado_por', 'aprovado_em', 'decisoes', 'fontes', 'parametros'];

// ---------- Leitura do cabeçalho (um pedaço pequeno de YAML, sem biblioteca) ----------
// Aceita: `chave: valor`; `chave:` seguida de linhas `  - item` (lista) ou `  sub: valor` (um nível de dicionário).
// Comentário depois de " #". Valor com vírgulas vira lista quando a chave pede lista.
export function lerCabecalho(texto) {
  const m = texto.match(/^---\n([\s\S]*?)\n---\n?/);
  if (!m) return null;
  const linhas = m[1].split('\n');
  const obj = {};
  let atual = null;
  const limpar = (v) => v.replace(/\s+#.*$/, '').trim();
  for (const bruta of linhas) {
    if (!bruta.trim() || bruta.trim().startsWith('#')) continue;
    const sub = bruta.match(/^\s{2,}(?:-\s+(.*)|([a-z0-9_]+):\s*(.*))$/i);
    if (sub && atual) {
      if (sub[1] !== undefined) {
        if (!Array.isArray(obj[atual])) obj[atual] = [];
        obj[atual].push(limpar(sub[1]));
      } else {
        if (typeof obj[atual] !== 'object' || Array.isArray(obj[atual]) || obj[atual] === null) obj[atual] = {};
        obj[atual][sub[2]] = limpar(sub[3]);
      }
      continue;
    }
    const top = bruta.match(/^([a-z0-9_]+):\s*(.*)$/i);
    if (!top) continue;
    atual = top[1];
    const v = limpar(top[2]);
    obj[atual] = v === '' ? null : v;
  }
  return { cab: obj, corpo: texto.slice(m[0].length) };
}

const comoLista = (v) => (Array.isArray(v) ? v : v ? String(v).split(',').map((s) => s.trim()).filter(Boolean) : []);
const numero = (v) => {
  const n = Number(String(v).replace(',', '.'));
  return Number.isFinite(n) ? n : null;
};

function listar(pasta) {
  if (!fs.existsSync(pasta)) return [];
  const saida = [];
  for (const nome of fs.readdirSync(pasta)) {
    const p = path.join(pasta, nome);
    if (fs.statSync(p).isDirectory()) saida.push(...listar(p));
    else saida.push(p);
  }
  return saida;
}

// ---------- 5. O catálogo de exercícios ----------
const CAMPOS_EXERCICIO = ['id', 'nome', 'musculos', 'equipamento', 'nivel', 'padrao_movimento', 'regiao_carga',
  'substitutos', 'contraindicacoes', 'como_fazer', 'adolescentes'];
let exercicios = new Map();
const CATALOGO = path.join(BASE, 'exercicios.json');
if (fs.existsSync(CATALOGO)) {
  let lista = null;
  try { lista = JSON.parse(fs.readFileSync(CATALOGO, 'utf8')); } catch (e) { erro('conhecimento/exercicios.json', `JSON inválido: ${e.message}`); }
  const itens = Array.isArray(lista) ? lista : (lista && Array.isArray(lista.exercicios) ? lista.exercicios : null);
  if (lista && !itens) erro('conhecimento/exercicios.json', 'esperava uma lista ou { "exercicios": [...] }');
  for (const ex of itens || []) {
    const rot = `exercicios.json (${ex && ex.id ? ex.id : 'sem id'})`;
    for (const c of CAMPOS_EXERCICIO) if (!(c in ex)) erro(rot, `falta o campo "${c}"`);
    if (ex.id && exercicios.has(ex.id)) erro(rot, 'id repetido');
    if (ex.id && !/^[a-z0-9]+(-[a-z0-9]+)*$/.test(ex.id)) erro(rot, 'id fora do padrão (minúsculas e hífen)');
    if (ex.id) exercicios.set(ex.id, ex);
    if (ex.como_fazer && (!Array.isArray(ex.como_fazer) || ex.como_fazer.length < 2)) erro(rot, '"como_fazer" precisa de pelo menos 2 passos');
    if (typeof ex.adolescentes !== 'boolean') erro(rot, '"adolescentes" precisa ser true ou false');
  }
  for (const ex of exercicios.values()) {
    for (const s of ex.substitutos || []) if (!exercicios.has(s)) erro(`exercicios.json (${ex.id})`, `substituto "${s}" não existe no catálogo`);
  }
}

// ---------- 1 a 4. Os protocolos ----------
const protocolos = listar(BASE).filter((p) => p.endsWith('.md') && !/(^|\/)(LEIA-ME|MODELO)\.md$/.test(p));
for (const arquivo of protocolos) {
  const rel = path.relative(RAIZ, arquivo);
  const lido = lerCabecalho(fs.readFileSync(arquivo, 'utf8'));
  if (!lido) { erro(rel, 'sem cabeçalho (--- no começo e no fim)'); continue; }
  const { cab, corpo } = lido;
  for (const c of OBRIGATORIOS) if (!(c in cab)) erro(rel, `falta o campo "${c}" no cabeçalho`);

  // id = pasta.arquivo
  const relBase = path.relative(BASE, arquivo).replace(/\.md$/, '');
  const idEsperado = relBase.split(path.sep).join('.');
  if (cab.id && cab.id !== idEsperado) erro(rel, `id "${cab.id}" diferente do caminho (esperado "${idEsperado}")`);
  const pasta = relBase.split(path.sep)[0];
  if (!AREAS.includes(pasta)) erro(rel, `pasta "${pasta}" fora das áreas (${AREAS.join(', ')})`);
  if (cab.area && cab.area !== pasta) erro(rel, `area "${cab.area}" diferente da pasta "${pasta}"`);
  if (cab.versao && !/^\d+\.\d+\.\d+$/.test(cab.versao)) erro(rel, 'versao fora do padrão (ex.: 0.1.0)');

  // estado e assinatura
  if (cab.estado && !ESTADOS.includes(cab.estado)) erro(rel, `estado "${cab.estado}" (use ${ESTADOS.join(', ')})`);
  const assina = comoLista(cab.assina).map((s) => s.toUpperCase());
  for (const a of assina) if (!ASSINATURAS[a]) erro(rel, `assina "${a}" (use CRN, CREF ou CRM)`);
  if (cab.estado === 'aprovado') {
    const por = comoLista(cab.aprovado_por).join(' ');
    for (const a of assina) if (ASSINATURAS[a] && !ASSINATURAS[a].test(por)) erro(rel, `aprovado sem a assinatura de ${a} em "aprovado_por" (nome e número do registro)`);
    if (!/^\d{4}-\d{2}-\d{2}$/.test(cab.aprovado_em || '')) erro(rel, 'aprovado sem "aprovado_em" (AAAA-MM-DD)');
    if (/^0\./.test(cab.versao || '')) erro(rel, 'versão aprovada começa em 1.0.0');
  } else {
    if (cab.aprovado_por || cab.aprovado_em) erro(rel, 'só protocolo aprovado tem "aprovado_por" e "aprovado_em"');
  }

  // para quem vale
  const vale = cab.vale_para && typeof cab.vale_para === 'object' ? cab.vale_para : {};
  for (const c of ['objetivos', 'niveis', 'faixa_etaria', 'condicoes']) if (!(c in vale)) erro(rel, `vale_para sem "${c}"`);
  const faixas = comoLista(vale.faixa_etaria);
  for (const f of faixas) if (!['18+', '14-17'].includes(f)) erro(rel, `faixa_etaria "${f}" (use 18+ e/ou 14-17)`);
  const adolescente = faixas.includes('14-17');

  // 4. Modo profissional
  const mp = String(cab.modo_profissional || '').toLowerCase();
  if (!['sim', 'nao'].includes(mp)) erro(rel, 'modo_profissional precisa ser "sim" ou "nao"');
  if (mp === 'sim' && adolescente) erro(rel, 'item do Modo profissional não vale de 14 a 17 (DEC-052, DEC-012)');

  // 2. os limites fixos
  const params = cab.parametros && typeof cab.parametros === 'object' && !Array.isArray(cab.parametros) ? cab.parametros : {};
  for (const [nome, valor] of Object.entries(params)) {
    const regra = LIMITES[nome];
    if (!regra) continue;
    const n = numero(valor);
    if (n === null) { erro(rel, `parâmetro "${nome}" não é número ("${valor}")`); continue; }
    if (regra.max !== undefined && n > regra.max) erro(rel, `"${nome}: ${valor}" passa do limite fixo ${regra.limite}: máximo ${regra.max}`);
    if (regra.min !== undefined && n < regra.min) erro(rel, `"${nome}: ${valor}" fica abaixo do limite fixo ${regra.limite}: mínimo ${regra.min}`);
  }
  if (adolescente && params.ul_zinco_mg !== undefined && numero(params.ul_zinco_mg) > 34) erro(rel, 'de 14 a 17, o teto do zinco é 34 mg (DEC-068)');
  if (adolescente && params.ul_folato_ug !== undefined && numero(params.ul_folato_ug) > 800) erro(rel, 'de 14 a 17, o teto do folato é 800 µg');
  if (adolescente && params.corrida_aumento_max_pct !== undefined && numero(params.corrida_aumento_max_pct) > 5) erro(rel, 'de 14 a 17, o longão sobe no máximo 5% (limite 14)');

  // 3. as regras de 14 a 17
  if (adolescente) {
    for (const [nome, valor] of Object.entries(params)) {
      if (!PROIBIDO_14_17.some((re) => re.test(nome))) continue;
      const v = String(valor).toLowerCase();
      if (!(v === '0' || v === 'nao' || v === 'não' || v === 'nunca')) erro(rel, `"${nome}: ${valor}" não existe de 14 a 17 (DEC-012): use 0 ou "nao"`);
    }
  }

  // 5. os exercícios citados
  const citados = new Set([...comoLista(cab.exercicios), ...[...corpo.matchAll(/`ex:([a-z0-9-]+)`/g)].map((m) => m[1])]);
  for (const id of citados) if (!exercicios.has(id)) erro(rel, `exercício "${id}" não existe em conhecimento/exercicios.json`);

  // fontes e decisões
  if (comoLista(cab.fontes).length === 0) erro(rel, 'sem fontes');
  if (!/DEC-\d{3}/.test(comoLista(cab.decisoes).join(' '))) erro(rel, 'sem a DEC que o sustenta');
  if (cab.estado !== 'aprovado') aviso(rel, `${cab.estado || 'sem estado'}: não vale para o motor até ser aprovado`);
}

// ---------- Resultado ----------
if (!protocolos.length && !exercicios.size) avisos.push('nenhum protocolo nem exercício encontrado em conhecimento/');
for (const a of avisos) console.log(`aviso: ${a}`);
if (erros.length) {
  console.error(`\nX ${erros.length} problema(s) na base técnica:`);
  for (const e of erros) console.error(`   - ${e}`);
  process.exit(1);
}
console.log(`\nOK Base técnica conferida: ${protocolos.length} protocolo(s), ${exercicios.size} exercício(s); limites fixos, 14 a 17, Modo profissional, assinaturas e exercícios.`);
