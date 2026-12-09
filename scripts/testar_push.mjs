// Teste do Web Push dos avisos (workflow 51, "Mandar os avisos"; sql/041, DEC-212). O código do nó roda aqui como está,
// com o crypto do Node, e o envio é trocado por um falso que guarda cada pedido. Confere, como o aparelho e o serviço de
// push conferem:
//   1. o código só usa o crypto do Node (DEC-108), sem outra biblioteca nem Web Crypto;
//   2. a chave pública calculada da privada é a que o Node calcula, e só é "nova" quando o banco ainda não a tem;
//   3. o cabeçalho Authorization ("vapid t=..., k=...") tem o JWT ES256 válido, o aud da origem do serviço, o exp em 12
//      horas e o sub mailto;
//   4. o conteúdo cifrado (aes128gcm, RFC 8291) abre com a chave do aparelho e traz o título, o texto e o endereço;
//   5. o TTL, o Content-Encoding e os resultados (o status de cada aparelho; serviço desconhecido nem é chamado; o envio
//      que falha vira status 0).
// Uso: node scripts/testar_push.mjs (a Action "Conferir n8n e SQL" roda junto)
import fs from 'node:fs'; import crypto from 'node:crypto'; import { createRequire } from 'node:module';

const w = JSON.parse(fs.readFileSync('n8n/51 - Avisos - Enviar.json', 'utf8'));
const no = w.nodes.find(n => n.name === 'Mandar os avisos');
let falhas = 0; const ok = (c, m) => { console.log((c ? '✓ ' : '✗ ') + m); if (!c) falhas++; };
if (!no) { console.log('✗ o 51 não tem o nó "Mandar os avisos"'); process.exit(1); }
const cod = no.parameters.jsCode;
ok(!/crypto\.subtle|globalThis\.crypto|require\s*\(\s*['"](?!crypto['"])/.test(cod), 'o nó só usa o crypto do Node (DEC-108)');

// Um aparelho inventado: a chave dele e o segredo de autenticação, como o navegador gera.
const aparelho = () => { const e = crypto.createECDH('prime256v1'); e.generateKeys(); return { e, p256dh: e.getPublicKey().toString('base64url'), auth: crypto.randomBytes(16) }; };
const abrir = (corpo, ap) => {
  const sal = corpo.subarray(0, 16), rs = corpo.readUInt32BE(16), n = corpo[20], as = corpo.subarray(21, 21 + n), cifra = corpo.subarray(21 + n);
  const ua = ap.e.getPublicKey();
  const ikm = Buffer.from(crypto.hkdfSync('sha256', ap.e.computeSecret(as), ap.auth, Buffer.concat([Buffer.from('WebPush: info\0'), ua, as]), 32));
  const cek = Buffer.from(crypto.hkdfSync('sha256', ikm, sal, Buffer.from('Content-Encoding: aes128gcm\0'), 16));
  const nonce = Buffer.from(crypto.hkdfSync('sha256', ikm, sal, Buffer.from('Content-Encoding: nonce\0'), 12));
  const d = crypto.createDecipheriv('aes-128-gcm', cek, nonce); d.setAuthTag(cifra.subarray(cifra.length - 16));
  const claro = Buffer.concat([d.update(cifra.subarray(0, cifra.length - 16)), d.final()]);
  if (rs !== 4096 || n !== 65 || claro[claro.length - 1] !== 2) throw new Error('registro fora do formato');
  return JSON.parse(claro.subarray(0, claro.length - 1).toString('utf8'));
};

async function rodar(chave, envios, responder) {
  const pedidos = [];
  const $ = nome => ({ first: () => ({ json: nome === 'Ler a chave' ? { k: chave } : { envios: JSON.stringify(envios) } }) });
  const ctx = { helpers: { httpRequest: async o => { pedidos.push(o); return responder(o); } } };
  const f = new (Object.getPrototypeOf(async function () {}).constructor)('$', 'require', cod);
  const saida = await f.call(ctx, $, createRequire(import.meta.url));
  return { saida: saida[0].json, pedidos };
}

const priv = crypto.randomBytes(32).toString('hex');
const ecdh = crypto.createECDH('prime256v1'); ecdh.setPrivateKey(Buffer.from(priv, 'hex'));
const publica = ecdh.getPublicKey().toString('base64url');
const a1 = aparelho(), a2 = aparelho(), a3 = aparelho();
const envios = [
  { aviso_id: 7, tipo: 'agua', titulo: 'Água', texto: 'Até agora foram 600 ml de 2,4 L. Um copo agora ajuda.', url: 'comida/agua.html', destinos: [
    { inscricao_id: 1, endpoint: 'https://web.push.apple.com/QGuQyavXutnMPa-exemplo', p256dh: a1.p256dh, auth: a1.auth.toString('base64url') },
    { inscricao_id: 2, endpoint: 'https://fcm.googleapis.com/fcm/send/exemplo', p256dh: a2.p256dh, auth: a2.auth.toString('base64url') },
    { inscricao_id: 3, endpoint: 'https://push.exemplo.test/x', p256dh: a3.p256dh, auth: a3.auth.toString('base64url') }] },
  { aviso_id: 8, tipo: 'confirmacao', titulo: 'Avisos ligados', texto: 'É por aqui que eu te aviso. Pode deixar o Toada fechado.', url: 'https://outro.exemplo.test/x.html', destinos: [
    { inscricao_id: 4, endpoint: 'https://updates.push.services.mozilla.com/wpush/v2/exemplo', p256dh: a3.p256dh, auth: a3.auth.toString('base64url') }] },
];
const agora = Math.floor(Date.now() / 1000);
const { saida, pedidos } = await rodar({ privada: priv, publica: null }, envios, o => {
  if (o.url.includes('fcm.googleapis.com')) return { statusCode: 410 };
  if (o.url.includes('mozilla')) throw new Error('sem rede');
  return { statusCode: 201 };
});

ok(saida.publica_nova === publica, 'a chave pública calculada é a do Node e é nova quando o banco não a tem');
ok(pedidos.length === 3 && !pedidos.some(p => p.url.includes('exemplo.test')), 'o serviço desconhecido não é chamado');
ok(JSON.stringify(saida.resultados) === JSON.stringify([
  { aviso_id: 7, inscricao_id: 1, status: 201 }, { aviso_id: 7, inscricao_id: 2, status: 410 }, { aviso_id: 7, inscricao_id: 3, status: 0 },
  { aviso_id: 8, inscricao_id: 4, status: 0 }]), 'os resultados: o status de cada aparelho (desconhecido e envio que falhou: 0)');
const p1 = pedidos[0];
const [, jwt, k] = String(p1.headers.Authorization).match(/^vapid t=([^,]+), k=(.+)$/) || [];
const [h, c, s] = String(jwt).split('.');
const pub = Buffer.from(publica, 'base64url');
const chavePub = crypto.createPublicKey({ format: 'jwk', key: { kty: 'EC', crv: 'P-256', x: pub.subarray(1, 33).toString('base64url'), y: pub.subarray(33).toString('base64url') } });
const corpoJwt = JSON.parse(Buffer.from(c, 'base64url'));
ok(k === publica && crypto.verify('sha256', Buffer.from(h + '.' + c), { key: chavePub, dsaEncoding: 'ieee-p1363' }, Buffer.from(s, 'base64url'))
   && JSON.parse(Buffer.from(h, 'base64url')).alg === 'ES256', 'o JWT VAPID é ES256 e a assinatura confere com a chave pública');
ok(corpoJwt.aud === 'https://web.push.apple.com' && Math.abs(corpoJwt.exp - (agora + 12 * 3600)) <= 5 && /^mailto:/.test(corpoJwt.sub), 'o JWT: aud da origem do serviço, exp em 12 horas, sub mailto');
const m1 = abrir(p1.body, a1);
ok(m1.titulo === 'Água' && m1.texto === envios[0].texto && m1.url === 'comida/agua.html' && m1.id === 7 && m1.tipo === 'agua', 'o conteúdo abre com a chave do aparelho (aes128gcm) e traz o título, o texto e o endereço');
let errado = false; try { abrir(p1.body, a2); } catch (e) { errado = true; }
ok(errado, 'outro aparelho não abre o conteúdo');
ok(p1.headers['Content-Encoding'] === 'aes128gcm' && p1.headers.TTL === '3600' && pedidos[2].headers.TTL === '600', 'os cabeçalhos: aes128gcm, TTL de 1 hora na água e de 10 minutos na confirmação');
ok(abrir(pedidos[2].body, a3).url === '', 'um endereço fora do app não vai no aviso');
const r2 = await rodar({ privada: priv, publica }, [], () => ({ statusCode: 201 }));
ok(r2.saida.publica_nova === '' && r2.pedidos.length === 0 && r2.saida.resultados.length === 0, 'com a pública no banco e sem envios: nada a mandar nem a gravar');
const muitos = [{ aviso_id: 9, tipo: 'agua', titulo: 'Água', texto: 'x', url: 'comida/agua.html', destinos: Array.from({ length: 302 }, (_, i) =>
  ({ inscricao_id: 100 + i, endpoint: 'https://fcm.googleapis.com/fcm/send/e' + i, p256dh: a1.p256dh, auth: a1.auth.toString('base64url') })) }];
const r3 = await rodar({ privada: priv, publica }, muitos, () => ({ statusCode: 201 }));
ok(r3.pedidos.length === 300 && r3.saida.resultados.filter(x => x.status === -1).length === 2,
  'o teto de 300 aparelhos por rodada (o mesmo da agenda): o que passa volta como -1, não tentado');
let recusou = false; try { await rodar({ privada: 'abc', publica: null }, [], () => ({})); } catch (e) { recusou = /chave_vapid_invalida/.test(e.message); }
ok(recusou, 'sem a chave privada no formato, o nó para com o erro (vai ao 01)');

console.log(falhas ? `${falhas} falha(s).` : 'Tudo certo: o Web Push do 51 confere com o crypto do Node.');
process.exit(falhas ? 1 : 0);
