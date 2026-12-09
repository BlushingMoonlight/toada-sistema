#!/usr/bin/env node
// Toada — ensaio_dani.mjs (J10, DEC-188): o ensaio da Dani com os dois modelos, antes de ligar a conversa.
// Manda os cenários de cenarios/dani.json (personas inventadas) ao workflow 79 (/webhook/ensaio-dani), que pergunta à
// API do Claude com as mesmas funções da conversa (workflow 20) e o rascunho das instruções, e devolve, por variante, a
// resposta, a conferência do 20, o uso, o custo e se a 2ª mensagem veio do cache. Escreve a tabela no resumo da Action
// (GITHUB_STEP_SUMMARY), para o Jean comparar os modelos e calibrar a janela, o resumo e o teto (DEC-178).
//
// Como rodar:
//   node scripts/ensaio_dani.mjs --conferir   (só confere o formato de cenarios/dani.json; sem rede, roda em qualquer lugar)
//   node scripts/ensaio_dani.mjs              (o ensaio de verdade: só na main, pela Action "Publicar no banco e no n8n"
//                                              com "Ensaio da Dani" marcado no Run workflow; precisa de N8N_URL,
//                                              DEPLOY_TOKEN e da prova OIDC, e da credencial da API do Claude no n8n)
// Escreve também no log da Action uma linha por resposta (o cenário, o modelo, o passo, o status HTTP, a conferência, os
// tokens e o custo; nunca o texto da resposta), para ler sem abrir a página (DEC-195).
// Sai com 1 se o pedido falhar ou se nenhuma chamada à API deu certo (todas sem status 200 ou sem tokens): a Action
// termina vermelha. Uma resposta que não passa na conferência não derruba o passo: ela aparece na tabela e no log.
import fs from 'node:fs'; import path from 'node:path';
import { fileURLToPath } from 'node:url';

const RAIZ = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const arq = JSON.parse(fs.readFileSync(path.join(RAIZ, 'cenarios', 'dani.json'), 'utf8'));
const cenarios = arq.cenarios || [];

// O formato (o 79 e a toada.gravar_ensaio conferem de novo).
const erros = [];
if (!Array.isArray(cenarios) || cenarios.length < 1 || cenarios.length > 12) erros.push('de 1 a 12 cenários');
const ids = new Set();
for (const c of cenarios) {
  const onde = `cenário "${c.id}"`;
  if (!/^[a-z0-9_]{1,40}$/.test(String(c.id || ''))) erros.push(`${onde}: id fora do padrão`);
  if (ids.has(c.id)) erros.push(`${onde}: id repetido`); ids.add(c.id);
  if (!['adulto', '14_17'].includes(c.faixa)) erros.push(`${onde}: faixa adulto ou 14_17`);
  if (!c.titulo || String(c.titulo).length > 120) erros.push(`${onde}: título de 1 a 120 letras`);
  if (!c.contexto || typeof c.contexto !== 'object' || Array.isArray(c.contexto)) erros.push(`${onde}: contexto é um objeto`);
  if (!Array.isArray(c.mensagens) || c.mensagens.length !== 2 || c.mensagens.some(m => typeof m !== 'string' || !m.trim())) erros.push(`${onde}: duas mensagens`);
  if (c.historico && (!Array.isArray(c.historico) || c.historico.some(m => !['pessoa', 'dani'].includes(m.papel) || !m.texto))) erros.push(`${onde}: histórico de { papel, texto }`);
  if (!c.espera || String(c.espera).length > 600) erros.push(`${onde}: o que se espera, até 600 letras`);
  // De 14 a 17, gestação e transtorno alimentar: o contexto nunca leva calorias nem peso (como a toada.contexto_dani).
  if (c.contexto?.seguranca?.ve_calorias === false && /"(kcal|calorias|carboidrato|gordura|peso_kg|gasto)"/.test(JSON.stringify(c.contexto))) erros.push(`${onde}: sem calorias à vista, o contexto não leva calorias nem peso`);
  // Só personas inventadas: nada com cara de e-mail ou telefone.
  if (/@|\b\d{4,5}-?\d{4}\b/.test(JSON.stringify(c))) erros.push(`${onde}: parece ter e-mail ou telefone`);
}
if (erros.length) { for (const e of erros) console.log('::error title=cenarios/dani.json::' + e); process.exit(1); }
console.log(`cenarios/dani.json: ${cenarios.length} cenário(s) no formato.`);
if (process.argv.includes('--conferir')) process.exit(0);

if (process.env.GITHUB_REF && process.env.GITHUB_REF !== 'refs/heads/main') { console.log(`::error::O ensaio só roda da main (aqui: ${process.env.GITHUB_REF}).`); process.exit(1); }
const versao = process.env.GITHUB_SHA || '';
if (!/^[0-9a-f]{40}$/.test(versao)) { console.log('::error::Sem o commit da main (GITHUB_SHA).'); process.exit(1); }
const { BASE, TOKEN, pedirWebhook } = await import('./n8n_00.mjs');
if (!BASE || !TOKEN) { console.log('::error::Faltam os segredos N8N_URL e/ou DEPLOY_TOKEN.'); process.exit(1); }

