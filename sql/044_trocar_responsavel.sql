-- 044_trocar_responsavel.sql — O "Trocar e-mail" do responsável, pelo adolescente, a qualquer hora (DEC-208, DEC-213).
--
-- O que é: o adolescente de 14 a 17 troca o e-mail do responsável em V12, antes ou depois do vínculo confirmado.
--   - antes do vínculo confirmado, como já era (DEC-137): o convite novo, com o código, substitui o que espera;
--   - depois, a troca espera num vínculo novo, no estado "trocando": o convite vai ao e-mail novo, e o responsável de
--     antes continua com tudo até a pessoa do e-mail novo confirmar (R1). Ao confirmar, o vínculo de antes é encerrado,
--     os ajustes dele passam ao novo, as autorizações do de antes (saúde e fotos) deixam de valer, as do novo entram,
--     e o workflow 15 manda o aviso ao e-mail antigo (voz.md, 6.9), sem conteúdo de saúde;
--   - com a exclusão da conta em andamento, nada muda: não há troca, e uma troca que esperava não confirma;
--   - se o vínculo de antes acaba enquanto a troca espera (o responsável encerrou ou saiu), a troca vira o convite.
-- Quem usa: o workflow 15 (convidar, desfazer o convite, o estado de V12, o código e a entrada do responsável, a área e
--   a confirmação), o 03 (toada.porteiro, a sessão do responsável que espera a troca) e o 02 (toada.limpeza_diaria).
-- Pode rodar de novo: sim. A troca do CHECK e do índice só se ainda forem os velhos, DROP TRIGGER IF EXISTS e
--   CREATE OR REPLACE.
-- Esquema: toada. Dono: toada_n8n. Do responsável novo, só o e-mail, como num primeiro convite (DEC-137). O aviso ao
--   e-mail antigo leva só o primeiro nome do adolescente.
-- Sem BEGIN/COMMIT: o arquivo inteiro já roda numa transação.

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '60s';

-- ---------------------------------------------------------------------------------------------------------------
-- 1. O estado "trocando": a troca que espera, ao lado do vínculo confirmado
-- ---------------------------------------------------------------------------------------------------------------
DO $do$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conrelid = 'toada.vinculos'::regclass AND conname = 'vinculos_estado_check'
                    AND pg_get_constraintdef(oid) LIKE '%trocando%') THEN
    ALTER TABLE toada.vinculos DROP CONSTRAINT IF EXISTS vinculos_estado_check;
    ALTER TABLE toada.vinculos ADD CONSTRAINT vinculos_estado_check
      CHECK (estado IN ('convidado', 'confirmado', 'trocando', 'recusado', 'encerrado'));
  END IF;
END
$do$;
-- Uma troca de cada vez por adolescente; o vínculo vivo continua um só (vinculos_um_vivo).
CREATE UNIQUE INDEX IF NOT EXISTS vinculos_uma_troca ON toada.vinculos (adolescente_id) WHERE estado = 'trocando';
-- Só existe troca ao lado de um vínculo confirmado: o gatilho abaixo a desfaz quando ele acaba.
COMMENT ON COLUMN toada.vinculos.estado IS 'convidado, confirmado, trocando (o convite ao e-mail novo depois do vínculo confirmado, que vale quando a pessoa confirma; DEC-208, DEC-213), recusado ou encerrado (aos 18, quando o adolescente ou o responsável sai, ou quando a troca vale).';
COMMENT ON COLUMN toada.vinculos.email_convidado IS 'O e-mail para onde foi o convite (passo 17 do começo; "Trocar e-mail" em V12, também o da troca que espera).';
COMMENT ON TABLE  toada.vinculos IS 'O vínculo do adolescente (14 a 17) com o responsável: um vivo por adolescente, e no máximo uma troca esperando ao lado do confirmado (DEC-213). Até confirmar, a conversa, as fotos e os avisos ficam fechados (DEC-035).';

-- O vínculo confirmado acabou (encerrado pelo responsável, o responsável saiu, a exclusão terminou, a troca valeu): a
-- troca que esperava vira o convite de um primeiro responsável, para o mesmo e-mail e com o mesmo código; aos 18, ela
-- acaba junto.
CREATE OR REPLACE FUNCTION toada.troca_sem_vinculo()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
BEGIN
  UPDATE toada.vinculos v
     SET estado = CASE WHEN toada.faixa_etaria(p.data_nascimento) = '14-17' THEN 'convidado' ELSE 'encerrado' END,
         encerrado_em = CASE WHEN toada.faixa_etaria(p.data_nascimento) = '14-17' THEN NULL ELSE now() END
    FROM toada.pessoas p
   WHERE v.adolescente_id = NEW.adolescente_id AND v.estado = 'trocando' AND p.id = v.adolescente_id;
  RETURN NULL;
END
$fn$;
COMMENT ON FUNCTION toada.troca_sem_vinculo() IS 'Gatilho: quando o vínculo confirmado acaba, a troca que esperava vira o convite (de 14 a 17) ou acaba (aos 18). DEC-213.';
DROP TRIGGER IF EXISTS troca_sem_vinculo ON toada.vinculos;
CREATE TRIGGER troca_sem_vinculo AFTER UPDATE OF estado ON toada.vinculos
  FOR EACH ROW WHEN (OLD.estado = 'confirmado' AND NEW.estado <> 'confirmado') EXECUTE FUNCTION toada.troca_sem_vinculo();

