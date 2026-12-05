-- 010_responsavel.sql — O responsável de 14 a 17: o convite, a entrada pelo código, a confirmação do vínculo e a área.
--
-- O que é: as funções do workflow 15 (a primeira metade; DEC-012, DEC-035, DEC-091, DEC-137), sobre as tabelas do
--   004_conta (responsaveis, vinculos, afericoes_idade, codigos_entrada, sessoes, consentimentos):
--   - o adolescente manda o convite (passo 17 do começo; "Reenviar convite" em V12) e vê o estado do vínculo (V12);
--   - o responsável pede o código, entra (R2), vê a área (R, R2) e confirma o vínculo com a autorização (R3);
--   - aos 18, a limpeza diária (workflow 02) encerra o vínculo.
--   As permissões, os avisos, encerrar e excluir pelo responsável (R3 a R5) entram no próximo par de PRs.
-- Quem usa: o workflow 15, sempre depois do porteiro (workflow 03), menos o pedir o código e o entrar do responsável,
--   que vêm do e-mail; e o 02 (toada.limpeza_diaria).
-- Pode rodar de novo: sim. ADD COLUMN IF NOT EXISTS e CREATE OR REPLACE.
-- Esquema: toada. Dono: toada_n8n. Do adolescente, até o responsável confirmar, o servidor guarda só o e-mail, a data
--   de nascimento e o primeiro nome que ele escreveu no convite (para o responsável saber de quem é o pedido); o nome
--   passa para a conta quando o responsável confirma (DEC-126, DEC-137). Do responsável, só o e-mail.
-- Sem BEGIN/COMMIT: o arquivo inteiro já roda numa transação.

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '60s';

-- ---------------------------------------------------------------------------------------------------------------
-- 1. O que o vínculo guarda do convite
-- ---------------------------------------------------------------------------------------------------------------
ALTER TABLE toada.vinculos ADD COLUMN IF NOT EXISTS nome_convite text CHECK (nome_convite ~ '^[A-Za-zÀ-ÖØ-öø-ÿ][A-Za-zÀ-ÖØ-öø-ÿ''-]{0,29}$');
ALTER TABLE toada.vinculos ADD COLUMN IF NOT EXISTS email_anterior text CHECK (length(email_anterior) <= 254);
ALTER TABLE toada.vinculos ADD COLUMN IF NOT EXISTS responsavel_anterior uuid;
ALTER TABLE toada.vinculos ADD COLUMN IF NOT EXISTS convites_dia date;
ALTER TABLE toada.vinculos ADD COLUMN IF NOT EXISTS convites_no_dia smallint NOT NULL DEFAULT 0 CHECK (convites_no_dia >= 0);
COMMENT ON COLUMN toada.vinculos.nome_convite IS 'O primeiro nome que o adolescente escreveu (uma palavra, só letras, até 30), para o convite e a tela de confirmar dizerem de quem é o pedido; outro texto não vai a e-mail de terceiro. Vai para a conta quando o responsável confirma (DEC-137).';
COMMENT ON COLUMN toada.vinculos.email_anterior IS 'O e-mail do convite antes do último, para o convite que não saiu voltar atrás (DEC-137). Vazio quando o vínculo nasceu no último convite.';
COMMENT ON COLUMN toada.vinculos.responsavel_anterior IS 'O responsável ligado antes do último convite, para o convite que não saiu voltar atrás (DEC-137).';
COMMENT ON COLUMN toada.vinculos.convites_dia IS 'O dia (Brasília) dos convites contados em convites_no_dia.';
COMMENT ON COLUMN toada.vinculos.convites_no_dia IS 'Quantos convites saíram no dia: até 5, para o e-mail de um terceiro não receber convite sem parar (DEC-137).';
COMMENT ON TABLE  toada.responsaveis IS 'A conta do responsável legal, criada quando ele entra pelo código do convite (R2). Vê só a área do responsável; sai sozinha um dia depois de ficar sem vínculo vivo.';
COMMENT ON COLUMN toada.responsaveis.criado_em IS 'Quando entrou pela primeira vez.';

