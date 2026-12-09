-- 055_relogios.sql — A Polar: conectar e desconectar o relógio, com o token cifrado (entrega 3, PR E3-4; DEC-253,
--   DEC-084, DEC-086).
--
-- O que é: a conexão de cada pessoa com a Polar (conexoes_relogio de dados.md), o token dela cifrado numa tabela
--   separada (tokens_relogio), a chave que cifra (uma só, aleatória, criada aqui, numa tabela que só as funções dos
--   relógios leem; Q-285), os pedidos de conexão em andamento (o state do OAuth, só como resumo SHA-256, de uso único,
--   por 10 minutos) e as funções do workflow 43: listar os relógios (V9, V9b), começar a conexão (V9a "Autorizo e
--   conectar a Polar", que grava o consentimento), conferir a volta da Polar, guardar o token, o que o 43 precisa para
--   desconectar na Polar e desconectar no Toada (mantendo ou apagando os dados que vieram dela).
-- Quem usa: o workflow 43 (POST /relogios, /relogio/polar/conectar e /relogio/polar/desconectar; GET
--   /relogio/polar/volta). Os workflows 45, 47 e 49 (PR E3-5) leem o token e a conexão por funções deste arquivo. O
--   teste é o testes/sql/relogios.sql.
-- Pode rodar de novo: sim (IF NOT EXISTS, CREATE OR REPLACE; a chave só é criada uma vez).
-- Esquema: toada. Dono: toada_n8n. Dado sensível (LGPD, art. 11): o que vem do relógio. O token é credencial da pessoa
--   na Polar: nunca vai a tela, log nem IA (DEC-085), e só sai do banco para o nó que chama a Polar. Sem o consentimento
--   de saúde, à espera do responsável ou sem o consentimento do relógio, nada se conecta. A exclusão da conta apaga a
--   conexão e o token (ON DELETE CASCADE); a autorização na Polar é apagada pelo 43 antes (o 14 chama, num PR da base).
-- Sem BEGIN/COMMIT: o arquivo inteiro já roda numa transação.

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '60s';

-- ---------------------------------------------------------------------------------------------------------------
-- 1. A conexão, o token cifrado, a chave e os pedidos de conexão
-- ---------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS toada.conexoes_relogio (
  pessoa_id             uuid        NOT NULL REFERENCES toada.pessoas (id) ON DELETE CASCADE,
  fabricante            text        NOT NULL CHECK (fabricante IN ('polar')),
  estado                text        NOT NULL CHECK (estado IN ('conectada', 'vencida', 'desconectada')),
  id_externo            text        CHECK (id_externo ~ '^[0-9]{1,20}$'),
  membro                text        NOT NULL CHECK (membro ~ '^[0-9a-f]{32}$'),
  versao_consentimento  text        NOT NULL CHECK (length(versao_consentimento) BETWEEN 1 AND 40),
  conectada_em          timestamptz,
  desconectada_em       timestamptz,
  ultima_sincronizacao  timestamptz,
  PRIMARY KEY (pessoa_id, fabricante)
);
CREATE UNIQUE INDEX IF NOT EXISTS conexoes_relogio_externo ON toada.conexoes_relogio (fabricante, id_externo) WHERE estado = 'conectada';
COMMENT ON TABLE toada.conexoes_relogio IS 'A conexão de cada pessoa com um relógio (conexoes_relogio de dados.md; DEC-084, DEC-086). Só a Polar (a Zepp saiu, DEC-203).';
COMMENT ON COLUMN toada.conexoes_relogio.pessoa_id IS 'A pessoa.';
COMMENT ON COLUMN toada.conexoes_relogio.fabricante IS 'polar.';
COMMENT ON COLUMN toada.conexoes_relogio.estado IS 'conectada; vencida (a Polar recusou o token: a pessoa conecta de novo); desconectada.';
COMMENT ON COLUMN toada.conexoes_relogio.id_externo IS 'O número da pessoa na Polar (x_user_id), para os avisos do webhook e para desconectar.';
COMMENT ON COLUMN toada.conexoes_relogio.membro IS 'O código que o Toada manda à Polar no registro (member-id): aleatório, não diz quem é a pessoa.';
COMMENT ON COLUMN toada.conexoes_relogio.versao_consentimento IS 'A versão do texto de V9a que a pessoa aceitou (o consentimento relogio_polar).';
COMMENT ON COLUMN toada.conexoes_relogio.conectada_em IS 'Quando a Polar voltou com a autorização.';
COMMENT ON COLUMN toada.conexoes_relogio.desconectada_em IS 'Quando a pessoa desconectou (a autorização foi apagada).';
COMMENT ON COLUMN toada.conexoes_relogio.ultima_sincronizacao IS 'A última vez que algo chegou da Polar (os workflows 45 e 47).';

CREATE TABLE IF NOT EXISTS toada.tokens_relogio (
  pessoa_id      uuid        NOT NULL REFERENCES toada.pessoas (id) ON DELETE CASCADE,
  fabricante     text        NOT NULL CHECK (fabricante IN ('polar')),
  token_cifrado  bytea       NOT NULL,
  criado_em      timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (pessoa_id, fabricante)
);
COMMENT ON TABLE toada.tokens_relogio IS 'O token da pessoa no fabricante, cifrado (pgp_sym_encrypt) com a chave de toada.chave_relogio (DEC-253). Separada da conexão; nenhuma tela lê.';
COMMENT ON COLUMN toada.tokens_relogio.pessoa_id IS 'A pessoa.';
COMMENT ON COLUMN toada.tokens_relogio.fabricante IS 'polar.';
COMMENT ON COLUMN toada.tokens_relogio.token_cifrado IS 'O token de acesso, cifrado. A Polar não manda token de renovação: ele vale até a pessoa desconectar.';
COMMENT ON COLUMN toada.tokens_relogio.criado_em IS 'Quando o token chegou.';

CREATE TABLE IF NOT EXISTS toada.chave_relogio (
  id     smallint PRIMARY KEY CHECK (id = 1),
  chave  text     NOT NULL CHECK (length(chave) = 64)
);
COMMENT ON TABLE toada.chave_relogio IS 'A chave que cifra os tokens dos relógios: uma só, aleatória, criada pelo sql/055 (DEC-253, Q-285). Só as funções dos relógios leem; protege o token de uma cópia de tabela, de um log e de uma tela, não de quem tem o banco inteiro.';
COMMENT ON COLUMN toada.chave_relogio.id IS 'Sempre 1.';
COMMENT ON COLUMN toada.chave_relogio.chave IS 'A chave, 32 bytes aleatórios em hexadecimal.';
INSERT INTO toada.chave_relogio (id, chave) VALUES (1, encode(toada.gen_random_bytes(32), 'hex')) ON CONFLICT (id) DO NOTHING;

CREATE TABLE IF NOT EXISTS toada.pedidos_relogio (
  resumo      text        PRIMARY KEY CHECK (resumo ~ '^[0-9a-f]{64}$'),
  pessoa_id   uuid        NOT NULL REFERENCES toada.pessoas (id) ON DELETE CASCADE,
  fabricante  text        NOT NULL CHECK (fabricante IN ('polar')),
  criado_em   timestamptz NOT NULL DEFAULT now()
);
COMMENT ON TABLE toada.pedidos_relogio IS 'Os pedidos de conexão em andamento: o state do OAuth só como resumo (SHA-256), de uso único, por 10 minutos (DEC-253). Diz de quem é a volta da Polar.';
COMMENT ON COLUMN toada.pedidos_relogio.resumo IS 'O SHA-256 do state, em hexadecimal. O state mesmo só passa pelo aparelho e pela Polar.';
COMMENT ON COLUMN toada.pedidos_relogio.pessoa_id IS 'Quem pediu.';
COMMENT ON COLUMN toada.pedidos_relogio.fabricante IS 'polar.';
COMMENT ON COLUMN toada.pedidos_relogio.criado_em IS 'Quando pediu (vale 10 minutos).';

-- ---------------------------------------------------------------------------------------------------------------
-- 2. O que as telas leem (V9 e V9b): nunca o token nem o número na Polar
-- ---------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION toada.relogios(p_pessoa uuid)
RETURNS jsonb
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE
  v_m text := toada.pode_gravar_saude(p_pessoa);
  v_c toada.conexoes_relogio;
BEGIN
  IF v_m IS NOT NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', v_m); END IF;
  SELECT * INTO v_c FROM toada.conexoes_relogio WHERE pessoa_id = p_pessoa AND fabricante = 'polar';
  RETURN jsonb_build_object('ok', true, 'polar', CASE WHEN v_c.pessoa_id IS NULL OR v_c.estado = 'desconectada' THEN
      jsonb_build_object('estado', 'desconectada')
    ELSE jsonb_strip_nulls(jsonb_build_object('estado', v_c.estado, 'conectada_em', v_c.conectada_em,
      'versao_consentimento', v_c.versao_consentimento, 'ultima_sincronizacao', v_c.ultima_sincronizacao)) END);
END
$fn$;
COMMENT ON FUNCTION toada.relogios(uuid) IS 'Workflow 43 (POST /relogios; V9 e V9b): a Polar com o estado, desde quando, a versão do consentimento e a última sincronização. Nunca o token nem o número na Polar.';

-- ---------------------------------------------------------------------------------------------------------------
-- 3. Conectar: V9a grava o consentimento e recebe o state; a volta da Polar confere o state e guarda o token
-- ---------------------------------------------------------------------------------------------------------------
-- { versao } (a versão do texto de V9a). Devolve { ok, state } para o aparelho ir à página de autorização da Polar.
CREATE OR REPLACE FUNCTION toada.relogio_conectar_comecar(p_pessoa uuid, p_dados jsonb)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_m     text := toada.pode_gravar_saude(p_pessoa);
  v_versao text := p_dados ->> 'versao';
  v_state text;
BEGIN
  IF v_m IS NOT NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', v_m); END IF;
  IF jsonb_typeof(p_dados) IS DISTINCT FROM 'object' OR coalesce(v_versao, '') !~ '^[a-z0-9-]{1,40}$' THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'pedido_invalido');
  END IF;
  -- Até 5 pedidos em andamento por pessoa: o mais velho sai.
  DELETE FROM toada.pedidos_relogio WHERE criado_em < now() - interval '10 minutes';
  DELETE FROM toada.pedidos_relogio WHERE resumo IN (SELECT resumo FROM toada.pedidos_relogio WHERE pessoa_id = p_pessoa ORDER BY criado_em DESC OFFSET 4);
  -- O consentimento do relógio (DEC-086): o toque em "Autorizo e conectar a Polar".
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto) VALUES (p_pessoa, 'relogio_polar', true, v_versao);
  v_state := encode(toada.gen_random_bytes(32), 'hex');
  INSERT INTO toada.pedidos_relogio (resumo, pessoa_id, fabricante) VALUES (encode(toada.digest(v_state, 'sha256'), 'hex'), p_pessoa, 'polar');
  INSERT INTO toada.conexoes_relogio (pessoa_id, fabricante, estado, membro, versao_consentimento)
  VALUES (p_pessoa, 'polar', 'desconectada', encode(toada.gen_random_bytes(16), 'hex'), v_versao)
  ON CONFLICT (pessoa_id, fabricante) DO UPDATE SET versao_consentimento = EXCLUDED.versao_consentimento;
  RETURN jsonb_build_object('ok', true, 'state', v_state);