-- ---------------------------------------------------------------------------------------------------------------
-- 2. O adolescente manda o convite: o primeiro, o de novo e a troca (passo 17; "Reenviar convite" e "Trocar e-mail"
--    em V12)
-- ---------------------------------------------------------------------------------------------------------------
-- Devolve { ok, email, codigo, nome, idade, troca } para o e-mail do convite (o código vai só no e-mail) ou { ok false,
-- motivo }: sem_conta, exclusao_em_andamento, so_14_a_17, email_invalido, email_do_proprio, ja_e_o_responsavel,
-- ja_confirmado (sem e-mail e sem troca esperando), muitos_convites. Devolve também o "antes" (o vínculo como era, a
-- marca deste convite e o id do código), que a toada.convite_nao_saiu usa. O limite de 5 por dia é do adolescente,
-- somando o vínculo e a troca.
CREATE OR REPLACE FUNCTION toada.convidar_responsavel(p_pessoa uuid, p_email text, p_nome text)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_email text := lower(trim(coalesce(p_email, '')));
  -- Só o primeiro nome, só letras: o convite vai para o e-mail de um terceiro, e nenhum outro texto entra nele.
  v_nome  text := toada.primeiro_nome(p_nome);
  v_hoje  date := (now() AT TIME ZONE 'America/Sao_Paulo')::date;
  v_p     record;
  v_v     record;
  v_t     record;
  v_resp  text;
  v_dia   integer;
  v_codigo text;
  v_antes  jsonb;
  v_cod_id uuid;
  v_troca  boolean := false;
  -- A marca deste convite: a toada.convite_nao_saiu só desfaz o vínculo se nenhum convite saiu depois dele.
  v_agora  timestamptz := clock_timestamp();
BEGIN
  SELECT p.id, p.email, p.nome, p.estado, p.data_nascimento, toada.faixa_etaria(p.data_nascimento) AS faixa INTO v_p
    FROM toada.pessoas p WHERE p.id = p_pessoa FOR UPDATE;
  IF NOT FOUND THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_conta'); END IF;
  -- Com a exclusão em andamento, nada muda (DEC-208): o "Desfazer" é de quem pediu.
  IF v_p.estado = 'excluindo' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'exclusao_em_andamento'); END IF;
  IF v_p.faixa <> '14-17' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'so_14_a_17'); END IF;

  SELECT v.id, v.estado, v.email_convidado, v.responsavel_id, v.nome_convite, v.convidado_em, v.convites_dia, v.convites_no_dia INTO v_v
    FROM toada.vinculos v WHERE v.adolescente_id = p_pessoa AND v.estado IN ('convidado', 'confirmado');
  v_troca := FOUND AND v_v.estado = 'confirmado';
  -- A troca que espera (só existe ao lado do vínculo confirmado).
  SELECT v.id, v.email_convidado, v.responsavel_id, v.nome_convite, v.convidado_em, v.convites_dia, v.convites_no_dia INTO v_t
    FROM toada.vinculos v WHERE v.adolescente_id = p_pessoa AND v.estado = 'trocando' FOR UPDATE;
  IF v_troca THEN
    -- Depois do vínculo confirmado, o convite é a troca (DEC-208): o responsável de antes continua até a confirmação.
    IF v_email = '' THEN
      -- "Reenviar convite" com a troca esperando: o mesmo e-mail da troca. Sem troca, não há o que reenviar.
      IF v_t.id IS NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', 'ja_confirmado'); END IF;
      v_email := v_t.email_convidado;
    END IF;
  ELSIF v_email = '' AND v_v.id IS NOT NULL THEN
    -- Sem e-mail ("Reenviar convite" em V12): o mesmo do convite que vale.
    v_email := v_v.email_convidado;
  END IF;
  IF v_email !~ '^[^@\s]+@[^@\s]+\.[^@\s]+$' OR length(v_email) > 254 THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'email_invalido');
  END IF;
  IF v_email = v_p.email THEN RETURN jsonb_build_object('ok', false, 'motivo', 'email_do_proprio'); END IF;
  IF v_troca THEN
    SELECT r.email INTO v_resp FROM toada.responsaveis r WHERE r.id = v_v.responsavel_id;
    IF v_email = coalesce(v_resp, v_v.email_convidado) THEN
      RETURN jsonb_build_object('ok', false, 'motivo', 'ja_e_o_responsavel');
    END IF;
  END IF;

  v_dia := CASE WHEN v_v.id IS NOT NULL AND v_v.convites_dia = v_hoje THEN v_v.convites_no_dia ELSE 0 END
         + CASE WHEN v_t.id IS NOT NULL AND v_t.convites_dia = v_hoje THEN v_t.convites_no_dia ELSE 0 END;
  IF v_dia >= 5 THEN RETURN jsonb_build_object('ok', false, 'motivo', 'muitos_convites'); END IF;

  -- O código do convite sai sem os limites de pedidos e de bloqueio do e-mail: eles só existem para um e-mail com
  -- vínculo, e recusar por eles diria ao adolescente que aquele e-mail é de um responsável (DEC-137). O limite do
  -- convite é o de 5 por dia e o da rede; a entrada continua recusando enquanto o e-mail está bloqueado.
  PERFORM pg_advisory_xact_lock(hashtext('toada.codigo:' || v_email));
  v_codigo := lpad((('x' || toada.aleatorio_hex(4))::bit(32)::bigint % 1000000)::text, 6, '0');
  INSERT INTO toada.codigos_entrada (email, para, hash_codigo, vale_ate)
  VALUES (v_email, 'responsavel', toada.hash_hex(v_email || ':' || v_codigo), now() + interval '10 minutes')
  RETURNING id INTO v_cod_id;

  IF v_troca THEN
    v_antes := CASE WHEN v_t.id IS NULL THEN jsonb_build_object('novo', true)
                    ELSE jsonb_build_object('novo', false, 'email', v_t.email_convidado, 'responsavel_id', v_t.responsavel_id,
                                            'nome', v_t.nome_convite, 'convidado_em', v_t.convidado_em) END
               || jsonb_build_object('este', v_agora, 'codigo_id', v_cod_id);
    -- O nome que vai ao convite é o da conta (ela já abriu); senão, o do convite de antes.
    v_nome := coalesce(toada.primeiro_nome(v_p.nome), v_v.nome_convite, v_nome);
    IF v_t.id IS NULL THEN
      INSERT INTO toada.vinculos (adolescente_id, email_convidado, nome_convite, estado, convidado_em, convites_dia, convites_no_dia)
      VALUES (p_pessoa, v_email, v_nome, 'trocando', v_agora, v_hoje, 1);
    ELSE
      -- E-mail novo: quem entrou pelo convite da troca de antes deixa de ver este adolescente.
      UPDATE toada.vinculos
         SET email_convidado = v_email, nome_convite = v_nome, convidado_em = v_agora,
             responsavel_id = CASE WHEN email_convidado = v_email THEN responsavel_id END,
             convites_no_dia = CASE WHEN convites_dia = v_hoje THEN convites_no_dia + 1 ELSE 1 END, convites_dia = v_hoje
       WHERE id = v_t.id;
    END IF;
  ELSE
    v_antes := CASE WHEN v_v.id IS NULL THEN jsonb_build_object('novo', true)
                    ELSE jsonb_build_object('novo', false, 'email', v_v.email_convidado, 'responsavel_id', v_v.responsavel_id,
                                            'nome', v_v.nome_convite, 'convidado_em', v_v.convidado_em) END
               || jsonb_build_object('este', v_agora, 'codigo_id', v_cod_id);
    IF v_v.id IS NULL THEN
      INSERT INTO toada.vinculos (adolescente_id, email_convidado, nome_convite, convidado_em, convites_dia, convites_no_dia)
      VALUES (p_pessoa, v_email, coalesce(v_nome, toada.primeiro_nome(v_p.nome)), v_agora, v_hoje, 1) RETURNING nome_convite INTO v_nome;
    ELSE
      -- E-mail novo: quem entrou pelo convite antigo deixa de ver este adolescente.
      UPDATE toada.vinculos
         SET email_convidado = v_email, nome_convite = coalesce(v_nome, nome_convite, toada.primeiro_nome(v_p.nome)), convidado_em = v_agora,
             responsavel_id = CASE WHEN email_convidado = v_email THEN responsavel_id END,
             convites_no_dia = CASE WHEN convites_dia = v_hoje THEN convites_no_dia + 1 ELSE 1 END, convites_dia = v_hoje
       WHERE id = v_v.id RETURNING nome_convite INTO v_nome;
    END IF;
  END IF;
  RETURN jsonb_build_object('ok', true, 'email', v_email, 'codigo', v_codigo, 'antes', v_antes,
                            'nome', v_nome, 'idade', toada.idade(v_p.data_nascimento), 'troca', v_troca);
