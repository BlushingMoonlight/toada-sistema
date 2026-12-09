#!/usr/bin/env node
// Toada — testar_metas.mjs (DEC-174): a conta das metas do servidor (toada.calcular_metas, sql/021) dá o mesmo número
// que o motor do app (app/motor.js do toada) em cada cenário de cenarios/cenarios.json e em cada caso de borda de
// cenarios/bordas.json (os 18 anos de hoje e de amanhã, o modo cuidado).
//
// O que faz: para cada cenário, grava a pessoa inventada no banco de teste numa transação que volta atrás, chama a
//   toada.calcular_metas e compara o gasto, as calorias, a proteína, a água e as refeições com o que o motor devolve
//   para a mesma entrada. A única diferença esperada: no modo cuidado, o servidor nunca faz déficit (motor.md, peça 4);
//   o app nem mostra a proposta nesse caso.
// Como rodar (depois do scripts/testar_sql.mjs, que deixa o banco toada_teste pronto; com o toada ao lado):
//   node scripts/testar_metas.mjs                     (o motor em ../toada/app/motor.js)
//   node scripts/testar_metas.mjs --motor <arquivo>   (outro motor)
// Lê PGHOST, PGPORT, PGUSER e PGPASSWORD do ambiente. Só pessoas inventadas; nunca rode contra o banco de produção.
import fs from 'node:fs'; import path from 'node:path'; import vm from 'node:vm';
import { execFileSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const RAIZ = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const args = process.argv.slice(2);
const i = args.indexOf('--motor');
const ARQ_MOTOR = i === -1 ? path.resolve(RAIZ, '..', 'toada', 'app', 'motor.js') : path.resolve(args[i + 1]);
if (!fs.existsSync(ARQ_MOTOR)) { console.log(`::error::Não achei o motor em ${ARQ_MOTOR}. Use --motor <arquivo>.`); process.exit(1); }
const modulo = { exports: {} };
vm.runInNewContext(fs.readFileSync(ARQ_MOTOR, 'utf8'), { module: modulo, exports: modulo.exports, console, Date, Math, JSON });
const Motor = modulo.exports;

const bruto = JSON.parse(fs.readFileSync(path.join(RAIZ, 'cenarios', 'cenarios.json'), 'utf8'));
// Os casos de borda: a data de nascimento sai de hoje em Brasília (a mesma data da toada.faixa_etaria e do motor), menos
// os anos e os dias de cada caso, para ele ficar na borda em qualquer dia (cenarios/bordas.json).
const AGORA = new Date();
const hoje = new Date(AGORA.getTime() - 3 * 3600 * 1000);
// No 29 de fevereiro, o ano do nascimento pode não ter o dia: vale o 28 (o dia não pode passar para março).
const nascimento = ({ anos, dias }) => {
  const a = hoje.getUTCFullYear() - anos, m = hoje.getUTCMonth();
  const d = Math.min(hoje.getUTCDate(), new Date(Date.UTC(a, m + 1, 0)).getUTCDate());
  return new Date(Date.UTC(a, m, d - dias)).toISOString().slice(0, 10);
};
const bordas = JSON.parse(fs.readFileSync(path.join(RAIZ, 'cenarios', 'bordas.json'), 'utf8')).bordas
  .map(b => ({ cenario: b.borda, titulo: b.titulo, entrada: { ...b.entrada, data_nascimento: nascimento(b.idade) } }));
const cenarios = [...(Array.isArray(bruto) ? bruto : bruto.cenarios), ...bordas];

const lit = v => v === null || v === undefined ? 'NULL' : typeof v === 'number' ? String(v) : typeof v === 'boolean' ? String(v)
  : `'${String(v).replace(/'/g, "''")}'`;
const MODALIDADES = ['musculacao', 'corrida', 'caminhada', 'bike'];

// Um bloco por cenário: grava, calcula e imprime uma linha "cenario|json"; tudo volta atrás no fim.
let sql = 'BEGIN;\nALTER TABLE toada.pessoas DISABLE TRIGGER pessoa_aceita;\n';
cenarios.forEach((c, n) => {
  const e = c.entrada, corpo = e.corpo || {}, s = e.saude || {}, a = e.antes || {};
  const id = `00000000-0000-4000-8000-${String(n + 1).padStart(12, '0')}`;
  const mods = (e.modalidades || ['musculacao']).filter(m => MODALIDADES.includes(m));
  sql += `INSERT INTO toada.pessoas (id, email, nome, data_nascimento, estado, rotina_trabalho) VALUES ('${id}', 'cenario${String(c.cenario).toLowerCase()}@exemplo.test', 'Cenário ${c.cenario}', ${lit(e.data_nascimento)}, 'ativa', ${lit(e.rotina_trabalho)});\n`;
  sql += `INSERT INTO toada.corpo (pessoa_id, sexo_calculo, altura_cm) VALUES ('${id}', ${lit(corpo.sexo_calculo)}, ${lit(corpo.altura_cm)});\n`;
  if (corpo.peso_kg && !corpo.sem_peso) sql += `INSERT INTO toada.pesagens (pessoa_id, peso_kg) VALUES ('${id}', ${lit(corpo.peso_kg)});\n`;
  if (s.respondida !== false && e.saude) {
    const b = k => lit(s[k] === true);
    sql += `INSERT INTO toada.saude (pessoa_id, dor_peito, tontura_desmaio, problema_coracao, pressao_sem_controle, medico_evitar, osso_articulacao, outra_cronica, remedio_cronico, doenca_renal, liberacao_medica, gestacao, gestacao_data, diabetes_insulina, remedio_emagrecer, historico_ta) VALUES ('${id}', ${b('dor_peito')}, ${b('tontura_desmaio')}, ${b('problema_coracao')}, ${b('pressao_sem_controle')}, ${b('medico_evitar')}, ${b('osso_articulacao')}, ${b('outra_cronica')}, ${b('remedio_cronico')}, ${b('doenca_renal')}, ${lit(s.liberacao_medica || null)}, ${lit(s.gestacao || 'nao')}, ${s.gestacao && s.gestacao !== 'nao' ? 'current_date' : 'NULL'}, ${lit(a.diabetes_insulina || null)}, ${lit(a.remedio_emagrecer || null)}, ${lit(a.historico_ta || null)});\n`;
  }
  sql += `INSERT INTO toada.objetivos (pessoa_id, objetivo, modalidades, local_treino, dias_treino) VALUES ('${id}', ${lit(e.objetivo)}, ARRAY[${mods.map(lit).join(', ')}]::text[], ${mods.includes('musculacao') ? lit(e.local_treino || 'academia_completa') : 'NULL'}, ${lit(e.dias_treino || 3)});\n`;
  sql += `SELECT '${c.cenario}|' || toada.calcular_metas('${id}')::text;\n`;
});
sql += 'ROLLBACK;\n';

let saida;
try {
  saida = execFileSync('psql', ['-X', '-q', '-t', '-A', '-v', 'ON_ERROR_STOP=1', '-d', 'toada_teste'], { input: sql, encoding: 'utf8' });
} catch (e) { console.log(`::error::O banco recusou um cenário: ${String(e.stderr || e.message).slice(0, 500)}`); process.exit(1); }
const doBanco = Object.fromEntries(saida.split('\n').filter(l => l.includes('|')).map(l => { const k = l.indexOf('|'); return [l.slice(0, k), JSON.parse(l.slice(k + 1))]; }));

const CAMPOS = ['gasto', 'calorias', 'proteina', 'agua', 'refeicoes'];
const RESTRICOES = ['faixa_etaria', 'modo_cuidado'];
let falhas = 0;
for (const c of cenarios) {
  const app = Motor.metas(c.entrada, AGORA);   // o mesmo agora das datas: a virada da meia-noite não separa app e servidor
  const srv = doBanco[c.cenario];
  if (!srv) { console.log(`✗ ${c.cenario}: o banco não devolveu nada`); falhas++; continue; }
  const esperado = { ...app };
  // Modo cuidado: o servidor não faz déficit; as calorias ficam no gasto e a proteína em 1,6 g/kg.
  const cuidado = srv.restricoes && srv.restricoes.modo_cuidado && c.entrada.objetivo === 'perder_gordura';
  if (cuidado && app.gasto !== null) {
    esperado.calorias = app.gasto;
    if (app.proteina !== null) esperado.proteina = Math.round(1.6 * Number(c.entrada.corpo.peso_kg));
  }
  const dif = CAMPOS.filter(k => (esperado[k] ?? null) !== (srv[k] === undefined ? null : srv[k] === null ? null : Number(srv[k])));
  // A faixa e o modo cuidado também batem: é o que decide a conta na borda dos 18 anos e no modo cuidado.
  for (const k of RESTRICOES) if ((app.restricoes || {})[k] !== (srv.restricoes || {})[k]) dif.push(`restricoes.${k}`);
  if (dif.length) {
    falhas++;
    console.log(`✗ ${c.cenario} ${c.titulo}: ` + dif.map(k => k.startsWith('restricoes.') ? `${k} app ${app.restricoes[k.slice(11)]} × servidor ${(srv.restricoes || {})[k.slice(11)]}` : `${k} app ${esperado[k]} × servidor ${srv[k]}`).join('; '));
  } else {
    console.log(`✓ ${c.cenario} ${c.titulo}` + (cuidado ? ' (modo cuidado: sem déficit no servidor)' : ''));
  }
}
if (falhas) { console.log(`::error::${falhas} cenário(s) com a conta do servidor diferente da do app.`); process.exit(1); }
console.log(`A conta das metas do servidor bate com a do app nos ${cenarios.length - bordas.length} cenários e nos ${bordas.length} casos de borda.`);
