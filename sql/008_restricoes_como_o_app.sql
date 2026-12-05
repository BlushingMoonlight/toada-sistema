-- 008_restricoes_como_o_app.sql — A toada.restricoes nega o déficit com problema no coração, como o app.
--
-- O que é: a troca da toada.restricoes do sql/007 (um arquivo aplicado nunca é editado), para dizer o mesmo que o
--   motor do app (app/motor.js do toada, DEC-133): o problema no coração (triagem 3) tira o déficit e a proteína alta
--   mesmo com a liberação médica (o limite 11 de necessidades.md); o remédio para emagrecer e o IMC abaixo de 18,5
--   (com a altura e a pesagem mais recente) também tiram o déficit. O resto da função fica igual (DEC-134).
-- Quem usa: o workflow 11 (a resposta da toada.salvar_perfil e da toada.ver_perfil) e, depois, o motor e o personal.
-- Pode rodar de novo: sim. Só CREATE OR REPLACE, COMMENT e REVOKE; nenhuma tabela nova, nenhum dado muda.
-- Esquema: toada. Dono: toada_n8n. Lê dado sensível (a triagem, o peso e a altura) e não grava nada.
-- Sem BEGIN/COMMIT: o arquivo inteiro já roda numa transação.

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '60s';

-- O que o motor nunca propõe para a pessoa (regulacao.md, seção 7; entrada.md, "Quando a triagem pede cuidado").
-- Devolve as travas que valem agora, com os motivos. Sem triagem respondida, fica no modo cuidado.
CREATE OR REPLACE FUNCTION toada.restricoes(p_pessoa uuid)
RETURNS jsonb
LANGUAGE plpgsql STABLE
SET search_path = toada, public
AS $fn$
DECLARE
  v_faixa  text;
  v_s      toada.saude%ROWTYPE;
  v_tem    boolean;
  v_obj    text;
  v_mot    text[] := '{}';
  v_sem_deficit boolean := false;
  v_sem_extra   boolean := false;
  v_sem_cal     boolean := false;
  v_sem_prot    boolean := false;
  v_cuidado     boolean := false;
  v_gest        boolean := false;
  v_prot_alta   boolean := false;
  v_jejum       boolean := false;
  v_imc         numeric;
  -- A condicoes_saude inteira ainda não é perguntada (só a doença renal e o diabetes com insulina, no começo); ela
  -- entra com o "Antes do uso". Até lá, a sugestão de sal nunca existe (motor.md, "Sal").
  v_condicoes_respondidas constant boolean := false;