END
$fn$;
COMMENT ON FUNCTION toada.convidar_responsavel(uuid, text, text) IS 'Workflow 15: o adolescente de 14 a 17 manda (ou manda de novo) o convite ao responsável, até 5 por dia; depois do vínculo confirmado, o convite é a troca, que espera a pessoa do e-mail novo confirmar; nada com a exclusão em andamento. Devolve o código para o e-mail do convite (DEC-035, DEC-137, DEC-208, DEC-213).';

-- O e-mail do convite não saiu: o vínculo (ou a troca) volta ao que era antes deste convite e o código sai. O mesmo do
-- sql/010, agora também para a troca: a troca que nasceu neste convite sai, e a de antes volta.
CREATE OR REPLACE FUNCTION toada.convite_nao_saiu(p_pessoa uuid, p_email text, p_recusado boolean, p_antes jsonb)
RETURNS integer
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_email text := lower(trim(coalesce(p_email, '')));
  v_id    uuid;
  v_n     integer;
BEGIN
  SELECT v.id INTO v_id FROM toada.vinculos v
   WHERE v.adolescente_id = p_pessoa AND v.estado IN ('convidado', 'trocando') AND v.email_convidado = v_email
     AND v.convidado_em = (p_antes->>'este')::timestamptz FOR UPDATE;
  IF FOUND THEN
    IF coalesce((p_antes->>'novo')::boolean, false) THEN
      DELETE FROM toada.vinculos WHERE id = v_id;
    ELSIF p_antes ? 'email' THEN
      UPDATE toada.vinculos
         SET email_convidado = p_antes->>'email',
             responsavel_id = (SELECT r.id FROM toada.responsaveis r WHERE r.id = NULLIF(p_antes->>'responsavel_id', '')::uuid),
             nome_convite = coalesce(p_antes->>'nome', nome_convite),
             convidado_em = coalesce((p_antes->>'convidado_em')::timestamptz, convidado_em),
             convites_no_dia = CASE WHEN coalesce(p_recusado, false) THEN convites_no_dia ELSE greatest(convites_no_dia - 1, 0) END
       WHERE id = v_id;
    END IF;
  END IF;
  -- Só o código deste convite: um código que saiu depois (de outro convite ou pedido pelo responsável) continua.
  DELETE FROM toada.codigos_entrada
   WHERE id = NULLIF(p_antes->>'codigo_id', '')::uuid AND email = v_email AND para = 'responsavel' AND usado_em IS NULL;
  GET DIAGNOSTICS v_n = ROW_COUNT;
  RETURN v_n;
