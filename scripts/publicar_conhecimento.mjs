// Publica conhecimento/ no banco pelo workflow 04 ("04 - Sistema - Publicar conhecimento", /webhook/conhecimento), da
// Action "Publicar no banco e no n8n", depois dos workflows (DEC-051, DEC-123).
// Antes de mandar, confere a base técnica (scripts/verificar_conhecimento.mjs): com erro, nada é mandado.
// Manda um pedido por protocolo (o cabeçalho, o texto e os trechos para a busca da Dani) e um pelo catálogo de
// exercícios, e no fim a lista dos ids que estão na pasta: o que saiu fica marcado como retirado e deixa de valer.
// Tudo vai, com o estado; o banco grava e só o aprovado vale (vistas protocolos_vigentes e exercicios_vigentes). O que
// não mudou o banco reconhece pelo resumo (SHA-256 do arquivo) e não regrava; versão aprovada não muda (suba a versão).
// Uso: node scripts/publicar_conhecimento.mjs            (precisa de N8N_URL, DEPLOY_TOKEN e da prova OIDC da Action)
//      node scripts/publicar_conhecimento.mjs --mostrar  (só monta os pedidos e mostra o resumo, sem mandar)
import fs from 'node:fs'; import path from 'node:path'; import { createHash } from 'node:crypto';
import { fileURLToPath } from 'node:url';
import { lerCabecalho } from './verificar_conhecimento.mjs';

const RAIZ = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const BASE = path.join(RAIZ, 'conhecimento');
const MAX_TRECHO = 8000;

const comoLista = v => (Array.isArray(v) ? v : v ? String(v).split(',').map(s => s.trim()).filter(Boolean) : []);
const sha = t => createHash('sha256').update(t, 'utf8').digest('hex');

function listar(pasta) {
  const saida = [];
  for (const nome of fs.readdirSync(pasta).sort()) {
    const p = path.join(pasta, nome);
    if (fs.statSync(p).isDirectory()) saida.push(...listar(p)); else saida.push(p);
  }
  return saida;
}

// Corta um texto longo em pedaços de até MAX_TRECHO letras, pelos parágrafos (e, se preciso, pelo meio).
function cortar(texto) {
  const pedacos = []; let atual = '';
  for (const par of texto.split(/\n{2,}/)) {
    const junto = atual ? atual + '\n\n' + par : par;
    if (junto.length <= MAX_TRECHO) { atual = junto; continue; }
    if (atual) pedacos.push(atual);
    let resto = par;
    while (resto.length > MAX_TRECHO) { pedacos.push(resto.slice(0, MAX_TRECHO)); resto = resto.slice(MAX_TRECHO); }
    atual = resto;
  }
  if (atual) pedacos.push(atual);
  return pedacos;
}

