// Toada — conferir_fase2.mjs (etapa 10, fechamento da Fase 2).
// Confere o protótipo (no repositório toada) contra os documentos daqui (toada-sistema). Sai com código 1 se algo não bate.
//
// Como rodar (na raiz do toada-sistema, com o toada ao lado ou em outra pasta):
//   node scripts/conferir_fase2.mjs                  → tudo (as jornadas e o design precisam do Playwright do toada)
//   node scripts/conferir_fase2.mjs --toada ../toada → onde está o toada (padrão: ../toada, ou ./toada na Action)
//   node scripts/conferir_fase2.mjs --estatico       → só o que não precisa de navegador
// A Action "Conferir a Fase 2" roda o mesmo em todo PR, com o toada do branch de mesmo nome (ou da main).
//
// O que confere:
//   1. Telas: toda tela da árvore (arvore.md, entrada.md e administrador.md) existe no protótipo, e toda tela do
//      protótipo declara um código da árvore (<html data-tela="C7" data-estado="normal">) e o seu "hoje" (data-hoje).
//   2. Jornadas: cada jornada de jornadas.md percorrida clicando no protótipo, com a conta de toques igual à do
//      documento (digitar conta 1 toque, DEC-089).
//   3. Funcionalidades: todo item de funcionalidades.md "desenhado na Fase 2" (ou "no ar", na Fase 3), com a coluna "Tela" citando telas que
//      existem no protótipo.
//   4. Textos: os títulos e os botões principais das telas batem com o dicionário de voz.md (6.1 e 6.2).
//   5. Personas: os dados de exemplo de cenarios.md (peso, metas, datas, treinos, valores) iguais em todas as telas.
//   6. Links: nenhum link quebrado (páginas, arquivos e ícones).
//   7. Design: o verificar_design.mjs do toada passando em tudo.
import fs from 'node:fs';
import path from 'node:path';
import http from 'node:http';
import { createRequire } from 'node:module';
import { spawnSync } from 'node:child_process';

const ARG = process.argv.slice(2);
const valor = (n, padrao) => { const i = ARG.indexOf(n); return i >= 0 ? ARG[i + 1] : padrao; };
const SIS = process.cwd();
const TOADA = path.resolve(valor('--toada', fs.existsSync(path.join(SIS, 'toada/prototipo')) ? 'toada' : '../toada'));
const ESTATICO = ARG.includes('--estatico');
const PROTO = path.join(TOADA, 'prototipo');
const SECOES = ['comeco', 'hoje', 'comida', 'treino', 'evolucao', 'voce', 'responsavel', 'admin'];
const ler = (p) => fs.readFileSync(p, 'utf8');
const doc = (p) => ler(path.join(SIS, p));

const erros = [];
const resumo = [];
const erro = (parte, msg) => erros.push(`[${parte}] ${msg}`);

if (!fs.existsSync(PROTO)) { console.error(`Não achei o protótipo em ${PROTO}. Use --toada <pasta do toada>.`); process.exit(2); }

// ---------- As telas do protótipo ----------
const TELAS = [];
for (const s of SECOES) for (const f of fs.readdirSync(path.join(PROTO, s)).filter((f) => f.endsWith('.html')).sort()) {
  const rel = `${s}/${f}`; const h = ler(path.join(PROTO, rel));
  const html = (h.match(/<html[^>]*>/) || [''])[0];
  const at = (n) => (html.match(new RegExp(`\\s${n}="([^"]*)"`)) || [])[1];
  TELAS.push({ rel, h, tela: at('data-tela'), estado: at('data-estado'), hoje: at('data-hoje') });
}
const porCodigo = {};
for (const t of TELAS) (porCodigo[t.tela] ||= []).push(t);
const normal = (cod) => (porCodigo[cod] || []).find((t) => t.estado === 'normal');
const textoDe = (h) => h.replace(/<script[\s\S]*?<\/script>/g, '').replace(/<[^>]+>/g, ' ').replace(/&nbsp;/g, ' ').replace(/\s+/g, ' ');
const limpa = (s) => s.replace(/<[^>]+>/g, '').replace(/\s+/g, ' ').trim();