END
$fn$;
COMMENT ON FUNCTION toada.convite_nao_saiu(uuid, text, boolean, jsonb) IS 'Workflow 15: quando o e-mail do convite (ou da troca) não sai, o vínculo ou a troca volta ao que era antes deste convite, se nenhum outro saiu depois (o que nasceu nele sai), e o código dele sai; o endereço recusado conta no limite do dia (DEC-137, DEC-213).';

-- V12: o vínculo, como no sql/011, e a troca que espera (o e-mail novo escondido e quando o convite saiu).
CREATE OR REPLACE FUNCTION toada.meu_responsavel(p_pessoa uuid)
RETURNS jsonb
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT coalesce(
    (SELECT jsonb_build_object('ok', true, 'estado', v.estado, 'email', toada.email_mascarado(v.email_convidado),
                               'convidado_em', v.convidado_em, 'confirmado_em', v.confirmado_em,
                               'ajustes', CASE WHEN v.estado = 'confirmado' THEN toada.ajustes_vinculo(v.configuracoes) END,
                               'troca', (SELECT jsonb_build_object('email', toada.email_mascarado(t.email_convidado), 'convidado_em', t.convidado_em)
                                           FROM toada.vinculos t WHERE t.adolescente_id = p_pessoa AND t.estado = 'trocando'))
       FROM toada.vinculos v WHERE v.adolescente_id = p_pessoa AND v.estado IN ('convidado', 'confirmado')),
    jsonb_build_object('ok', true, 'estado', 'nenhum'));
$fn$;
COMMENT ON FUNCTION toada.meu_responsavel(uuid) IS 'Workflow 15: o vínculo do adolescente para V12 (o estado, o e-mail escondido, as datas, depois de confirmado os ajustes do responsável, DEC-140, e a troca que espera, com o e-mail novo escondido, DEC-213).';

-- ---------------------------------------------------------------------------------------------------------------
-- 3. A pessoa do e-mail novo pede o código, entra e vê a área (R, R1): a troca conta como um convite
-- ---------------------------------------------------------------------------------------------------------------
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
                  WHERE (v.estado IN ('convidado', 'trocando') AND v.email_convidado = v_email)
                     OR (v.estado = 'confirmado' AND r.email = v_email)) THEN
    RETURN jsonb_build_object('ok', true, 'enviar', false);
  END IF;
  -- O limite e o bloqueio do e-mail também não aparecem: responder diferente diria que o e-mail tem vínculo.
  v_r := toada.pedir_codigo(v_email, 'responsavel');
  IF NOT (v_r->>'ok')::boolean THEN RETURN jsonb_build_object('ok', true, 'enviar', false); END IF;
  RETURN v_r || jsonb_build_object('enviar', true);
END
$fn$;
COMMENT ON FUNCTION toada.pedir_codigo_responsavel(text) IS 'Workflow 15: o código para o responsável entrar, só quando o e-mail tem um vínculo vivo ou uma troca esperando (DEC-213); sem vínculo, nada sai e a resposta é a mesma.';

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
  -- Uma recusa só para errado, vencido e bloqueado: sem vínculo nunca há código, e motivos diferentes diriam quem é
  -- responsável (DEC-137).
  v_res := toada.conferir_codigo(v_email, 'responsavel', p_codigo);
  IF v_res <> 'certo' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'codigo_invalido'); END IF;

  -- Sem vínculo vivo nem troca para o e-mail (o convite mudou depois do código), nada fica guardado dele.
  IF NOT EXISTS (SELECT 1 FROM toada.vinculos v LEFT JOIN toada.responsaveis r ON r.id = v.responsavel_id
                  WHERE (v.estado IN ('convidado', 'trocando') AND v.email_convidado = v_email)
                     OR (v.estado = 'confirmado' AND r.email = v_email)) THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'sem_vinculo');
  END IF;
  INSERT INTO toada.responsaveis (email) VALUES (v_email)
  ON CONFLICT (email) DO UPDATE SET email = EXCLUDED.email RETURNING id INTO v_id;
  UPDATE toada.vinculos SET responsavel_id = v_id
   WHERE estado IN ('convidado', 'trocando') AND email_convidado = v_email AND responsavel_id IS DISTINCT FROM v_id;

  v_token := translate(rtrim(encode(decode(toada.aleatorio_hex(32), 'hex'), 'base64'), '='), '+/', '-_');
  INSERT INTO toada.sessoes (responsavel_id, hash_token, aparelho, vale_ate)
  VALUES (v_id, toada.hash_hex(v_token), NULLIF(left(trim(coalesce(p_aparelho, '')), 120), ''), now() + interval '365 days');
  RETURN jsonb_build_object('ok', true, 'token', v_token);
END
$fn$;
COMMENT ON FUNCTION toada.entrar_responsavel(text, text, text) IS 'Workflow 15: confere o código do responsável, liga a ele os convites e as trocas do e-mail (DEC-213) e cria a sessão da área do responsável (o token só sai daqui para o app).';

