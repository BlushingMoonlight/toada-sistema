// A trava da IA nos workflows (DEC-172): nenhum nó que fala com a OpenAI pode ser alcançado sem passar antes por um
// portão, um nó cuja consulta chama toada.exigir_ia( (sql/019). O portão para o workflow com um erro quando falta o
// consentimento do art. 33, VIII (e, de 14 a 17, a autorização do responsável). O conferir_n8n.mjs usa esta função em
// todo workflow; "node scripts/trava_ia.mjs --testar" roda os casos de exemplo abaixo (Action "Conferir n8n e SQL").
//
// O que conta como falar com a OpenAI: o tipo do nó tem "openai" (o nó da OpenAI e o modelo de chat), uma credencial
// do tipo openAiApi, ou o texto do nó cita "openai" de qualquer jeito (o endereço, uma credencial pelo nome num Code).
// Um modelo ligado a um agente conta pelo agente.
// O que conta como portão: um nó cuja consulta chama toada.exigir_ia(, ligado, sem executeOnce (que confere só o
// primeiro item), sem o continueOnFail antigo, e que para no erro (onError vazio ou stopWorkflow) ou manda o erro para
// a saída de erro (continueErrorOutput: só a saída 0 passou pelo portão). O portão vale só dentro do mesmo workflow.
// Também recusado em qualquer nó que fala com a OpenAI (DEC-172: nada guardado lá além do prazo dela): os recursos que
// a OpenAI guarda até alguém apagar (files, conversations, vector_stores, assistants, threads, batches, uploads) e o
// "store": true.
export function recursosGuardados(w) {
  const ruins = /(\/v1\/(files|conversations|vector_stores|assistants|threads|batches|uploads)\b|\bstore\W{0,4}[:=]\W{0,3}true\b)/i;
  return (w.nodes || []).filter(n => /openai/i.test(JSON.stringify(n)) && ruins.test(JSON.stringify(n.parameters || {}))).map(n => n.name);
}
export function chamadasSemPortao(w) {
  const nos = new Map((w.nodes || []).map(n => [n.name, n]));
  const falaComIa = n => /openai/i.test(n.type || '') || Object.keys(n.credentials || {}).some(t => /openai/i.test(t)) || /openai/i.test(JSON.stringify(n.parameters || {}));
  const portao = n => /toada\.exigir_ia\s*\(/.test(JSON.stringify(n.parameters || {})) && !n.disabled && !n.executeOnce && !n.continueOnFail && [undefined, 'stopWorkflow', 'continueErrorOutput'].includes(n.onError);
  // Arestas: main segue o fluxo; as ligações de IA (ai_languageModel, ai_tool...) vão do agente para o modelo.
  const saidas = new Map(); const temEntrada = new Set();
  const liga = (de, para, saida) => { if (!saidas.has(de)) saidas.set(de, []); saidas.get(de).push({ para, saida }); temEntrada.add(para); };
  for (const [de, tipos] of Object.entries(w.connections || {})) for (const [tipo, listas] of Object.entries(tipos || {}))
    (listas || []).forEach((lista, i) => (lista || []).forEach(c => { if (!c?.node) return; if (tipo === 'main') liga(de, c.node, i); else liga(c.node, de, -1); }));
  const vistos = new Set(); const fila = [...nos.keys()].filter(n => !temEntrada.has(n));
  for (const n of fila) vistos.add(n);
  const problemas = [];
  while (fila.length) {
    const atual = fila.shift(); const n = nos.get(atual);
    if (n && falaComIa(n)) problemas.push(atual);
    for (const { para, saida } of saidas.get(atual) || []) {
      if (n && portao(n) && (n.onError !== 'continueErrorOutput' || saida === 0)) continue;
      if (!vistos.has(para)) { vistos.add(para); fila.push(para); }
    }
  }
  return problemas;
}

if (process.argv.includes('--testar')) {
  const no = (name, extra = {}) => ({ name, type: 'n8n-nodes-base.code', parameters: {}, ...extra });
  const pg = (name, query, extra = {}) => no(name, { type: 'n8n-nodes-base.postgres', parameters: { query }, ...extra });
  const ia = name => no(name, { type: '@n8n/n8n-nodes-langchain.openAi' });
  const http = name => no(name, { type: 'n8n-nodes-base.httpRequest', parameters: { url: 'https://api.openai.com/v1/responses' } });
  const ligar = (...pares) => { const c = {}; for (const [de, para, i = 0] of pares) { c[de] ??= { main: [] }; while (c[de].main.length <= i) c[de].main.push([]); c[de].main[i].push({ node: para, type: 'main', index: 0 }); } return c; };
  const casos = [
    ['sem portão', { nodes: [no('Webhook'), ia('Perguntar à Dani')], connections: ligar(['Webhook', 'Perguntar à Dani']) }, ['Perguntar à Dani']],
    ['HTTP direto à OpenAI', { nodes: [no('Webhook'), http('Chamar a API')], connections: ligar(['Webhook', 'Chamar a API']) }, ['Chamar a API']],
    ['com o portão', { nodes: [no('Webhook'), pg('Conferir a autorização', 'SELECT toada.exigir_ia(:p)'), ia('Perguntar à Dani')], connections: ligar(['Webhook', 'Conferir a autorização'], ['Conferir a autorização', 'Perguntar à Dani']) }, []],
    ['portão que só lê (pode_ir_a_ia não para nada)', { nodes: [no('Webhook'), pg('Ler a autorização', 'SELECT toada.pode_ir_a_ia(:p)'), ia('Perguntar à Dani')], connections: ligar(['Webhook', 'Ler a autorização'], ['Ler a autorização', 'Perguntar à Dani']) }, ['Perguntar à Dani']],
    ['portão que segue no erro', { nodes: [no('Webhook'), pg('Conferir a autorização', 'SELECT toada.exigir_ia(:p)', { onError: 'continueRegularOutput' }), ia('Perguntar à Dani')], connections: ligar(['Webhook', 'Conferir a autorização'], ['Conferir a autorização', 'Perguntar à Dani']) }, ['Perguntar à Dani']],
    ['saída de erro do portão leva à IA', { nodes: [no('Webhook'), pg('Conferir a autorização', 'SELECT toada.exigir_ia(:p)', { onError: 'continueErrorOutput' }), no('Avisar'), ia('Perguntar à Dani')], connections: ligar(['Webhook', 'Conferir a autorização'], ['Conferir a autorização', 'Avisar', 0], ['Conferir a autorização', 'Perguntar à Dani', 1]) }, ['Perguntar à Dani']],
    ['saída de erro do portão só avisa', { nodes: [no('Webhook'), pg('Conferir a autorização', 'SELECT toada.exigir_ia(:p)', { onError: 'continueErrorOutput' }), no('Avisar'), ia('Perguntar à Dani')], connections: ligar(['Webhook', 'Conferir a autorização'], ['Conferir a autorização', 'Perguntar à Dani', 0], ['Conferir a autorização', 'Avisar', 1]) }, []],
    ['portão desligado', { nodes: [no('Webhook'), pg('Conferir a autorização', 'SELECT toada.exigir_ia(:p)', { disabled: true }), ia('Perguntar à Dani')], connections: ligar(['Webhook', 'Conferir a autorização'], ['Conferir a autorização', 'Perguntar à Dani']) }, ['Perguntar à Dani']],
    ['atalho ao lado do portão', { nodes: [no('Webhook'), pg('Conferir a autorização', 'SELECT toada.exigir_ia(:p)'), ia('Perguntar à Dani')], connections: ligar(['Webhook', 'Conferir a autorização'], ['Conferir a autorização', 'Perguntar à Dani'], ['Webhook', 'Perguntar à Dani']) }, ['Perguntar à Dani']],
    ['modelo de chat num agente sem portão', { nodes: [no('Webhook'), no('Agente', { type: '@n8n/n8n-nodes-langchain.agent' }), no('Modelo', { type: '@n8n/n8n-nodes-langchain.lmChatOpenAi' })], connections: { ...ligar(['Webhook', 'Agente']), Modelo: { ai_languageModel: [[{ node: 'Agente', type: 'ai_languageModel', index: 0 }]] } } }, ['Modelo']],
    ['modelo de chat num agente com portão', { nodes: [no('Webhook'), pg('Conferir a autorização', 'SELECT toada.exigir_ia(:p)'), no('Agente', { type: '@n8n/n8n-nodes-langchain.agent' }), no('Modelo', { type: '@n8n/n8n-nodes-langchain.lmChatOpenAi' })], connections: { ...ligar(['Webhook', 'Conferir a autorização'], ['Conferir a autorização', 'Agente']), Modelo: { ai_languageModel: [[{ node: 'Agente', type: 'ai_languageModel', index: 0 }]] } } }, []],
    ['credencial da OpenAI num HTTP genérico', { nodes: [no('Webhook'), no('Chamar', { type: 'n8n-nodes-base.httpRequest', credentials: { openAiApi: { id: 'x', name: 'y' } } })], connections: ligar(['Webhook', 'Chamar']) }, ['Chamar']],
    ['portão com o continueOnFail antigo', { nodes: [no('Webhook'), pg('Conferir a autorização', 'SELECT toada.exigir_ia(:p)', { continueOnFail: true }), ia('Perguntar à Dani')], connections: ligar(['Webhook', 'Conferir a autorização'], ['Conferir a autorização', 'Perguntar à Dani']) }, ['Perguntar à Dani']],
    ['portão com executeOnce', { nodes: [no('Webhook'), pg('Conferir a autorização', 'SELECT toada.exigir_ia(:p)', { executeOnce: true }), ia('Perguntar à Dani')], connections: ligar(['Webhook', 'Conferir a autorização'], ['Conferir a autorização', 'Perguntar à Dani']) }, ['Perguntar à Dani']],
    ['Code com a credencial da OpenAI pelo nome', { nodes: [no('Webhook'), no('Montar', { parameters: { jsCode: "return this.helpers.httpRequestWithAuthentication.call(this, 'openAiApi', {})" } })], connections: ligar(['Webhook', 'Montar']) }, ['Montar']],
  ];
  const guardados = [
    ['Files da OpenAI', { nodes: [no('Subir', { type: 'n8n-nodes-base.httpRequest', parameters: { url: 'https://api.openai.com/v1/files' } })] }, ['Subir']],
    ['store true', { nodes: [no('Perguntar', { type: 'n8n-nodes-base.httpRequest', parameters: { url: 'https://api.openai.com/v1/responses', jsonBody: '{"store": true}' } })] }, ['Perguntar']],
    ['store false', { nodes: [no('Perguntar', { type: 'n8n-nodes-base.httpRequest', parameters: { url: 'https://api.openai.com/v1/responses', jsonBody: '{"store": false}' } })] }, []],
    ['Batch', { nodes: [no('Lote', { type: 'n8n-nodes-base.httpRequest', parameters: { url: 'https://api.openai.com/v1/batches' } })] }, ['Lote']],
  ];
  let falhas = 0;
  for (const [nome, w, esperado] of guardados) {
    const veio = recursosGuardados(w); const ok = JSON.stringify(veio) === JSON.stringify(esperado);
    if (!ok) falhas++;
    console.log(`${ok ? '✓' : '✗'} ${nome}${ok ? '' : `: esperava [${esperado}], veio [${veio}]`}`);
  }
  for (const [nome, w, esperado] of casos) {
    const veio = chamadasSemPortao(w);
    const ok = JSON.stringify(veio.sort()) === JSON.stringify([...esperado].sort());
    if (!ok) falhas++;
    console.log(`${ok ? '✓' : '✗'} ${nome}${ok ? '' : `: esperava [${esperado}], veio [${veio}]`}`);
  }
  if (falhas) { console.log(`::error::${falhas} caso(s) da trava da IA falharam.`); process.exit(1); }
  console.log(`A trava da IA passou nos ${casos.length + guardados.length} casos.`);
}
