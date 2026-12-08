// Gera o sql/027_alimentos.sql, a base de alimentos do Toada, a partir de dados/alimentos/ (DEC-182).
// O que faz:
//   node scripts/gerar_alimentos.mjs             → lê dados/alimentos/taco.csv e medidas.csv e grava o sql/027_alimentos.sql
//   node scripts/gerar_alimentos.mjs --conferir  → sai com código 1 se o sql/027 gravado não é o que sai dos dados
//                                                  (Action "Conferir n8n e SQL", em todo PR que mexe em dados/ ou sql/)
//   node scripts/gerar_alimentos.mjs --extrair <taco.txt> <medidas.txt>
//                                                → refaz os dois CSV a partir do texto dos PDFs (pdftotext -layout), como
//                                                  conta o dados/alimentos/LEIA-ME.md. Os PDFs não ficam no repositório.
// As regras da família e das marcas (fonte de ferro, de cálcio, leguminosa, fruta ou verdura, tempero, origem animal)
// ficam aqui, escritas a partir de conhecimento/nutricao/ideias-refeicao.md (seção 2) e
// conhecimento/micronutrientes/grupos-semana.md ("Os grupos que o app conta" e "Como cada registro conta"). O que não
// está escrito lá fica vazio, nunca inventado. Os alergênicos (contem) ficam vazios: nenhuma regra escrita (Q-231).
import fs from 'node:fs'; import path from 'node:path';
import { fileURLToPath } from 'node:url';

const RAIZ = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const DADOS = path.join(RAIZ, 'dados', 'alimentos');
const SAIDA = path.join(RAIZ, 'sql', '027_alimentos.sql');
const COLS = ['kcal', 'proteina', 'carboidrato', 'lipidios', 'fibra', 'sodio', 'calcio', 'ferro', 'potassio', 'magnesio', 'zinco'];

// ---------------------------------------------------------------------------------------------------------------
// 1. Extrair da TACO e das medidas do IBGE (só quando os PDFs mudam; o resultado são os dois CSV do repositório)
// ---------------------------------------------------------------------------------------------------------------
const GRUPOS = ['Cereais e derivados', 'Verduras, hortaliças e derivados', 'Frutas e derivados', 'Gorduras e óleos',
  'Pescados e frutos do mar', 'Carnes e derivados', 'Leite e derivados', 'Bebidas (alcoólicas e não alcoólicas)',
  'Ovos e derivados', 'Produtos açucarados', 'Miscelâneas', 'Outros alimentos industrializados', 'Alimentos preparados',
  'Leguminosas e derivados', 'Nozes e sementes'];
// "NA" (não aplicável), "Tr" (traço) e "*" (análise a refazer) viram vazio, e a célula em branco (análise não
// solicitada) também: vazio nunca vira zero.
const VAL = /^(NA|Tr|\*|-?\d+(,\d+)?[a-z]?)$/;
const valor = (t) => (!t || /^(NA|Tr|\*)$/.test(t) ? '' : t.replace(/[a-z]$/, '').replace(',', '.'));