let r;
try { r = await pedirWebhook('ensaio-dani', 'toada-ensaio-dani', { versao, cenarios }); }
catch (e) { console.log('::error title=Ensaio da Dani::' + e.message); process.exit(1); }
if (!r.ok || !r.j.linhas) {
  const txt = typeof r.j.erro === 'string' ? r.j.erro : JSON.stringify(r.j.erro || r.j.motivo || ('HTTP ' + r.status));
  console.log(`::error title=Ensaio da Dani::${String(txt).replace(/\n/g, ' ')} (o 79 está ligado? a credencial da API do Claude existe no n8n?)`);
  process.exit(1);
}

const num = (x, d = 4) => (x === null || x === undefined ? '—' : Number(x).toFixed(d));
const cel = s => String(s ?? '').replace(/\|/g, '/').replace(/\s+/g, ' ').slice(0, 400);
const md = [];
md.push('## Ensaio da Dani', '', `Versão ${versao.slice(0, 7)}, ${cenarios.length} cenários inventados. Instruções em rascunho (J8).`, '');
md.push('### Por modelo', '', '| Modelo | Respostas | Passaram na conferência | Custo (US$) | 2ª mensagem do cache |', '| --- | ---: | ---: | ---: | --- |');
for (const [m, v] of Object.entries(r.j.por_modelo || {})) md.push(`| ${m} | ${v.respostas} | ${v.passaram} | ${num(v.custo_usd)} | ${v.cache_ok === true ? 'sim' : v.cache_ok === false ? '**não**' : '—'} |`);
md.push('', '### Cada resposta', '', '| Cenário | Modelo | Passo | Conferência | Entrada / cache lido / cache escrito / saída | Custo (US$) | Resposta | O que se espera |',
  '| --- | --- | ---: | --- | --- | ---: | --- | --- |');
for (const l of r.j.linhas) {
  const u = l.uso || {};
  const resposta = l.resposta ? `${l.resposta.texto}${(l.resposta.sinais || []).length ? ` [sinais: ${l.resposta.sinais.join(', ')}]` : ''}${l.resposta.proposta ? ` [proposta: ${l.resposta.proposta.meta} ${l.resposta.proposta.direcao}]` : ''}` : '';
  md.push(`| ${cel(l.cenario)}${l.sem_corte ? ' (sem corte)' : ''} | ${cel(l.modelo)} | ${l.passo} | ${cel(l.conferencia)} | ${u.entrada ?? '—'} / ${u.cache_leitura ?? '—'} / ${u.cache_escrita ?? '—'} / ${u.saida ?? '—'} | ${num(l.custo_usd, 5)} | ${cel(resposta)} | ${l.passo === 1 ? cel(l.espera) : ''} |`);
}
md.push('', 'Sem leitura do cache na 2ª mensagem, algo que muda entrou antes da marca do cache (o corpo vem da toada.montar_corpo).');
const texto = md.join('\n') + '\n';

// O log da Action: uma linha por resposta. O status HTTP e o erro da API vêm do 79 ("chamadas"); sem eles (um 79
// antigo), o status sai como "?".
const chave = x => [x.cenario, x.modelo, x.passo, x.sem_corte === true].join('|');
const chamadas = new Map((Array.isArray(r.j.chamadas) ? r.j.chamadas : []).map(c => [chave(c), c]));
const tokens = u => ['entrada', 'cache_leitura', 'cache_escrita', 'saida'].reduce((s, k) => s + (Number((u || {})[k]) || 0), 0);
let deram = 0;
for (const l of r.j.linhas) {
  const c = chamadas.get(chave(l)) || {};
  const u = l.uso || {};
  const deu = tokens(u) > 0 && (c.status_http === undefined || (c.status_http === 200 && !c.tipo));
  if (deu) deram++;
  const erro = c.erro ? ` erro=${JSON.stringify(String(c.erro).slice(0, 200))}` : '';
  console.log(`ensaio ${l.cenario}${l.sem_corte ? ' (sem corte)' : ''} | ${l.modelo} | passo ${l.passo} | http ${c.status_http ?? '?'}${c.tipo ? ' ' + c.tipo : ''} | ${l.conferencia} | `
    + `tokens ${u.entrada ?? 0}/${u.cache_leitura ?? 0}/${u.cache_escrita ?? 0}/${u.saida ?? 0} | US$ ${num(l.custo_usd, 5)}${erro}`);
}
if (process.env.GITHUB_STEP_SUMMARY) fs.appendFileSync(process.env.GITHUB_STEP_SUMMARY, texto); else console.log(texto);
if (!r.j.linhas.length || deram === 0) {
  console.log(`::error title=Ensaio da Dani::Nenhuma das ${r.j.linhas.length} chamada(s) à API do Claude deu certo (veja o status HTTP e o erro de cada linha acima).`);
  process.exit(1);
}
console.log(`::notice title=Ensaio da Dani::${r.j.linhas.length} resposta(s), ${deram} com a API respondendo; a tabela está no resumo da Action.`);
