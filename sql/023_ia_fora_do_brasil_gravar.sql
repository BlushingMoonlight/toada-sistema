-- 023_ia_fora_do_brasil_gravar.sql — A gravação da IA fora do Brasil: o passo 3b, a V10, a R1 e a R3 (DEC-179).
-- O que é: o que faltava para a porta da IA (sql/019 e sql/020) abrir. A pessoa grava o consentimento do art. 33, VIII
--   (o tipo ia_fora_do_brasil, DEC-167) no começo, pelo passo 3b (a toada.salvar_perfil, com a chave
--   consentimento_ia_fora_do_brasil), e dá ou retira em Você › Privacidade e dados (a toada.mudar_consentimento). De 14 a
--   17, o responsável dá a dele na confirmação do vínculo (a toada.confirmar_vinculo, com uma caixa própria, separada da
--   dos dados de saúde) e retira ou dá de novo em Permissões e limites (a toada.mudar_consentimento_responsavel). As duas
--   autorizações são trilhas separadas: a do adolescente (por pessoa) e a do responsável do vínculo confirmado, dada
--   desde a confirmação (por responsavel, como a toada.pode_ir_a_ia lê). Uma nunca liga nem desliga a outra.
--   A V10 e a R3 mostram as duas (a toada.meus_consentimentos). O "Baixar meus dados" já leva todo registro de
--   consentimento, com quem deu (a toada.meus_dados do sql/022), e não muda.
-- Quem usa: o workflow 11 (POST /comeco), o 12 (POST /consentimentos e /consentimentos/mudar) e o 15 (POST
--   /responsavel/area, /responsavel/confirmar e /responsavel/permissao). O teste é o
--   testes/sql/ia_fora_do_brasil_gravar.sql (Action "Testar o SQL").
-- Pode rodar de novo: sim (CREATE OR REPLACE; a confirmar_vinculo de 5 parâmetros sai por DROP FUNCTION IF EXISTS).
-- Esquema: toada. Dono: toada_n8n. Cada mudança é um registro novo, com a versão do texto lido; nada se apaga (DEC-135).
-- Sem BEGIN/COMMIT: o arquivo inteiro já roda numa transação.

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '60s';

-- ---------------------------------------------------------------------------------------------------------------
-- 1. As duas autorizações, cada uma na sua trilha
-- ---------------------------------------------------------------------------------------------------------------
-- A da própria pessoa: o último registro dela mesma (por pessoa). Vazio: nunca deu ("Agora não" no 3b).
CREATE OR REPLACE FUNCTION toada.ia_da_pessoa(p_pessoa uuid)
RETURNS TABLE (dado boolean, versao_texto text, registrado_em timestamptz)
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT c.dado, c.versao_texto, c.registrado_em FROM toada.consentimentos c
   WHERE c.pessoa_id = p_pessoa AND c.tipo = 'ia_fora_do_brasil' AND c.por = 'pessoa'
   ORDER BY c.registrado_em DESC, c.id DESC LIMIT 1;
$fn$;
COMMENT ON FUNCTION toada.ia_da_pessoa(uuid) IS 'A IA fora do Brasil da própria pessoa (o passo 3b e a V10): o último registro dela, por pessoa. Vazio quando ela nunca deu (DEC-167, DEC-179).';

-- A do responsável (de 14 a 17): o último registro do responsável do vínculo confirmado, desde a confirmação, a mesma
-- leitura da toada.pode_ir_a_ia (sql/020). Sem vínculo confirmado, ou sem registro desde a confirmação: vazio (o
-- responsável novo autoriza de novo).
CREATE OR REPLACE FUNCTION toada.ia_do_responsavel(p_pessoa uuid)
RETURNS TABLE (dado boolean, versao_texto text, registrado_em timestamptz)
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT c.dado, c.versao_texto, c.registrado_em
    FROM (SELECT v.responsavel_id, v.confirmado_em FROM toada.vinculos v
           WHERE v.adolescente_id = p_pessoa AND v.estado = 'confirmado' ORDER BY v.confirmado_em DESC LIMIT 1) v
    JOIN toada.consentimentos c ON c.pessoa_id = p_pessoa AND c.tipo = 'ia_fora_do_brasil' AND c.por = 'responsavel'
                               AND c.responsavel_id = v.responsavel_id AND c.registrado_em >= v.confirmado_em
   ORDER BY c.registrado_em DESC, c.id DESC LIMIT 1;
$fn$;
COMMENT ON FUNCTION toada.ia_do_responsavel(uuid) IS 'De 14 a 17: a IA fora do Brasil do responsável do vínculo confirmado, o último registro dele desde a confirmação (a mesma leitura da toada.pode_ir_a_ia). Vazio sem vínculo confirmado ou quando ele ainda não deu (DEC-167, DEC-179).';