-- A área: a do sql/023, com a troca que espera esta pessoa mostrada como um convite (estado "convidado", sem os
-- consentimentos nem os ajustes do responsável de antes, que não são dela).
CREATE OR REPLACE FUNCTION toada.area_responsavel(p_resp uuid)
RETURNS jsonb
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT jsonb_build_object('ok', true, 'adolescentes', coalesce(jsonb_agg(jsonb_build_object(
           'vinculo_id', v.id, 'estado', CASE WHEN v.estado = 'trocando' THEN 'convidado' ELSE v.estado END,
           'troca', v.estado = 'trocando',
           'nome', coalesce(p.nome, v.nome_convite), 'idade', toada.idade(p.data_nascimento),
           'conta', p.estado, 'convidado_em', v.convidado_em, 'confirmado_em', v.confirmado_em,
           'consentimentos', CASE WHEN v.estado = 'confirmado' THEN toada.meus_consentimentos(p.id) END,
           'configuracoes', CASE WHEN v.estado = 'confirmado' THEN v.configuracoes END,
           'ajustes', CASE WHEN v.estado = 'confirmado' THEN toada.ajustes_vinculo(v.configuracoes) END,
           'pode_dar', CASE WHEN v.estado = 'confirmado' THEN
             coalesce((SELECT jsonb_agg(t ORDER BY t) FROM unnest(ARRAY['avisos', 'fotos', 'ia_fora_do_brasil', 'saude']) t
                        WHERE toada.responsavel_pode_dar(p_resp, p.id, t)), '[]'::jsonb) END,
           'tempo_semana', CASE WHEN v.estado = 'confirmado' THEN
             (SELECT jsonb_agg(jsonb_build_object('dia', d.dia,
                       'minutos', least(1440, (SELECT coalesce(sum(t.minutos), 0) FROM toada.tempo_uso t WHERE t.pessoa_id = p.id AND t.dia = d.dia))) ORDER BY d.dia)
                FROM (SELECT (now() AT TIME ZONE 'America/Sao_Paulo')::date - n AS dia FROM generate_series(0, 6) AS n) d) END,
           'apagar_em', CASE WHEN p.estado = 'excluindo' THEN
             (SELECT e.apagar_em FROM toada.exclusoes e WHERE e.pessoa_id = p.id AND e.desfeita_em IS NULL AND e.apagada_em IS NULL
               ORDER BY e.pedida_em DESC LIMIT 1) END)
         ORDER BY v.convidado_em), '[]'::jsonb))
    FROM toada.vinculos v JOIN toada.pessoas p ON p.id = v.adolescente_id
   WHERE v.responsavel_id = p_resp AND v.estado IN ('convidado', 'confirmado', 'trocando')
     AND toada.faixa_etaria(p.data_nascimento) = '14-17';   -- fez 18: some da área já no dia, antes da limpeza
$fn$;
COMMENT ON FUNCTION toada.area_responsavel(uuid) IS 'Workflow 15: os adolescentes vinculados ao responsável, só o que a área mostra: o estado (a troca que espera por ele aparece como convite, DEC-213), os consentimentos (a IA fora do Brasil com as duas autorizações), o que ele pode dar de novo, os ajustes, a semana do tempo de uso (somando os aparelhos) e, com a conta sendo excluída, quando ela some (arvore.md, R a R5; DEC-137, DEC-140, DEC-145, DEC-179).';

-- O porteiro (sql/004) com a sessão de quem espera a troca: ela entra na área para confirmar.
CREATE OR REPLACE FUNCTION toada.porteiro(p_token text)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_s record;
  v_p record;
BEGIN
  IF p_token IS NULL OR p_token !~ '^[A-Za-z0-9_-]{43,128}$' THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'sem_sessao');
  END IF;
  SELECT s.id, s.pessoa_id, s.responsavel_id, s.ultimo_uso_em, s.vale_ate, s.encerrada_em INTO v_s
    FROM toada.sessoes s WHERE s.hash_token = encode(sha256(convert_to(p_token, 'UTF8')), 'hex');
  IF NOT FOUND OR v_s.encerrada_em IS NOT NULL THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'sem_sessao');
  END IF;
  IF v_s.vale_ate <= now() OR v_s.ultimo_uso_em <= now() - interval '90 days' THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'sessao_vencida');
  END IF;
  IF v_s.ultimo_uso_em < now() - interval '1 hour' THEN
    UPDATE toada.sessoes SET ultimo_uso_em = now() WHERE id = v_s.id;
  END IF;

  IF v_s.responsavel_id IS NOT NULL THEN
    -- O responsável só entra enquanto tem um vínculo vivo (convidado ou confirmado) ou uma troca esperando por ele.
    IF NOT EXISTS (SELECT 1 FROM toada.vinculos v WHERE v.responsavel_id = v_s.responsavel_id
                    AND v.estado IN ('convidado', 'confirmado', 'trocando')) THEN
      RETURN jsonb_build_object('ok', false, 'motivo', 'sem_vinculo');
    END IF;
    RETURN jsonb_build_object('ok', true, 'quem', 'responsavel', 'responsavel_id', v_s.responsavel_id);
  END IF;

  SELECT p.estado, toada.faixa_etaria(p.data_nascimento) AS faixa INTO v_p FROM toada.pessoas p WHERE p.id = v_s.pessoa_id;
  IF v_p.estado = 'excluindo' THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'conta_excluindo');
  END IF;
  IF v_p.faixa = 'menos_de_14' THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'menos_de_14');
  END IF;
  RETURN jsonb_build_object('ok', true, 'quem', 'pessoa', 'pessoa_id', v_s.pessoa_id, 'faixa_etaria', v_p.faixa,
                            'estado', v_p.estado);
