#!/usr/bin/env node
/*
  As jornadas de ponta a ponta do app do Toada (a entrega de sexta, 11/12/2026; DEC-310).

  O que faz: abre a página publicada (o GitHub Pages do `toada`) no celular (390 px) e no iPad (820 px), clica as
  jornadas do roteiro do Jean (docs/testes/roteiro-sexta.md) e escreve o que quebrou: erro de JavaScript, arquivo que
  não carrega (404), página que rola para o lado, tela sem título, tela com mais de uma ação principal e seção que não
  abre.

  O servidor é simulado: o endereço da API vira https://api.exemplo.test, e toda chamada a /webhook/ é respondida aqui, com dados inventados (a Ana de jornadas.md).
  Nada chega ao n8n nem ao banco de verdade, e nenhum e-mail sai. O que depende do servidor de verdade (o código no
  e-mail, a Dani, a foto) fica para o teste do Jean no iPhone e no iPad.

  Como rodar (na pasta do toada-sistema):
    node testes/jornadas/jornadas.mjs                      # WebKit (o motor do Safari), se estiver instalado
    NAVEGADOR=chromium node testes/jornadas/jornadas.mjs   # no Chromium (os tamanhos de tela são os mesmos)
    BASE=http://localhost:8080/ node testes/jornadas/jornadas.mjs   # contra uma cópia local do toada
    CAPTURAS=pasta node testes/jornadas/jornadas.mjs       # grava uma captura de cada tela visitada
    ESTRITO=1 node testes/jornadas/jornadas.mjs            # seção que falta (Hoje, Treino, Evolução) é quebra
  Sai com 1 se alguma jornada quebrou. O relatório (Markdown) vai para a saída; com RELATORIO=arquivo.md, também
  para o arquivo.
*/
import { mkdirSync, writeFileSync } from 'node:fs';
import { createRequire } from 'node:module';

const require = createRequire(import.meta.url);
let pw;
try { pw = await import('playwright'); } catch { pw = require('playwright'); }

const BASE = (process.env.BASE || 'https://blushingmoonlight.github.io/toada/').replace(/\/?$/, '/');
const NAVEGADOR = process.env.NAVEGADOR || 'webkit';
const CAPTURAS = process.env.CAPTURAS || '';
if (CAPTURAS) mkdirSync(CAPTURAS, { recursive: true });

const APARELHOS = [
  { nome: 'celular 390', viewport: { width: 390, height: 844 }, isMobile: true, hasTouch: true, deviceScaleFactor: 1,
    userAgent: 'Mozilla/5.0 (iPhone; CPU iPhone OS 18_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.0 Mobile/15E148 Safari/604.1' },
  { nome: 'iPad 820', viewport: { width: 820, height: 1180 }, isMobile: true, hasTouch: true, deviceScaleFactor: 1,
    userAgent: 'Mozilla/5.0 (iPad; CPU OS 18_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.0 Mobile/15E148 Safari/604.1' },
];

// ---------- O servidor simulado (dados inventados) ----------
const LISTAS = ['refeicoes', 'registros', 'itens', 'alimentos', 'recentes', 'historico', 'sessoes', 'pedidos',
  'lesoes', 'medidas', 'exercicios', 'atividades', 'treinos', 'semana', 'dias', 'pesos'];
function resposta(caminho, corpo) {
  const base = { ok: true };
  for (const l of LISTAS) base[l] = [];
  switch (caminho) {
    case 'entrar/codigo': return { ok: true };
    case 'entrar/confirmar':
      return { ok: true, token: 'token-de-teste', faixa_etaria: corpo?.data_nascimento?.startsWith('2011') ? '14-17' : '18+',
        estado: 'ativa', nova: true };
    case 'comeco': return { ok: true };
    case 'perfil':
      return { ...base, perfil: { nome: 'Ana', faixa_etaria: '18+', objetivo: 'perder_gordura', modalidades: ['musculacao', 'corrida'],
        dias_treino: 4, sexo_calculo: 'feminino', altura: 165, peso: 68, rotina_trabalho: 'sentado' } };
    default: return base;
  }
}