-- ---------------------------------------------------------------------------------------------------------------
-- 2. O que vale agora, para a V10 e a R3 (workflows 12 e 15)
-- ---------------------------------------------------------------------------------------------------------------
-- O de antes (sql/009), um por tipo; a IA fora do Brasil sai das duas trilhas: o "dado" é o da própria pessoa (falso
-- quando ela nunca deu), e, de 14 a 17, o "responsavel" diz o do responsável do vínculo confirmado. A linha aparece
-- quando um dos dois já registrou algo; sem nada, a tela mostra a permissão ainda não dada.
CREATE OR REPLACE FUNCTION toada.meus_consentimentos(p_pessoa uuid)
RETURNS jsonb
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT coalesce(jsonb_agg(x.j ORDER BY x.tipo), '[]'::jsonb) FROM (
    SELECT c.tipo, jsonb_build_object('tipo', c.tipo, 'dado', c.dado, 'versao_texto', c.versao_texto, 'por', c.por,
                                      'registrado_em', c.registrado_em) AS j
      FROM toada.consentimentos_atuais c WHERE c.pessoa_id = p_pessoa AND c.tipo <> 'ia_fora_do_brasil'
    UNION ALL
    SELECT 'ia_fora_do_brasil', jsonb_build_object('tipo', 'ia_fora_do_brasil', 'dado', coalesce(e.dado, false),
                                      'versao_texto', e.versao_texto, 'por', 'pessoa', 'registrado_em', e.registrado_em)
           || CASE WHEN toada.faixa_etaria(p.data_nascimento) = '14-17' THEN
                jsonb_build_object('responsavel', jsonb_build_object('dado', coalesce(r.dado, false), 'versao_texto', r.versao_texto,
                                                                     'registrado_em', r.registrado_em))
              ELSE '{}'::jsonb END
      FROM toada.pessoas p
      LEFT JOIN LATERAL (SELECT * FROM toada.ia_da_pessoa(p.id)) e ON true
      LEFT JOIN LATERAL (SELECT * FROM toada.ia_do_responsavel(p.id)) r ON true
     WHERE p.id = p_pessoa
       AND EXISTS (SELECT 1 FROM toada.consentimentos c WHERE c.pessoa_id = p.id AND c.tipo = 'ia_fora_do_brasil')
  ) x;
$fn$;
COMMENT ON FUNCTION toada.meus_consentimentos(uuid) IS 'Workflows 12 e 15: o que vale agora, um por tipo, para Privacidade e dados e para Permissões e limites. A IA fora do Brasil traz a autorização da própria pessoa e, de 14 a 17, a do responsável do vínculo confirmado, separadas (DEC-167, DEC-179).';

-- ---------------------------------------------------------------------------------------------------------------
-- 3. A pessoa dá e retira (workflow 12; V10)
-- ---------------------------------------------------------------------------------------------------------------
-- O de antes (sql/009), mais o tipo novo. A IA fora do Brasil é só a trilha da própria pessoa: ela dá e retira a dela
-- sempre (inclusive de 14 a 17, com a conta esperando o responsável), e nada do que o responsável fez muda isso; o
-- responsável retirar a dele fecha a Dani pela trilha dele, sem tocar nesta. Dar pede a versão do texto lido (o do 3b).
CREATE OR REPLACE FUNCTION toada.mudar_consentimento(p_pessoa uuid, p_tipo text, p_dado boolean, p_versao text)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_faixa  text;
  v_atual  record;
  v_versao text := p_versao;
  v_tem    boolean;