// ---------- 1. Telas: a árvore e o protótipo ----------
function codigosDaArvore() {
  const cods = new Set();
  for (const p of ['docs/fluxo/arvore.md', 'docs/fluxo/administrador.md']) {
    for (const bloco of doc(p).match(/```mermaid[\s\S]*?```/g) || [])
      for (const m of bloco.matchAll(/(?:^|\s|>)([A-Z][A-Z0-9a-z]*)\s*[\[(]/gm)) cods.add(m[1]);
  }
  for (const x of ['COM', 'ADM']) cods.delete(x); // o começo e a área do administrador são grupos, não telas
  for (const m of doc('docs/fluxo/entrada.md').matchAll(/^\| (\d+) \(/gm)) if (Number(m[1]) <= 17) cods.add('passo-' + m[1]);
  return cods;
}
const CODIGOS = codigosDaArvore();

// Marcador de conflito do git esquecido num documento, num SQL ou num workflow (um merge ou um stash mal resolvido).
{
  const pastas = ['docs', 'sql', 'n8n', 'conhecimento'].map((d) => path.join(SIS, d)).filter((d) => fs.existsSync(d));
  const andar = (d) => fs.readdirSync(d, { withFileTypes: true }).flatMap((e) => (e.isDirectory() ? andar(path.join(d, e.name)) : [path.join(d, e.name)]));
  for (const f of pastas.flatMap(andar).filter((f) => /\.(md|sql|json)$/.test(f))) {
    // Só o começo e o fim do conflito (o ======= sozinho pode ser um título sublinhado do Markdown).
    ler(f).split('\n').forEach((l, i) => { if (/^(<{7}|>{7})( |$)/.test(l)) erro('conflito', `${path.relative(SIS, f)}:${i + 1}: marcador de conflito do git`); });
  }
}
function conferirTelas() {
  for (const t of TELAS) {
    if (!t.tela) erro('telas', `${t.rel}: sem data-tela (o código da árvore)`);
    else if (!CODIGOS.has(t.tela)) erro('telas', `${t.rel}: o código "${t.tela}" não está na árvore`);
    if (!['normal', 'variante'].includes(t.estado)) erro('telas', `${t.rel}: data-estado deve ser "normal" ou "variante"`);
    if (!/^\d{4}-\d{2}-\d{2}$/.test(t.hoje || '')) erro('telas', `${t.rel}: sem o "hoje" da tela (data-hoje)`);
  }
  for (const c of CODIGOS) {
    if (!porCodigo[c]) erro('telas', `a tela ${c} da árvore não existe no protótipo`);
    else if (!normal(c)) erro('telas', `a tela ${c} não tem a versão normal (data-estado="normal")`);
  }
  resumo.push(`Telas: ${CODIGOS.size} códigos na árvore, ${TELAS.length} telas no protótipo`);
}

// ---------- 3. Funcionalidades ----------
function conferirFuncionalidades() {
  let n = 0;
  for (const linha of doc('docs/fluxo/funcionalidades.md').split('\n')) {
    const m = linha.match(/^\| (\d+\.\d+) \|/); if (!m) continue; n++;
    const col = linha.split('|').map((c) => c.trim());
    const [id, nome, , , tela, , , situacao] = col.slice(1);
    // Na Fase 3, o item que entrou no ar passa a "no ar" (DEC-106): continua com a tela da árvore conferida abaixo.
    if (!/^(desenhado na Fase 2|no ar)/.test(situacao)) erro('funcionalidades', `${id} ${nome}: a situação é "${situacao}", não "desenhado na Fase 2" nem "no ar"`);
    const cods = (tela.replace(/\([^)]*\)/g, '').match(/\b(passo-\d+|[A-Z][A-Z0-9a-z]{0,3})\b/g) || []);
    for (const c of cods) if (!CODIGOS.has(c)) erro('funcionalidades', `${id} ${nome}: "${c}" não é uma tela da árvore`);
    if (!cods.length) erro('funcionalidades', `${id} ${nome}: a coluna "Tela" está vazia`);
    for (const c of cods) if (!porCodigo[c]) erro('funcionalidades', `${id} ${nome}: a tela ${c} não existe no protótipo`);
  }
  resumo.push(`Funcionalidades: ${n} itens`);
}

// ---------- 4. Textos: voz.md, 6.1 e 6.2 ----------
function citados(cel) { return [...cel.matchAll(/"([^"]+)"/g)].map((m) => m[1]); }
function tituloDa(t) {
  const h = t.h;
  const cab = h.match(/class="cabecalho__titulo">([\s\S]*?)<\/span>/); if (cab) return limpa(cab[1]);
  const h1 = h.match(/<h1[^>]*>([\s\S]*?)<\/h1>/); if (h1) return limpa(h1[1]);
  const sau = h.match(/class="saudacao">([\s\S]*?)<\/span>/); if (sau) return limpa(sau[1]);
  return '';
}
function principalDa(t) { const m = t.h.match(/class="botao botao--principal"[^>]*>([\s\S]*?)<\/(?:a|button)>/); return m ? limpa(m[1]) : null; }
function conferirTextos() {
  const voz = doc('docs/design/voz.md');
  const s61 = voz.split('### 6.1')[1].split('### 6.2')[0];
  const nomes = {};
  for (const m of s61.matchAll(/^\| ([HCTEV]) \| \*\*([^*]+)\*\*/gm)) nomes[m[1]] = m[2];
  // A barra das seções diz os nomes de 6.1
  for (const t of TELAS.filter((t) => t.h.includes('class="secoes"'))) {
    const itens = [...t.h.matchAll(/<nav class="secoes"[\s\S]*?<\/nav>/g)][0][0];
    const lidos = [...itens.matchAll(/<\/svg>([^<]+)<\/a>/g)].map((m) => m[1].trim());
    const esperados = ['H', 'C', 'T', 'E', 'V'].map((c) => nomes[c]);
    if (lidos.join('|') !== esperados.join('|')) { erro('textos', `${t.rel}: a barra das seções diz "${lidos.join(', ')}", e voz.md 6.1 diz "${esperados.join(', ')}"`); break; }
  }
  const s62 = voz.split('### 6.2')[1].split('### 6.3')[0];
  let n = 0;
  for (const linha of s62.split('\n')) {
    const col = linha.split('|').map((c) => c.trim()).slice(1, -1);
    if (col.length < 3) continue;
    const cod = (col[0].match(/^([A-Z]{1,2}\d*[a-z]?)\b/) || [])[1];
    if (!cod || !CODIGOS.has(cod)) continue;
    const t = normal(cod); if (!t) continue; n++;
    // O título: o texto em negrito ou sem aspas é fixo; entre aspas, uma das opções; "O nome..." e "O dia..." são variáveis
    const celT = col[1];
    if (!/^(O nome|O dia|"?O nome)/.test(celT)) {
      const opcoes = citados(celT).length ? citados(celT) : [celT.replace(/\*\*/g, '').replace(/\s*\(.*$/, '').trim()];
      const titulo = tituloDa(t);
      if (!opcoes.some((o) => titulo === o || titulo.startsWith(o))) erro('textos', `${cod} (${t.rel}): o título é "${titulo}", e voz.md diz ${opcoes.map((o) => `"${o}"`).join(' ou ')}`);
    }
    // O botão principal: "(...)" quer dizer nenhum fixo; senão, uma das opções entre aspas
    const celB = col[2];
    const pri = principalDa(t);
    if (/^\(/.test(celB) || /nenhuma|em cada item|enquanto não|\(se faltar\)/.test(celB) && !principalDa(t)) continue;
    const ops = citados(celB);
    if (!ops.length) continue;
    if (!pri) erro('textos', `${cod} (${t.rel}): sem botão principal; voz.md diz ${ops.map((o) => `"${o}"`).join(' ou ')}`);
    else if (!ops.some((o) => pri === o || pri.startsWith(o.replace(/\s*\(.*\)$/, '')))) erro('textos', `${cod} (${t.rel}): o botão principal é "${pri}", e voz.md diz ${ops.map((o) => `"${o}"`).join(' ou ')}`);
  }
  // Toda tela da árvore tem a sua linha no dicionário
  const noDic = new Set([...s62.matchAll(/^\| ([A-Z]{1,2}\d*[a-z]?)\b/gm)].map((m) => m[1]));
  const s63 = voz.split('### 6.3')[1].split('### 6.4')[0];
  for (const c of CODIGOS) {
    if (c.startsWith('passo-')) { if (!new RegExp(`^\\| ${c.slice(6)} `, 'm').test(s63)) erro('textos', `o passo ${c.slice(6)} do começo não está em voz.md, 6.3`); continue; }
    if (!noDic.has(c)) erro('textos', `a tela ${c} não tem linha no dicionário de voz.md (6.2)`);
  }
  resumo.push(`Textos: ${n} telas conferidas com voz.md`);
}

// ---------- 5. Personas: os dados de exemplo de cenarios.md iguais em todas as telas ----------
// Cada fato cita o número de cenarios.md (que precisa estar lá) e o que as telas devem mostrar.
// "telas" é uma lista de expressões sobre o caminho; "deve" precisa aparecer em cada uma; "nunca" não pode aparecer.
const FATOS = [
  { persona: 'Ana (cenário 1)', doc: /Meta base:\s*\n?\s*1\.429 kcal/, nunca: /1\.600 kcal|~2\.000 kcal/, telas: [/^(hoje|comida|evolucao|voce)\//] },
  { persona: 'Ana (cenário 1)', doc: /\*\*1\.517\*\*/, deve: /1\.517/, telas: [/^hoje\/index\.html$/, /^comida\/index\.html$/, /^comida\/metas\.html$/] },
  { persona: 'Ana (cenário 1)', doc: /\*\*140 g\*\*/, deve: /140<\/span> ?g|140 g/, telas: [/^hoje\/index\.html$/, /^comida\/metas\.html$/] },
  { persona: 'Ana (cenário 1)', doc: /168 cm, 70 kg, 80 cm/, deve: /168/, telas: [/^voce\/corpo\.html$/] },
  { persona: 'Ana (cenário 1)', doc: /\*\*1\.429 kcal\*\*/, deve: /1\.429/, telas: [/^hoje\/pq\.html$/] },
  { persona: 'Ana (cenário 1)', doc: /quinta, corpo inteiro A \*\*com perna leve\*\*/, deve: /perna leve/, telas: [/^treino\/plano\.html$/] },
  { persona: 'Ana (cenário 1)', doc: /corrida leve de \*\*até 5,5 km\*\*/, deve: /5,5 km/, telas: [/^treino\/plano\.html$/] },
  { persona: 'Diego (cenário 16)', doc: /5:54\/km/, deve: /5:54/, telas: [/^treino\/analise\.html$/] },
  { persona: 'Ana (cenário 1)', doc: /80 cm \(no ponto médio/, deve: /79,5/, telas: [/^evolucao\/peso\.html$/, /^evolucao\/pq-cintura\.html$/] },
  { persona: 'Ana (cenário 1)', doc: /Cintura pela altura/, nunca: /0,48/, telas: [/^evolucao\//] },
  { persona: 'Ana (cenário 1)', doc: /168 cm, 70 kg/, deve: /70,0/, telas: [/^hoje\/pq\.html$/, /^hoje\/pq-proteina\.html$/] },
  { persona: 'Ana (cenário 1)', doc: /mais sentado/, deve: /69,6/, telas: [/^voce\/corpo\.html$/, /^evolucao\/index\.html$/] },
  { persona: 'Ana (cenário 1)', doc: /musculação \(60 min\)/, deve: /60/, telas: [/^voce\/treino\.html$/, /^treino\/hoje\.html$/] },
  { persona: 'Ana (a linha do tempo)', doc: null, deve: /12\/10\/2026/, telas: [/^admin\/pessoa\.html$/] },
  { persona: 'Ana (a linha do tempo)', doc: null, deve: /19\/10 e 19\/11/, telas: [/^voce\/assinatura-ativa\.html$/] },
  { persona: 'Ana (a linha do tempo)', doc: null, nunca: /Teste: dia \d de 7/, telas: [/^voce\/index\.html$/] },
  { persona: 'Lucas (cenário 4)', doc: /## 4\. Lucas, 15/, deve: /172/, telas: [/^voce\/corpo-adolescente\.html$/] },
  { persona: 'Rafael (cenário 15)', doc: /\*\*3 g por dia\*\*/, deve: /<span class="num">3<\/span> g por dia/, telas: [/^hoje\/conversa-profissional\.html$/] },
  { persona: 'Lucas (cenário 4)', doc: /Lucas, 15/, nunca: /kcal/, telas: [/adolescente/, /^responsavel\//] },
  { persona: 'Planos (assinatura.md)', doc: null, deve: /19,90/, telas: [/^voce\/assinatura-plano\.html$/, /^responsavel\/assinatura-plano\.html$/] },
];
function conferirPersonas() {
  const cen = doc('docs/fluxo/cenarios.md');
  let n = 0;
  for (const f of FATOS) {
    if (f.doc && !f.doc.test(cen)) erro('personas', `${f.persona}: cenarios.md não tem mais ${f.doc}; atualize o fato aqui`);
    for (const t of TELAS.filter((t) => f.telas.some((r) => r.test(t.rel)))) {
      n++;
      const tx = t.h;
      if (f.deve && !f.deve.test(tx)) erro('personas', `${f.persona}: ${t.rel} não mostra ${f.deve}`);
      if (f.nunca && f.nunca.test(textoDe(tx))) erro('personas', `${f.persona}: ${t.rel} mostra ${textoDe(tx).match(f.nunca)[0]} (cenarios.md diz outra coisa)`);
    }
  }
  resumo.push(`Personas: ${FATOS.length} fatos em ${n} telas`);
}

// ---------- 6. Links ----------
function conferirLinks() {
  const paginas = [...TELAS.map((t) => t.rel), 'index.html', 'componentes/index.html'];
  const icones = new Set([...ler(path.join(TOADA, 'assets/icones/phosphor.svg')).matchAll(/id="([^"]+)"/g)].map((m) => m[1]));
  let n = 0;
  for (const rel of paginas) {
    const h = ler(path.join(PROTO, rel));
    for (const m of h.matchAll(/\s(?:href|src)="([^"]+)"/g)) {
      const alvo = m[1];
      if (/^(https?:|mailto:|tel:|#$|data:)/.test(alvo) || alvo === '#') continue;
      n++;
      const [arq, ancora] = alvo.split('#');
      const caminho = arq ? path.resolve(path.dirname(path.join(PROTO, rel)), arq.split('?')[0]) : path.join(PROTO, rel);
      const fim = fs.existsSync(caminho) && fs.statSync(caminho).isDirectory() ? path.join(caminho, 'index.html') : caminho;
      if (!fs.existsSync(fim)) { erro('links', `${rel}: o link "${alvo}" não leva a nada`); continue; }
      if (ancora && fim.endsWith('.svg') && !icones.has(ancora)) erro('links', `${rel}: o ícone "${ancora}" não existe`);
      if (ancora && fim.endsWith('.html') && !new RegExp(`id="${ancora}"`).test(ler(fim))) erro('links', `${rel}: "${alvo}" aponta para um trecho que não existe`);
    }
  }
  resumo.push(`Links: ${n} conferidos`);
}

// ---------- 2. Jornadas ----------
// Cada caminho: [o número da jornada, o que mede, a tela de início, os passos, a tela do fim, os toques].
// Um passo é o texto de um link ou botão, {label} para marcar uma opção, {css} para um elemento, {fill, v} para digitar
// e {goto} para abrir a mesma tela em outro estado (a pergunta do óleo, a Polar já conectada), sem contar toque.
// {aviso: 1} é abrir o aviso do aparelho (fora do protótipo); {conta: n, porque} são toques que o protótipo já traz feitos
// (uma opção marcada, um campo preenchido), sempre com o porquê.
// Os toques precisam ser iguais aos de jornadas.md (o número aparece na linha da jornada, na tabela "Resumo").
const S = { css: '.secoes a[href*="comida"]' }, TR = { css: '.secoes a[href*="treino"]' }, EV = { css: '.secoes a[href*="evolucao"]' }, VC = { css: '.secoes a[href*="voce"]' };
const P = { css: '.botao--principal' };
const COMECO_ANA = [P, { fill: '#nascimento', v: '12/03/1994' }, P, { css: '#concordo' }, P, { fill: '#nome', v: 'Ana' }, P, { label: 'Perder gordura' },
  { conta: 2, porque: 'musculação e corrida já vêm marcadas no protótipo' }, P,
  { css: 'fieldset:nth-of-type(1) .opcao >> nth=2' }, { css: 'fieldset:nth-of-type(2) .opcao >> nth=1' }, { css: 'fieldset:nth-of-type(3) .opcao >> nth=2' },
  { css: '.opcao >> nth=0' }, { css: '.opcao >> nth=3' }, { conta: 3, porque: 'sexo, altura e peso já vêm preenchidos' }, P, { css: '.opcao >> nth=0' },
  { css: '#triagem-botao' }, { css: '#deficit-botao' }, P, { fill: '#email', v: 'ana@exemplo.com' }, P, { fill: '#codigo', v: '482913' }];
const COMECO_LUCAS = [P, { goto: 'comeco/02-nascimento-adolescente.html?perfil=adolescente' }, { fill: '#nascimento', v: '08/05/2011' }, P, { css: '#concordo' }, P,
  { conta: 1, porque: 'o nome já vem preenchido' }, P, { label: 'Ganhar massa' }, { conta: 2, porque: 'musculação e corrida já vêm marcadas' }, P,
  { css: 'fieldset:nth-of-type(1) .opcao >> nth=0' }, { css: 'fieldset:nth-of-type(2) .opcao >> nth=1' }, { css: 'fieldset:nth-of-type(3) .opcao >> nth=2' },
  { css: '.opcao >> nth=0' }, { css: '.opcao >> nth=2' }, { conta: 3, porque: 'sexo, altura e peso já vêm preenchidos' }, P, { css: '.opcao >> nth=0' },
  { css: '#triagem-botao' }, P, { conta: 1, porque: 'o e-mail já vem preenchido' }, P, { fill: '#codigo', v: '482913' },
  { conta: 1, porque: 'o e-mail da mãe já vem preenchido' }, P];
const JORNADAS = [
  [1, 'O começo da Ana (até o código)', 'comeco/index.html', COMECO_ANA, 'hoje/index-vazio.html', 27],
  [4, 'Dia de corrida, sábado (água, registrar como foi)', 'hoje/index.html', ['Mais água: 250 ml', 'Mais água: 250 ml', { goto: 'hoje/index-corrida.html' }, 'Registrar como foi',
    { fill: '#dist', v: '10' }, { fill: '#tempo', v: '62' }, { label: '7' }, 'Salvar'], 'treino/index-salvo.html', 7],
  [5, 'Treino de musculação (2 séries no protótipo, mais 16 "Feita", a mudança de repetições e a troca)', 'hoje/index.html',
    ['Começar o treino', { label: 'Bem' }, 'Começar', 'Feita', 'Feita', { conta: 19, porque: 'as séries 3 a 18 (16 "Feita"), as repetições mudadas (+1) e a troca (+2)' }, { label: '4' }, 'Salvar'], 'treino/index-salvo.html', 26],
  [6, 'Esqueceu de abrir: abrir o aviso', 'hoje/index-voltou.html', [{ aviso: 1 }], 'hoje/index-voltou.html', 1],
  [10, 'O começo do Lucas (14 a 17)', 'comeco/index.html?perfil=adolescente', COMECO_LUCAS, null, 28],
  [10, 'A mãe confirma o vínculo', 'comeco/r1-convite.html', ['Abrir o convite', { fill: '#rcodigo', v: '615204' }, { css: '#autorizo' }, 'Confirmar o vínculo'], 'responsavel/index.html', 4],
  [12, 'Pagamento atrasado', 'hoje/index-atrasada.html', [{ aviso: 1 }, 'Trocar a forma de pagamento'], 'voce/assinatura-forma.html', 2],
  [14, 'Enviar o primeiro exame (5 valores)', 'hoje/index.html', [EV, 'Exames', { goto: 'evolucao/exames-vazio.html' }, 'Enviar exame', 'Autorizo e enviar o exame', { label: 'PDF' },
    { conta: 1, porque: 'tocar no arquivo, no seletor do aparelho' }, 'Confere', 'Confere', 'Confere', 'Confere', 'Confere', 'Confere', 'Salvar'], 'evolucao/exames.html', 13],
  [15, 'Exame com valor crítico (4 valores)', 'hoje/index.html', [EV, 'Exames', 'Enviar exame', { label: 'PDF' }, { conta: 1, porque: 'tocar no arquivo' },
    'Confere', 'Confere', 'Confere', 'Confere', 'Confere', { goto: 'evolucao/exame-conferir-critico.html' }, 'Confere', 'Salvar'], 'evolucao/exames-critico.html', 12],
  [19, 'Retorno do mês: ver e aplicar', 'evolucao/retorno.html', [{ aviso: 1 }, 'Aplicar'], null, 2],
  [19, 'Retorno do mês com o relatório', 'evolucao/retorno.html', [{ aviso: 1 }, 'Aplicar', { goto: 'evolucao/retorno.html' }, 'Levar ao profissional',
    { conta: 2, porque: 'comida e medidas já vêm marcadas' }, 'Baixar'], null, 6],
  [20, 'Modo profissional: o plano do dia, com uma troca e o registro', 'hoje/index.html', [S, 'Ideias de refeição', { goto: 'comida/ideias-profissional.html' },
    { conta: 1, porque: 'a troca é uma das opções escritas em cada grupo' }, 'Registrar o almoço'], null, 4],
  [22, 'Conectar a Zepp', 'hoje/index.html', [VC, 'Apps conectados', 'Zepp', 'Autorizo e conectar a Zepp'], null, 4],
  [18, 'Ideias de refeição com uma troca e o registro', 'hoje/index.html', [S, 'Ideias de refeição', 'Arroz: trocar', 'Registrar o almoço'], null, 4],
  [2, 'Refeição por foto', 'hoje/index.html', ['Registrar refeição', 'Tirar foto', 'Salvar refeição'], 'hoje/index-salva.html', 3],
  [2, 'Refeição por foto, com a pergunta do óleo', 'hoje/index.html', ['Registrar refeição', 'Tirar foto', { goto: 'comida/confira-oleo.html' }, { label: 'Sim' }, 'Salvar refeição'], null, 4],
  [3, 'Código de barras', 'hoje/index.html', ['Registrar refeição', 'Código de barras', 'Salvar'], null, 3],
  [7, 'Mudar de objetivo pelo perfil', 'hoje/index.html', [VC, 'Objetivos', 'Mudar objetivo', { label: 'Ganhar massa' }, 'Aplicar'], 'voce/objetivos.html', 5],
  [8, 'Evolução da semana', 'hoje/index.html', [EV], 'evolucao/index.html', 1],
  [9, 'Excluir conta', 'hoje/index.html', [VC, 'Privacidade e dados', 'Excluir conta', { fill: '#palavra', v: 'EXCLUIR' }, 'Excluir conta e dados'], null, 5],
  [11, 'Fim do teste e assinar', 'hoje/index-pausada.html', ['Assinar', { label: 'Anual' }, { label: 'Pix' }, { fill: '#cpf', v: '00000000000' }, 'Ir para o pagamento'], null, 5],
  [13, 'O responsável assina', 'responsavel/index.html', [{ css: '.acao-fixa a' }, 'Assinatura', 'Assinar', { label: 'Mensal' }, { label: 'Pix' }, 'Ir para o pagamento'], null, 6],
  [16, 'Medidas (cintura e quadril)', 'hoje/index.html', [EV, 'Medidas do corpo', 'Registrar medidas', { fill: '#cint', v: '79,5' }, { fill: '#quad', v: '100' }, 'Salvar'], 'evolucao/medidas.html', 6],
  [16, 'Bioimpedância, depois da primeira vez', 'hoje/index.html', [EV, 'Medidas do corpo', 'Importar relatório', 'Tirar foto', 'Confere', 'Confere', 'Confere', 'Confere', 'Salvar'], 'evolucao/medidas.html', 9],
  [17, 'Por que este número, do Hoje', 'hoje/index.html', [{ css: 'a.meta' }], 'hoje/pq.html', 1],
  [18, 'Ver as ideias de refeição', 'hoje/index.html', [S, 'Ideias de refeição'], 'comida/ideias.html', 2],
  [21, 'Conectar a Polar', 'hoje/index.html', [VC, 'Apps conectados', 'Conectar a Polar', 'Autorizo e conectar a Polar'], null, 4],
  [23, 'O treino chega do relógio, com a análise', 'hoje/index-polar.html', ['Ver a análise', { label: '4' }], null, 2],
  [24, 'Desconectar a Polar e apagar os dados', 'hoje/index.html', [VC, 'Apps conectados', { goto: 'voce/apps-conectada.html' }, 'Polar', 'Desconectar', 'Desconectar e apagar os dados', 'Desconectar e apagar'], null, 6],
];
async function conferirJornadas(chromium, base) {
  const jtx = doc('docs/fluxo/jornadas.md');
  const linhaResumo = (n) => (jtx.split('## Resumo')[1].match(new RegExp(`^\\| ${n}\\. [^|]*\\| ([^|]*)\\|`, 'm')) || [])[1] || '';
  const b = await chromium.launch(); const p = await b.newPage({ viewport: { width: 390, height: 844 } });
  for (const [num, nome, inicio, passos, fim, esperado] of JORNADAS) {
    const cel = linhaResumo(num);
    if (!new RegExp(`(^|\\D)${esperado}(\\D|$)`).test(cel)) erro('jornadas', `jornada ${num} (${nome}): ${esperado} toques não aparece no resumo de jornadas.md ("${cel.trim()}")`);
    let n = 0;
    try {
      await p.goto(base + inicio);
      for (const s of passos) {
        if (s.goto) { await p.goto(base + s.goto); continue; } // a mesma tela em outro estado (a pergunta do óleo)
        if (s.aviso || s.conta) { n += s.aviso || s.conta; continue; } // abrir o aviso do aparelho; toques que o protótipo já traz feitos
        if (s.fill) { await p.fill(s.fill, s.v); n++; await p.waitForTimeout(400); await p.waitForLoadState(); continue; }
        const el = typeof s === 'string' ? p.getByRole('link', { name: s }).or(p.getByRole('button', { name: s })).first()
          : s.label ? p.locator('label', { hasText: s.label }).first() : p.locator(s.css).first();
        await el.evaluate((e) => e.scrollIntoView({ block: 'center' })).catch(() => {}); // como a pessoa, rola até o meio da tela
        await el.click({ timeout: 5000 }); n++;
        await p.waitForLoadState(); await p.waitForTimeout(200);
      }
    } catch (e) { erro('jornadas', `jornada ${num} (${nome}): parou no toque ${n + 1} em ${p.url().replace(base, '')} (${String(e.message).split('\n')[0]})`); continue; }
    const onde = p.url().replace(base, '').split('?')[0];
    if (n !== esperado) erro('jornadas', `jornada ${num} (${nome}): ${n} toques no protótipo, ${esperado} em jornadas.md`);
    if (fim && onde !== fim) erro('jornadas', `jornada ${num} (${nome}): terminou em ${onde}, e devia terminar em ${fim}`);
  }
  await b.close();
  resumo.push(`Jornadas: ${JORNADAS.length} caminhos clicados`);
}

// ---------- 7. Design ----------
function conferirDesign() {
  const r = spawnSync(process.execPath, ['scripts/verificar_design.mjs', ...(ESTATICO ? ['--estatico'] : [])], { cwd: TOADA, encoding: 'utf8' });
  if (r.status !== 0) erro('design', 'o verificar_design.mjs do toada não passou:\n' + (r.stdout + r.stderr).trim().split('\n').slice(-15).join('\n'));
  resumo.push('Design: verificar_design.mjs' + (ESTATICO ? ' (parte estática)' : ''));
}

// ---------- Rodar ----------
function servidor() {
  const tipos = { '.html': 'text/html', '.css': 'text/css', '.js': 'text/javascript', '.svg': 'image/svg+xml', '.png': 'image/png', '.woff2': 'font/woff2' };
  return new Promise((ok) => {
    const s = http.createServer((req, res) => {
      let f = path.join(TOADA, decodeURIComponent(req.url.split('?')[0]));
      if (fs.existsSync(f) && fs.statSync(f).isDirectory()) f = path.join(f, 'index.html');
      if (!f.startsWith(TOADA) || !fs.existsSync(f)) { res.writeHead(404); res.end(); return; }
      res.writeHead(200, { 'content-type': tipos[path.extname(f)] || 'application/octet-stream' }); fs.createReadStream(f).pipe(res);
    }).listen(0, () => ok(s));
  });
}
conferirTelas(); conferirFuncionalidades(); conferirTextos(); conferirPersonas(); conferirLinks();
if (!ESTATICO) {
  let chromium = null;
  for (const de of [import.meta.url, path.join(TOADA, 'package.json')]) { try { chromium = createRequire(de)('playwright').chromium; break; } catch {} }
  if (!chromium) erro('jornadas', 'sem o Playwright: rode npm install no toada, ou use --estatico');
  else { const s = await servidor(); await conferirJornadas(chromium, `http://localhost:${s.address().port}/prototipo/`); s.close(); }
}
conferirDesign();

for (const r of resumo) console.log('· ' + r);
if (erros.length) {
  console.log(`\n${erros.length} coisa(s) não batem:`);
  for (const e of erros) console.log('  - ' + e);
  process.exit(1);
}
console.log('\nA Fase 2 confere: telas, jornadas, funcionalidades, textos, personas, links e design.');