END
$fn$;
COMMENT ON FUNCTION toada.porteiro(text) IS 'Workflow 03: confere o SHA-256 do token na tabela sessoes (90 dias sem uso, 365 no máximo, DEC-125) e devolve a pessoa ou o responsável (com vínculo vivo ou uma troca esperando por ele, DEC-213), com a faixa e o estado, ou a recusa.';

-- ---------------------------------------------------------------------------------------------------------------
-- 4. Confirmar (R1): o primeiro vínculo, como no sql/023, e a troca
-- ---------------------------------------------------------------------------------------------------------------
-- Na troca (DEC-208): o vínculo de antes é encerrado (o responsável de antes perde a área), os ajustes dele passam ao
-- novo (só deixam mais protegido), as autorizações que ele deu (saúde e fotos) deixam de valer, com um registro, e as
-- do novo entram; a IA fora do Brasil já é só do responsável do vínculo confirmado, desde a confirmação (sql/023). O
-- que o adolescente retirou continua retirado. A resposta leva "aviso_troca" (o e-mail antigo e o nome), que o
-- workflow 15 usa para o aviso e tira da resposta ao app.
CREATE OR REPLACE FUNCTION toada.confirmar_vinculo(p_resp uuid, p_vinculo uuid, p_saude boolean, p_fotos boolean, p_versao text,
                                                   p_ia boolean, p_versao_ia text)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_v    record;
  v_a    record;
  v_c    record;
  v_aviso jsonb;
  -- O que o próprio adolescente retirou, lido antes de qualquer registro novo: só ele dá de novo (DEC-145).
  v_tirou_saude boolean;
  v_tirou_fotos boolean;
  v_t    timestamptz := clock_timestamp();
BEGIN
  SELECT v.id, v.adolescente_id, v.nome_convite, v.estado, toada.faixa_etaria(p.data_nascimento) AS faixa, p.estado AS conta, p.nome INTO v_v
    FROM toada.vinculos v JOIN toada.pessoas p ON p.id = v.adolescente_id
   WHERE v.id = p_vinculo AND v.responsavel_id = p_resp AND v.estado IN ('convidado', 'trocando') FOR UPDATE OF v, p;
  -- Com a exclusão em andamento, nada muda, nem a troca (DEC-208).
  IF NOT FOUND OR v_v.conta = 'excluindo' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_vinculo'); END IF;
  IF v_v.faixa <> '14-17' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'fez_18'); END IF;
  IF p_saude IS NOT TRUE THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_autorizacao'); END IF;
  IF p_versao IS NULL OR p_versao !~ '^[a-z0-9][a-z0-9._-]{0,39}$' THEN RETURN jsonb_build_object('ok', false, 'motivo', 'versao_invalida'); END IF;
  IF p_ia IS TRUE AND (p_versao_ia IS NULL OR p_versao_ia !~ '^[a-z0-9][a-z0-9._-]{0,39}$') THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'versao_invalida');
  END IF;

  v_tirou_saude := toada.adolescente_retirou(v_v.adolescente_id, 'saude');
  v_tirou_fotos := toada.adolescente_retirou(v_v.adolescente_id, 'fotos');

  IF v_v.estado = 'trocando' THEN
    SELECT v.id, v.responsavel_id, v.configuracoes, r.email INTO v_a
      FROM toada.vinculos v LEFT JOIN toada.responsaveis r ON r.id = v.responsavel_id
     WHERE v.adolescente_id = v_v.adolescente_id AND v.estado = 'confirmado' FOR UPDATE OF v;
    IF FOUND THEN
      -- O vínculo de antes acaba agora (o gatilho troca_sem_vinculo passa esta troca a "convidado", e ela é confirmada
      -- logo abaixo); os ajustes dele ficam.
      UPDATE toada.vinculos SET estado = 'encerrado', encerrado_em = now() WHERE id = v_a.id;
      UPDATE toada.vinculos SET configuracoes = v_a.configuracoes WHERE id = v_v.id;
      -- As autorizações que o de antes deu deixam de valer: vale o mais protetivo até o novo dar as dele. Conta o
      -- último registro de responsável de cada tipo, mesmo que o adolescente tenha registrado algo depois (deu as
      -- fotos dele, por exemplo). Só quando a última palavra é a retirada do próprio adolescente nada é gravado: ela
      -- já fechou o que o responsável deu, e um registro depois dela tiraria dele o "só ele dá de novo" (DEC-145).
      FOR v_c IN SELECT DISTINCT ON (c.tipo) c.tipo, c.dado FROM toada.consentimentos c
                  WHERE c.pessoa_id = v_v.adolescente_id AND c.tipo IN ('saude', 'fotos') AND c.por = 'responsavel'
                  ORDER BY c.tipo, c.registrado_em DESC, c.id
      LOOP
        IF v_c.dado AND NOT (CASE v_c.tipo WHEN 'saude' THEN v_tirou_saude ELSE v_tirou_fotos END) THEN
          INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, por, responsavel_id, registrado_em)
          VALUES (v_v.adolescente_id, v_c.tipo, false, 'troca-de-responsavel', 'responsavel', v_a.responsavel_id, v_t);
        END IF;
      END LOOP;
      IF v_a.email IS NOT NULL THEN
        v_aviso := jsonb_build_object('email', v_a.email, 'nome', coalesce(toada.primeiro_nome(v_v.nome), v_v.nome_convite));
      END IF;
    END IF;
    -- As autorizações do novo vêm depois do registro acima.
    v_t := clock_timestamp();
  END IF;

  -- A autorização que o responsável aceitou fica no vínculo, sempre (DEC-091, DEC-145).
  UPDATE toada.vinculos SET estado = 'confirmado', confirmado_em = now(), autorizacao_saude_versao = p_versao, autorizacao_saude_em = v_t
   WHERE id = v_v.id;
  UPDATE toada.pessoas SET estado = 'ativa', nome = coalesce(nome, v_v.nome_convite), atualizada_em = now()
   WHERE id = v_v.adolescente_id AND estado = 'aguardando_responsavel';
  -- A saúde e as fotos que o próprio adolescente retirou continuam desligadas até ele dar de novo (Q-199, DEC-145).
  IF NOT v_tirou_saude THEN
    INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, por, responsavel_id, registrado_em)
    VALUES (v_v.adolescente_id, 'saude', true, p_versao, 'responsavel', p_resp, v_t);
  END IF;
  IF p_fotos IS TRUE AND NOT v_tirou_fotos THEN
    INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, por, responsavel_id, registrado_em)
    VALUES (v_v.adolescente_id, 'fotos', true, p_versao, 'responsavel', p_resp, v_t);
  END IF;
  -- A IA fora do Brasil do responsável, a trilha dele (DEC-167, DEC-179): o registro é da hora da confirmação, então
  -- vale para este vínculo e nunca para um de antes.
  IF p_ia IS TRUE THEN
    INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, por, responsavel_id, registrado_em)
    VALUES (v_v.adolescente_id, 'ia_fora_do_brasil', true, p_versao_ia, 'responsavel', p_resp, v_t);
  END IF;
  -- A conferência da idade: por enquanto, a data que o adolescente declarou, e o método fica para a Q-064.
  INSERT INTO toada.afericoes_idade (vinculo_id, metodo, resultado) VALUES (v_v.id, 'autodeclaracao', 'pendente');
  RETURN toada.area_responsavel(p_resp) || CASE WHEN v_aviso IS NULL THEN '{}'::jsonb ELSE jsonb_build_object('aviso_troca', v_aviso) END;