BEGIN
  SELECT toada.faixa_etaria(p.data_nascimento) INTO v_faixa FROM toada.pessoas p WHERE p.id = p_pessoa AND p.estado <> 'excluindo'
     FOR UPDATE;
  IF v_faixa IS NULL THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_conta'); END IF;
  IF p_tipo IS NULL OR p_tipo NOT IN ('saude', 'avisos', 'fotos', 'integracao', 'bioimpedancia_ia', 'exames', 'relogio_polar', 'relogio_zepp',
                                      'ia_fora_do_brasil')
     OR p_dado IS NULL THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'tipo_invalido');
  END IF;
  -- Menos de 14, a IA fora do Brasil nunca (a conta nem existe nessa faixa; a trava fica aqui também).
  IF p_tipo = 'ia_fora_do_brasil' AND v_faixa NOT IN ('18+', '14-17') THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'sem_conta');
  END IF;

  IF p_tipo = 'ia_fora_do_brasil' THEN
    SELECT e.dado, e.versao_texto, 'pessoa'::text AS por INTO v_atual FROM toada.ia_da_pessoa(p_pessoa) e;
  ELSE
    SELECT c.dado, c.versao_texto, c.por INTO v_atual FROM toada.consentimentos_atuais c WHERE c.pessoa_id = p_pessoa AND c.tipo = p_tipo;
  END IF;
  v_tem := FOUND;
  IF p_dado THEN
    IF v_versao IS NULL OR v_versao !~ '^[a-z0-9][a-z0-9._-]{0,39}$' THEN
      RETURN jsonb_build_object('ok', false, 'motivo', 'versao_invalida');
    END IF;
    IF v_faixa = '14-17' AND v_tem AND NOT v_atual.dado AND v_atual.por = 'responsavel' THEN
      RETURN jsonb_build_object('ok', false, 'motivo', 'responsavel_retirou');
    END IF;
  ELSE
    -- Retirar o que já não vale não grava nada; a versão é a do texto que estava valendo.
    IF NOT v_tem OR NOT v_atual.dado THEN
      RETURN jsonb_build_object('ok', true, 'consentimentos', toada.meus_consentimentos(p_pessoa));
    END IF;
    v_versao := v_atual.versao_texto;
  END IF;
  -- Dar de novo o mesmo, na mesma versão, também não grava.
  IF NOT (v_tem AND v_atual.dado = p_dado AND v_atual.versao_texto = v_versao) THEN
    -- A hora do relógio, não a da transação: dois registros no mesmo pedido nunca empatam (consentimentos_atuais).
    INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, por, registrado_em)
    VALUES (p_pessoa, p_tipo, p_dado, v_versao, 'pessoa', clock_timestamp());
  END IF;
  RETURN jsonb_build_object('ok', true, 'consentimentos', toada.meus_consentimentos(p_pessoa));
END
$fn$;
COMMENT ON FUNCTION toada.mudar_consentimento(uuid, text, boolean, text) IS 'Workflow 12: a pessoa dá ou retira um consentimento, com a versão do texto; um registro novo por mudança, sem apagar os anteriores. Todos se retiram, inclusive o dos dados de saúde; de 14 a 17, o que o responsável retirou só ele dá de novo (DEC-035, DEC-135). A IA fora do Brasil é a trilha da própria pessoa: ela dá e retira a dela sempre (DEC-167, DEC-179).';

-- ---------------------------------------------------------------------------------------------------------------
-- 4. O começo grava o passo 3b (workflow 11)
-- ---------------------------------------------------------------------------------------------------------------
-- A salvar_perfil do sql/007, com a chave consentimento_ia_fora_do_brasil { versao }; o resto fica igual.
CREATE OR REPLACE FUNCTION toada.salvar_perfil(p_pessoa uuid, p_dados jsonb, p_origem text)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_p     record;
  v_d     jsonb := coalesce(p_dados, '{}'::jsonb);
  v_c     jsonb;
  v_s     jsonb;
  v_o     jsonb;
  v_mod   text[];
  v_e     jsonb;
  v_peso  numeric;
