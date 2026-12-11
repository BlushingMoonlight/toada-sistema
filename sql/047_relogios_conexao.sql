-- 047_relogios_conexao.sql — Conectar e desconectar a Polar: a conexão, o token cifrado e o estado do OAuth (DEC-300).
--
-- O que é: a parte da conexão da Polar (entrega 3, workflow 43; V9, V9a e V9b): a conexão de cada pessoa, o token da
--   Polar cifrado numa tabela separada (pgp_sym_encrypt, AES-256, com uma chave que nasce aqui e nunca sai do banco), o
--   "state" de uso único do OAuth (10 minutos, só o resumo), o client id da Polar (do segredo POLAR_CLIENT_ID; o client
--   secret fica só na credencial "Polar AccessLink (Toada)" do n8n), a chave de assinatura do webhook (cifrada, para o
--   45) e a fila do que precisa ser revogado na Polar quando a conta some sem passar pelo "Desconectar" (o 49 revoga; ele entra no PR seguinte, o do treino importado, e até lá a fila espera).
-- Quem usa: o workflow 43 (conectar, a volta do OAuth, o estado, desconectar e o client id da Action); o 45 e o 49 nos
--   PRs seguintes (DEC-301 e DEC-302). O retirar do consentimento relogio_polar pelo 12 desconecta pelo gatilho.
-- Pode rodar de novo: sim (IF NOT EXISTS, CREATE OR REPLACE; a chave é criada uma vez, ON CONFLICT DO NOTHING).
-- Esquema: toada. Dono: toada_n8n. A cópia inteira do banco leva a chave junto (como a do sql/015): a cifra protege do
--   vazamento de uma tabela, de uma consulta ou de um log, não do backup inteiro (DEC-300).
-- Sem BEGIN/COMMIT: o arquivo inteiro já roda numa transação.

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '60s';

-- ---------------------------------------------------------------------------------------------------------------
-- 1. A chave da cifra (uma linha, nunca sai do banco)
-- ---------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS toada.relogio_chave (
  um         boolean PRIMARY KEY DEFAULT true CHECK (um),
  chave      text NOT NULL CHECK (chave ~ '^[0-9a-f]{64}$'),
  criada_em  timestamptz NOT NULL DEFAULT now()
);
COMMENT ON TABLE  toada.relogio_chave IS 'Uma linha só: a chave da cifra dos tokens dos relógios e da chave do webhook (DEC-300). Nunca sai do banco. Quem lê é o usuário do n8n (toada_n8n), dono do esquema, pelas funções deste arquivo: a cifra protege do vazamento de uma tabela, de uma consulta ou de um log, não de quem já entra no banco como o n8n.';
COMMENT ON COLUMN toada.relogio_chave.um IS 'Sempre true: garante uma linha só.';
COMMENT ON COLUMN toada.relogio_chave.chave IS '32 bytes aleatórios em hexadecimal, criados uma vez por este arquivo. Trocar deixa todos os tokens ilegíveis: as pessoas conectam de novo.';
COMMENT ON COLUMN toada.relogio_chave.criada_em IS 'Quando a chave foi criada.';
INSERT INTO toada.relogio_chave (chave) VALUES (toada.aleatorio_hex(32)) ON CONFLICT (um) DO NOTHING;

CREATE OR REPLACE FUNCTION toada.relogio_cifrar(p_texto text)
RETURNS text
LANGUAGE sql VOLATILE
SET search_path = toada, public
AS $fn$
  SELECT toada.armor(toada.pgp_sym_encrypt(p_texto, (SELECT k.chave FROM toada.relogio_chave k), 'cipher-algo=aes256, compress-algo=0'));
$fn$;
COMMENT ON FUNCTION toada.relogio_cifrar(text) IS 'Cifra um token ou uma chave de relógio com a chave de toada.relogio_chave (AES-256, em texto ASCII armor: nenhuma coluna bytea no esquema, DEC-300). Só para as funções deste esquema.';

CREATE OR REPLACE FUNCTION toada.relogio_decifrar(p_cifrado text)
RETURNS text
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT CASE WHEN p_cifrado IS NULL THEN NULL
              ELSE toada.pgp_sym_decrypt(toada.dearmor(p_cifrado), (SELECT k.chave FROM toada.relogio_chave k)) END;
$fn$;
COMMENT ON FUNCTION toada.relogio_decifrar(text) IS 'Decifra o que a toada.relogio_cifrar cifrou. Chamada só pelas funções que entregam o token aos workflows 43, 45 e 49 (DEC-300).';