END
$fn$;
COMMENT ON FUNCTION toada.relogio_conectar_comecar(uuid, jsonb) IS 'Workflow 43 (POST /relogio/polar/conectar; V9a "Autorizo e conectar a Polar"): grava o consentimento relogio_polar e devolve um state de uso único, que vale 10 minutos (só o resumo fica).';

-- A volta da Polar: o state diz de quem é. Gasta o state (uso único). Devolve { ok, pessoa_id, membro } ou { ok: false }.
CREATE OR REPLACE FUNCTION toada.relogio_conferir_volta(p_state text)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_p toada.pedidos_relogio;
  v_c toada.conexoes_relogio;
BEGIN
  IF coalesce(p_state, '') !~ '^[0-9a-f]{64}$' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'state_invalido'); END IF;
  DELETE FROM toada.pedidos_relogio WHERE resumo = encode(toada.digest(p_state, 'sha256'), 'hex') RETURNING * INTO v_p;
  IF v_p.resumo IS NULL OR v_p.criado_em < now() - interval '10 minutes' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'state_invalido'); END IF;
  IF toada.pode_gravar_saude(v_p.pessoa_id) IS NOT NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_consentimento'); END IF;
  SELECT * INTO v_c FROM toada.conexoes_relogio WHERE pessoa_id = v_p.pessoa_id AND fabricante = 'polar';
  RETURN jsonb_build_object('ok', true, 'pessoa_id', v_p.pessoa_id, 'membro', v_c.membro);