BEGIN
  IF p_origem NOT IN ('comeco', 'correcao') OR p_origem IS NULL THEN RAISE EXCEPTION 'origem inválida'; END IF;
  IF jsonb_typeof(v_d) <> 'object'
     OR (v_d ? 'corpo' AND jsonb_typeof(v_d -> 'corpo') <> 'object')
     OR (v_d ? 'objetivos' AND (jsonb_typeof(v_d -> 'objetivos') <> 'object' OR jsonb_typeof(v_d -> 'objetivos' -> 'modalidades') IS DISTINCT FROM 'array'))
     OR (v_d ? 'saude' AND jsonb_typeof(v_d -> 'saude') <> 'object')
     OR (v_d ? 'consentimento_saude' AND jsonb_typeof(v_d -> 'consentimento_saude') <> 'object')
     OR (v_d ? 'consentimento_ia_fora_do_brasil' AND jsonb_typeof(v_d -> 'consentimento_ia_fora_do_brasil') <> 'object') THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'dado_invalido');
  END IF;
  SELECT p.id, p.estado, toada.faixa_etaria(p.data_nascimento) AS faixa INTO v_p FROM toada.pessoas p WHERE p.id = p_pessoa FOR UPDATE;
  IF NOT FOUND OR v_p.estado = 'excluindo' OR v_p.faixa = 'menos_de_14' THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'sem_conta');
  END IF;
  -- De 14 a 17, nada sobe antes de o responsável confirmar (entrada.md, DEC-035): fica no aparelho.
  IF v_p.estado = 'aguardando_responsavel' THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'aguardando_responsavel');
  END IF;

  -- Quem mudou, para o histórico (toada.guardar_historico): vale só nesta transação.
  PERFORM set_config('toada.origem', p_origem, true);

  BEGIN
    -- O consentimento de saúde (passo 3): vem no começo, e sem ele nenhum dado de saúde é gravado.
    IF v_d ? 'consentimento_saude' THEN
      IF NOT (v_d -> 'consentimento_saude' ? 'versao') OR length(coalesce(v_d -> 'consentimento_saude' ->> 'versao', '')) NOT BETWEEN 1 AND 40 THEN
        RAISE EXCEPTION 'dado_invalido' USING ERRCODE = 'TD001';
      END IF;
      IF NOT EXISTS (SELECT 1 FROM toada.consentimentos_atuais a WHERE a.pessoa_id = p_pessoa AND a.tipo = 'saude' AND a.dado
                       AND a.versao_texto = v_d -> 'consentimento_saude' ->> 'versao') THEN
        INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto) VALUES (p_pessoa, 'saude', true, v_d -> 'consentimento_saude' ->> 'versao');
      END IF;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM toada.consentimentos_atuais a WHERE a.pessoa_id = p_pessoa AND a.tipo = 'saude' AND a.dado) THEN
      RAISE EXCEPTION 'sem_consentimento' USING ERRCODE = 'TD001';
    END IF;

    -- A IA fora do Brasil (o passo 3b, DEC-167, DEC-179): só o "deu" vem; o "Agora não" não manda a chave e não grava
    -- nada. Grava só se a pessoa ainda não tem registro próprio desse tipo: depois do começo, dar e retirar são em V10
    -- (o começo de 14 a 17, que sobe só depois de o responsável confirmar, nunca desfaz uma retirada feita antes em V10).
    IF v_d ? 'consentimento_ia_fora_do_brasil' THEN
      IF coalesce(v_d -> 'consentimento_ia_fora_do_brasil' ->> 'versao', '') !~ '^[a-z0-9][a-z0-9._-]{0,39}$' THEN
        RAISE EXCEPTION 'dado_invalido' USING ERRCODE = 'TD001';
      END IF;
      IF NOT EXISTS (SELECT 1 FROM toada.consentimentos a WHERE a.pessoa_id = p_pessoa AND a.tipo = 'ia_fora_do_brasil' AND a.por = 'pessoa') THEN
        INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, por, registrado_em)
        VALUES (p_pessoa, 'ia_fora_do_brasil', true, v_d -> 'consentimento_ia_fora_do_brasil' ->> 'versao', 'pessoa', clock_timestamp());
      END IF;
    END IF;

    IF v_d ? 'nome' THEN
      IF length(trim(coalesce(v_d ->> 'nome', ''))) NOT BETWEEN 1 AND 60 THEN RAISE EXCEPTION 'dado_invalido' USING ERRCODE = 'TD001'; END IF;
      UPDATE toada.pessoas SET nome = trim(v_d ->> 'nome'), atualizada_em = now() WHERE id = p_pessoa;
    END IF;
    IF v_d ? 'rotina_trabalho' THEN
      UPDATE toada.pessoas SET rotina_trabalho = v_d ->> 'rotina_trabalho', atualizada_em = now() WHERE id = p_pessoa;
    END IF;

    -- O corpo (passo 10). O peso é opcional ("não sei agora").
    IF v_d ? 'corpo' THEN
      v_c := v_d -> 'corpo';
      INSERT INTO toada.corpo (pessoa_id, sexo_calculo, altura_cm, altura_em)
      VALUES (p_pessoa, v_c ->> 'sexo_calculo', (v_c ->> 'altura_cm')::numeric, CASE WHEN v_c ? 'altura_cm' THEN now() END)
      ON CONFLICT (pessoa_id) DO UPDATE SET
        sexo_calculo = CASE WHEN v_c ? 'sexo_calculo' THEN EXCLUDED.sexo_calculo ELSE toada.corpo.sexo_calculo END,
        altura_cm    = CASE WHEN v_c ? 'altura_cm' THEN EXCLUDED.altura_cm ELSE toada.corpo.altura_cm END,
        altura_em    = CASE WHEN v_c ? 'altura_cm' THEN now() ELSE toada.corpo.altura_em END,
        atualizado_em = now();
      IF v_c ? 'peso_kg' AND v_c ->> 'peso_kg' IS NOT NULL THEN
        v_peso := (v_c ->> 'peso_kg')::numeric;
        INSERT INTO toada.pesagens (pessoa_id, peso_kg) VALUES (p_pessoa, v_peso);
      END IF;
    END IF;

    -- O objetivo, as modalidades, onde treina e os dias (passos 5, 6, 8 e 9).
    IF v_d ? 'objetivos' THEN
      v_o := v_d -> 'objetivos';
      -- O peso-alvo e o ritmo de perda só existem com perder gordura: mandados com outro objetivo, é pedido errado.
      IF (v_o ->> 'objetivo') IS DISTINCT FROM 'perder_gordura' AND (v_o ->> 'peso_alvo_kg' IS NOT NULL OR v_o ->> 'ritmo_objetivo' IS NOT NULL) THEN
        RAISE EXCEPTION 'dado_invalido' USING ERRCODE = 'TD001';
      END IF;
      SELECT coalesce(array_agg(DISTINCT x ORDER BY x), '{}') INTO v_mod FROM jsonb_array_elements_text(coalesce(v_o -> 'modalidades', '[]')) x;
      INSERT INTO toada.objetivos (pessoa_id, objetivo, modalidades, local_treino, dias_treino, peso_alvo_kg, ritmo_objetivo)
      VALUES (p_pessoa, v_o ->> 'objetivo', v_mod, v_o ->> 'local_treino', (v_o ->> 'dias_treino')::smallint,
              (v_o ->> 'peso_alvo_kg')::numeric, v_o ->> 'ritmo_objetivo')
      ON CONFLICT (pessoa_id) DO UPDATE SET
        objetivo = EXCLUDED.objetivo, modalidades = EXCLUDED.modalidades, local_treino = EXCLUDED.local_treino,
        dias_treino = EXCLUDED.dias_treino,
        peso_alvo_kg = CASE WHEN v_o ? 'peso_alvo_kg' THEN EXCLUDED.peso_alvo_kg ELSE toada.objetivos.peso_alvo_kg END,
        ritmo_objetivo = CASE WHEN v_o ? 'ritmo_objetivo' THEN EXCLUDED.ritmo_objetivo ELSE toada.objetivos.ritmo_objetivo END;
      -- Quem deixa de perder gordura: o peso-alvo e o ritmo de perda saem junto.
      UPDATE toada.objetivos SET peso_alvo_kg = NULL, ritmo_objetivo = NULL
       WHERE pessoa_id = p_pessoa AND objetivo <> 'perder_gordura' AND (peso_alvo_kg IS NOT NULL OR ritmo_objetivo IS NOT NULL);
      -- A experiência só das modalidades que ficaram (passo 7).
      DELETE FROM toada.experiencias WHERE pessoa_id = p_pessoa AND NOT (modalidade = ANY (v_mod));
    END IF;
    IF v_d ? 'experiencias' THEN
      IF jsonb_typeof(v_d -> 'experiencias') <> 'array' THEN RAISE EXCEPTION 'dado_invalido' USING ERRCODE = 'TD001'; END IF;
      FOR v_e IN SELECT * FROM jsonb_array_elements(v_d -> 'experiencias') LOOP
        IF jsonb_typeof(v_e) <> 'object' THEN RAISE EXCEPTION 'dado_invalido' USING ERRCODE = 'TD001'; END IF;
        IF NOT EXISTS (SELECT 1 FROM toada.objetivos o WHERE o.pessoa_id = p_pessoa AND (v_e ->> 'modalidade') = ANY (o.modalidades)) THEN
          RAISE EXCEPTION 'dado_invalido' USING ERRCODE = 'TD001';
        END IF;
        INSERT INTO toada.experiencias (pessoa_id, modalidade, experiencia, maior_treino_recente)
        VALUES (p_pessoa, v_e ->> 'modalidade', v_e ->> 'experiencia', v_e ->> 'maior_treino_recente')
        ON CONFLICT (pessoa_id, modalidade) DO UPDATE SET experiencia = EXCLUDED.experiencia,
          maior_treino_recente = EXCLUDED.maior_treino_recente, atualizada_em = now();
      END LOOP;
    END IF;

    -- A triagem, a gestação e o "Antes do déficit" (passos 12 e 13). A triagem vem inteira; o resto, se vier.
    IF v_d ? 'saude' THEN
      v_s := v_d -> 'saude';
      INSERT INTO toada.saude (pessoa_id, dor_peito, tontura_desmaio, problema_coracao, pressao_sem_controle, medico_evitar,
                               osso_articulacao, outra_cronica, remedio_cronico, doenca_renal, liberacao_medica, gestacao,
                               gestacao_data, diabetes_insulina, remedio_emagrecer, historico_ta)
      VALUES (p_pessoa, (v_s ->> 'dor_peito')::boolean, (v_s ->> 'tontura_desmaio')::boolean, (v_s ->> 'problema_coracao')::boolean,
              (v_s ->> 'pressao_sem_controle')::boolean, (v_s ->> 'medico_evitar')::boolean, (v_s ->> 'osso_articulacao')::boolean,
              (v_s ->> 'outra_cronica')::boolean, (v_s ->> 'remedio_cronico')::boolean, (v_s ->> 'doenca_renal')::boolean,
              v_s ->> 'liberacao_medica', coalesce(v_s ->> 'gestacao', 'nao'), (v_s ->> 'gestacao_data')::date,
              v_s ->> 'diabetes_insulina', v_s ->> 'remedio_emagrecer', v_s ->> 'historico_ta')
      ON CONFLICT (pessoa_id) DO UPDATE SET
        dor_peito = EXCLUDED.dor_peito, tontura_desmaio = EXCLUDED.tontura_desmaio, problema_coracao = EXCLUDED.problema_coracao,
        pressao_sem_controle = EXCLUDED.pressao_sem_controle, medico_evitar = EXCLUDED.medico_evitar,
        osso_articulacao = EXCLUDED.osso_articulacao, outra_cronica = EXCLUDED.outra_cronica,
        remedio_cronico = EXCLUDED.remedio_cronico, doenca_renal = EXCLUDED.doenca_renal,
        liberacao_medica = EXCLUDED.liberacao_medica, gestacao = EXCLUDED.gestacao, gestacao_data = EXCLUDED.gestacao_data,
        diabetes_insulina = CASE WHEN v_s ? 'diabetes_insulina' THEN EXCLUDED.diabetes_insulina ELSE toada.saude.diabetes_insulina END,
        remedio_emagrecer = CASE WHEN v_s ? 'remedio_emagrecer' THEN EXCLUDED.remedio_emagrecer ELSE toada.saude.remedio_emagrecer END,
        historico_ta      = CASE WHEN v_s ? 'historico_ta' THEN EXCLUDED.historico_ta ELSE toada.saude.historico_ta END;
    END IF;
    -- Quem não perde gordura não guarda o "Antes do déficit" (o passo não existiu para ela).
    UPDATE toada.saude s SET diabetes_insulina = NULL, remedio_emagrecer = NULL, historico_ta = NULL
     WHERE s.pessoa_id = p_pessoa
       AND (s.diabetes_insulina IS NOT NULL OR s.remedio_emagrecer IS NOT NULL OR s.historico_ta IS NOT NULL)
       AND NOT EXISTS (SELECT 1 FROM toada.objetivos o WHERE o.pessoa_id = p_pessoa AND o.objetivo = 'perder_gordura');
  EXCEPTION
    -- Os motivos desta função (o bloco é desfeito inteiro: nada da chamada fica gravado).
    WHEN SQLSTATE 'TD001' THEN
      RETURN jsonb_build_object('ok', false, 'motivo', SQLERRM);
    WHEN check_violation OR not_null_violation OR invalid_text_representation OR numeric_value_out_of_range
      OR datetime_field_overflow OR invalid_datetime_format OR invalid_parameter_value
      OR string_data_right_truncation THEN
      -- Tudo o que esta chamada gravou é desfeito; a mensagem não sai (pode ter dado de saúde), só o motivo.
      RETURN jsonb_build_object('ok', false, 'motivo', CASE WHEN SQLERRM LIKE 'só_18_ou_mais%' THEN 'so_18_ou_mais' ELSE 'dado_invalido' END);
  END;
  RETURN jsonb_build_object('ok', true, 'restricoes', toada.restricoes(p_pessoa));