-- ---------------------------------------------------------------------------------------------------------------
-- 2. O cliente da Polar (o client id, do segredo POLAR_CLIENT_ID) e o webhook (a chave de assinatura, cifrada)
-- ---------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS toada.relogio_cliente (
  fabricante   text PRIMARY KEY CHECK (fabricante IN ('polar')),
  client_id    text NOT NULL CHECK (client_id ~ '^[A-Za-z0-9-]{8,64}$'),
  webhook_url  text NOT NULL CHECK (webhook_url ~ '^https://[a-z0-9.-]+/webhook/polar$'),
  gravado_em   timestamptz NOT NULL DEFAULT now()
);
COMMENT ON TABLE  toada.relogio_cliente IS 'O cliente da Polar AccessLink: só o client id, que monta o endereço de autorização (DEC-300). O client secret nunca vem ao banco: fica na credencial "Polar AccessLink (Toada)" do n8n.';
COMMENT ON COLUMN toada.relogio_cliente.fabricante IS 'polar (a Zepp saiu, DEC-203).';
COMMENT ON COLUMN toada.relogio_cliente.client_id IS 'O client id da Polar, do segredo POLAR_CLIENT_ID, gravado pela Action no Merge. Não é segredo: aparece no endereço de autorização.';
COMMENT ON COLUMN toada.relogio_cliente.webhook_url IS 'O endereço do webhook 45 (o N8N_URL da Action seguido de /webhook/polar), que o 49 cadastra na Polar.';
COMMENT ON COLUMN toada.relogio_cliente.gravado_em IS 'Quando foi gravado ou trocado.';

CREATE TABLE IF NOT EXISTS toada.relogio_webhook (
  fabricante     text PRIMARY KEY CHECK (fabricante IN ('polar')),
  webhook_id     text NOT NULL CHECK (length(webhook_id) BETWEEN 1 AND 100),
  chave_cifrada  text NOT NULL CHECK (chave_cifrada LIKE '-----BEGIN PGP MESSAGE-----%'),
  ativo          boolean NOT NULL DEFAULT true,
  criado_em      timestamptz NOT NULL DEFAULT now(),
  conferido_em   timestamptz NOT NULL DEFAULT now()
);
COMMENT ON TABLE  toada.relogio_webhook IS 'O webhook da Polar (um por cliente): o id e a chave de assinatura, cifrada. A Polar mostra a chave só na criação; o 49 cria e religa (DEC-301, DEC-302).';
COMMENT ON COLUMN toada.relogio_webhook.fabricante IS 'polar.';
COMMENT ON COLUMN toada.relogio_webhook.webhook_id IS 'O id do webhook na Polar (para religar ou trocar).';
COMMENT ON COLUMN toada.relogio_webhook.chave_cifrada IS 'A signature_secret_key do webhook, cifrada pela toada.relogio_cifrar. O 45 confere o HMAC SHA-256 de cada aviso com ela.';
COMMENT ON COLUMN toada.relogio_webhook.ativo IS 'Se a Polar diz que o webhook está ligado (ela desliga depois de 7 dias de falha).';
COMMENT ON COLUMN toada.relogio_webhook.criado_em IS 'Quando o webhook foi criado.';
COMMENT ON COLUMN toada.relogio_webhook.conferido_em IS 'A última conferência do 49.';

-- ---------------------------------------------------------------------------------------------------------------
-- 3. A conexão, o token e o state do OAuth
-- ---------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS toada.conexoes_relogio (
  pessoa_id               uuid NOT NULL REFERENCES toada.pessoas(id) ON DELETE CASCADE,
  fabricante              text NOT NULL CHECK (fabricante IN ('polar')),
  estado                  text NOT NULL CHECK (estado IN ('conectando', 'conectada', 'desconectada')),
  usuario_fabricante      bigint,
  versao_consentimento    text,
  conectada_em            timestamptz,
  vence_em                timestamptz,
  ultima_sincronizacao_em timestamptz,
  desconectada_em         timestamptz,
  dados_apagados          boolean,
  atualizada_em           timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (pessoa_id, fabricante)
);
COMMENT ON TABLE  toada.conexoes_relogio IS 'A conexão de cada pessoa com um relógio (dados.md, conexao_relogio; DEC-086). Sem token aqui: ele fica em toada.tokens_relogio.';
COMMENT ON COLUMN toada.conexoes_relogio.pessoa_id IS 'A pessoa. Apaga em cascata na exclusão da conta (o token vai antes para a fila de revogar).';
COMMENT ON COLUMN toada.conexoes_relogio.fabricante IS 'polar (a Zepp saiu, DEC-203).';
COMMENT ON COLUMN toada.conexoes_relogio.estado IS 'conectando (autorizou no Toada e foi à Polar), conectada ou desconectada. "A conexão venceu" é conectada com vence_em no passado (V9).';
COMMENT ON COLUMN toada.conexoes_relogio.usuario_fabricante IS 'O id da pessoa na Polar (x_user_id), para revogar e para achar a pessoa no aviso do webhook.';
COMMENT ON COLUMN toada.conexoes_relogio.versao_consentimento IS 'A versão do texto do consentimento relogio_polar que a pessoa aceitou ao conectar (V9b).';
COMMENT ON COLUMN toada.conexoes_relogio.conectada_em IS 'Quando a Polar devolveu o token pela última vez.';
COMMENT ON COLUMN toada.conexoes_relogio.vence_em IS 'Quando o token vence (expires_in da Polar, cerca de 1 ano).';
COMMENT ON COLUMN toada.conexoes_relogio.ultima_sincronizacao_em IS 'A última vez que chegou dado da Polar (o 45 e o 49 gravam).';
COMMENT ON COLUMN toada.conexoes_relogio.desconectada_em IS 'Quando a pessoa desconectou (ou retirou o consentimento).';
COMMENT ON COLUMN toada.conexoes_relogio.dados_apagados IS 'No desconectar: true se a pessoa escolheu apagar os dados importados, false se manteve.';
COMMENT ON COLUMN toada.conexoes_relogio.atualizada_em IS 'A última mudança.';
CREATE UNIQUE INDEX IF NOT EXISTS conexoes_relogio_usuario ON toada.conexoes_relogio (fabricante, usuario_fabricante)
  WHERE usuario_fabricante IS NOT NULL AND estado = 'conectada';