-- A idade em anos completos, no dia de hoje em Brasília (para o convite e a área do responsável).
CREATE OR REPLACE FUNCTION toada.idade(p_nascimento date)
RETURNS integer
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT extract(year FROM age((now() AT TIME ZONE 'America/Sao_Paulo')::date, p_nascimento))::integer;
$fn$;
COMMENT ON FUNCTION toada.idade(date) IS 'A idade em anos completos, hoje em Brasília.';

-- O e-mail com o meio escondido, para a tela do adolescente (V12): m***@exemplo.com.
CREATE OR REPLACE FUNCTION toada.email_mascarado(p_email text)
RETURNS text
LANGUAGE sql IMMUTABLE
AS $fn$
  SELECT left(p_email, 1) || '***' || substr(p_email, position('@' in p_email));
$fn$;
COMMENT ON FUNCTION toada.email_mascarado(text) IS 'O e-mail com o meio escondido (m***@exemplo.com), para mostrar no app.';

-- ---------------------------------------------------------------------------------------------------------------
-- 2. O adolescente manda o convite (passo 17; "Reenviar convite" em V12)
-- ---------------------------------------------------------------------------------------------------------------
-- Devolve { ok, email, codigo, nome, idade } para o e-mail do convite (o código vai só no e-mail) ou { ok false,
-- motivo }: sem_conta, so_14_a_17, email_invalido, email_do_proprio, ja_confirmado, muitos_convites, bloqueado,
-- muitos_pedidos. Trocar o e-mail (V12) troca o convite: o código novo vai para o e-mail novo.
CREATE OR REPLACE FUNCTION toada.convidar_responsavel(p_pessoa uuid, p_email text, p_nome text)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_email text := lower(trim(coalesce(p_email, '')));
  -- Só o primeiro nome, só letras: o convite vai para o e-mail de um terceiro, e nenhum outro texto entra nele.
  v_nome  text := substring(split_part(trim(coalesce(p_nome, '')), ' ', 1) FROM '^[A-Za-zÀ-ÖØ-öø-ÿ][A-Za-zÀ-ÖØ-öø-ÿ''-]{0,29}$');
  v_hoje  date := (now() AT TIME ZONE 'America/Sao_Paulo')::date;
  v_p     record;
  v_v     record;
  v_r     jsonb;
BEGIN
  SELECT p.id, p.email, p.nome, p.data_nascimento, toada.faixa_etaria(p.data_nascimento) AS faixa INTO v_p
    FROM toada.pessoas p WHERE p.id = p_pessoa AND p.estado <> 'excluindo' FOR UPDATE;
  IF NOT FOUND THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_conta'); END IF;
  IF v_p.faixa <> '14-17' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'so_14_a_17'); END IF;

  SELECT v.id, v.estado, v.email_convidado, v.responsavel_id, v.convites_dia, v.convites_no_dia INTO v_v
    FROM toada.vinculos v WHERE v.adolescente_id = p_pessoa AND v.estado IN ('convidado', 'confirmado');
  IF FOUND AND v_v.estado = 'confirmado' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'ja_confirmado'); END IF;
  -- Sem e-mail ("Reenviar convite" em V12): o mesmo do convite que vale.
  IF v_email = '' AND v_v.id IS NOT NULL THEN v_email := v_v.email_convidado; END IF;
  IF v_email !~ '^[^@\s]+@[^@\s]+\.[^@\s]+$' OR length(v_email) > 254 THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'email_invalido');
  END IF;
  IF v_email = v_p.email THEN RETURN jsonb_build_object('ok', false, 'motivo', 'email_do_proprio'); END IF;

  IF v_v.id IS NOT NULL AND v_v.convites_dia = v_hoje AND v_v.convites_no_dia >= 5 THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'muitos_convites');
  END IF;

  -- O código primeiro: se os limites do e-mail recusam, o convite não muda.
  v_r := toada.pedir_codigo(v_email, 'responsavel');
  IF NOT (v_r->>'ok')::boolean THEN RETURN v_r; END IF;

  IF v_v.id IS NULL THEN
    INSERT INTO toada.vinculos (adolescente_id, email_convidado, nome_convite, convites_dia, convites_no_dia)
    VALUES (p_pessoa, v_email, coalesce(v_nome, v_p.nome), v_hoje, 1) RETURNING nome_convite INTO v_nome;
  ELSE
    -- E-mail novo: quem entrou pelo convite antigo deixa de ver este adolescente.
    UPDATE toada.vinculos
       SET email_anterior = email_convidado, responsavel_anterior = responsavel_id,
           email_convidado = v_email, nome_convite = coalesce(v_nome, nome_convite, v_p.nome), convidado_em = now(),
           responsavel_id = CASE WHEN email_convidado = v_email THEN responsavel_id END,
           convites_no_dia = CASE WHEN convites_dia = v_hoje THEN convites_no_dia + 1 ELSE 1 END, convites_dia = v_hoje
     WHERE id = v_v.id RETURNING nome_convite INTO v_nome;
  END IF;
  RETURN jsonb_build_object('ok', true, 'email', v_email, 'codigo', v_r->>'codigo',
                            'nome', v_nome, 'idade', toada.idade(v_p.data_nascimento));