END
$fn$;
COMMENT ON FUNCTION toada.salvar_perfil(uuid, jsonb, text) IS 'Workflow 11: grava as respostas do começo ou uma correção da pessoa (só as partes que vierem), com a IA fora do Brasil do passo 3b quando ela deu (DEC-179). Recusa sem o consentimento de saúde, de 14 a 17 antes de o responsável confirmar, e o que não vale na faixa. Devolve as restrições, nunca o erro do banco. A origem (comeco ou correcao) fica no histórico de cada mudança.';

-- ---------------------------------------------------------------------------------------------------------------
-- 5. O responsável: a confirmação do vínculo (R1) e Permissões e limites (R3) (workflow 15)
-- ---------------------------------------------------------------------------------------------------------------
-- R3: o que este responsável pode dar de novo. O de antes (sql/012), mais a IA fora do Brasil: a trilha dele começa
-- vazia em cada confirmação, então ele dá sempre que a dele não vale (em aberto na confirmação ou retirada por ele). A
-- do adolescente é outra trilha, que só o adolescente liga: a regra das fotos (nunca o que o adolescente retirou) vale
-- assim (DEC-167, DEC-179).
CREATE OR REPLACE FUNCTION toada.responsavel_pode_dar(p_resp uuid, p_pessoa uuid, p_tipo text)
RETURNS boolean
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT CASE WHEN p_tipo = 'ia_fora_do_brasil' THEN NOT coalesce((SELECT r.dado FROM toada.ia_do_responsavel(p_pessoa) r), false)
              WHEN u.tipo IS NULL THEN p_tipo = 'fotos'
              ELSE NOT u.dado AND u.por = 'responsavel' END
    FROM (SELECT p_tipo AS t) x
    LEFT JOIN LATERAL (SELECT c.tipo, c.dado, c.por FROM toada.consentimentos c
                        WHERE c.pessoa_id = p_pessoa AND c.tipo = p_tipo
                        ORDER BY c.registrado_em DESC, c.id LIMIT 1) u ON true;