CREATE TABLE IF NOT EXISTS toada.tokens_relogio (
  pessoa_id           uuid NOT NULL,
  fabricante          text NOT NULL,
  usuario_fabricante  bigint NOT NULL,
  token_cifrado       text NOT NULL CHECK (token_cifrado LIKE '-----BEGIN PGP MESSAGE-----%'),
  criado_em           timestamptz NOT NULL DEFAULT now(),
  vence_em            timestamptz,
  PRIMARY KEY (pessoa_id, fabricante),
  FOREIGN KEY (pessoa_id, fabricante) REFERENCES toada.conexoes_relogio (pessoa_id, fabricante) ON DELETE CASCADE
);
COMMENT ON TABLE  toada.tokens_relogio IS 'O token de cada conexão, cifrado (DEC-085, DEC-300), numa tabela separada: só as funções dos workflows 43, 45 e 49 o decifram, nunca vai a log, tela nem IA. Apagado na hora ao desconectar (acordo da Polar, 3.3).';
COMMENT ON COLUMN toada.tokens_relogio.pessoa_id IS 'A pessoa (pela conexão; apaga em cascata).';
COMMENT ON COLUMN toada.tokens_relogio.fabricante IS 'polar.';
COMMENT ON COLUMN toada.tokens_relogio.usuario_fabricante IS 'O id da pessoa na Polar, repetido aqui para a fila de revogar quando a conexão some junto.';
COMMENT ON COLUMN toada.tokens_relogio.token_cifrado IS 'O access token da Polar, cifrado pela toada.relogio_cifrar (AES-256).';
COMMENT ON COLUMN toada.tokens_relogio.criado_em IS 'Quando o token chegou.';
COMMENT ON COLUMN toada.tokens_relogio.vence_em IS 'Quando o token vence.';

CREATE TABLE IF NOT EXISTS toada.relogio_estados_oauth (
  estado_hash  text PRIMARY KEY CHECK (estado_hash ~ '^[0-9a-f]{64}$'),
  pessoa_id    uuid NOT NULL REFERENCES toada.pessoas(id) ON DELETE CASCADE,
  fabricante   text NOT NULL CHECK (fabricante IN ('polar')),
  criado_em    timestamptz NOT NULL DEFAULT now(),
  vale_ate     timestamptz NOT NULL,
  usado_em     timestamptz
);
COMMENT ON TABLE  toada.relogio_estados_oauth IS 'O state de uso único do OAuth, contra a volta falsificada (DEC-300): só o resumo SHA-256, vale 10 minutos (o tempo do código da Polar).';
COMMENT ON COLUMN toada.relogio_estados_oauth.estado_hash IS 'O SHA-256 do state que foi no endereço de autorização. O state mesmo não fica.';
COMMENT ON COLUMN toada.relogio_estados_oauth.pessoa_id IS 'Quem pediu para conectar.';
COMMENT ON COLUMN toada.relogio_estados_oauth.fabricante IS 'polar.';
COMMENT ON COLUMN toada.relogio_estados_oauth.criado_em IS 'Quando o "Autorizo e conectar a Polar" foi tocado.';
COMMENT ON COLUMN toada.relogio_estados_oauth.vale_ate IS 'Depois disso, a volta é recusada.';
COMMENT ON COLUMN toada.relogio_estados_oauth.usado_em IS 'Quando a volta usou o state; usado não vale de novo.';

