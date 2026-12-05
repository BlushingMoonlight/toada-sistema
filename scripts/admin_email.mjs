// admin_email.mjs — Grava no banco o e-mail do administrador, que vem do segredo ADMIN_EMAIL do GitHub (DEC-146).
//
// Roda só na Action "Publicar no banco e no n8n" (publicar.yml), depois dos SQL (a tabela vem do 013_admin_entrada).
// Manda { tipo: 'admin_email', email } ao workflow 00, com o token de publicação e a prova do GitHub (OIDC), e o banco
// (toada.admin_definir_email) responde só se mudou. O e-mail nunca é escrito no log: nem aqui nem no n8n (DEC-147).
// Sem o segredo, avisa e não faz nada (a entrada do administrador fica fechada até ele existir).
// Como rodar: na Action, com N8N_URL, DEPLOY_TOKEN e ADMIN_EMAIL. Localmente não roda (precisa da prova do GitHub).
import { BASE, TOKEN, pedir00 } from './n8n_00.mjs';

const email = (process.env.ADMIN_EMAIL || '').trim();
if (!BASE || !TOKEN) { console.error('Faltam N8N_URL e DEPLOY_TOKEN.'); process.exit(1); }
if (!email) {
  console.log('::warning::Sem o segredo ADMIN_EMAIL: a entrada do administrador fica fechada até ele existir.');
  process.exit(0);
}
// O GitHub já esconde o valor dos segredos no log; isto garante o mesmo se o valor vier por outro caminho.
console.log('::add-mask::' + email);

const { ok, status, j } = await pedir00({ tipo: 'admin_email', email });
if (!ok) {
  const motivo = j.motivo === 'email_invalido' ? 'o segredo ADMIN_EMAIL não é um e-mail válido' : (j.erro || `HTTP ${status}`);
  console.error(`O e-mail do administrador não foi gravado: ${motivo}.`);
  process.exit(1);
}
console.log(j.mudou ? 'E-mail do administrador gravado (novo ou trocado).' : 'E-mail do administrador já estava gravado; nada mudou.');