BEGIN
  SELECT toada.faixa_etaria(p.data_nascimento) INTO v_faixa FROM toada.pessoas p WHERE p.id = p_pessoa;
  IF v_faixa IS NULL THEN RETURN NULL; END IF;
  SELECT * INTO v_s FROM toada.saude s WHERE s.pessoa_id = p_pessoa;
  v_tem := FOUND;
  SELECT o.objetivo INTO v_obj FROM toada.objetivos o WHERE o.pessoa_id = p_pessoa;

  IF v_faixa = '14-17' THEN
    v_sem_deficit := true; v_sem_cal := true; v_mot := array_append(v_mot, 'adolescente');
  END IF;
  IF NOT v_tem THEN
    v_cuidado := true; v_mot := array_append(v_mot, 'sem_triagem');
  ELSE
    IF (v_s.dor_peito OR v_s.tontura_desmaio OR v_s.problema_coracao OR v_s.pressao_sem_controle OR v_s.medico_evitar
        OR v_s.osso_articulacao OR v_s.outra_cronica OR v_s.remedio_cronico) AND v_s.liberacao_medica IS DISTINCT FROM 'tem' THEN
      v_cuidado := true; v_mot := array_append(v_mot, 'sem_liberacao_medica');
    END IF;
    -- Gestação (regulacao.md, 6.5; DEC-054, DEC-131): nunca déficit, sem calorias à vista fora do Modo profissional,
    -- sem proteína alta, e o treino só com a liberação de quem acompanha a gestação (até lá, o modo cuidado).
    IF v_s.gestacao <> 'nao' THEN
      v_sem_deficit := true; v_sem_cal := true; v_gest := true; v_prot_alta := true; v_mot := array_append(v_mot, 'gestacao');
      IF v_s.liberacao_medica IS DISTINCT FROM 'tem' THEN
        v_cuidado := true; v_mot := array_append(v_mot, 'gestacao_sem_liberacao');
      END IF;
    END IF;
    -- Problema no coração (triagem 3, DEC-134): nunca déficit nem proteína alta, mesmo com a liberação médica. A
    -- liberação só tira o modo cuidado; o limite 11 de necessidades.md (condicoes-especiais.md) continua.
    IF v_s.problema_coracao THEN
      v_sem_deficit := true; v_prot_alta := true; v_mot := array_append(v_mot, 'problema_coracao');
    END IF;
    IF v_s.doenca_renal THEN
      v_sem_deficit := true; v_sem_prot := true; v_prot_alta := true; v_mot := array_append(v_mot, 'doenca_renal');
    END IF;
    IF v_s.diabetes_insulina = 'sim' THEN
      v_sem_deficit := true; v_prot_alta := true; v_jejum := true; v_mot := array_append(v_mot, 'diabetes_insulina');
    END IF;
    IF v_s.historico_ta = 'sim' THEN v_sem_deficit := true; v_sem_cal := true; v_mot := array_append(v_mot, 'historico_ta'); END IF;
    -- Remédio para emagrecer (DEC-133, DEC-134): nada de déficit do Toada por cima do que o remédio faz.
    IF v_s.remedio_emagrecer = 'sim' THEN
      v_sem_deficit := true; v_sem_extra := true; v_mot := array_append(v_mot, 'remedio_emagrecer');
    END IF;
  END IF;
  -- IMC abaixo de 18,5 de adulto (DEC-133, DEC-134; de 14 a 17 o déficit já não existe): com a altura e a pesagem mais recente; sem uma das duas, não conta.
  SELECT pg.peso_kg / ((c.altura_cm / 100) ^ 2) INTO v_imc
    FROM toada.corpo c
    JOIN LATERAL (SELECT p.peso_kg FROM toada.pesagens p WHERE p.pessoa_id = c.pessoa_id ORDER BY p.medido_em DESC, p.id DESC LIMIT 1) pg ON true
   WHERE c.pessoa_id = p_pessoa AND c.altura_cm IS NOT NULL;
  IF v_faixa = '18+' AND v_imc IS NOT NULL AND v_imc < 18.5 THEN
    v_sem_deficit := true; v_mot := array_append(v_mot, 'imc_baixo');
  END IF;
  -- Quem perde gordura sem ter respondido o "Antes do déficit" ainda não recebe déficit.
  IF v_obj = 'perder_gordura' AND (NOT v_tem OR v_s.historico_ta IS NULL OR v_s.diabetes_insulina IS NULL OR v_s.remedio_emagrecer IS NULL) THEN
    v_sem_deficit := true; v_mot := array_append(v_mot, 'antes_do_deficit_sem_resposta');
  END IF;

  RETURN jsonb_build_object(
    'faixa_etaria', v_faixa,
    'sem_deficit', v_sem_deficit,             -- nunca déficit (14 a 17, gestação, coração, rins, insulina, TA, remédio, IMC < 18,5)
    'sem_deficit_extra', v_sem_extra,         -- remédio para emagrecer (também no sem_deficit, DEC-134)
    'sem_calorias_a_vista', v_sem_cal,        -- 14 a 17, gestação fora do Modo profissional (DEC-054) e TA
    'sem_meta_proteina_agua', v_sem_prot,     -- doença renal (DEC-068)
    'sem_proteina_alta', v_prot_alta,         -- gestação, coração, doença renal e insulina (motor.md, DEC-134)
    'sem_jejum', v_jejum,                     -- insulina (DEC-022)
    -- Sal (motor.md, DEC-029): nunca de 14 a 17, sem a condicoes_saude respondida, na gestação, com pressão sem
    -- controle, doença renal, problema no coração ou diabetes com insulina.
    'sem_sal', NOT v_condicoes_respondidas OR v_faixa <> '18+' OR NOT v_tem OR v_gest OR v_s.doenca_renal
               OR v_s.pressao_sem_controle OR v_s.problema_coracao OR v_s.diabetes_insulina = 'sim',
    'modo_cuidado', v_cuidado,                -- sem números de déficit, cargas nem intensidade
    'gestacao', v_gest,
    'motivos', to_jsonb(v_mot));
END
$fn$;
COMMENT ON FUNCTION toada.restricoes(uuid) IS 'O que o motor e a Dani nunca propõem para a pessoa agora, com os motivos (regulacao.md, seção 7): sem déficit, sem déficit extra, sem calorias à vista, sem meta de proteína e água, sem proteína alta, sem jejum, sem sal e o modo cuidado. Sem triagem respondida, ou com triagem marcada ou gestação sem liberação, modo cuidado. O problema no coração, o remédio para emagrecer e o IMC abaixo de 18,5 tiram o déficit mesmo com a liberação, como o app (sql/008, DEC-134).';

REVOKE ALL ON FUNCTION toada.restricoes(uuid) FROM PUBLIC;