CREATE TABLE IF NOT EXISTS toada.relogio_revogar (
  id                  bigserial PRIMARY KEY,
  fabricante          text NOT NULL CHECK (fabricante IN ('polar')),
  usuario_fabricante  bigint NOT NULL,
  token_cifrado       text NOT NULL CHECK (token_cifrado LIKE '-----BEGIN PGP MESSAGE-----%'),
  desde               timestamptz NOT NULL DEFAULT now(),
  tentativas          integer NOT NULL DEFAULT 0
);
COMMENT ON TABLE  toada.relogio_revogar IS 'Os tokens que saíram sem passar pelo "Desconectar" (conta excluída, consentimento retirado em Privacidade): o 49 revoga na Polar e apaga daqui (acordo da Polar, 3.3; DEC-300). Sem pessoa_id: a conta pode já não existir.';
COMMENT ON COLUMN toada.relogio_revogar.id IS 'O número do pedido.';
COMMENT ON COLUMN toada.relogio_revogar.fabricante IS 'polar.';
COMMENT ON COLUMN toada.relogio_revogar.usuario_fabricante IS 'O id da pessoa na Polar (DELETE /v3/users/{id}).';
COMMENT ON COLUMN toada.relogio_revogar.token_cifrado IS 'O token, ainda cifrado, só para revogar.';
COMMENT ON COLUMN toada.relogio_revogar.desde IS 'Quando entrou na fila.';
COMMENT ON COLUMN toada.relogio_revogar.tentativas IS 'Quantas vezes o 49 tentou; depois de 7, sai da fila e a falha vai ao administrador.';

REVOKE ALL ON TABLE toada.relogio_chave, toada.relogio_cliente, toada.relogio_webhook, toada.conexoes_relogio,
  toada.tokens_relogio, toada.relogio_estados_oauth, toada.relogio_revogar FROM PUBLIC;

-- O token que sai sem o "Desconectar" do 43 vai para a fila de revogar. O 43 marca o caminho dele com a variável
-- toada.relogio_revogado = 'sim' (ele mesmo já revogou na Polar).
CREATE OR REPLACE FUNCTION toada.relogio_token_saiu()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
BEGIN
  IF coalesce(current_setting('toada.relogio_revogado', true), '') <> 'sim' THEN
    INSERT INTO toada.relogio_revogar (fabricante, usuario_fabricante, token_cifrado)
    VALUES (OLD.fabricante, OLD.usuario_fabricante, OLD.token_cifrado);
  END IF;
  RETURN OLD;
END
$fn$;
COMMENT ON FUNCTION toada.relogio_token_saiu() IS 'Gatilho: o token apagado fora do "Desconectar" (a conta excluída, o consentimento retirado) vai para a fila que o 49 revoga na Polar (DEC-300).';
DROP TRIGGER IF EXISTS relogio_token_saiu ON toada.tokens_relogio;
CREATE TRIGGER relogio_token_saiu AFTER DELETE ON toada.tokens_relogio FOR EACH ROW EXECUTE FUNCTION toada.relogio_token_saiu();

-- O que veio da Polar: as tabelas dos dados entram com o 45 (sql/046). Aqui, a função que o "Desconectar" chama quando
-- a pessoa escolhe apagar; o sql/046 a troca pela que apaga de verdade.
CREATE OR REPLACE FUNCTION toada.relogio_apagar_importados(p_pessoa uuid, p_fabricante text)
RETURNS integer
LANGUAGE sql VOLATILE
SET search_path = toada, public
AS $fn$
  SELECT 0;
$fn$;
COMMENT ON FUNCTION toada.relogio_apagar_importados(uuid, text) IS 'Apaga os dados que vieram do relógio (o "apagar" do Desconectar, DEC-086). Até o sql/046, não há o que apagar.';

-- Retirar o consentimento relogio_polar ou o dos dados de saúde (em Privacidade e dados, pelo 12, ou o responsável, de 14
-- a 17, pelo 15) desconecta: o token sai na hora e vai à fila de revogar; os dados importados ficam (a pessoa apaga em
-- V9b ou em Privacidade).
CREATE OR REPLACE FUNCTION toada.relogio_consentimento_mudou()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
BEGIN
  IF NEW.tipo IN ('relogio_polar', 'saude') AND NOT NEW.dado THEN
    DELETE FROM toada.tokens_relogio t WHERE t.pessoa_id = NEW.pessoa_id AND t.fabricante = 'polar';
    UPDATE toada.conexoes_relogio c
       SET estado = 'desconectada', desconectada_em = coalesce(c.desconectada_em, now()), atualizada_em = now()
     WHERE c.pessoa_id = NEW.pessoa_id AND c.fabricante = 'polar' AND c.estado <> 'desconectada';
  END IF;
  RETURN NEW;