END
$fn$;
COMMENT ON FUNCTION toada.relogio_conferir_volta(text) IS 'Workflow 43 (GET /relogio/polar/volta): confere e gasta o state; diz de quem é a volta e o member-id para o registro na Polar. A volta sem state válido não grava nada (DEC-253).';

-- { token, id_externo }: o 43 trocou o código pelo token e registrou a pessoa na Polar.
CREATE OR REPLACE FUNCTION toada.relogio_guardar(p_pessoa uuid, p_dados jsonb)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_token text := p_dados ->> 'token';
  v_ext   text := p_dados ->> 'id_externo';
BEGIN
  IF toada.pode_gravar_saude(p_pessoa) IS NOT NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_consentimento'); END IF;
  IF coalesce(v_token, '') !~ '^[A-Za-z0-9._~+/=-]+$' OR length(v_token) NOT BETWEEN 10 AND 2000 OR coalesce(v_ext, '') !~ '^[0-9]{1,20}$' THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'pedido_invalido');
  END IF;
  -- O mesmo número da Polar conectado a outra pessoa do Toada: a outra conexão cai (o relógio é de uma pessoa só).
  UPDATE toada.conexoes_relogio SET estado = 'desconectada', desconectada_em = now()
   WHERE fabricante = 'polar' AND id_externo = v_ext AND pessoa_id <> p_pessoa AND estado = 'conectada';
  DELETE FROM toada.tokens_relogio t USING toada.conexoes_relogio c
   WHERE c.fabricante = 'polar' AND c.id_externo = v_ext AND c.pessoa_id <> p_pessoa AND t.pessoa_id = c.pessoa_id AND t.fabricante = 'polar';
  INSERT INTO toada.tokens_relogio (pessoa_id, fabricante, token_cifrado, criado_em)
  VALUES (p_pessoa, 'polar', toada.pgp_sym_encrypt(v_token, (SELECT chave FROM toada.chave_relogio WHERE id = 1)), now())
  ON CONFLICT (pessoa_id, fabricante) DO UPDATE SET token_cifrado = EXCLUDED.token_cifrado, criado_em = now();
  UPDATE toada.conexoes_relogio SET estado = 'conectada', id_externo = v_ext, conectada_em = now(), desconectada_em = NULL
   WHERE pessoa_id = p_pessoa AND fabricante = 'polar';
  RETURN jsonb_build_object('ok', true);