END
$fn$;
COMMENT ON FUNCTION toada.convidar_responsavel(uuid, text, text) IS 'Workflow 15: o adolescente de 14 a 17 manda (ou manda de novo) o convite ao responsável, até 5 por dia; devolve o código para o e-mail do convite (DEC-035, DEC-137).';

-- O e-mail do convite não saiu: o vínculo volta ao que era antes do convite (o e-mail e o responsável de antes; o
-- vínculo que nasceu nele sai) e o código sai. O convite só deixa de contar no limite do dia quando a falha foi do
-- envio; o endereço que o Resend recusou conta, para ninguém gastar os envios com endereços ruins (DEC-129, DEC-137).
CREATE OR REPLACE FUNCTION toada.convite_nao_saiu(p_pessoa uuid, p_email text, p_recusado boolean)
RETURNS integer
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_v record;
BEGIN
  SELECT v.id, v.email_anterior, v.responsavel_anterior INTO v_v
    FROM toada.vinculos v WHERE v.adolescente_id = p_pessoa AND v.estado = 'convidado' AND v.email_convidado = lower(trim(coalesce(p_email, ''))) FOR UPDATE;
  IF FOUND THEN
    IF v_v.email_anterior IS NULL AND NOT coalesce(p_recusado, false) THEN
      DELETE FROM toada.vinculos WHERE id = v_v.id;
    ELSE
      UPDATE toada.vinculos
         SET email_convidado = coalesce(email_anterior, email_convidado), responsavel_id = CASE WHEN email_anterior IS NULL THEN responsavel_id ELSE responsavel_anterior END,
             email_anterior = NULL, responsavel_anterior = NULL,
             convites_no_dia = CASE WHEN coalesce(p_recusado, false) THEN convites_no_dia ELSE greatest(convites_no_dia - 1, 0) END
       WHERE id = v_v.id;
    END IF;
  END IF;
  RETURN toada.desfazer_codigo(p_email, 'responsavel');
END
$fn$;
COMMENT ON FUNCTION toada.convite_nao_saiu(uuid, text, boolean) IS 'Workflow 15: quando o e-mail do convite não sai, o vínculo volta ao que era antes e o código sai; só a falha do envio deixa de contar no limite do dia (o endereço recusado conta).';

-- O vínculo para a tela do adolescente (V12): o estado, o e-mail escondido e as datas. Sem vínculo: estado "nenhum".
CREATE OR REPLACE FUNCTION toada.meu_responsavel(p_pessoa uuid)
RETURNS jsonb
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT coalesce(
    (SELECT jsonb_build_object('ok', true, 'estado', v.estado, 'email', toada.email_mascarado(v.email_convidado),
                               'convidado_em', v.convidado_em, 'confirmado_em', v.confirmado_em)
       FROM toada.vinculos v WHERE v.adolescente_id = p_pessoa AND v.estado IN ('convidado', 'confirmado')),
    jsonb_build_object('ok', true, 'estado', 'nenhum'));
$fn$;
COMMENT ON FUNCTION toada.meu_responsavel(uuid) IS 'Workflow 15: o vínculo do adolescente para V12 (o estado, o e-mail escondido, quando foi convidado e confirmado).';