END
$fn$;
COMMENT ON FUNCTION toada.relogio_consentimento_mudou() IS 'Gatilho: retirar o consentimento relogio_polar ou o dos dados de saúde (pela pessoa ou pelo responsável) desconecta a Polar na hora (DEC-086, DEC-300).';
DROP TRIGGER IF EXISTS relogio_consentimento_mudou ON toada.consentimentos;
CREATE TRIGGER relogio_consentimento_mudou AFTER INSERT ON toada.consentimentos FOR EACH ROW EXECUTE FUNCTION toada.relogio_consentimento_mudou();

-- A conta pedida para excluir (os 7 dias do "Desfazer"): o token sai na hora e vai à fila de revogar. Se a pessoa desfaz,
-- conecta de novo.
CREATE OR REPLACE FUNCTION toada.relogio_conta_excluindo()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
BEGIN
  IF NEW.estado = 'excluindo' AND OLD.estado IS DISTINCT FROM 'excluindo' THEN
    DELETE FROM toada.tokens_relogio t WHERE t.pessoa_id = NEW.id;
    UPDATE toada.conexoes_relogio c SET estado = 'desconectada', desconectada_em = now(), atualizada_em = now()
     WHERE c.pessoa_id = NEW.id AND c.estado <> 'desconectada';
  END IF;
  RETURN NEW;
END
$fn$;
COMMENT ON FUNCTION toada.relogio_conta_excluindo() IS 'Gatilho: a conta pedida para excluir desconecta o relógio na hora; o token vai à fila de revogar (DEC-300).';
DROP TRIGGER IF EXISTS relogio_conta_excluindo ON toada.pessoas;
CREATE TRIGGER relogio_conta_excluindo AFTER UPDATE OF estado ON toada.pessoas FOR EACH ROW EXECUTE FUNCTION toada.relogio_conta_excluindo();

-- ---------------------------------------------------------------------------------------------------------------
-- 4. As funções do workflow 43
-- ---------------------------------------------------------------------------------------------------------------

-- O client id do segredo POLAR_CLIENT_ID (a Action, pelo 43, no Merge). Devolve só se mudou; nunca o valor.
CREATE OR REPLACE FUNCTION toada.relogio_definir_cliente(p_fabricante text, p_client_id text, p_webhook_url text)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_id    text := trim(coalesce(p_client_id, ''));
  v_url   text := trim(coalesce(p_webhook_url, ''));
  v_antes record;
BEGIN
  IF p_fabricante IS DISTINCT FROM 'polar' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'fabricante_invalido'); END IF;
  IF v_id !~ '^[A-Za-z0-9-]{8,64}$' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'client_id_invalido'); END IF;
  IF v_url !~ '^https://[a-z0-9.-]+/webhook/polar$' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'webhook_url_invalido'); END IF;
  SELECT c.client_id, c.webhook_url INTO v_antes FROM toada.relogio_cliente c WHERE c.fabricante = p_fabricante;
  IF FOUND AND v_antes.client_id = v_id AND v_antes.webhook_url = v_url THEN RETURN jsonb_build_object('ok', true, 'mudou', false); END IF;
  INSERT INTO toada.relogio_cliente (fabricante, client_id, webhook_url) VALUES (p_fabricante, v_id, v_url)
  ON CONFLICT (fabricante) DO UPDATE SET client_id = EXCLUDED.client_id, webhook_url = EXCLUDED.webhook_url, gravado_em = now();
  RETURN jsonb_build_object('ok', true, 'mudou', true);
END
$fn$;
COMMENT ON FUNCTION toada.relogio_definir_cliente(text, text, text) IS 'Workflow 43 (a Action, com o segredo POLAR_CLIENT_ID): grava o client id da Polar e o endereço do webhook 45. Devolve só se mudou (DEC-300).';