END
$fn$;
COMMENT ON FUNCTION toada.confirmar_vinculo(uuid, uuid, boolean, boolean, text, boolean, text) IS 'Workflow 15: o responsável confirma o vínculo, ou a troca, com a autorização dos dados de saúde (obrigatória), a das fotos e a da IA fora do Brasil (as duas opcionais), registradas; a conta do adolescente abre. Na troca, o vínculo de antes acaba, os ajustes ficam, as autorizações do de antes deixam de valer e a resposta leva o aviso_troca para o e-mail antigo. O que o adolescente retirou continua desligado (DEC-091, DEC-137, DEC-145, DEC-167, DEC-179, DEC-208, DEC-213).';

-- ---------------------------------------------------------------------------------------------------------------
-- 5. A limpeza de todo dia (workflow 02): a do sql/026, com a troca aos 18 e o responsável que espera a troca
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
  v_90       integer := 0;
  v_tempo    integer;
  v_admin    integer := 0;
  v_acesso   integer := 0;
  v_barras   integer;
  v_n        integer;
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
  -- A troca que esperava acaba junto (DEC-213).
  UPDATE toada.vinculos v SET estado = 'encerrado', encerrado_em = now()
    FROM toada.pessoas p
   WHERE p.id = v.adolescente_id AND v.estado IN ('convidado', 'confirmado', 'trocando') AND toada.faixa_etaria(p.data_nascimento) = '18+';
  GET DIAGNOSTICS v_18 = ROW_COUNT;
  UPDATE toada.pessoas SET estado = 'ativa', atualizada_em = now()
   WHERE estado = 'aguardando_responsavel' AND toada.faixa_etaria(data_nascimento) = '18+';

  -- 90 dias sem responsável (DEC-140): a conta nova que nunca teve a confirmação e a do vínculo encerrado. Os dados
  -- ficaram guardados, sem uso pela Dani, até aqui.
  FOR v_e IN SELECT p.id FROM toada.pessoas p
              WHERE p.estado = 'aguardando_responsavel' AND toada.faixa_etaria(p.data_nascimento) = '14-17'
                AND p.aguardando_desde <= now() - interval '90 days'
                AND p.aviso_sem_responsavel = 7 AND p.aviso_sem_responsavel_em <= now() - interval '7 days'
              ORDER BY p.aguardando_desde LIMIT 500
  LOOP
    -- Confere de novo na hora de apagar: um responsável que confirmou agora mesmo salva a conta.
    DELETE FROM toada.pessoas
     WHERE id = v_e.id AND estado = 'aguardando_responsavel' AND aguardando_desde <= now() - interval '90 days'
       AND aviso_sem_responsavel = 7 AND aviso_sem_responsavel_em <= now() - interval '7 days';
    IF FOUND THEN
      INSERT INTO toada.exclusoes (pessoa_id, pedida_por, apagar_em, apagada_em) VALUES (v_e.id, 'sem_responsavel', now(), now());
      v_90 := v_90 + 1;
    END IF;
  END LOOP;

  -- O responsável que ficou sem vínculo vivo há mais de 1 dia (o adolescente saiu, fez 18, recusou ou ele encerrou,
  -- ou a troca valeu): o e-mail de um terceiro não fica sem finalidade. Quem espera uma troca fica (DEC-213). As sessões dele saem em cascata.
  DELETE FROM toada.responsaveis r
   WHERE r.criado_em < now() - interval '1 day'
     AND NOT EXISTS (SELECT 1 FROM toada.vinculos v WHERE v.responsavel_id = r.id
                      AND (v.estado IN ('convidado', 'confirmado', 'trocando') OR v.encerrado_em > now() - interval '1 day'));
  GET DIAGNOSTICS v_resp = ROW_COUNT;

  -- O tempo de uso guarda só os últimos 14 dias (DEC-145, Q-198): R4 mostra 7, e o resto sai.
  DELETE FROM toada.tempo_uso WHERE dia < (now() AT TIME ZONE 'America/Sao_Paulo')::date - 13;
  GET DIAGNOSTICS v_tempo = ROW_COUNT;

  -- As tentativas por rede depois de 24 horas (DEC-129): o resumo da rede não fica mais que isso.
  DELETE FROM toada.tentativas_ip WHERE criado_em < now() - interval '24 hours';
  GET DIAGNOSTICS v_ip = ROW_COUNT;

  -- O administrador (DEC-147): os códigos depois de 1 dia, as tentativas depois de 24 horas, as sessões 30 dias depois
  -- de acabarem, os aparelhos 30 dias depois de deixarem de valer e o registro depois de 12 meses.
  DELETE FROM toada.admin_codigos WHERE criado_em < now() - interval '1 day';
  GET DIAGNOSTICS v_n = ROW_COUNT; v_admin := v_admin + v_n;
  DELETE FROM toada.admin_tentativas WHERE criado_em < now() - interval '24 hours';
  GET DIAGNOSTICS v_n = ROW_COUNT; v_admin := v_admin + v_n;
  DELETE FROM toada.admin_sessoes
   WHERE coalesce(encerrada_em, least(criada_em + interval '8 hours', ultimo_uso_em + interval '30 minutes')) < now() - interval '30 days';
  GET DIAGNOSTICS v_n = ROW_COUNT; v_admin := v_admin + v_n;
  DELETE FROM toada.admin_lembrancas
   WHERE coalesce(esquecida_em, least(criada_em + interval '90 days', ultimo_uso_em + interval '30 days')) < now() - interval '30 days';
  GET DIAGNOSTICS v_n = ROW_COUNT; v_admin := v_admin + v_n;
  DELETE FROM toada.admin_registro WHERE em < now() - interval '12 months';
  GET DIAGNOSTICS v_n = ROW_COUNT; v_admin := v_admin + v_n;

  -- Os pedidos de acesso (DEC-150, acesso.md): o não confirmado depois de 24 horas, o aceito sem conta depois de 90
  -- dias e o recusado (só o resumo do e-mail) depois de 30 dias. O esperando fica até o Jean responder.
  DELETE FROM toada.pedidos_acesso
   WHERE (estado = 'nao_confirmado' AND pedido_em < now() - interval '24 hours')
      OR (estado = 'aceito' AND decidido_em < now() - interval '90 days')
      OR (estado = 'recusado' AND decidido_em < now() - interval '30 days');
  GET DIAGNOSTICS v_acesso = ROW_COUNT;
  DELETE FROM toada.acesso_envios WHERE em < now() - interval '24 hours';
  GET DIAGNOSTICS v_n = ROW_COUNT; v_acesso := v_acesso + v_n;

  -- Os códigos de barras sem produto, 7 dias depois da última leitura (sql/026, workflow 32 do PR 21b).
  DELETE FROM toada.codigos_sem_produto WHERE ultimo_em < now() - interval '7 days';
  GET DIAGNOSTICS v_barras = ROW_COUNT;

  PERFORM toada.marcar_rodada(2::smallint);
  RETURN jsonb_build_object('apagados', jsonb_build_object('codigos', v_codigos, 'sessoes', v_sessoes, 'contas', v_contas, 'responsaveis', v_resp,
                                                           'tentativas_ip', v_ip, 'sem_responsavel', v_90, 'tempo_uso', v_tempo,
                                                           'administrador', v_admin, 'pedidos_acesso', v_acesso, 'codigos_sem_produto', v_barras),
                            'vinculos_aos_18', v_18);