$fn$;
COMMENT ON FUNCTION toada.responsavel_pode_dar(uuid, uuid, text) IS 'Workflow 15: se o responsável pode dar de novo a permissão: o que um responsável retirou (ele ou um de antes) ou as fotos em aberto; nunca o que o adolescente retirou (DEC-140, DEC-145). A IA fora do Brasil dele, sempre que ela não vale (a trilha dele, DEC-179).';

-- R1: a confirmação com a caixa própria da IA fora do Brasil (DEC-167), separada da dos dados de saúde, que continua
-- obrigatória (DEC-091). p_ia: o responsável marcou a caixa; p_versao_ia: a versão do texto dela. Sem a caixa, o
-- vínculo é confirmado e a Dani fica fechada até ele dar em R3. A do responsável é a trilha dele e vale mesmo que o
-- adolescente tenha retirado a dele (a Dani continua fechada pela trilha do adolescente). O resto é o do sql/012.
-- Recusa: sem_vinculo, fez_18, sem_autorizacao, versao_invalida.
DROP FUNCTION IF EXISTS toada.confirmar_vinculo(uuid, uuid, boolean, boolean, text);
CREATE OR REPLACE FUNCTION toada.confirmar_vinculo(p_resp uuid, p_vinculo uuid, p_saude boolean, p_fotos boolean, p_versao text,
                                                   p_ia boolean, p_versao_ia text)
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
  IF p_ia IS TRUE AND (p_versao_ia IS NULL OR p_versao_ia !~ '^[a-z0-9][a-z0-9._-]{0,39}$') THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'versao_invalida');
  END IF;

  -- A autorização que o responsável aceitou fica no vínculo, sempre (DEC-091, DEC-145).
  UPDATE toada.vinculos SET estado = 'confirmado', confirmado_em = now(), autorizacao_saude_versao = p_versao, autorizacao_saude_em = v_t
   WHERE id = v_v.id;
  UPDATE toada.pessoas SET estado = 'ativa', nome = coalesce(nome, v_v.nome_convite), atualizada_em = now()
   WHERE id = v_v.adolescente_id AND estado = 'aguardando_responsavel';
  -- A saúde e as fotos que o próprio adolescente retirou continuam desligadas até ele dar de novo (Q-199, DEC-145).
  IF NOT toada.adolescente_retirou(v_v.adolescente_id, 'saude') THEN
    INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, por, responsavel_id, registrado_em)
    VALUES (v_v.adolescente_id, 'saude', true, p_versao, 'responsavel', p_resp, v_t);
  END IF;
  IF p_fotos IS TRUE AND NOT toada.adolescente_retirou(v_v.adolescente_id, 'fotos') THEN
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
  RETURN toada.area_responsavel(p_resp);