-- O estado dos relógios da pessoa (V9 e V9b). Sem token, sem id na Polar.
CREATE OR REPLACE FUNCTION toada.relogio_estado(p_pessoa uuid)
RETURNS jsonb
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT CASE WHEN NOT EXISTS (SELECT 1 FROM toada.pessoas p WHERE p.id = p_pessoa AND p.estado <> 'excluindo')
    THEN jsonb_build_object('ok', false, 'motivo', 'sem_conta')
    ELSE jsonb_build_object('ok', true, 'relogios', jsonb_build_array(jsonb_build_object(
      'fabricante', 'polar',
      'disponivel', EXISTS (SELECT 1 FROM toada.relogio_cliente k WHERE k.fabricante = 'polar'),
      'estado', CASE WHEN c.estado IS NULL OR c.estado = 'conectando' THEN 'desconectada'
                     WHEN c.estado = 'conectada' AND NOT EXISTS (SELECT 1 FROM toada.tokens_relogio t WHERE t.pessoa_id = c.pessoa_id AND t.fabricante = c.fabricante) THEN 'venceu'
                     WHEN c.estado = 'conectada' AND c.vence_em IS NOT NULL AND c.vence_em <= now() THEN 'venceu'
                     ELSE c.estado END,
      'conectada_em', c.conectada_em,
      'ultima_sincronizacao_em', c.ultima_sincronizacao_em,
      'vence_em', c.vence_em,
      'desconectada_em', c.desconectada_em,
      'versao_consentimento', c.versao_consentimento)))
  END
  FROM (SELECT 1) um
  LEFT JOIN toada.conexoes_relogio c ON c.pessoa_id = p_pessoa AND c.fabricante = 'polar';
$fn$;
COMMENT ON FUNCTION toada.relogio_estado(uuid) IS 'Workflow 43 (/relogios): a Polar da pessoa para V9 e V9b: se está disponível, o estado (conectada, venceu ou desconectada), as datas e a versão do consentimento. Nunca o token (DEC-086).';

-- "Autorizo e conectar a Polar" (V9a): grava o consentimento relogio_polar com a versão do texto, cria o state de uso
-- único e devolve o endereço de autorização da Polar. De 14 a 17, conecta sozinho (DEC-083).
CREATE OR REPLACE FUNCTION toada.relogio_polar_conectar(p_pessoa uuid, p_versao text)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_cliente text;
  v_r       jsonb;
  v_state   text;
BEGIN
  IF NOT EXISTS (SELECT 1 FROM toada.pessoas p WHERE p.id = p_pessoa AND p.estado = 'ativa') THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'sem_conta');
  END IF;
  SELECT k.client_id INTO v_cliente FROM toada.relogio_cliente k WHERE k.fabricante = 'polar';
  IF v_cliente IS NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', 'polar_indisponivel'); END IF;
  -- Sem o consentimento dos dados de saúde, nada do relógio entra (os dados são de saúde, LGPD art. 11).
  IF NOT toada.saude_consentida(p_pessoa) THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_consentimento'); END IF;
  v_r := toada.mudar_consentimento(p_pessoa, 'relogio_polar', true, p_versao);
  IF NOT coalesce((v_r ->> 'ok')::boolean, false) THEN RETURN v_r - 'consentimentos'; END IF;

  -- Os states vencidos (de todos) saem; os abertos da pessoa também: vale só o mais novo.
  DELETE FROM toada.relogio_estados_oauth e WHERE e.vale_ate < now() - interval '1 day' OR (e.pessoa_id = p_pessoa AND e.usado_em IS NULL);
  v_state := toada.aleatorio_hex(32);
  INSERT INTO toada.relogio_estados_oauth (estado_hash, pessoa_id, fabricante, vale_ate)
  VALUES (toada.hash_hex('polar-state:' || v_state), p_pessoa, 'polar', now() + interval '10 minutes');

  INSERT INTO toada.conexoes_relogio (pessoa_id, fabricante, estado, versao_consentimento)
  VALUES (p_pessoa, 'polar', 'conectando', p_versao)
  ON CONFLICT (pessoa_id, fabricante) DO UPDATE
    SET versao_consentimento = EXCLUDED.versao_consentimento,
        estado = CASE WHEN toada.conexoes_relogio.estado = 'conectada' THEN 'conectada' ELSE 'conectando' END,
        atualizada_em = now();

  RETURN jsonb_build_object('ok', true, 'url',
    'https://flow.polar.com/oauth2/authorization?response_type=code&scope=accesslink.read_all&client_id='
    || v_cliente || '&state=' || v_state);
END
$fn$;
COMMENT ON FUNCTION toada.relogio_polar_conectar(uuid, text) IS 'Workflow 43 (/relogio/polar/conectar, V9a): grava o consentimento relogio_polar com a versão, cria o state de uso único (10 minutos) e devolve o endereço de autorização da Polar (DEC-086, DEC-300).';

-- Os dois consentimentos que o relógio pede: o dos dados de saúde e o relogio_polar.
CREATE OR REPLACE FUNCTION toada.relogio_consentido(p_pessoa uuid)
RETURNS boolean
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT toada.saude_consentida(p_pessoa)
     AND coalesce((SELECT c.dado FROM toada.consentimentos_atuais c WHERE c.pessoa_id = p_pessoa AND c.tipo = 'relogio_polar'), false);