// ---------- O que cada tela confere ----------
async function conferirTela(page, jornada, aparelho, problemas, visitadas) {
  const url = page.url();
  const caminho = url.replace(BASE, '').split('#')[0];
  const r = await page.evaluate(() => {
    const doc = document.documentElement;
    const visivel = (el) => { const s = getComputedStyle(el); const b = el.getBoundingClientRect();
      return s.display !== 'none' && s.visibility !== 'hidden' && b.width > 0 && b.height > 0 && !el.closest('[hidden]'); };
    return {
      tela: doc.dataset.tela || '',
      // O título: o h1, o nome da seção (Comida, Você) ou o título do cabeçalho das telas de dentro (Água e sal).
      titulo: (document.querySelector('h1, .cabecalho .saudacao, .cabecalho__titulo')?.textContent || '').trim().slice(0, 80),
      largura: doc.scrollWidth, janela: doc.clientWidth,
      principais: [...document.querySelectorAll('.botao--principal')].filter(visivel).length,
      secoes: [...document.querySelectorAll('nav.secoes a')].map((a) => a.textContent.trim()),
    };
  });
  visitadas.push({ jornada, aparelho, caminho, ...r });
  if (r.largura > r.janela + 1) problemas.push({ jornada, aparelho, caminho, o: `rola para o lado (${r.largura} px numa tela de ${r.janela})` });
  if (!r.titulo) problemas.push({ jornada, aparelho, caminho, o: 'sem título (h1 ou o nome da seção)' });
  if (r.principais > 1) problemas.push({ jornada, aparelho, caminho, o: `${r.principais} ações principais visíveis` });
  if (CAPTURAS) {
    const nome = `${aparelho.replace(/\W+/g, '-')}_${jornada.replace(/\W+/g, '-')}_${caminho.replace(/\W+/g, '-') || 'raiz'}.png`;
    await page.screenshot({ path: `${CAPTURAS}/${nome}`, fullPage: true }).catch(() => {});
  }
  return r;
}

// ---------- O Começo: o que fazer em cada passo (a Ana: 32 anos, perder gordura, musculação e corrida) ----------
const ANA = {
  'nascimento.html': async (p) => { await p.fill('#nascimento', '14/03/1994'); },
  'consentimento.html': async (p) => { await p.locator('#concordo').click({ force: true, noWaitAfter: true }); },
  'ia-fora.html': async (p) => { await p.locator('#autorizo').click({ force: true, noWaitAfter: true }); },
  'nome.html': async (p) => { await p.fill('#nome', 'Ana'); },
  'objetivo.html': async (p) => { await p.locator('input[name=objetivo][value="perder_gordura"]').click({ force: true, noWaitAfter: true }); return 'avanca'; },
  'modalidades.html': async (p) => {
    await p.locator('input[name=modalidade][value="musculacao"]').click({ force: true, noWaitAfter: true });
    await p.locator('input[name=modalidade][value="corrida"]').click({ force: true, noWaitAfter: true });
  },
  'experiencia.html': async (p) => {
    await p.locator('input[name=exp-musculacao][value="voltando"]').click({ force: true, noWaitAfter: true });
    await p.locator('input[name=exp-corrida][value="comecando"]').click({ force: true, noWaitAfter: true });
    await p.locator('input[name=maior-corrida][value="3_5km"]').click({ force: true, noWaitAfter: true });
    return 'avanca';
  },
  'onde-treina.html': async (p) => { await p.locator('input[name=local][value="academia_completa"]').click({ force: true, noWaitAfter: true }); return 'avanca'; },
  'dias.html': async (p) => { await p.locator('input[name=dias][value="4"]').click({ force: true, noWaitAfter: true }); return 'avanca'; },
  'corpo.html': async (p) => {
    await p.locator('input[name=sexo][value="feminino"]').click({ force: true, noWaitAfter: true });
    await p.fill('#altura', '165'); await p.fill('#peso', '68');
  },
  'rotina.html': async (p) => { await p.locator('input[name=rotina][value="sentado"]').click({ force: true, noWaitAfter: true }); return 'avanca'; },
  'triagem.html': async () => {},
  'antes-do-deficit.html': async (p) => {
    for (const n of ['diabetes_insulina', 'remedio_emagrecer', 'historico_ta']) await p.locator(`input[name=${n}][value="nao"]`).click({ force: true, noWaitAfter: true });
  },
  'proposta.html': async () => {},
};

async function seguirPasso(page, faz) {
  const antes = page.url();
  const r = await faz(page);
  if (r === 'avanca') { await page.waitForURL((u) => u.href !== antes, { timeout: 4000 }).catch(() => {}); if (page.url() !== antes) return; }
  const principal = page.locator('.botao--principal:visible').first();
  await principal.click({ timeout: 4000 });
  await page.waitForURL((u) => u.href !== antes, { timeout: 6000 });
}