END
$fn$;
COMMENT ON FUNCTION toada.confirmar_vinculo(uuid, uuid, boolean, boolean, text, boolean, text) IS 'Workflow 15: o responsável confirma o vínculo com a autorização dos dados de saúde (obrigatória), a das fotos e a da IA fora do Brasil (as duas opcionais, a da IA com a versão do texto dela), registradas; a conta do adolescente abre. O que o adolescente retirou continua desligado (DEC-091, DEC-137, DEC-145, DEC-167, DEC-179).';

-- R3: o de antes (sql/011 e sql/012), mais a IA fora do Brasil do responsável, a trilha dele: retirar vale sempre
-- (fica "por responsável", e a Dani fecha); dar, sempre que a dele não vale. Recusa: sem_vinculo, tipo_invalido,
-- versao_invalida, adolescente_retirou, outro_responsavel_retirou.
CREATE OR REPLACE FUNCTION toada.mudar_consentimento_responsavel(p_resp uuid, p_vinculo uuid, p_tipo text, p_dado boolean, p_versao text)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = toada, public
AS $fn$
DECLARE
  v_v     record;
  v_atual record;
  v_tem   boolean;
  v_versao text := p_versao;
BEGIN
  SELECT * INTO v_v FROM toada.vinculo_do_responsavel(p_resp, p_vinculo);
  IF NOT FOUND THEN RETURN jsonb_build_object('ok', false, 'motivo', 'sem_vinculo'); END IF;
  IF p_tipo IS NULL OR p_tipo NOT IN ('fotos', 'avisos', 'saude', 'ia_fora_do_brasil') OR p_dado IS NULL THEN
    RETURN jsonb_build_object('ok', false, 'motivo', 'tipo_invalido');
  END IF;
  IF p_tipo = 'ia_fora_do_brasil' THEN
    SELECT r.dado, r.versao_texto, 'responsavel'::text AS por INTO v_atual FROM toada.ia_do_responsavel(v_v.adolescente_id) r;
  ELSE
    SELECT c.dado, c.versao_texto, c.por INTO v_atual FROM toada.consentimentos_atuais c WHERE c.pessoa_id = v_v.adolescente_id AND c.tipo = p_tipo;
  END IF;
  v_tem := FOUND;
  IF p_dado THEN
    IF v_versao IS NULL OR v_versao !~ '^[a-z0-9][a-z0-9._-]{0,39}$' THEN
      RETURN jsonb_build_object('ok', false, 'motivo', 'versao_invalida');
    END IF;
    IF v_tem AND v_atual.dado THEN
      RETURN toada.area_responsavel(p_resp);   -- já vale: nada a gravar
    END IF;
    IF NOT toada.responsavel_pode_dar(p_resp, v_v.adolescente_id, p_tipo) THEN
      RETURN jsonb_build_object('ok', false, 'motivo', CASE WHEN v_tem AND v_atual.por = 'responsavel' THEN 'outro_responsavel_retirou' ELSE 'adolescente_retirou' END);
    END IF;
  ELSE
    IF NOT v_tem OR NOT v_atual.dado THEN
      RETURN toada.area_responsavel(p_resp);   -- já não vale: nada a gravar
    END IF;
    v_versao := v_atual.versao_texto;
  END IF;
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, por, responsavel_id, registrado_em)
  VALUES (v_v.adolescente_id, p_tipo, p_dado, v_versao, 'responsavel', p_resp, clock_timestamp());
  RETURN toada.area_responsavel(p_resp);