function extrairTaco(arquivo) {
  const L = fs.readFileSync(arquivo, 'utf8').replace(/\f/g, '').split('\n');
  const ini = L.findIndex((l) => l.startsWith('Tabela 1. Composição'));
  const fim = L.findIndex((l, i) => i > ini && /^Tabela 2/.test(l));
  if (ini < 0 || fim < 0) throw new Error('não achei a Tabela 1 no texto da TACO');
  let modo = null, cols = null, grupo = null;
  const A = {}, B = {};
  // As colunas pelo centro de cada unidade na linha do cabeçalho: o valor vai para a coluna mais perto. Assim a célula
  // em branco não puxa os valores da direita para a esquerda.
  const centros = (l) => [...l.matchAll(/\((%|kcal|kJ|g|mg|µg)\)/g)].map((m) => m.index + m[0].length / 2);
  for (let i = ini; i < fim; i++) {
    const l = L[i];
    if (/Umidade/.test(l)) { modo = 'A'; continue; }
    if (/Manganês/.test(l)) { modo = 'B'; continue; }
    if (GRUPOS.includes(l.trim())) { grupo = l.trim(); continue; }
    if (/^\s*Alimento\b.*\(/.test(l)) { cols = centros(l); continue; }
    const m = l.match(/^(\s*)(\d{1,3})(\s+)(\S.*)$/);
    if (!m || !modo) continue;
    const n = Number(m[2]);
    const off = m[1].length + m[2].length + m[3].length;
    const pec = [...m[4].matchAll(/\S+(?: \S+)*/g)].map((x) => ({ t: x[0], c: off + x.index + x[0].length / 2 }));
    let nome = null, vals = pec;
    if (modo === 'A') { nome = pec[0].t; vals = pec.slice(1); }
    const out = Array(cols.length).fill('');
    for (const v of vals) {
      if (!VAL.test(v.t)) throw new Error(`linha ${i + 1}: valor estranho "${v.t}"`);
      let k = 0, d = Infinity;
      cols.forEach((c, j) => { const dd = Math.abs(c - v.c); if (dd < d) { d = dd; k = j; } });
      if (out[k]) throw new Error(`linha ${i + 1}: dois valores na mesma coluna`);
      out[k] = v.t;
    }
    // A nota de rodapé no fim do nome ("Cana, aguardente 1", "Cerveja, pilsen 2") sai.
    if (modo === 'A') A[n] = { nome: nome.replace(/ \d$/, ''), v: out, grupo };
    else B[n] = out;
  }
  const ids = Object.keys(A).map(Number).sort((a, b) => a - b);
  if (ids.length !== 597 || Object.keys(B).length !== 597) throw new Error(`esperava 597 alimentos, achei ${ids.length} e ${Object.keys(B).length}`);
  // A: Umidade, kcal, kJ, Proteína, Lipídeos, Colesterol, Carboidrato, Fibra, Cinzas, Cálcio, Magnésio.
  // B: Manganês, Fósforo, Ferro, Sódio, Potássio, Cobre, Zinco, ...
  const linhas = ['codigo_taco;nome;grupo;' + COLS.join(';')];
  for (const n of ids) {
    const a = A[n].v, b = B[n];
    const v = [a[1], a[3], a[6], a[4], a[7], b[3], a[9], b[2], b[4], a[10], b[6]].map(valor);
    linhas.push([n, A[n].nome, A[n].grupo, ...v].join(';'));
  }
  return linhas.join('\n') + '\n';
}

// As medidas: [código TACO, código IBGE, preparação IBGE, [códigos das medidas]]. O critério (LEIA-ME): o alimento e a
// preparação do IBGE são os da TACO, e o texto de referência do IBGE nomeia a mesma medida (a palavra abaixo).
const ESCOLHA = [
  [3, '6300101', 99, [16, 12, 28, 17]], [1, '6300201', 99, [16, 12, 28]], [53, '8000105', 99, [103, 78]],
  [140, '8000801', 99, [103, 104]], [7, '6500401', 99, [16, 15]], [122, '6501401', 99, [16, 15]],
  [13, '8002201', 99, [103, 80]], [8, '8002301', 99, [103, 80]], [61, '8501202', 99, [22, 92, 80]], [63, '8001901', 99, [103]],
  [91, '6400101', 2, [103, 104, 16, 12]], [93, '6400101', 5, [16, 12, 91]], [88, '6400401', 2, [32, 16, 103]],
  [129, '6400601', 2, [81, 16, 12]], [132, '6400601', 5, [16]],
  [78, '6700101', 99, [34, 91, 16]], [157, '6705101', 99, [103, 32, 104]], [110, '6401201', 1, [103, 16, 104]],
  [109, '6401201', 2, [16, 12, 103]], [98, '6401101', 1, [103, 16]], [97, '6401101', 2, [32, 16, 103]], [100, '6701704', 2, [16]],
  [116, '6700501', 7, [16, 34]], [142, '6704001', 99, [103, 32, 16]], [70, '6703701', 2, [16, 12]], [112, '6704101', 2, [16, 12, 103]],
  [149, '6700901', 1, [16, 34, 12]], [120, '6700701', 7, [16]],
  [182, '6801101', 1, [103, 104, 32]], [179, '6801101', 1, [103, 104, 32]], [222, '6803001', 99, [103, 104, 78]],
  [214, '6801801', 99, [103, 104, 67]], [215, '8500407', 99, [18, 22, 106]], [225, '6803101', 99, [32]], [226, '6803101', 99, [32, 16, 103]],
  [235, '6803401', 99, [32, 81]], [236, '6803501', 99, [32]], [231, '6803201', 99, [103, 32, 104]], [256, '6803901', 99, [103, 8]],
  [163, '6802701', 99, [16, 103]], [239, '6805201', 99, [103, 104]], [164, '6802601', 99, [32]], [200, '6804201', 99, [103, 104]],
  [251, '6802201', 99, [103, 104]], [242, '6803601', 99, [103, 78]], [207, '6807801', 99, [103]],
  [260, '8400101', 99, [16]], [272, '8400301', 99, [16]], [261, '7901501', 99, [16, 86]], [263, '7901602', 99, [16, 86]],
  [410, '7800401', 3, [33]], [408, '7800401', 2, [16, 33]], [377, '7100501', 3, [5]], [346, '7100201', 3, [5]], [370, '7100301', 3, [5]],
  [383, '7100304', 3, [5, 32]], [326, '7104301', 2, [16, 12]], [371, '7101001', 2, [16]], [432, '7103701', 4, [32]],
  [422, '8102204', 5, [67, 32, 16]], [439, '8102901', 99, [32]], [319, '7703002', 99, [103, 104]], [277, '7703402', 99, [16]],
  [488, '7803301', 2, [103]], [490, '7803301', 5, [103, 78]],
  [458, '7900101', 99, [18, 22, 106]], [457, '7903601', 99, [18, 22, 106]], [455, '7903102', 99, [18, 22, 106]],
  [448, '7901204', 99, [18]], [451, '7901201', 99, [18]], [461, '7902001', 99, [32]], [463, '7901801', 99, [32]], [467, '7901701', 99, [32]],
  [468, '7902901', 99, [16, 86]], [469, '7902201', 99, [32]],
  [561, '6303102', 99, [17, 16, 12]], [567, '6303102', 99, [17, 16, 12]], [577, '6302901', 99, [17, 16, 12]], [557, '6301001', 99, [16, 88]],
  [589, '6600701', 99, [103]], [588, '6600801', 99, [103, 88]],
  [494, '6906602', 99, [16]], [507, '6901602', 99, [16]], [495, '8507601', 99, [100]], [471, '8501302', 99, [105, 19, 106]],
  [480, '8200101', 99, [72, 18, 22]], [481, '8200301', 99, [72, 18, 22]], [540, '7701901', 99, [17]],
];
// A palavra que o texto de referência do IBGE precisa ter para a medida valer.
const PALAVRA = {
  'Unidade': /unidade|espada|bife/i, 'Unidade pequena': /pequen|75%/i, 'Metade': /1\/2/, 'Fatia': /fatia/i, 'Pedaço': /pedaço/i,
  'Folha': /folha/i, 'Colher de sopa': /colher(es)? (de )?sopa/i, 'Colher de sobremesa': /sobremesa/i,
  'Colher de arroz/servir': /colher (de )?arroz/i, 'Escumadeira': /escumadeira/i, 'Concha': /concha/i, 'Gomo': /gomo/i,
  'Cacho': /cacho/i, 'Pacote': /pacote/i, 'Tablete': /tablete/i, 'Punhado': /punhado/i, 'Ponta de faca': /ponta de faca/i,
  'Filé': /filé/i, 'Bife': /bife/i, 'Copo americano': /^copo americano$/i, 'Copo médio': /copo médio/i,
  'Xícara de chá': /^xícara de chá$/i, 'Xícara de café': /^xícara de café$/i, 'Copo de cafezinho': /^copo de cafezinho$/i,
  'Lata (350 ml)': /lata/i, 'Prato de sobremesa': /prato de sobremesa/i, 'Prato fundo': /prato fundo/i,
};
const NOME_MEDIDA = { 'Colher de arroz/servir': 'colher de servir', 'Lata (350 ml)': 'lata (350 ml)' };

function extrairMedidas(arquivo) {
  const R = /^(\d{7}) (.+?)\s{2,}(\d{1,3}) (.+?)\s{2,}(\d{1,3}) (.+?)\s{2,}(\d{1,3}) (.+?)\s{2,}([\d.]+(?:,\d+)?)\s{2,}(\d{1,2}) (.*)$/;
  const D = [];
  for (const l of fs.readFileSync(arquivo, 'utf8').replace(/\f/g, '').split('\n')) {
    if (!/^\d{7} /.test(l)) continue;
    const m = l.match(R);
    if (m) D.push({ cod: m[1], alimento: m[2].trim(), prep: Number(m[3]), prepd: m[4].trim(), med: Number(m[5]), medd: m[6].trim(), g: m[9], ref: m[11].trim() });
  }
  const linhas = ['codigo_taco;medida;gramas;ordem;ibge_codigo;ibge_alimento;ibge_preparacao;ibge_medida;ibge_referencia'];
  for (const [t, cod, prep, meds] of ESCOLHA) {
    meds.forEach((med, i) => {
      const r = D.find((x) => x.cod === cod && x.prep === prep && x.med === med);
      if (!r) throw new Error(`TACO ${t}: o IBGE não tem a medida ${med} de ${cod}/${prep}`);
      if (!PALAVRA[r.medd]) throw new Error(`TACO ${t}: medida sem palavra de conferência: ${r.medd}`);
      if (!PALAVRA[r.medd].test(r.ref)) throw new Error(`TACO ${t}: a referência "${r.ref}" não nomeia "${r.medd}"`);
      const nome = NOME_MEDIDA[r.medd] || r.medd.toLowerCase();
      linhas.push([t, nome, r.g.replace(/\./g, '').replace(',', '.'), i + 1, r.cod, r.alimento, r.prepd, r.medd, r.ref].join(';'));
    });
  }
  return linhas.join('\n') + '\n';
}

// ---------------------------------------------------------------------------------------------------------------
// 2. As regras da família e das marcas (conhecimento/, citado em cada uma)
// ---------------------------------------------------------------------------------------------------------------
// ideias-refeicao.md, seção 2 ("Os grupos (as famílias de troca)"): os nomes e os exemplos de cada família. Só entra quem
// é um dos exemplos da tabela, ou o grupo da TACO que tem o mesmo nome da família.
function familia(a) {
  const n = a.nome, g = a.grupo;
  if (/chips/i.test(n)) return '';                                     // o industrializado não é o exemplo da família
  if (/^(Arroz|Macarrão|Pão,|Cuscuz|Tapioca|Mandioca, (cozida|crua|frita)|Batata, (inglesa|doce|baroa)|Inhame|Cará|Aveia)/.test(n)) return 'cereais_raizes_tuberculos';
  if (/^(Feijão, (?!broto)|Lentilha|Grão-de-bico|Ervilha)/.test(n)) return 'feijoes_leguminosas';
  if (/^Amendoim, (grão|torrado)/.test(n)) return 'castanhas_sementes'; // "castanha, amendoim, pasta de amendoim"
  if (g === 'Nozes e sementes' && !/^(Farinha|Pupunha)/.test(n)) return 'castanhas_sementes';
  if (['Carnes e derivados', 'Pescados e frutos do mar', 'Ovos e derivados'].includes(g)) return 'carnes_peixes_ovos';
  if (g === 'Leite e derivados') return 'leite_derivados';
  if (g === 'Gorduras e óleos') return 'oleos_gorduras';
  // Frutas: o grupo da TACO, menos o doce, a calda, o xarope e o suco concentrado (não são "uma fruta").
  if (g === 'Frutas e derivados' && !/doce|calda|xarope|concentrado/i.test(n)) return 'frutas';
  // Verduras e legumes: o grupo da TACO, menos o que é farinha, biscoito, pão ou outra preparação, e o extrato e o molho
  // industrializados.
  if (g === 'Verduras, hortaliças e derivados' && !/^(Biscoito|Farinha|Fécula|Polvilho|Nhoque|Mandioca, farofa)|extrato|molho industrializado|enlatada|desidratad/i.test(n)) return 'verduras_legumes';
  return '';
}
// grupos-semana.md, "Os grupos que o app conta" e "Como cada registro conta".
function marcas(a, fam) {
  const n = a.nome, g = a.grupo;
  const leguminosa = /^(Feijão, (?!broto)|Lentilha|Grão-de-bico)/.test(n);  // "feijão, lentilha, grão-de-bico ou ervilha seca" (a TACO não tem ervilha seca)
  const tempero = /^(Salsa, crua|Cebolinha, crua)$/.test(n);               // "Salsinha, cebolinha ... não contam"
  return {
    fonte_ferro: leguminosa || ['Carnes e derivados', 'Pescados e frutos do mar', 'Ovos e derivados'].includes(g)
      || /^(Couve, manteiga|Espinafre|Rúcula)/.test(n),                     // "carne, frango, peixe, ovo ou folha verde-escura (couve, espinafre, rúcula)"
    fonte_calcio: g === 'Leite e derivados' && /^(Leite|Iogurte|Queijo)/.test(n), // "leite, iogurte, queijo"
    leguminosa,
    // "Cada item de fruta, legume ou verdura": a família das frutas ou das verduras, menos o suco (não está escrito que conta) e o tempero.
    fruta_verdura: (fam === 'frutas' || fam === 'verduras_legumes') && !/suco/i.test(n) && !tempero,
    tempero,
    // ideias-refeicao.md, "vegetariano tira carnes e peixes; vegano tira também ovos, leite e mel": só o que é claro; o resto fica vazio.
    origem_animal: ['Carnes e derivados', 'Pescados e frutos do mar', 'Ovos e derivados', 'Leite e derivados'].includes(g)
      || /^(Mel, de abelha|Manteiga)/.test(n) ? true : null,
  };
}
// Líquido: os valores valem por 100 ml (sodio-lupa.md, o corte de 300 mg por 100 ml).
const liquido = (a) => a.grupo === 'Bebidas (alcoólicas e não alcoólicas)'
  || /suco|^Leite, de (vaca|cabra)|^Leite, fermentado|^Bebida láctea|^Soja, extrato solúvel, natural, fluido|^Leite, de coco/.test(a.nome) && !/pó|condensado/.test(a.nome);

// ---------------------------------------------------------------------------------------------------------------
// 3. O SQL
// ---------------------------------------------------------------------------------------------------------------
const lerCsv = (f) => {
  const [cab, ...ls] = fs.readFileSync(path.join(DADOS, f), 'utf8').trim().split('\n');
  const k = cab.split(';');
  return ls.map((l) => Object.fromEntries(l.split(';').map((v, i) => [k[i], v])));
};
const txt = (s) => (s === '' || s == null ? 'NULL' : `'${String(s).replace(/'/g, "''")}'`);
const num = (s) => (s === '' || s == null ? 'NULL' : String(Number(s)));
const bool = (b) => (b === null ? 'NULL' : b ? 'true' : 'false');

function gerarSql() {
  const taco = lerCsv('taco.csv');
  const medidas = lerCsv('medidas.csv');
  if (taco.length !== 597) throw new Error(`taco.csv: esperava 597 alimentos, achei ${taco.length}`);
  const ids = new Set(taco.map((a) => a.codigo_taco));
  for (const m of medidas) if (!ids.has(m.codigo_taco)) throw new Error(`medidas.csv: o código ${m.codigo_taco} não está na TACO`);
  const linhas = taco.map((a) => {
    const fam = familia(a); const mk = marcas(a, fam);
    return `  ('taco', ${a.codigo_taco}, ${txt(a.nome)}, ${txt(a.grupo)}, ${txt(fam)}, ${COLS.map((c) => num(a[c])).join(', ')}, `
      + `${bool(liquido(a))}, ${bool(mk.fonte_ferro)}, ${bool(mk.fonte_calcio)}, ${bool(mk.leguminosa)}, ${bool(mk.fruta_verdura)}, `
      + `${bool(mk.tempero)}, ${bool(mk.origem_animal)})`;
  });
  const meds = medidas.map((m) => `  (${m.codigo_taco}, ${txt(m.medida)}, ${num(m.gramas)}, ${m.ordem})`);
  return `-- 027_alimentos.sql — A base de alimentos: a TACO inteira e as medidas caseiras dos alimentos mais comuns (DEC-182).
-- O que é: só dados. Os 597 alimentos da Tabela Brasileira de Composição de Alimentos (TACO), 4ª ed. revisada e
--   ampliada, NEPA/UNICAMP, Campinas, 2011, por 100 g (por 100 ml nos líquidos): energia, proteína, carboidrato,
--   lipídios, fibra, sódio, cálcio, ferro, potássio, magnésio e zinco ("NA", "Tr", "*" e a célula em branco ficam
--   vazios, nunca zero), com a família e as marcas das regras de conhecimento/; e ${medidas.length} medidas caseiras de
--   ${new Set(medidas.map((m) => m.codigo_taco)).size} alimentos, da Tabela de Medidas Referidas para os Alimentos Consumidos no Brasil (POF 2008-2009,
--   IBGE, Rio de Janeiro, 2011). Fonte, licença, como foi extraído e as conferências: dados/alimentos/LEIA-ME.md.
-- GERADO por node scripts/gerar_alimentos.mjs a partir de dados/alimentos/. Não edite à mão: mude os dados e gere de
--   novo (o --conferir acusa a diferença).
-- Quem usa: as tabelas toada.alimentos e toada.medidas_caseiras do sql/026, lidas pelos workflows 30 e 33.
-- Pode rodar de novo: sim (INSERT ... ON CONFLICT DO NOTHING; nada é apagado nem trocado).
-- Esquema: toada. Dono: toada_n8n. Nenhum dado de pessoa.
-- Sem BEGIN/COMMIT: o arquivo inteiro já roda numa transação.

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '60s';

-- Os alimentos da TACO. A lupa de sódio, o nome de busca e a hora vêm das próprias colunas (sql/026).
INSERT INTO toada.alimentos (fonte, codigo_taco, nome, grupo, familia, kcal, proteina, carboidrato, gordura, fibra, sodio,
  calcio, ferro, potassio, magnesio, zinco, liquido, fonte_ferro, fonte_calcio, leguminosa, fruta_verdura, tempero, origem_animal)
VALUES
${linhas.join(',\n')}
ON CONFLICT (codigo_taco) DO NOTHING;

-- As medidas caseiras (IBGE, POF 2008-2009), pelo código da TACO.
INSERT INTO toada.medidas_caseiras (alimento_id, nome, gramas, ordem, fonte)
SELECT a.id, m.nome, m.gramas, m.ordem, 'ibge_pof_2008'
  FROM (VALUES
${meds.join(',\n')}
  ) AS m (codigo_taco, nome, gramas, ordem)
  JOIN toada.alimentos a ON a.codigo_taco = m.codigo_taco
ON CONFLICT (alimento_id, nome) DO NOTHING;
`;
}

const arg = process.argv[2];
if (arg === '--extrair') {
  const [t, m] = process.argv.slice(3);
  if (!t || !m) { console.error('uso: node scripts/gerar_alimentos.mjs --extrair <taco.txt> <medidas.txt>'); process.exit(1); }
  fs.mkdirSync(DADOS, { recursive: true });
  fs.writeFileSync(path.join(DADOS, 'taco.csv'), extrairTaco(t));
  fs.writeFileSync(path.join(DADOS, 'medidas.csv'), extrairMedidas(m));
  console.log('dados/alimentos/taco.csv e medidas.csv gravados.');
} else if (arg === '--conferir') {
  const atual = fs.existsSync(SAIDA) ? fs.readFileSync(SAIDA, 'utf8') : '';
  if (atual !== gerarSql()) {
    console.log('::error::O sql/027_alimentos.sql não é o que sai de dados/alimentos/. Rode node scripts/gerar_alimentos.mjs e confira.');
    process.exit(1);
  }
  console.log('O sql/027_alimentos.sql bate com dados/alimentos/.');
} else {
  fs.writeFileSync(SAIDA, gerarSql());
  console.log('sql/027_alimentos.sql gravado.');
}
