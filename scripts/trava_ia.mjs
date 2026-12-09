// A trava da IA nos workflows (DEC-172, DEC-186): a IA do Toada é só o Claude, pela API da Anthropic, e nenhum nó que
// fala com ela pode ser alcançado sem passar antes por um portão, um nó cuja consulta chama toada.exigir_ia( (sql/019).
// O portão para o workflow com um erro quando falta o consentimento do art. 33, VIII (e, de 14 a 17, a autorização do
// responsável). O conferir_n8n.mjs usa estas funções em todo workflow; "node scripts/trava_ia.mjs --testar" roda os
// casos de exemplo abaixo (Action "Conferir n8n e SQL").
//
// O que conta como falar com a IA: o tipo do nó tem "anthropic" (o nó da Anthropic e o modelo de chat
// lmChatAnthropic), uma credencial do tipo anthropicApi, ou o texto do nó cita "anthropic" de qualquer jeito (o
// endereço api.anthropic.com, a credencial pelo nome num Code) ou um modelo "claude-" (claude-sonnet-5-5). Um modelo
// ligado a um agente conta pelo agente. A nota (stickyNote) não roda: nunca conta, cite o que citar.
// O que conta como portão: um nó cuja consulta chama toada.exigir_ia(, ligado, sem executeOnce (que confere só o
// primeiro item), sem o continueOnFail antigo, e que para no erro (onError vazio ou stopWorkflow) ou manda o erro para
// a saída de erro (continueErrorOutput: só a saída 0 passou pelo portão). O portão vale só dentro do mesmo workflow.
// A OpenAI, em qualquer nó, é sempre erro (DEC-186): o tipo, a credencial, o endereço ou o nome dela, um modelo gpt-*
// ou o ChatGPT. Ela também conta como falar com a IA, para a trava do portão nunca deixar passar.
// Também recusado em qualquer nó que fala com a Anthropic (DEC-186: nada guardado lá além do prazo dela): os recursos
// que a Anthropic guarda até alguém apagar (/v1/files, /v1/messages/batches, /v1/agents, /v1/sessions,
// /v1/environments, /v1/skills, memory_stores e o campo "thread" no corpo) e o parâmetro "fallbacks" (outro modelo
// responderia sem a conferência). A recusa do modelo (stop_reason "refusal") não é falha: o workflow manda o texto fixo
// de segurança da faixa, se a mensagem tem sinal de risco, ou o texto fixo curto de que a Dani não pode ajudar com isso
// ali, conta o evento sem o texto e não avisa o 01 (DEC-186).
const OPENAI = /openai|chatgpt|\bgpt-\d/i;
const texto = n => JSON.stringify(n.parameters || {});
const nota = n => /stickyNote$/i.test(n.type || '');
export function sinaisOpenAi(w) {
  return (w.nodes || []).filter(n => !nota(n)).filter(n => OPENAI.test(n.type || '') || Object.keys(n.credentials || {}).some(t => OPENAI.test(t))
    || Object.values(n.credentials || {}).some(c => OPENAI.test(c?.name || '')) || OPENAI.test(texto(n)) || OPENAI.test(n.name || '')).map(n => n.name);
}
const falaComAnthropic = n => !nota(n) && (/anthropic/i.test(n.type || '') || Object.keys(n.credentials || {}).some(t => /anthropic/i.test(t))
  || /anthropic|\bclaude-/i.test(texto(n)));