$fn$;
COMMENT ON FUNCTION toada.relogio_consentido(uuid) IS 'Se valem agora os dois consentimentos que o relógio pede: o dos dados de saúde e o relogio_polar (DEC-086, DEC-300).';

-- A volta do OAuth: a Polar volta à tela Apps conectados do app (o endereço de retorno), e o app manda o código e o state
-- com a sessão. Confere o state (de uso único, dentro dos 10 minutos, da mesma pessoa da sessão, com os consentimentos
-- ainda dados) e devolve a pessoa e o member-id que vai à Polar (um resumo, nunca o id da pessoa no Toada).
CREATE OR REPLACE FUNCTION toada.relogio_polar_volta(p_pessoa uuid, p_state text)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_pessoa uuid;
BEGIN
  IF p_state IS NULL OR p_state !~ '^[0-9a-f]{64}$' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'state_invalido'); END IF;
  UPDATE toada.relogio_estados_oauth e SET usado_em = now()
   WHERE e.estado_hash = toada.hash_hex('polar-state:' || p_state) AND e.usado_em IS NULL AND e.vale_ate > now()
     AND e.pessoa_id = p_pessoa
  RETURNING e.pessoa_id INTO v_pessoa;
  IF v_pessoa IS NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', 'state_invalido'); END IF;
  IF NOT EXISTS (SELECT 1 FROM toada.pessoas p WHERE p.id = v_pessoa AND p.estado = 'ativa')
     OR NOT toada.relogio_consentido(v_pessoa) THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'sem_consentimento');
  END IF;
  RETURN jsonb_build_object('ok', true, 'pessoa_id', v_pessoa,
    'membro', left(encode(toada.hmac(convert_to('polar-membro:' || v_pessoa::text, 'UTF8'),
                                     sha256(convert_to('membro:' || (SELECT k.chave FROM toada.relogio_chave k), 'UTF8')), 'sha256'), 'hex'), 32));
END
$fn$;
COMMENT ON FUNCTION toada.relogio_polar_volta(uuid, text) IS 'Workflow 43 (/relogio/polar/concluir, com a sessão): usa o state uma vez só, e só se ele é da pessoa da sessão (contra a volta trocada, RFC 6749, 10.12); devolve o member-id da Polar (um HMAC com uma chave derivada, nunca o id do Toada). Recusa o vencido, o usado, o de outra pessoa e o sem consentimento (DEC-300).';

-- O token chegou: cifra, guarda separado e marca conectada.
CREATE OR REPLACE FUNCTION toada.relogio_polar_gravar(p_pessoa uuid, p_usuario bigint, p_token text, p_expira_s integer)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_vence timestamptz := CASE WHEN p_expira_s > 0 THEN now() + make_interval(secs => p_expira_s) END;
BEGIN
  IF p_usuario IS NULL OR p_usuario <= 0 OR p_token IS NULL OR length(p_token) NOT BETWEEN 10 AND 4000 THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'token_invalido');
  END IF;
  IF NOT EXISTS (SELECT 1 FROM toada.conexoes_relogio c JOIN toada.pessoas p ON p.id = c.pessoa_id AND p.estado = 'ativa'
                  WHERE c.pessoa_id = p_pessoa AND c.fabricante = 'polar') THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'sem_conta');
  END IF;
  -- Retirou um dos consentimentos entre a volta e agora: o token não fica (o 43 o revoga na Polar).
  IF NOT toada.relogio_consentido(p_pessoa) THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_consentimento'); END IF;
  -- A mesma conta da Polar em outra pessoa do Toada: a outra fica desconectada (a Polar só tem um registro por conta).
  PERFORM set_config('toada.relogio_revogado', 'sim', true);
  DELETE FROM toada.tokens_relogio t WHERE t.fabricante = 'polar' AND t.usuario_fabricante = p_usuario AND t.pessoa_id <> p_pessoa;
  -- O consentimento relogio_polar dela sai junto (ela não está mais conectada); o de saúde fica.
  PERFORM toada.mudar_consentimento(c.pessoa_id, 'relogio_polar', false, NULL)
     FROM toada.conexoes_relogio c
    WHERE c.fabricante = 'polar' AND c.usuario_fabricante = p_usuario AND c.pessoa_id <> p_pessoa AND c.estado = 'conectada';
  UPDATE toada.conexoes_relogio c SET estado = 'desconectada', desconectada_em = now(), atualizada_em = now()
   WHERE c.fabricante = 'polar' AND c.usuario_fabricante = p_usuario AND c.pessoa_id <> p_pessoa AND c.estado = 'conectada';
  -- O token antigo da mesma pessoa é trocado pelo novo (a Polar já o substituiu).
  DELETE FROM toada.tokens_relogio t WHERE t.pessoa_id = p_pessoa AND t.fabricante = 'polar';
  PERFORM set_config('toada.relogio_revogado', '', true);

  UPDATE toada.conexoes_relogio c
     SET estado = 'conectada', usuario_fabricante = p_usuario, conectada_em = now(), vence_em = v_vence,
         desconectada_em = NULL, dados_apagados = NULL, atualizada_em = now()
   WHERE c.pessoa_id = p_pessoa AND c.fabricante = 'polar';
  INSERT INTO toada.tokens_relogio (pessoa_id, fabricante, usuario_fabricante, token_cifrado, vence_em)
  VALUES (p_pessoa, 'polar', p_usuario, toada.relogio_cifrar(p_token), v_vence);
  RETURN jsonb_build_object('ok', true);