END
$fn$;
COMMENT ON FUNCTION toada.relogio_guardar(uuid, jsonb) IS 'Workflow 43 (a volta da Polar): guarda o token cifrado e marca a Polar conectada. O token nunca volta para a tela.';

-- O token decifrado, só para o nó que chama a Polar (43, 47, 49). Nunca para tela, log ou IA (DEC-085).
CREATE OR REPLACE FUNCTION toada.relogio_token(p_pessoa uuid)
RETURNS text
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT toada.pgp_sym_decrypt(t.token_cifrado, (SELECT chave FROM toada.chave_relogio WHERE id = 1))
    FROM toada.tokens_relogio t WHERE t.pessoa_id = p_pessoa AND t.fabricante = 'polar';
$fn$;
COMMENT ON FUNCTION toada.relogio_token(uuid) IS 'O token da Polar decifrado, só para o nó que chama a Polar (workflows 43, 47 e 49). Nunca vai a tela, log nem IA (DEC-085).';

-- ---------------------------------------------------------------------------------------------------------------
-- 4. Desconectar (V9b): o 43 apaga a autorização na Polar e depois aqui; os dados ficam ou saem, pela escolha
-- ---------------------------------------------------------------------------------------------------------------
-- O que o 43 precisa para apagar a autorização na Polar: { ok, token, id_externo } (vazio quando não há conexão).
CREATE OR REPLACE FUNCTION toada.relogio_para_desconectar(p_pessoa uuid)
RETURNS jsonb
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE
  v_c toada.conexoes_relogio;