export function recursosGuardados(w) {
  const ruins = /(\/v1\/(files|messages\/batches|agents|sessions|environments|skills)\b|memory_stores|["'\\]*\bthread["'\\]*\s*:|\bfallbacks\b)/i;
  return (w.nodes || []).filter(n => falaComAnthropic(n) && ruins.test(texto(n))).map(n => n.name);
}
export function chamadasSemPortao(w) {
  const nos = new Map((w.nodes || []).map(n => [n.name, n]));
  const falaComIa = n => falaComAnthropic(n) || !nota(n) && OPENAI.test(n.type || '') || Object.keys(n.credentials || {}).some(t => OPENAI.test(t)) || OPENAI.test(texto(n));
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
  const ia = name => no(name, { type: '@n8n/n8n-nodes-langchain.anthropic' });
  const URL = 'https://api.anthropic.com/v1/messages';
  const http = (name, corpo) => no(name, { type: 'n8n-nodes-base.httpRequest', parameters: { url: URL, ...(corpo ? { jsonBody: corpo } : {}) }, credentials: { anthropicApi: { id: 'x', name: 'Anthropic (Toada)' } } });
  const ligar = (...pares) => { const c = {}; for (const [de, para, i = 0] of pares) { c[de] ??= { main: [] }; while (c[de].main.length <= i) c[de].main.push([]); c[de].main[i].push({ node: para, type: 'main', index: 0 }); } return c; };
  const casos = [
    ['sem portão', { nodes: [no('Webhook'), ia('Perguntar à Dani')], connections: ligar(['Webhook', 'Perguntar à Dani']) }, ['Perguntar à Dani']],
    ['HTTP direto à Anthropic', { nodes: [no('Webhook'), http('Chamar a API')], connections: ligar(['Webhook', 'Chamar a API']) }, ['Chamar a API']],
    ['HTTP à Anthropic com o portão', { nodes: [no('Webhook'), pg('Conferir a autorização', 'SELECT toada.exigir_ia(:p)'), http('Chamar a API')], connections: ligar(['Webhook', 'Conferir a autorização'], ['Conferir a autorização', 'Chamar a API']) }, []],
    ['com o portão', { nodes: [no('Webhook'), pg('Conferir a autorização', 'SELECT toada.exigir_ia(:p)'), ia('Perguntar à Dani')], connections: ligar(['Webhook', 'Conferir a autorização'], ['Conferir a autorização', 'Perguntar à Dani']) }, []],
    ['portão que só lê (pode_ir_a_ia não para nada)', { nodes: [no('Webhook'), pg('Ler a autorização', 'SELECT toada.pode_ir_a_ia(:p)'), ia('Perguntar à Dani')], connections: ligar(['Webhook', 'Ler a autorização'], ['Ler a autorização', 'Perguntar à Dani']) }, ['Perguntar à Dani']],
    ['portão que segue no erro', { nodes: [no('Webhook'), pg('Conferir a autorização', 'SELECT toada.exigir_ia(:p)', { onError: 'continueRegularOutput' }), ia('Perguntar à Dani')], connections: ligar(['Webhook', 'Conferir a autorização'], ['Conferir a autorização', 'Perguntar à Dani']) }, ['Perguntar à Dani']],
    ['saída de erro do portão leva à IA', { nodes: [no('Webhook'), pg('Conferir a autorização', 'SELECT toada.exigir_ia(:p)', { onError: 'continueErrorOutput' }), no('Avisar'), ia('Perguntar à Dani')], connections: ligar(['Webhook', 'Conferir a autorização'], ['Conferir a autorização', 'Avisar', 0], ['Conferir a autorização', 'Perguntar à Dani', 1]) }, ['Perguntar à Dani']],
    ['saída de erro do portão só avisa', { nodes: [no('Webhook'), pg('Conferir a autorização', 'SELECT toada.exigir_ia(:p)', { onError: 'continueErrorOutput' }), no('Avisar'), ia('Perguntar à Dani')], connections: ligar(['Webhook', 'Conferir a autorização'], ['Conferir a autorização', 'Perguntar à Dani', 0], ['Conferir a autorização', 'Avisar', 1]) }, []],
    ['portão desligado', { nodes: [no('Webhook'), pg('Conferir a autorização', 'SELECT toada.exigir_ia(:p)', { disabled: true }), ia('Perguntar à Dani')], connections: ligar(['Webhook', 'Conferir a autorização'], ['Conferir a autorização', 'Perguntar à Dani']) }, ['Perguntar à Dani']],
    ['atalho ao lado do portão', { nodes: [no('Webhook'), pg('Conferir a autorização', 'SELECT toada.exigir_ia(:p)'), ia('Perguntar à Dani')], connections: ligar(['Webhook', 'Conferir a autorização'], ['Conferir a autorização', 'Perguntar à Dani'], ['Webhook', 'Perguntar à Dani']) }, ['Perguntar à Dani']],
    ['modelo de chat num agente sem portão', { nodes: [no('Webhook'), no('Agente', { type: '@n8n/n8n-nodes-langchain.agent' }), no('Modelo', { type: '@n8n/n8n-nodes-langchain.lmChatAnthropic' })], connections: { ...ligar(['Webhook', 'Agente']), Modelo: { ai_languageModel: [[{ node: 'Agente', type: 'ai_languageModel', index: 0 }]] } } }, ['Modelo']],
    ['modelo de chat num agente com portão', { nodes: [no('Webhook'), pg('Conferir a autorização', 'SELECT toada.exigir_ia(:p)'), no('Agente', { type: '@n8n/n8n-nodes-langchain.agent' }), no('Modelo', { type: '@n8n/n8n-nodes-langchain.lmChatAnthropic' })], connections: { ...ligar(['Webhook', 'Conferir a autorização'], ['Conferir a autorização', 'Agente']), Modelo: { ai_languageModel: [[{ node: 'Agente', type: 'ai_languageModel', index: 0 }]] } } }, []],
    ['credencial da Anthropic num HTTP genérico', { nodes: [no('Webhook'), no('Chamar', { type: 'n8n-nodes-base.httpRequest', credentials: { anthropicApi: { id: 'x', name: 'y' } } })], connections: ligar(['Webhook', 'Chamar']) }, ['Chamar']],
    ['portão com o continueOnFail antigo', { nodes: [no('Webhook'), pg('Conferir a autorização', 'SELECT toada.exigir_ia(:p)', { continueOnFail: true }), ia('Perguntar à Dani')], connections: ligar(['Webhook', 'Conferir a autorização'], ['Conferir a autorização', 'Perguntar à Dani']) }, ['Perguntar à Dani']],
    ['portão com executeOnce', { nodes: [no('Webhook'), pg('Conferir a autorização', 'SELECT toada.exigir_ia(:p)', { executeOnce: true }), ia('Perguntar à Dani')], connections: ligar(['Webhook', 'Conferir a autorização'], ['Conferir a autorização', 'Perguntar à Dani']) }, ['Perguntar à Dani']],
    ['Code com a credencial da Anthropic pelo nome', { nodes: [no('Webhook'), no('Montar', { parameters: { jsCode: "return this.helpers.httpRequestWithAuthentication.call(this, 'anthropicApi', {})" } })], connections: ligar(['Webhook', 'Montar']) }, ['Montar']],
    ['um modelo claude- num Code sem portão', { nodes: [no('Webhook'), no('Montar', { parameters: { jsCode: "const modelo = 'claude-sonnet-5-5';" } })], connections: ligar(['Webhook', 'Montar']) }, ['Montar']],
    ['um modelo claude- com o portão', { nodes: [no('Webhook'), pg('Conferir a autorização', 'SELECT toada.exigir_ia(:p)'), no('Montar', { parameters: { jsCode: "const modelo = 'claude-haiku-5-5';" } })], connections: ligar(['Webhook', 'Conferir a autorização'], ['Conferir a autorização', 'Montar']) }, []],
    ['a nota que cita a Anthropic e o Claude não é chamada', { nodes: [no('Leia-me', { type: 'n8n-nodes-base.stickyNote', parameters: { content: 'Chama a Anthropic (claude-sonnet-5-5) depois do portão.' } })] }, []],
    ['a OpenAI sem portão também conta como IA', { nodes: [no('Webhook'), no('Chamar', { type: '@n8n/n8n-nodes-langchain.openAi' })], connections: ligar(['Webhook', 'Chamar']) }, ['Chamar']],
  ];
  const guardados = [
    ['Files da Anthropic', { nodes: [no('Subir', { type: 'n8n-nodes-base.httpRequest', parameters: { url: 'https://api.anthropic.com/v1/files' } })] }, ['Subir']],
    ['Message Batches', { nodes: [no('Lote', { type: 'n8n-nodes-base.httpRequest', parameters: { url: 'https://api.anthropic.com/v1/messages/batches' } })] }, ['Lote']],
    ['Managed Agents (agents, sessions, environments)', { nodes: [no('Agente', { type: 'n8n-nodes-base.httpRequest', parameters: { url: 'https://api.anthropic.com/v1/agents' } }),
      no('Sessão', { type: 'n8n-nodes-base.httpRequest', parameters: { url: 'https://api.anthropic.com/v1/sessions' } }),
      no('Ambiente', { type: 'n8n-nodes-base.httpRequest', parameters: { url: 'https://api.anthropic.com/v1/environments' } })] }, ['Agente', 'Sessão', 'Ambiente']],
    ['Skills', { nodes: [no('Skill', { type: 'n8n-nodes-base.httpRequest', parameters: { url: 'https://api.anthropic.com/v1/skills' } })] }, ['Skill']],
    ['memory_stores', { nodes: [http('Memória', '{"memory_stores": ["x"]}')] }, ['Memória']],
    ['o campo thread no corpo', { nodes: [http('Perguntar', '{"model": "claude-sonnet-5-5", "thread": {"id": "t1"}}')] }, ['Perguntar']],
    ['fallbacks', { nodes: [http('Perguntar', '{"model": "claude-sonnet-5-5", "fallbacks": [{"model": "claude-haiku-5-5"}]}')] }, ['Perguntar']],
    ['o pedido certo, com o cache no system', { nodes: [http('Perguntar', '{"model": "claude-sonnet-5-5", "max_tokens": 2048, "system": [{"type": "text", "text": "fixo", "cache_control": {"type": "ephemeral"}}], "messages": []}')] }, []],
    ['a palavra thread fora de um campo', { nodes: [http('Perguntar', '{"model": "claude-sonnet-5-5", "messages": [{"role": "user", "content": "o thread da conversa"}]}')] }, []],
  ];
  const openai = [
    ['o nó da OpenAI', { nodes: [no('Perguntar', { type: '@n8n/n8n-nodes-langchain.openAi' })] }, ['Perguntar']],
    ['o modelo de chat da OpenAI', { nodes: [no('Modelo', { type: '@n8n/n8n-nodes-langchain.lmChatOpenAi' })] }, ['Modelo']],
    ['a credencial openAiApi', { nodes: [no('Chamar', { type: 'n8n-nodes-base.httpRequest', credentials: { openAiApi: { id: 'x', name: 'y' } } })] }, ['Chamar']],
    ['o endereço da OpenAI, mesmo com o portão', { nodes: [pg('Conferir a autorização', 'SELECT toada.exigir_ia(:p)'), no('Chamar', { type: 'n8n-nodes-base.httpRequest', parameters: { url: 'https://api.openai.com/v1/responses' } })], connections: ligar(['Conferir a autorização', 'Chamar']) }, ['Chamar']],
    ['um modelo gpt num Code', { nodes: [no('Montar', { parameters: { jsCode: "const modelo = 'gpt-6-luna';" } })] }, ['Montar']],
    ['a credencial da OpenAI pelo nome', { nodes: [no('Chamar', { type: 'n8n-nodes-base.httpRequest', credentials: { httpHeaderAuth: { id: 'x', name: 'OpenAI (Toada)' } } })] }, ['Chamar']],
    ['a nota que cita a OpenAI não é erro', { nodes: [no('Leia-me', { type: 'n8n-nodes-base.stickyNote', parameters: { content: 'Antes era a OpenAI; agora é só o Claude.' } })] }, []],
    ['o pedido à Anthropic não tem sinal da OpenAI', { nodes: [http('Perguntar', '{"model": "claude-haiku-5-5"}')] }, []],
  ];
  let falhas = 0;
  const conferir = (nome, veio, esperado) => {
    const ok = JSON.stringify([...veio].sort()) === JSON.stringify([...esperado].sort());
    if (!ok) falhas++;
    console.log(`${ok ? '✓' : '✗'} ${nome}${ok ? '' : `: esperava [${esperado}], veio [${veio}]`}`);
  };
  for (const [nome, w, esperado] of openai) conferir(`OpenAI: ${nome}`, sinaisOpenAi(w), esperado);
  for (const [nome, w, esperado] of guardados) conferir(`guardado: ${nome}`, recursosGuardados(w), esperado);
  for (const [nome, w, esperado] of casos) conferir(nome, chamadasSemPortao(w), esperado);
  if (falhas) { console.log(`::error::${falhas} caso(s) da trava da IA falharam.`); process.exit(1); }
  console.log(`A trava da IA passou nos ${casos.length + guardados.length + openai.length} casos.`);
}