-- ---------------------------------------------------------------------------------------------------------------
-- 3. O responsável pede o código e entra (R2)
-- ---------------------------------------------------------------------------------------------------------------
-- Só gera o código se o e-mail tem um vínculo vivo (convidado para ele ou confirmado por ele). Sem vínculo, devolve
-- { ok, enviar: false }, e o workflow responde igual: ninguém descobre se um e-mail é de um responsável.
CREATE OR REPLACE FUNCTION toada.pedir_codigo_responsavel(p_email text)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_email text := lower(trim(coalesce(p_email, '')));
  v_r     jsonb;
BEGIN
  IF NOT EXISTS (SELECT 1 FROM toada.vinculos v LEFT JOIN toada.responsaveis r ON r.id = v.responsavel_id
                  WHERE (v.estado = 'convidado' AND v.email_convidado = v_email)
                     OR (v.estado = 'confirmado' AND r.email = v_email)) THEN
    RETURN jsonb_build_object('ok', true, 'enviar', false);
  END IF;
  -- O limite e o bloqueio do e-mail também não aparecem: responder diferente diria que o e-mail tem vínculo.
  v_r := toada.pedir_codigo(v_email, 'responsavel');
  IF NOT (v_r->>'ok')::boolean THEN RETURN jsonb_build_object('ok', true, 'enviar', false); END IF;
  RETURN v_r || jsonb_build_object('enviar', true);
END
$fn$;
COMMENT ON FUNCTION toada.pedir_codigo_responsavel(text) IS 'Workflow 15: o código para o responsável entrar, só quando o e-mail tem um vínculo vivo; sem vínculo, nada sai e a resposta é a mesma.';

-- Entra pelo código: cria (ou acha) o responsável, liga a ele os convites para o seu e-mail e devolve a sessão.
-- Devolve { ok, token } ou { ok false, motivo }: codigo_errado, codigo_vencido, bloqueado, sem_vinculo.
CREATE OR REPLACE FUNCTION toada.entrar_responsavel(p_email text, p_codigo text, p_aparelho text)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_email text := lower(trim(coalesce(p_email, '')));
  v_res   text;
  v_id    uuid;
  v_token text;
BEGIN
  v_res := toada.conferir_codigo(v_email, 'responsavel', p_codigo);
  IF v_res = 'errado' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'codigo_errado'); END IF;
  IF v_res = 'vencido' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'codigo_vencido'); END IF;
  IF v_res = 'bloqueado' THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'bloqueado', 'espera_minutos', toada.espera_bloqueio(v_email, 'responsavel'));
  END IF;

  -- Sem vínculo vivo para o e-mail (o convite mudou depois do código), nada fica guardado dele.
  IF NOT EXISTS (SELECT 1 FROM toada.vinculos v LEFT JOIN toada.responsaveis r ON r.id = v.responsavel_id
                  WHERE (v.estado = 'convidado' AND v.email_convidado = v_email)
                     OR (v.estado = 'confirmado' AND r.email = v_email)) THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'sem_vinculo');
  END IF;
  INSERT INTO toada.responsaveis (email) VALUES (v_email)
  ON CONFLICT (email) DO UPDATE SET email = EXCLUDED.email RETURNING id INTO v_id;
  UPDATE toada.vinculos SET responsavel_id = v_id
   WHERE estado = 'convidado' AND email_convidado = v_email AND responsavel_id IS DISTINCT FROM v_id;

  v_token := translate(rtrim(encode(decode(toada.aleatorio_hex(32), 'hex'), 'base64'), '='), '+/', '-_');
  INSERT INTO toada.sessoes (responsavel_id, hash_token, aparelho, vale_ate)
  VALUES (v_id, toada.hash_hex(v_token), NULLIF(left(trim(coalesce(p_aparelho, '')), 120), ''), now() + interval '365 days');
  RETURN jsonb_build_object('ok', true, 'token', v_token);
END
$fn$;
COMMENT ON FUNCTION toada.entrar_responsavel(text, text, text) IS 'Workflow 15: confere o código do responsável, liga os convites do e-mail a ele e cria a sessão da área do responsável (o token só sai daqui para o app).';