// O Lucas (15 anos, ganhar massa, musculação e corrida; jornadas.md): a faixa de 14 a 17, sem o "Antes do déficit".
const LUCAS = {
  ...ANA,
  'nascimento.html': async (p) => { await p.fill('#nascimento', '10/05/2011'); },
  'nome.html': async (p) => { await p.fill('#nome', 'Lucas'); },
  'objetivo.html': async (p) => { await p.locator('input[name=objetivo][value="ganhar_massa"]').click({ force: true, noWaitAfter: true }); return 'avanca'; },
  'corpo.html': async (p) => {
    await p.locator('input[name=sexo][value="masculino"]').click({ force: true, noWaitAfter: true });
    await p.fill('#altura', '172'); await p.fill('#peso', '60');
  },
};

// Do "Começar" do e-mail de aceite até a tela depois do código, passo a passo.
async function comeco(page, ctx, quem, email, destino) {
  await ctx.ir('app/#aceito');
  await ctx.conferir();
  await page.getByRole('link', { name: 'Começar' }).click();
  for (let i = 0; i < 20; i++) {
    await page.waitForLoadState('load');
    const arq = new URL(page.url()).pathname.split('/').pop();
    await ctx.conferir();
    if (!page.url().includes('/comeco/')) break;
    const faz = quem[arq];
    if (!faz) throw new Error(`passo do Começo sem roteiro: ${arq}`);
    await seguirPasso(page, faz);
  }
  if (!/entrar\.html/.test(page.url())) throw new Error(`a proposta levou a ${page.url()}, não ao e-mail`);
  await page.fill('#email', email);
  await page.click('#mandar');
  await page.waitForURL(/codigo\.html/, { timeout: 6000 });
  await ctx.conferir();
  await page.locator('input').first().fill('123456');
  await page.waitForURL((u) => !/codigo\.html/.test(u.href), { timeout: 8000 });
  await page.waitForLoadState('load');
  await ctx.conferir();
  if (!destino.test(page.url())) throw new Error(`depois do código, o app abriu em ${page.url().replace(BASE, '')}`);
}

