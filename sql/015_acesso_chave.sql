-- 015_acesso_chave.sql — O resumo do e-mail do pedido de acesso com chave secreta (HMAC; DEC-156).
--
-- O que é: o resumo do e-mail do pedido de acesso (pedidos_acesso.email_hash e acesso_envios.email_hash) deixa de ser
--   um SHA-256 simples e passa a ser um HMAC-SHA-256 com uma chave que nasce aqui, dentro do banco, e nunca sai dele.
--   Sem a chave, quem tem uma lista de e-mails e um pedaço vazado do banco (uma tabela exportada, uma consulta, um log)
--   não descobre quem pediu nem quem foi recusado. A cópia inteira do banco leva a chave junto: aí não protege.
-- Quem usa: as funções do sql/014 que chamam a toada.acesso_resumo (o workflow 16, o 76, o 10 e o gatilho da conta).
-- Pode rodar de novo: sim. A chave é criada uma vez (ON CONFLICT DO NOTHING) e os resumos antigos são trocados uma
--   vez só (a marca convertido_em da chave).
-- Esquema: toada. Dono: toada_n8n. A chave fica só na tabela toada.chave_acesso, sem permissão para mais ninguém.
-- Sem BEGIN/COMMIT: o arquivo inteiro já roda numa transação.

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '60s';

-- 1. A chave

CREATE TABLE IF NOT EXISTS toada.chave_acesso (
  um             boolean PRIMARY KEY DEFAULT true CHECK (um),
  chave          text NOT NULL CHECK (chave ~ '^[0-9a-f]{64}$'),
  criada_em      timestamptz NOT NULL DEFAULT now(),
  convertido_em  timestamptz
);
COMMENT ON TABLE  toada.chave_acesso IS 'Uma linha só: a chave secreta do resumo do e-mail do pedido de acesso (DEC-156). Nunca sai do banco.';
COMMENT ON COLUMN toada.chave_acesso.um IS 'Sempre true: garante uma linha só.';
COMMENT ON COLUMN toada.chave_acesso.chave IS '32 bytes aleatórios em hexadecimal, criados uma vez por este arquivo. Trocar faz o recusado poder pedir de novo antes dos 30 dias.';
COMMENT ON COLUMN toada.chave_acesso.criada_em IS 'Quando a chave foi criada.';
COMMENT ON COLUMN toada.chave_acesso.convertido_em IS 'Quando os resumos antigos (SHA-256 simples) foram trocados pelos novos; vazio até a troca.';
INSERT INTO toada.chave_acesso (chave) VALUES (toada.aleatorio_hex(32)) ON CONFLICT (um) DO NOTHING;

-- 2. O resumo: o HMAC-SHA-256, com a chave, do resumo de antes (o SHA-256 do sql/014). Por ser feito em cima do
--    resumo de antes, a troca abaixo vale igual para todas as linhas, inclusive o recusado e os envios, que não têm
--    mais o e-mail: eles continuam batendo com o resumo novo (os 30 dias e os 5 por hora seguem valendo). STABLE,
--    porque lê a chave da tabela. pgcrypto no esquema toada desde o sql/013.
CREATE OR REPLACE FUNCTION toada.acesso_resumo(p_email text)
RETURNS text
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT encode(toada.hmac(decode(toada.hash_hex('acesso:' || lower(trim(coalesce(p_email, '')))), 'hex'),
                           decode((SELECT k.chave FROM toada.chave_acesso k), 'hex'), 'sha256'), 'hex');
$fn$;
COMMENT ON FUNCTION toada.acesso_resumo(text) IS 'O resumo do e-mail do pedido de acesso: o HMAC-SHA-256, com a chave de toada.chave_acesso, do SHA-256 do e-mail (DEC-156).';

-- 3. Os resumos de antes, uma vez só: cada um vira o HMAC dele, nas duas tabelas. Nada é apagado.
DO $do$
DECLARE
  v_k bytea := decode((SELECT k.chave FROM toada.chave_acesso k), 'hex');
BEGIN
  IF (SELECT k.convertido_em FROM toada.chave_acesso k) IS NULL THEN
    UPDATE toada.pedidos_acesso SET email_hash = encode(toada.hmac(decode(email_hash, 'hex'), v_k, 'sha256'), 'hex');
    UPDATE toada.acesso_envios SET email_hash = encode(toada.hmac(decode(email_hash, 'hex'), v_k, 'sha256'), 'hex');
    UPDATE toada.chave_acesso SET convertido_em = now();
  END IF;
END
$do$;

COMMENT ON COLUMN toada.pedidos_acesso.email_hash IS 'O resumo do e-mail (toada.acesso_resumo, HMAC com chave secreta, DEC-156): acha o pedido e, no recusado, segura os 30 dias sem guardar o e-mail.';
COMMENT ON COLUMN toada.acesso_envios.email_hash IS 'O resumo do e-mail (toada.acesso_resumo, HMAC com chave secreta, DEC-156), nunca o e-mail.';

REVOKE ALL ON TABLE toada.chave_acesso FROM PUBLIC;
REVOKE ALL ON FUNCTION toada.acesso_resumo(text) FROM PUBLIC;