-- O arquivo "Baixar meus dados" (workflow 13) passa a levar o nome que o adolescente escreveu no convite: é dado
-- dele guardado aqui (LGPD, art. 18; DEC-137). O resto é o mesmo do 009.
CREATE OR REPLACE FUNCTION toada.meus_dados(p_pessoa uuid)
RETURNS jsonb
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT jsonb_build_object(
    'formato', 'toada-meus-dados-1',
    'gerado_em', now(),
    'conta', jsonb_build_object('email', p.email, 'nome', p.nome, 'data_nascimento', p.data_nascimento,
                                'faixa_etaria', toada.faixa_etaria(p.data_nascimento), 'estado', p.estado,
                                'criada_em', p.criada_em, 'atualizada_em', p.atualizada_em),
    'perfil', toada.ver_perfil(p.id),
    'consentimentos', coalesce((SELECT jsonb_agg(jsonb_build_object('tipo', c.tipo, 'dado', c.dado, 'versao_texto', c.versao_texto,
                                                                     'por', c.por, 'registrado_em', c.registrado_em) ORDER BY c.registrado_em, c.id)
                                  FROM toada.consentimentos c WHERE c.pessoa_id = p.id), '[]'::jsonb),
    'responsavel', coalesce((SELECT jsonb_agg(jsonb_build_object('email_convidado', v.email_convidado, 'nome_convite', v.nome_convite, 'estado', v.estado,
                                                                  'convidado_em', v.convidado_em, 'confirmado_em', v.confirmado_em,
                                                                  'encerrado_em', v.encerrado_em, 'configuracoes', v.configuracoes,
                                                                  'afericoes_idade', coalesce((SELECT jsonb_agg(jsonb_build_object('metodo', a.metodo, 'resultado', a.resultado, 'feita_em', a.feita_em) ORDER BY a.feita_em)
                                                                                                 FROM toada.afericoes_idade a WHERE a.vinculo_id = v.id), '[]'::jsonb))
                                               ORDER BY v.convidado_em)
                               FROM toada.vinculos v WHERE v.adolescente_id = p.id), '[]'::jsonb),
    'aparelhos', coalesce((SELECT jsonb_agg(jsonb_build_object('aparelho', s.aparelho, 'criada_em', s.criada_em, 'ultimo_uso_em', s.ultimo_uso_em,
                                                                'vale_ate', s.vale_ate, 'encerrada_em', s.encerrada_em) ORDER BY s.criada_em DESC)
                             FROM toada.sessoes s WHERE s.pessoa_id = p.id), '[]'::jsonb))
  FROM toada.pessoas p WHERE p.id = p_pessoa AND p.estado <> 'excluindo';
$fn$;
COMMENT ON FUNCTION toada.meus_dados(uuid) IS 'Workflow 13: tudo o que o Toada guarda da pessoa (conta, perfil com o histórico, consentimentos com o histórico, o vínculo com o responsável e os aparelhos), para baixar. Sem hash de token nem de código. Cada grupo acrescenta as suas tabelas (DEC-135); o 010 acrescenta o nome do convite (DEC-137).';

-- ---------------------------------------------------------------------------------------------------------------
-- 4. A área do responsável (R, R2) e confirmar o vínculo (R3)
-- ---------------------------------------------------------------------------------------------------------------
-- Os adolescentes dele: o nome, a idade, o estado do vínculo e da conta e, depois de confirmado, as permissões e as
-- configurações. Nada da conversa, da comida, do peso nem da memória (arvore.md, R; Q-065).
CREATE OR REPLACE FUNCTION toada.area_responsavel(p_resp uuid)
RETURNS jsonb
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT jsonb_build_object('ok', true, 'adolescentes', coalesce(jsonb_agg(jsonb_build_object(
           'vinculo_id', v.id, 'estado', v.estado, 'nome', coalesce(p.nome, v.nome_convite), 'idade', toada.idade(p.data_nascimento),
           'conta', p.estado, 'convidado_em', v.convidado_em, 'confirmado_em', v.confirmado_em,
           'consentimentos', CASE WHEN v.estado = 'confirmado' THEN toada.meus_consentimentos(p.id) END,
           'configuracoes', CASE WHEN v.estado = 'confirmado' THEN v.configuracoes END)
         ORDER BY v.convidado_em), '[]'::jsonb))
    FROM toada.vinculos v JOIN toada.pessoas p ON p.id = v.adolescente_id
   WHERE v.responsavel_id = p_resp AND v.estado IN ('convidado', 'confirmado')
     AND toada.faixa_etaria(p.data_nascimento) = '14-17';   -- fez 18: some da área já no dia, antes da limpeza
