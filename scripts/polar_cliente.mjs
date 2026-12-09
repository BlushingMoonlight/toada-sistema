// polar_cliente.mjs — Grava no banco o client id da Polar, que vem do segredo POLAR_CLIENT_ID do GitHub (DEC-300).
//
// Roda só na Action "Publicar no banco e no n8n" (publicar.yml), depois dos workflows (o 43 precisa estar no ar) e dos
// SQL (a tabela vem do sql/045). Manda { client_id, webhook_url } ao 43 (/webhook/relogio/polar/cliente, com o DEPLOY_TOKEN) e o banco
// (toada.relogio_definir_cliente) responde só se mudou. O client id não é segredo (vai no endereço de autorização da
// Polar), mas fica fora do repositório; o client secret nunca passa por aqui: fica só na credencial
// "Polar AccessLink (Toada)" do n8n.
// Sem o segredo, ou com o 43 ainda fora do n8n (a credencial pendente, DEC-188), avisa e não faz nada: a Polar aparece
// como "em breve" em Apps conectados até os dois existirem.
// Como rodar: na Action, com N8N_URL, DEPLOY_TOKEN e POLAR_CLIENT_ID. Localmente não roda.
import { BASE, TOKEN, pedirWebhook } from './n8n_00.mjs';

const id = (process.env.POLAR_CLIENT_ID || '').trim();
if (!BASE || !TOKEN) { console.error('Faltam N8N_URL e DEPLOY_TOKEN.'); process.exit(1); }
if (!id) {
  console.log('::warning::Sem o segredo POLAR_CLIENT_ID: a Polar fica indisponível em Apps conectados até ele existir.');
  process.exit(0);
}
console.log('::add-mask::' + id);

const { ok, status, j } = await pedirWebhook('relogio/polar/cliente', 'toada-polar-cliente', { client_id: id, webhook_url: BASE + '/webhook/polar' });
if (status === 404) {
  console.log('::warning::O workflow 43 ainda não está no n8n (a credencial "Polar AccessLink (Toada)" pendente): o client id entra na próxima publicação.');
  process.exit(0);
}
if (!ok) {
  const motivo = j.motivo === 'client_id_invalido' ? 'o segredo POLAR_CLIENT_ID não parece um client id' : (j.erro || j.motivo || `HTTP ${status}`);
  // Um aviso, não um erro: o client id não segura o resto da publicação (o conhecimento e as Amostras vêm depois).
  console.log(`::warning::O client id da Polar não foi gravado: ${motivo}.`);
  process.exit(0);
}
console.log(j.mudou ? 'Client id da Polar gravado (novo ou trocado).' : 'Client id da Polar já estava gravado; nada mudou.');