BEGIN
  IF NOT EXISTS (SELECT 1 FROM toada.pessoas WHERE id = p_pessoa) THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_conta'); END IF;
  SELECT * INTO v_c FROM toada.conexoes_relogio WHERE pessoa_id = p_pessoa AND fabricante = 'polar';
  RETURN jsonb_build_object('ok', true, 'id_externo', v_c.id_externo, 'token', toada.relogio_token(p_pessoa));
END
$fn$;
COMMENT ON FUNCTION toada.relogio_para_desconectar(uuid) IS 'Workflow 43 (POST /relogio/polar/desconectar): o número e o token para apagar a autorização na Polar. Só para o nó que chama a Polar.';

-- { apagar_dados: true | false }. Vale também sem o consentimento de saúde (quem retirou ainda desconecta). Apaga o token na hora; marca desconectada; retira o consentimento; apaga, se a pessoa
-- escolheu, o que veio da Polar.
CREATE OR REPLACE FUNCTION toada.relogio_desconectar(p_pessoa uuid, p_dados jsonb)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_apagar boolean;
  v_versao text;
BEGIN
  IF NOT EXISTS (SELECT 1 FROM toada.pessoas WHERE id = p_pessoa) THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_conta'); END IF;
  IF jsonb_typeof(p_dados) IS DISTINCT FROM 'object' OR jsonb_typeof(p_dados -> 'apagar_dados') IS DISTINCT FROM 'boolean' THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'pedido_invalido');
  END IF;
  v_apagar := (p_dados ->> 'apagar_dados')::boolean;
  DELETE FROM toada.tokens_relogio WHERE pessoa_id = p_pessoa AND fabricante = 'polar';
  UPDATE toada.conexoes_relogio SET estado = 'desconectada', desconectada_em = now()
   WHERE pessoa_id = p_pessoa AND fabricante = 'polar' AND estado <> 'desconectada'
  RETURNING versao_consentimento INTO v_versao;
  IF v_versao IS NOT NULL THEN
    INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto) VALUES (p_pessoa, 'relogio_polar', false, v_versao);
  END IF;
  IF v_apagar THEN
    DELETE FROM toada.atividades WHERE pessoa_id = p_pessoa AND fonte = 'polar';
    DELETE FROM toada.pesagens WHERE pessoa_id = p_pessoa AND fonte = 'polar';
  END IF;
  RETURN jsonb_build_object('ok', true, 'apagou_dados', v_apagar);
END
$fn$;
COMMENT ON FUNCTION toada.relogio_desconectar(uuid, jsonb) IS 'Workflow 43 (V9b "Desconectar e manter os dados" ou "Desconectar e apagar os dados da Polar"): apaga o token na hora, marca desconectada, retira o consentimento relogio_polar e, se a pessoa escolheu, apaga as atividades e as pesagens que vieram da Polar (DEC-086). As tabelas do PR E3-5 entram aqui no sql delas.';

REVOKE ALL ON TABLE toada.conexoes_relogio, toada.tokens_relogio, toada.chave_relogio, toada.pedidos_relogio FROM PUBLIC;
REVOKE ALL ON FUNCTION toada.relogio_token(uuid), toada.relogio_para_desconectar(uuid) FROM PUBLIC;