$fn$;
COMMENT ON FUNCTION toada.area_responsavel(uuid) IS 'Workflow 15: os adolescentes vinculados ao responsável, só o que a área mostra (arvore.md, R; DEC-137).';

-- Confirmar o vínculo (R3; DEC-091): a autorização dos dados de saúde é obrigatória; a das fotos à IA, opcional. A
-- conta do adolescente abre (ativa), o nome do convite vai para ela, e as autorizações ficam como consentimentos dados
-- pelo responsável. Recusa: sem_vinculo, sem_autorizacao, versao_invalida, fez_18.
CREATE OR REPLACE FUNCTION toada.confirmar_vinculo(p_resp uuid, p_vinculo uuid, p_saude boolean, p_fotos boolean, p_versao text)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_v record;
  v_t timestamptz := clock_timestamp();
BEGIN
  SELECT v.id, v.adolescente_id, v.nome_convite, toada.faixa_etaria(p.data_nascimento) AS faixa, p.estado AS conta INTO v_v
    FROM toada.vinculos v JOIN toada.pessoas p ON p.id = v.adolescente_id
   WHERE v.id = p_vinculo AND v.responsavel_id = p_resp AND v.estado = 'convidado' FOR UPDATE OF v, p;
  IF NOT FOUND OR v_v.conta = 'excluindo' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_vinculo'); END IF;
  IF v_v.faixa <> '14-17' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'fez_18'); END IF;
  IF p_saude IS NOT TRUE THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_autorizacao'); END IF;
  IF p_versao IS NULL OR p_versao !~ '^[a-z0-9][a-z0-9._-]{0,39}$' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'versao_invalida'); END IF;

  UPDATE toada.vinculos SET estado = 'confirmado', confirmado_em = now() WHERE id = v_v.id;
  UPDATE toada.pessoas SET estado = 'ativa', nome = coalesce(nome, v_v.nome_convite), atualizada_em = now()
   WHERE id = v_v.adolescente_id AND estado = 'aguardando_responsavel';
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, por, responsavel_id, registrado_em)
  VALUES (v_v.adolescente_id, 'saude', true, p_versao, 'responsavel', p_resp, v_t);
  IF p_fotos IS TRUE THEN
    INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, por, responsavel_id, registrado_em)
    VALUES (v_v.adolescente_id, 'fotos', true, p_versao, 'responsavel', p_resp, v_t);
  END IF;
  -- A conferência da idade: por enquanto, a data que o adolescente declarou, e o método fica para a Q-064.
  INSERT INTO toada.afericoes_idade (vinculo_id, metodo, resultado) VALUES (v_v.id, 'autodeclaracao', 'pendente');
  RETURN toada.area_responsavel(p_resp);
END
$fn$;
COMMENT ON FUNCTION toada.confirmar_vinculo(uuid, uuid, boolean, boolean, text) IS 'Workflow 15: o responsável confirma o vínculo com a autorização dos dados de saúde (e, se quiser, a das fotos); a conta do adolescente abre (DEC-091, DEC-137).';

-- ---------------------------------------------------------------------------------------------------------------
-- 5. A limpeza de todo dia (workflow 02): a do 006, mais o fim do vínculo aos 18
-- ---------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION toada.limpeza_diaria()
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_codigos  integer;
  v_sessoes  integer;
  v_contas   integer := 0;
  v_resp     integer;
  v_ip       integer;
  v_18       integer;
  v_e        record;