// Os trechos: o que vem antes do primeiro "## " (com o título "# ") e cada seção "## ".
export function trechos(corpo) {
  const saida = [];
  let titulo = (corpo.match(/^# (.+)$/m) || [, ''])[1].trim();
  let linhas = [];
  const fechar = () => {
    const t = linhas.join('\n').replace(/^# .+$/m, '').trim();
    for (const p of cortar(t)) if (p.trim()) saida.push({ titulo: titulo.slice(0, 200), texto: p.trim() });
  };
  for (const l of corpo.split('\n')) {
    const m = l.match(/^## (.+)$/);
    if (m) { fechar(); titulo = m[1].trim(); linhas = []; } else linhas.push(l);
  }
  fechar();
  return saida;
}

export function montarPedidos() {
  const pedidos = [];
  const arquivos = listar(BASE).filter(p => p.endsWith('.md') && !/(^|\/)(LEIA-ME|MODELO)\.md$/.test(p));
  for (const arq of arquivos) {
    const texto = fs.readFileSync(arq, 'utf8');
    const { cab, corpo } = lerCabecalho(texto);
    const vale = cab.vale_para && typeof cab.vale_para === 'object' ? cab.vale_para : {};
    pedidos.push({
      tipo: 'protocolo', arquivo: path.relative(RAIZ, arq).split(path.sep).join('/'), resumo: sha(texto),
      dados: {
        id: cab.id, versao: cab.versao, titulo: cab.titulo, area: cab.area, assina: comoLista(cab.assina).map(s => s.toUpperCase()),
        vale_para: vale, faixas: comoLista(vale.faixa_etaria), modo_profissional: String(cab.modo_profissional).toLowerCase() === 'sim',
        estado: cab.estado, aprovado_por: cab.aprovado_por || '', aprovado_em: cab.aprovado_em || '',
        decisoes: comoLista(cab.decisoes), fontes: comoLista(cab.fontes),
        parametros: cab.parametros && typeof cab.parametros === 'object' && !Array.isArray(cab.parametros) ? cab.parametros : {},
        exercicios: comoLista(cab.exercicios), texto: corpo.trim(), trechos: trechos(corpo),
      },
    });
  }
  const catArq = path.join(BASE, 'exercicios.json');
  if (fs.existsSync(catArq)) {
    const texto = fs.readFileSync(catArq, 'utf8');
    const c = JSON.parse(texto);
    pedidos.push({
      tipo: 'catalogo', arquivo: 'conhecimento/exercicios.json', resumo: sha(texto),
      dados: {
        id: 'treino.exercicios', versao: c.versao, titulo: c.titulo, area: 'treino', assina: comoLista(c.assina).map(s => s.toUpperCase()),
        vale_para: {}, faixas: ['18+', '14-17'], modo_profissional: false, estado: c.estado,
        aprovado_por: c.aprovado_por || '', aprovado_em: c.aprovado_em || '', decisoes: comoLista(c.decisoes), fontes: comoLista(c.fontes),
        parametros: {}, exercicios: [], texto: '', exercicios_catalogo: c.exercicios,
      },
    });
  }
  return pedidos;
}

if (process.argv[1] === fileURLToPath(import.meta.url)) {
  const pedidos = montarPedidos();
  const ids = pedidos.map(p => p.dados.id);
  if (process.argv.includes('--mostrar')) {
    for (const p of pedidos) console.log(`${p.dados.id} ${p.dados.versao} (${p.dados.estado}): ${p.tipo === 'catalogo' ? p.dados.exercicios_catalogo.length + ' exercício(s)' : p.dados.trechos.length + ' trecho(s)'}`);
    console.log(`\n${pedidos.length} pedido(s) e a lista de ${ids.length} id(s).`);
    process.exit(0);
  }
  const { BASE: URL_N8N, TOKEN, pedirWebhook } = await import('./n8n_00.mjs');
  if (!URL_N8N || !TOKEN) { console.log('::error::Faltam os segredos N8N_URL e/ou DEPLOY_TOKEN.'); process.exit(1); }
  if (!ids.length) { console.log('::error::Nenhum protocolo em conhecimento/: a lista vazia retiraria tudo. Nada foi mandado.'); process.exit(1); }
  const contagem = {};
  const pedir = async corpo => {
    let r;
    try { r = await pedirWebhook('conhecimento', 'toada-publicar-conhecimento', corpo); } catch (e) { console.log('::error::' + e.message); process.exit(1); }
    if (!r.ok) {
      const txt = typeof r.j.erro === 'string' ? r.j.erro : JSON.stringify(r.j.erro || r.j.message || ('HTTP ' + r.status));
      console.log(`::error title=Conhecimento ${corpo.dados ? corpo.dados.id : 'lista'}::${String(txt).replace(/\n/g, ' ')}`);
      console.log('Os pedidos anteriores ficaram gravados; este e os seguintes, não. Corrija com um PR e publique de novo.');
      process.exit(1);
    }
    return r.j.resultado;
  };
  for (const p of pedidos) {
    const res = await pedir(p);
    contagem[res] = (contagem[res] || 0) + 1;
    if (res !== 'igual') console.log(`• ${p.dados.id} ${p.dados.versao} (${p.dados.estado}): ${res}`);
  }
  const retirados = await pedir({ tipo: 'lista', ids });
  console.log(`::notice title=Conhecimento::${Object.entries(contagem).map(([k, v]) => `${v} ${k}`).join(', ')}; ${retirados} retirado(s).`);
}