END
$fn$;
COMMENT ON FUNCTION toada.mudar_consentimento_responsavel(uuid, uuid, text, boolean, text) IS 'Workflow 15: R3, o responsável retira ou dá de novo as fotos, os avisos, os dados de saúde e a IA fora do Brasil dele; dá de novo o que um responsável retirou, as fotos em aberto e a IA fora do Brasil dele sempre que ela não vale, nunca o que o adolescente retirou (DEC-135, DEC-140, DEC-145, DEC-179).';

-- R e R2 a R5: o de antes (sql/012), com a IA fora do Brasil no que o responsável pode dar.
CREATE OR REPLACE FUNCTION toada.area_responsavel(p_resp uuid)
RETURNS jsonb
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT jsonb_build_object('ok', true, 'adolescentes', coalesce(jsonb_agg(jsonb_build_object(
           'vinculo_id', v.id, 'estado', v.estado, 'nome', coalesce(p.nome, v.nome_convite), 'idade', toada.idade(p.data_nascimento),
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
   WHERE v.responsavel_id = p_resp AND v.estado IN ('convidado', 'confirmado')
     AND toada.faixa_etaria(p.data_nascimento) = '14-17';   -- fez 18: some da área já no dia, antes da limpeza
$fn$;
COMMENT ON FUNCTION toada.area_responsavel(uuid) IS 'Workflow 15: os adolescentes vinculados ao responsável, só o que a área mostra: o estado, os consentimentos (a IA fora do Brasil com as duas autorizações), o que ele pode dar de novo, os ajustes, a semana do tempo de uso (somando os aparelhos) e, com a conta sendo excluída, quando ela some (arvore.md, R a R5; DEC-137, DEC-140, DEC-145, DEC-179).';

REVOKE ALL ON FUNCTION toada.ia_da_pessoa(uuid), toada.ia_do_responsavel(uuid), toada.meus_consentimentos(uuid),
  toada.mudar_consentimento(uuid, text, boolean, text), toada.salvar_perfil(uuid, jsonb, text),
  toada.responsavel_pode_dar(uuid, uuid, text), toada.confirmar_vinculo(uuid, uuid, boolean, boolean, text, boolean, text),
  toada.mudar_consentimento_responsavel(uuid, uuid, text, boolean, text), toada.area_responsavel(uuid) FROM PUBLIC;