END
$fn$;
COMMENT ON FUNCTION toada.limpeza_diaria() IS 'Workflow 02: a limpeza diária. Códigos de entrada depois de 1 dia, sessões encerradas ou vencidas depois de 30 dias, as contas excluídas depois dos 7 dias, o vínculo e a troca de quem fez 18 (DEC-137, DEC-213), as contas 90 dias sem responsável (DEC-140), o responsável sem vínculo vivo nem troca esperando (DEC-030, DEC-125, DEC-213), o tempo de uso depois de 14 dias (DEC-145), as tentativas por rede depois de 24 horas (DEC-129), o que é do administrador (DEC-147), os pedidos de acesso vencidos (DEC-150) e os códigos de barras sem produto depois de 7 dias (DEC-182). Devolve só contagens.';

-- ---------------------------------------------------------------------------------------------------------------
-- 6. Permissões: só o dono (toada_n8n) usa
-- ---------------------------------------------------------------------------------------------------------------
REVOKE ALL ON FUNCTION toada.troca_sem_vinculo(), toada.convidar_responsavel(uuid, text, text), toada.convite_nao_saiu(uuid, text, boolean, jsonb),
  toada.meu_responsavel(uuid), toada.pedir_codigo_responsavel(text), toada.entrar_responsavel(text, text, text), toada.area_responsavel(uuid),
  toada.porteiro(text), toada.confirmar_vinculo(uuid, uuid, boolean, boolean, text, boolean, text), toada.limpeza_diaria() FROM PUBLIC;
