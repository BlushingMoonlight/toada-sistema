#!/usr/bin/env node
// Toada — indice_decisoes.mjs (ADR 0017, item 9, do saas-standards): gera o docs/decisoes-indice.md, o índice curto das
// decisões que valem, a partir do docs/decisoes.md. As sessões leem o índice e buscam o trecho ("## DEC-NNN"), nunca o
// decisoes.md inteiro.
//
// O que entra: cada "## DEC-NNN — título", com o título numa linha. O que fica de fora: a decisão substituída por
// inteiro (o título diz "substituída", ou o texto diz "**Substituída pela DEC-NNN"). A substituída em parte fica, com a
// marca "em parte: DEC-NNN".
// Como rodar (na raiz do toada-sistema):
//   node scripts/indice_decisoes.mjs            → grava o índice
//   node scripts/indice_decisoes.mjs --conferir → sai com código 1 se o índice gravado não é o que sai do decisoes.md
//                                                 (a Action "Conferir a Fase 2" roda em todo PR)
import fs from 'node:fs'; import path from 'node:path';
import { fileURLToPath } from 'node:url';

const RAIZ = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const FONTE = path.join(RAIZ, 'docs', 'decisoes.md');
const INDICE = path.join(RAIZ, 'docs', 'decisoes-indice.md');

const texto = fs.readFileSync(FONTE, 'utf8');
const blocos = texto.split(/^(?=## DEC-\d+ )/m).filter((b) => b.startsWith('## DEC-'));
const vigentes = [];
let fora = 0;
// 1ª passada: o título e o texto de cada decisão, e quem cada uma diz que substitui ("Substitui a parte ... da DEC-X",
// "Substitui, na DEC-X, ...", "substitui a DEC-X nesse ponto"): a antiga ganha a marca "em parte" da nova.
const lidas = [];
const substituidaPor = {};
for (const b of blocos) {
  const [cab, ...corpo] = b.split('\n');
  const m = cab.match(/^## (DEC-\d+) — (.+)$/);
  if (!m) { console.log(`::error::Cabeçalho fora do padrão "## DEC-NNN — título" (com o travessão): ${cab}`); process.exit(1); }
  const resto = corpo.join('\n');
  lidas.push({ num: m[1], titulo: m[2], resto });
  for (const x of resto.matchAll(/\b[Ss]ubstitui\b[^.\n]{0,80}?(DEC-\d+)/g)) {
    if (x[1] !== m[1]) (substituidaPor[x[1]] ||= new Set()).add(m[1]);
  }
}
for (const { num, titulo, resto } of lidas) {
  // Substituída por inteiro: o título diz, ou o texto marca em negrito "**Substituída pela/por DEC-NNN" (a marca da
  // regra do decisoes.md; "em parte" nunca vem nesse negrito).
  if (/substituída/i.test(titulo) || /\*\*Substituída (?:pela|por)\s+DEC-\d+/.test(resto)) { fora++; continue; }
  // Em parte: "substituída em parte pela", "em parte substituída por" e "a parte ... substituída pela DEC-NNN".
  const parte = new Set([...resto.matchAll(/(?:substituída em parte|em parte substituída|\bparte\b[^.\n]{0,60}?substituída) (?:pela|por)\s+(DEC-\d+)/gi)].map((x) => x[1]));
  for (const n of substituidaPor[num] || []) parte.add(n);
  const lista = [...parte].sort((a, b) => Number(a.slice(4)) - Number(b.slice(4)));
  vigentes.push(`- **${num}** ${titulo}${lista.length ? ` (em parte: ${lista.join(', ')})` : ''}`);
}

const saida = `# Índice das decisões que valem

Gerado pelo \`scripts/indice_decisoes.mjs\` a partir do [decisoes.md](decisoes.md); não edite à mão. ${vigentes.length}
decisões valem; ${fora} substituídas por inteiro ficam de fora. Para ler uma, busque \`## DEC-NNN\` no decisoes.md e leia só
o trecho dela. "Em parte" diz qual decisão mais nova muda um pedaço dela.

${vigentes.join('\n')}
`;

if (process.argv.includes('--conferir')) {
  const atual = fs.existsSync(INDICE) ? fs.readFileSync(INDICE, 'utf8') : '';
  if (atual !== saida) {
    console.log('::error title=Índice das decisões::O docs/decisoes-indice.md não é o que sai do decisoes.md. Rode node scripts/indice_decisoes.mjs e faça o commit.');
    process.exit(1);
  }
  console.log(`OK índice das decisões: ${vigentes.length} valem, ${fora} substituídas fora.`);
} else {
  fs.writeFileSync(INDICE, saida);
  console.log(`Gravado o docs/decisoes-indice.md: ${vigentes.length} valem, ${fora} substituídas fora.`);
}