END
$fn$;
COMMENT ON FUNCTION toada.relogio_polar_gravar(uuid, bigint, text, integer) IS 'Workflow 43: grava o token da Polar cifrado (toada.tokens_relogio) e marca a conexão como conectada. Devolve só ok (DEC-300).';

-- Desconectar, primeiro passo: o 43 recebe o token (decifrado) e o id na Polar, para o DELETE /v3/users/{id}.
CREATE OR REPLACE FUNCTION toada.relogio_polar_para_desconectar(p_pessoa uuid)
RETURNS jsonb
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT coalesce(
    (SELECT jsonb_build_object('ok', true, 'tem_token', true, 'usuario', t.usuario_fabricante, 'token', toada.relogio_decifrar(t.token_cifrado))
       FROM toada.tokens_relogio t WHERE t.pessoa_id = p_pessoa AND t.fabricante = 'polar'),
    jsonb_build_object('ok', true, 'tem_token', false));
$fn$;
COMMENT ON FUNCTION toada.relogio_polar_para_desconectar(uuid) IS 'Workflow 43 (/relogio/polar/desconectar): o token decifrado e o id na Polar, só para revogar. Nunca vai à resposta do app (DEC-300).';

-- Desconectar, segundo passo: apaga o token na hora, marca desconectada, retira o consentimento e, se a pessoa
-- escolheu, apaga os dados que vieram do relógio (DEC-086). Se a Polar não revogou (fora do ar), o token vai à fila do 49.
CREATE OR REPLACE FUNCTION toada.relogio_polar_desconectado(p_pessoa uuid, p_apagar boolean, p_revogou boolean)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_apagados integer := 0;
BEGIN
  IF NOT EXISTS (SELECT 1 FROM toada.pessoas p WHERE p.id = p_pessoa AND p.estado <> 'excluindo') THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'sem_conta');
  END IF;
  IF p_apagar IS NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', 'escolha_invalida'); END IF;
  PERFORM set_config('toada.relogio_revogado', CASE WHEN p_revogou THEN 'sim' ELSE '' END, true);
  DELETE FROM toada.tokens_relogio t WHERE t.pessoa_id = p_pessoa AND t.fabricante = 'polar';
  PERFORM set_config('toada.relogio_revogado', '', true);
  UPDATE toada.conexoes_relogio c
     SET estado = 'desconectada', desconectada_em = now(), dados_apagados = p_apagar, atualizada_em = now()
   WHERE c.pessoa_id = p_pessoa AND c.fabricante = 'polar';
  PERFORM toada.mudar_consentimento(p_pessoa, 'relogio_polar', false, NULL);
  IF p_apagar THEN v_apagados := toada.relogio_apagar_importados(p_pessoa, 'polar'); END IF;
  RETURN jsonb_build_object('ok', true, 'apagados', v_apagados) || (toada.relogio_estado(p_pessoa) - 'ok');
END
$fn$;
COMMENT ON FUNCTION toada.relogio_polar_desconectado(uuid, boolean, boolean) IS 'Workflow 43: apaga o token na hora, marca desconectada, retira o consentimento relogio_polar e apaga os dados importados se a pessoa escolheu (DEC-086). Se a Polar não revogou, o token vai à fila do 49.';

REVOKE ALL ON FUNCTION toada.relogio_cifrar(text), toada.relogio_decifrar(text), toada.relogio_token_saiu(),
  toada.relogio_apagar_importados(uuid, text), toada.relogio_consentimento_mudou(), toada.relogio_definir_cliente(text, text, text),
  toada.relogio_estado(uuid), toada.relogio_polar_conectar(uuid, text), toada.relogio_polar_volta(uuid, text), toada.relogio_consentido(uuid), toada.relogio_conta_excluindo(),
  toada.relogio_polar_gravar(uuid, bigint, text, integer), toada.relogio_polar_para_desconectar(uuid),
  toada.relogio_polar_desconectado(uuid, boolean, boolean) FROM PUBLIC;