// ---------- As jornadas ----------
const JORNADAS = [
  {
    nome: 'Abertura sem o aceite',
    async rodar(page, ctx) {
      await ctx.ir('app/');
      await ctx.conferir();
      await page.getByRole('link', { name: 'Pedir para entrar' }).click();
      await page.waitForLoadState('load');
      await ctx.conferir();
      if (!/\/pedir\//.test(page.url())) throw new Error(`"Pedir para entrar" levou a ${page.url()}`);
    },
  },
  {
    nome: 'Site de apresentação',
    async rodar(page, ctx) {
      for (const c of ['', 'pedir/', 'guias/', 'privacidade/']) { await ctx.ir(c); await ctx.conferir(); }
    },
  },
  { nome: 'Primeiro acesso da Ana, 32 anos (Começo, e-mail, código, Início)', rodar: (page, ctx) => comeco(page, ctx, ANA, 'ana@exemplo.com', /pronta\.html|hoje\//) },
  { nome: 'Primeiro acesso do Lucas, 15 anos (Começo, e-mail, código, convite ao responsável)', rodar: (page, ctx) => comeco(page, ctx, LUCAS, 'lucas@exemplo.com', /responsavel\.html/) },
  {
    nome: 'Cada seção do app (com a sessão da Ana)',
    async rodar(page, ctx) {
      // A sessão inventada, como a que o workflow 10 devolve; o servidor continua simulado.
      await ctx.ir('app/');
      await page.evaluate(() => localStorage.setItem('toada-sessao', JSON.stringify({ token: 'token-de-teste', email: 'ana@exemplo.com', faixa_etaria: '18+', estado: 'ativa', desde: new Date().toISOString() })));
      // O Início, e daí cada seção pela barra de seções.
      // O Início: o Hoje (app/hoje/) quando ele existe; antes dele, "Sua conta foi criada" (app/pronta.html).
      let inicio = { titulo: '' };
      for (const c of ['app/hoje/index.html', 'app/pronta.html']) {
        const r = await ctx.ir(c);
        if (r && r.status() < 400) { inicio = await ctx.conferir(); break; }
      }
      const portas = ['app/hoje/index.html', 'app/comida/index.html', 'app/treino/index.html', 'app/evolucao/index.html', 'app/voce/index.html'];
      const vistas = new Set(), abertas = new Set();
      for (const p of portas) {
        const resp = await ctx.ir(p);
        if (!resp || resp.status() >= 400) { (process.env.ESTRITO && !/pronta/.test(p) ? ctx.problema : ctx.nota)(`${p}: ainda não publicada (${resp ? resp.status() : 'sem resposta'})`); continue; }
        const r = await ctx.conferir();
        for (const s of r.secoes) vistas.add(s);
        // Cada link da tela que fica dentro do app (um nível), para pegar página que não existe.
        const links = await page.$$eval('a[href]', (as) => [...new Set(as.map((a) => a.href))]);
        const pasta = new URL('.', page.url()).href;
        for (const l of links) {
          if (!l.startsWith(new URL('app/', ctx.base).href) || l.includes('#') || l.endsWith('/sair')) continue;
          const rr = await page.request.get(l).catch(() => null);
          if (!rr || rr.status() >= 400) { ctx.problema(`link para ${l.replace(ctx.base, '')} não abre (${rr ? rr.status() : 'sem resposta'})`, p); continue; }
          // As telas da própria seção (um nível abaixo) são abertas e conferidas também.
          if (l.startsWith(pasta) && !portas.some((q) => l.endsWith(q)) && !abertas.has(l) && abertas.size < 60) {
            abertas.add(l);
            const t = await ctx.abrir(l);
            await ctx.conferir();
            await t.close();
          }
        }
      }
      ctx.nota(`seções na barra: ${[...vistas].join(', ') || '(nenhuma)'}; o Início é "${inicio.titulo}"`);
      // ESTRITO=1 (quinta e sexta): seção que falta na barra é quebra, não nota.
      for (const s of ['Hoje', 'Comida', 'Treino', 'Evolução', 'Você']) if (!vistas.has(s)) (process.env.ESTRITO ? ctx.problema : ctx.nota)(`a seção "${s}" não está na barra`);
    },
  },
];

// ---------- Rodar ----------
const problemas = [], visitadas = [], notas = [], resultado = [];
let tipo = pw[NAVEGADOR] ? NAVEGADOR : 'chromium';
let browser;
try { browser = await pw[tipo].launch(); }
catch (e) {
  if (tipo === 'chromium') throw e;
  notas.push(`O ${tipo} não está instalado aqui (${String(e.message).split('\n')[0].slice(0, 120)}); rodou no Chromium, com os mesmos tamanhos de tela.`);
  tipo = 'chromium'; browser = await pw.chromium.launch();
}

for (const ap of APARELHOS) {
  for (const j of JORNADAS) {
    const opc = { viewport: ap.viewport, hasTouch: ap.hasTouch, deviceScaleFactor: ap.deviceScaleFactor, userAgent: ap.userAgent, locale: 'pt-BR', timezoneId: 'America/Sao_Paulo' };
    if (tipo !== 'firefox') opc.isMobile = ap.isMobile;
    // Sem o service worker: no WebKit, a chamada que passa por ele escapa do route e iria ao servidor de verdade.
    opc.serviceWorkers = 'block';
    const context = await browser.newContext(opc);
    let page = await context.newPage();
    const erros = [], chamadas = [];
    const ouvir = (page) => {
    page.on('requestfailed', (r) => { if (r.url().includes('/webhook/')) chamadas.push(`falhou ${r.url().replace(/^.*\/webhook\//, '')}: ${r.failure()?.errorText || ''}`); });
    page.on('pageerror', (e) => erros.push({ caminho: page.url().replace(BASE, ''), o: `erro de JavaScript: ${String(e.message).split('\n')[0].slice(0, 160)}` }));
    page.on('console', (m) => { if (m.type() === 'error' && !/Failed to load resource/.test(m.text())) erros.push({ caminho: page.url().replace(BASE, ''), o: `console: ${m.text().slice(0, 160)}` }); });
    page.on('response', (r) => { if (r.url().startsWith(BASE) && r.status() === 404 && r.request().resourceType() !== 'document') erros.push({ caminho: page.url().replace(BASE, ''), o: `não carrega: ${r.url().replace(BASE, '')} (404)` }); });
    };
    ouvir(page);
    // Primeira trava: o endereço da API vira um que não existe (api.exemplo.test), antes de qualquer script da página.
    // O config.js publicado tenta gravar o endereço de verdade e não consegue (a propriedade não aceita escrita). Se o
    // route falhar, a chamada não acha o servidor: nunca chega ao n8n.
    await context.addInitScript(() => {
      Object.defineProperty(window, 'TOADA_CONFIG', { value: Object.freeze({ api: 'https://api.exemplo.test' }), writable: false, configurable: false });
    });
    // Segunda trava: fora o próprio site e o /webhook/ simulado, nenhuma chamada sai (o Google Analytics, uma fonte).
    await context.route((u) => !u.href.startsWith(BASE) && !u.pathname.includes('/webhook/'), (route) => route.abort());
    await context.route('**/webhook/**', async (route) => {
      const req = route.request();
      const cors = { 'access-control-allow-origin': '*', 'access-control-allow-methods': 'POST, OPTIONS',
        'access-control-allow-headers': 'Authorization, Content-Type' };
      if (req.method() === 'OPTIONS') { await route.fulfill({ status: 204, headers: cors }); return; }
      const caminho = new URL(req.url()).pathname.replace(/^.*\/webhook\//, '');
      let corpo = {}; try { corpo = JSON.parse(req.postData() || '{}'); } catch {}
      chamadas.push(`${req.method()} ${caminho}`);
      await route.fulfill({ status: 200, contentType: 'application/json', headers: cors, body: JSON.stringify(resposta(caminho, corpo)) });
    });
    const ctx = {
      base: BASE,
      ir: (c) => page.goto(BASE + c, { waitUntil: 'load' }),
      // Abre outra tela numa aba à parte (a de cima continua onde estava) e passa a conferir nela até fechar.
      abrir: async (url) => {
        const aba = await context.newPage(); ouvir(aba); const anterior = page; page = aba;
        await aba.goto(url, { waitUntil: 'load' }).catch(() => {});
        return { close: async () => { await aba.close(); page = anterior; } };
      },
      conferir: async () => { await page.waitForTimeout(400); return conferirTela(page, j.nome, ap.nome, problemas, visitadas); },
      nota: (t) => notas.push(`${ap.nome} · ${j.nome}: ${t}`),
      problema: (t, c) => problemas.push({ jornada: j.nome, aparelho: ap.nome, caminho: c || page.url().replace(BASE, ''), o: t }),
    };
    let ok = true, falha = '';
    try { await j.rodar(page, ctx); }
    catch (e) {
      ok = false; falha = `${String(e.message).split('\n')[0].slice(0, 200)} (em ${page.url().replace(BASE, '')})`;
      // O diagnóstico: o que a tela mostrava (erro, aviso) e as últimas chamadas ao servidor simulado.
      const aviso = await page.evaluate(() => [...document.querySelectorAll('[role=alert], [role=status], .campo__erro')]
        .filter((el) => !el.closest('[hidden]') && el.textContent.trim()).map((el) => el.textContent.trim().slice(0, 120)).join(' / ')).catch(() => '');
      falha += `; a tela dizia: ${aviso || '(nada)'}; chamadas: ${chamadas.slice(-4).join(', ') || '(nenhuma)'}`;
    }
    for (const e of erros) problemas.push({ jornada: j.nome, aparelho: ap.nome, ...e });
    resultado.push({ jornada: j.nome, aparelho: ap.nome, ok: ok && !problemas.some((p) => p.jornada === j.nome && p.aparelho === ap.nome), falha });
    await context.close();
  }
}
await browser.close();

// ---------- O relatório ----------
const agora = new Intl.DateTimeFormat('pt-BR', { dateStyle: 'short', timeStyle: 'short', timeZone: 'America/Sao_Paulo' }).format(new Date());
const L = [];
L.push(`# Jornadas do app: ${agora} (Brasília), ${tipo}, contra ${BASE}`, '');
L.push('| Jornada | Aparelho | Resultado |', '| --- | --- | --- |');
for (const r of resultado) L.push(`| ${r.jornada} | ${r.aparelho} | ${r.ok ? 'passou' : 'quebrou' + (r.falha ? `: ${r.falha}` : '')} |`);
L.push('', '## O que quebrou', '');
const unicos = [...new Map(problemas.map((p) => [`${p.aparelho}|${p.caminho}|${p.o}`, p])).values()];
if (!unicos.length) L.push('Nada.');
for (const p of unicos) L.push(`- ${p.aparelho} · ${p.jornada} · \`${p.caminho || '(raiz)'}\`: ${p.o}`);
L.push('', '## Notas', '');
for (const n of [...new Set(notas)]) L.push(`- ${n}`);
L.push('', `Telas visitadas: ${new Set(visitadas.map((v) => v.caminho)).size}.`);
const texto = L.join('\n') + '\n';
process.stdout.write(texto);
if (process.env.RELATORIO) writeFileSync(process.env.RELATORIO, texto);
process.exit(resultado.every((r) => r.ok) ? 0 : 1);