BEGIN
  -- Os códigos de entrada depois de 1 dia (usados, vencidos ou não).
  DELETE FROM toada.codigos_entrada WHERE criado_em < now() - interval '1 day';
  GET DIAGNOSTICS v_codigos = ROW_COUNT;

  -- As sessões encerradas ou vencidas, 30 dias depois (a lista de aparelhos ainda mostra as recentes).
  DELETE FROM toada.sessoes
   WHERE (encerrada_em IS NOT NULL AND encerrada_em < now() - interval '30 days')
      OR vale_ate < now() - interval '30 days'
      OR ultimo_uso_em < now() - interval '120 days';
  GET DIAGNOSTICS v_sessoes = ROW_COUNT;

  -- As contas excluídas, passados os 7 dias para desfazer: apaga a pessoa e, em cascata, tudo o que é dela.
  FOR v_e IN SELECT e.id, e.pessoa_id FROM toada.exclusoes e
              WHERE e.desfeita_em IS NULL AND e.apagada_em IS NULL AND e.apagar_em <= now()
              ORDER BY e.apagar_em LIMIT 500
  LOOP
    DELETE FROM toada.pessoas WHERE id = v_e.pessoa_id;
    UPDATE toada.exclusoes SET apagada_em = now() WHERE id = v_e.id;
    v_contas := v_contas + 1;
  END LOOP;

  -- Aos 18 (DEC-035, DEC-137): o vínculo termina, e a conta que esperava o responsável abre. A faixa já muda sozinha
  -- (toada.faixa_etaria); o app avisa o adolescente, e o responsável deixa de ver a conta.
  UPDATE toada.pessoas p SET nome = v.nome_convite, atualizada_em = now()
    FROM toada.vinculos v
   WHERE p.id = v.adolescente_id AND p.nome IS NULL AND v.nome_convite IS NOT NULL
     AND v.estado IN ('convidado', 'confirmado') AND toada.faixa_etaria(p.data_nascimento) = '18+';
  UPDATE toada.vinculos v SET estado = 'encerrado', encerrado_em = now()
    FROM toada.pessoas p
   WHERE p.id = v.adolescente_id AND v.estado IN ('convidado', 'confirmado') AND toada.faixa_etaria(p.data_nascimento) = '18+';
  GET DIAGNOSTICS v_18 = ROW_COUNT;
  UPDATE toada.pessoas SET estado = 'ativa', atualizada_em = now()
   WHERE estado = 'aguardando_responsavel' AND toada.faixa_etaria(data_nascimento) = '18+';

  -- O responsável que ficou sem vínculo vivo há mais de 1 dia (o adolescente saiu, fez 18 ou recusou): o e-mail de um
  -- terceiro não fica sem finalidade. As sessões dele saem em cascata.
  DELETE FROM toada.responsaveis r
   WHERE r.criado_em < now() - interval '1 day'
     AND NOT EXISTS (SELECT 1 FROM toada.vinculos v WHERE v.responsavel_id = r.id
                      AND (v.estado IN ('convidado', 'confirmado') OR v.encerrado_em > now() - interval '1 day'));
  GET DIAGNOSTICS v_resp = ROW_COUNT;

  -- As tentativas por rede depois de 24 horas (DEC-129): o resumo da rede não fica mais que isso.
  DELETE FROM toada.tentativas_ip WHERE criado_em < now() - interval '24 hours';
  GET DIAGNOSTICS v_ip = ROW_COUNT;

  PERFORM toada.marcar_rodada(2::smallint);
  RETURN jsonb_build_object('apagados', jsonb_build_object('codigos', v_codigos, 'sessoes', v_sessoes, 'contas', v_contas, 'responsaveis', v_resp, 'tentativas_ip', v_ip),
                            'vinculos_aos_18', v_18);
END
$fn$;
COMMENT ON FUNCTION toada.limpeza_diaria() IS 'Workflow 02: a limpeza diária. Códigos de entrada depois de 1 dia, sessões encerradas ou vencidas depois de 30 dias, as contas excluídas depois dos 7 dias, o vínculo de quem fez 18 (DEC-137), o responsável sem vínculo vivo (DEC-030, DEC-125) e as tentativas por rede depois de 24 horas (DEC-129). Devolve só contagens.';

REVOKE ALL ON FUNCTION toada.idade(date), toada.email_mascarado(text), toada.convidar_responsavel(uuid, text, text), toada.meus_dados(uuid),
  toada.convite_nao_saiu(uuid, text, boolean), toada.meu_responsavel(uuid), toada.pedir_codigo_responsavel(text),
  toada.entrar_responsavel(text, text, text), toada.area_responsavel(uuid),
  toada.confirmar_vinculo(uuid, uuid, boolean, boolean, text), toada.limpeza_diaria() FROM PUBLIC;
