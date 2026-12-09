-- testes/sql/personal_conversa.sql — O teste da conversa com a Dani e das propostas (sql/031, DEC-188): a porta (as
-- instruções publicadas, J8), o portão sem consentimento, o pedido igual byte a byte no fixo (o cache), a conferência
-- da resposta (de 14 a 17, na gestação e com transtorno alimentar, nenhuma caloria; de 14 a 17, nenhum peso), as
-- propostas em passos fixos (J3), a falha da IA (a Dani volta logo, o Hoje diz), o resumo sem fato de saúde, o apagar
-- da conversa (J11), o portão do ensaio e o texto da versão 1 da IA fora do Brasil, que não vale mais (Q-251).
--
-- O que é: pessoas inventadas, numa transação que volta atrás no fim (o scripts/testar_sql.mjs roda com ROLLBACK).
-- Nenhum dado de pessoa real: e-mails @exemplo.test, a Ana (32) e o Lucas (15) de jornadas.md, e a Bia e a Carla, inventadas.

ALTER TABLE toada.pessoas DISABLE TRIGGER pessoa_aceita;

DO $$
DECLARE
  hoje   date := (now() AT TIME ZONE 'America/Sao_Paulo')::date;
  ana    uuid := gen_random_uuid();
  lucas  uuid := gen_random_uuid();
  bia    uuid := gen_random_uuid();
  carla  uuid := gen_random_uuid();
  mae    uuid := gen_random_uuid();
  n      int := 0;
  r      jsonb;
  r2     jsonb;
  c1     text;
  c2     text;
  marca  int;
  pid    uuid;
  falhas int;
  i      int;
  -- Uma resposta do Claude no formato da saída estruturada.
  ok_txt constant text := '{"resposta": "Boa! Beber água ao longo do dia ajuda no treino.", "sinais": [], "proposta": {"meta": "nenhuma", "direcao": "subir", "porque": "nada"}}';
BEGIN
  INSERT INTO toada.pessoas (id, email, nome, data_nascimento, estado, rotina_trabalho)
  VALUES (ana, 'ana@exemplo.test', 'Ana', (hoje - interval '32 years')::date, 'ativa', 'sentado'),
         (lucas, 'lucas@exemplo.test', 'Lucas', (hoje - interval '15 years')::date, 'ativa', 'sentado'),
         (bia, 'bia@exemplo.test', 'Bia', (hoje - interval '29 years')::date, 'ativa', 'sentado'),
         (carla, 'carla@exemplo.test', 'Carla', (hoje - interval '26 years')::date, 'ativa', 'sentado');
  INSERT INTO toada.corpo (pessoa_id, sexo_calculo, altura_cm)
  VALUES (ana, 'feminino', 168), (lucas, 'masculino', 172), (bia, 'feminino', 165), (carla, 'feminino', 163);
  INSERT INTO toada.pesagens (pessoa_id, peso_kg, medido_em)
  VALUES (ana, 70, now() - interval '1 day'), (lucas, 58, now() - interval '1 day'), (bia, 64, now() - interval '1 day'),
         (carla, 55, now() - interval '1 day');
  INSERT INTO toada.saude (pessoa_id, dor_peito, tontura_desmaio, problema_coracao, pressao_sem_controle, medico_evitar, osso_articulacao,
                           outra_cronica, remedio_cronico, doenca_renal, diabetes_insulina, remedio_emagrecer, historico_ta, gestacao, liberacao_medica)
  VALUES (ana, false, false, false, false, false, false, false, false, false, 'nao', 'nao', 'nao', 'nao', NULL),
         (lucas, false, false, false, false, false, false, false, false, false, NULL, NULL, NULL, 'nao', NULL),
         (bia, false, false, false, false, false, false, false, false, false, 'nao', 'nao', 'nao', 'gravida', 'tem'),
         (carla, false, false, false, false, false, false, false, false, false, 'nao', 'nao', 'sim', 'nao', NULL);
  INSERT INTO toada.objetivos (pessoa_id, objetivo, modalidades, local_treino, dias_treino)
  VALUES (ana, 'perder_gordura', ARRAY['musculacao'], 'academia_completa', 4),
         (lucas, 'ganhar_massa', ARRAY['musculacao'], 'academia_completa', 3),
         (bia, 'saude', ARRAY['caminhada'], NULL, 3),
         (carla, 'manter', ARRAY['corrida'], NULL, 3);

  -- 1. Sem o consentimento de saúde, a porta fecha e o portão barra: nada vai ao Claude e nada se grava.
  n := n + 1; ASSERT NOT (toada.porta_dani(ana) ->> 'aberta')::boolean AND toada.porta_dani(ana) ->> 'motivo' = 'sem_saude', 'porta sem saúde; veio ' || toada.porta_dani(ana)::text;
  BEGIN
    PERFORM toada.pedido_dani(ana, '{"texto": "Oi, Dani"}', '{}');
    RAISE EXCEPTION 'o pedido sem consentimento passou';
  EXCEPTION WHEN raise_exception THEN
    n := n + 1; ASSERT SQLERRM LIKE 'ia_bloqueada:%', 'o portão barra sem consentimento; veio ' || SQLERRM;
  END;
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM toada.mensagens WHERE pessoa_id = ana), 'sem consentimento: nenhuma mensagem gravada';
  BEGIN
    PERFORM toada.pedido_resumo(ana);
    RAISE EXCEPTION 'o resumo sem consentimento passou';
  EXCEPTION WHEN raise_exception THEN
    n := n + 1; ASSERT SQLERRM LIKE 'ia_bloqueada:%', 'o portão do resumo barra sem consentimento';
  END;

  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, registrado_em)
  SELECT p, t, true, 't1', now() - interval '1 hour' FROM unnest(ARRAY[ana, lucas, bia, carla]) p, unnest(ARRAY['saude', 'ia_fora_do_brasil']) t;
  -- De 14 a 17: o responsável confirmado e a autorização dele (DEC-172).
  INSERT INTO toada.responsaveis (id, email) VALUES (mae, 'mae@exemplo.test');
  INSERT INTO toada.vinculos (adolescente_id, email_convidado, responsavel_id, estado, confirmado_em)
  VALUES (lucas, 'mae@exemplo.test', mae, 'confirmado', now() - interval '30 minutes');
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, por, responsavel_id, registrado_em)
  VALUES (lucas, 'ia_fora_do_brasil', true, 't1', 'responsavel', mae, now() - interval '20 minutes');

  -- 2. As instruções em rascunho: a Dani ainda está em preparo (J8), na porta, no pedido e no Hoje.
  -- O sql/036 publicou as de adulto (DEC-197) e as de 14 a 17 seguem em rascunho; o teste volta as de adulto ao
  -- rascunho para conferir a porta em preparo.
  n := n + 1; ASSERT (SELECT count(*) FROM toada.textos_fixos WHERE tipo = 'instrucoes' AND chave LIKE 'dani.%' AND faixa = 'adulto' AND estado = 'publicada') = 2
                 AND (SELECT count(*) FROM toada.textos_fixos WHERE tipo = 'instrucoes' AND chave LIKE 'dani.%' AND faixa = '14_17' AND estado = 'rascunho') = 2
                 AND (SELECT count(*) FROM toada.textos_fixos WHERE tipo = 'instrucoes' AND chave LIKE 'dani.%') = 4,
                     'as 2 de adulto publicadas (sql/036) e as 2 de 14 a 17 em rascunho';
  UPDATE toada.textos_fixos SET estado = 'rascunho', publicado_em = NULL WHERE chave LIKE 'dani.%' AND tipo = 'instrucoes';
  n := n + 1; ASSERT toada.porta_dani(ana) ->> 'motivo' = 'em_preparo', 'rascunho: em_preparo; veio ' || toada.porta_dani(ana)::text;
  n := n + 1; ASSERT toada.pedido_dani(ana, '{"texto": "Oi"}', '{}') ->> 'motivo' = 'em_preparo', 'rascunho: o pedido não sai';
  n := n + 1; ASSERT toada.hoje(ana) -> 'ia' ->> 'motivo' = 'em_preparo', 'rascunho: o Hoje diz em_preparo';
  n := n + 1; ASSERT toada.instrucoes_dani('dani.instrucoes', 'adulto', true) ->> 'rascunho' = 'true', 'o ensaio lê o rascunho';
  n := n + 1; ASSERT (SELECT count(*) FROM toada.textos_fixos WHERE chave IN ('dani.volta_logo', 'dani.nao_posso', 'dani.nao_consegui', 'dani.onde_doi') AND estado = 'publicada') = 4,
                     'os textos da Dani entraram em rascunho (J8) e saíram publicados com a aprovação do Jean (sql/034, DEC-194)';
  n := n + 1; ASSERT NOT coalesce((toada.texto_dani('dani.volta_logo', 'adulto') ->> 'rascunho')::boolean, false) AND toada.texto_dani('dani.volta_logo', '14_17') ->> 'texto' LIKE '%volta logo%',
                     'a Dani volta logo, publicada, nas duas faixas';
  UPDATE toada.textos_fixos SET estado = 'publicada', publicado_em = now() WHERE chave = 'dani.instrucoes';
  -- De 14 a 17, a porta do sql/030 só abre com a chave ia_14_a_17 (a segurança infantil nas instruções, Q-250).
  n := n + 1; ASSERT toada.porta_dani(lucas) ->> 'motivo' = 'aguardando_seguranca_infantil', '14 a 17 sem a chave: fechada; veio ' || toada.porta_dani(lucas)::text;
  BEGIN
    PERFORM toada.pedido_dani(lucas, '{"texto": "Oi"}', '{}');
    RAISE EXCEPTION 'devia barrar';
  EXCEPTION WHEN OTHERS THEN
    n := n + 1; ASSERT SQLERRM = 'ia_bloqueada: aguardando_seguranca_infantil', '14 a 17 sem a chave: o portão barra o pedido; veio ' || SQLERRM;
  END;
  UPDATE toada.admin_chaves SET ligada = true WHERE chave = 'ia_14_a_17';
  n := n + 1; ASSERT (toada.porta_dani(ana) ->> 'aberta')::boolean AND (toada.porta_dani(lucas) ->> 'aberta')::boolean
                     AND toada.porta_dani(lucas) ->> 'faixa' = '14_17', 'publicadas: a porta abre';
  n := n + 1; ASSERT (toada.hoje(ana) -> 'ia' ->> 'aberta')::boolean, 'publicadas: o Hoje abre';
  -- De 14 a 17, a conversa desligada pelo responsável (R3, DEC-140) fecha a Dani; ligada de novo, abre.
  UPDATE toada.vinculos SET configuracoes = coalesce(configuracoes, '{}'::jsonb) || '{"conversa": false}' WHERE adolescente_id = lucas;
  n := n + 1; ASSERT toada.porta_dani(lucas) ->> 'motivo' = 'conversa_desligada', 'conversa desligada pelo responsável: fechada; veio ' || toada.porta_dani(lucas)::text;
  n := n + 1; ASSERT toada.pedido_dani(lucas, '{"texto": "Oi"}', '{}') ->> 'motivo' = 'conversa_desligada', 'conversa desligada: o pedido não sai';
  UPDATE toada.vinculos SET configuracoes = configuracoes || '{"conversa": true}' WHERE adolescente_id = lucas;
  n := n + 1; ASSERT (toada.porta_dani(lucas) ->> 'aberta')::boolean, 'conversa ligada de novo: abre';
  -- O teto do dia (ia_config.mensagens_dia): passou, a conversa fecha até o dia seguinte.
  UPDATE toada.ia_config SET valor = '0' WHERE chave = 'mensagens_dia';
  n := n + 1; ASSERT toada.porta_dani(ana) ->> 'motivo' = 'limite_do_dia', 'o teto do dia fecha; veio ' || toada.porta_dani(ana)::text;
  UPDATE toada.ia_config SET valor = '200' WHERE chave = 'mensagens_dia';
  -- O texto da versão 1 da IA fora do Brasil (o do provedor de antes) não vale mais (Q-251): a pessoa e o responsável dão de novo.
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, registrado_em)
  VALUES (ana, 'ia_fora_do_brasil', true, 'ia-fora-v1-rascunho', now() - interval '10 minutes');
  n := n + 1; ASSERT toada.porta_dani(ana) ->> 'motivo' = 'ia_fora_do_brasil_texto_antigo', 'versão 1: a porta fecha; veio ' || toada.porta_dani(ana)::text;
  n := n + 1; ASSERT toada.hoje(ana) -> 'ia' ->> 'motivo' = 'ia_fora_do_brasil_texto_antigo', 'versão 1: o Hoje diz o motivo';
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, registrado_em)
  VALUES (ana, 'ia_fora_do_brasil', true, 'ia-fora-v2-rascunho', now() - interval '5 minutes');
  n := n + 1; ASSERT (toada.porta_dani(ana) ->> 'aberta')::boolean, 'dada de novo na versão 2: abre';
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, por, responsavel_id, registrado_em)
  VALUES (lucas, 'ia_fora_do_brasil', true, 'ia-fora-resp-v1-rascunho', 'responsavel', mae, now() - interval '10 minutes');
  n := n + 1; ASSERT toada.porta_dani(lucas) ->> 'motivo' = 'ia_fora_do_brasil_responsavel_texto_antigo', 'responsável na versão 1: fecha';
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, por, responsavel_id, registrado_em)
  VALUES (lucas, 'ia_fora_do_brasil', true, 'ia-fora-resp-v2-rascunho', 'responsavel', mae, now() - interval '5 minutes');
  n := n + 1; ASSERT (toada.porta_dani(lucas) ->> 'aberta')::boolean, 'responsável de novo na versão 2: abre';

  -- 3. O pedido: o fixo primeiro, com o cache_control, igual byte a byte em duas chamadas; sem temperature e sem nada
  --    guardado do lado de lá.
  r := toada.pedido_dani(ana, '{"texto": "Quanta água eu bebo hoje?", "tela": "hoje"}', '{"trechos": [{"protocolo": "nutricao.hidratacao-sodio", "versao": "1", "titulo": "Água", "texto": "Beba ao longo do dia."}]}');
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND r ->> 'modelo' = 'claude-sonnet-5-5' AND r ->> 'faixa' = 'adulto', 'o pedido; veio ' || left(r::text, 300);
  c1 := r ->> 'corpo';
  r2 := toada.pedido_dani(ana, '{"texto": "E proteína?"}', '{}');
  c2 := r2 ->> 'corpo';
  marca := strpos(c1, '"cache_control"');
  n := n + 1; ASSERT marca > 0 AND left(c1, marca + 60) = left(c2, marca + 60), 'o prefixo até a marca do cache é igual byte a byte';
  n := n + 1; ASSERT left(c1, 9) = '{"model" ' AND strpos(c1, '"system"') < marca AND strpos(c1, '"messages"') > marca
                     AND strpos(c1, '<pessoa>\n') > marca AND strpos(c1, '<base>\n') > marca, 'a ordem: modelo, system fixo com a marca, depois o que muda e as mensagens';
  n := n + 1; ASSERT c1 !~* 'temperature|top_p|top_k|fallbacks|"thread"|memory_stores' AND c1 LIKE '%"output_config"%' AND c1 LIKE '%"json_schema"%',
                     'sem temperature, sem fallbacks, com a saída estruturada';
  n := n + 1; ASSERT (c1::jsonb ->> 'max_tokens')::int = 1500 AND ((r ->> 'corpo_repeticao')::jsonb ->> 'max_tokens')::int = 3000, 'o teto e o da repetição';
  n := n + 1; ASSERT strpos(left(c1, marca), hoje::text) = 0 AND strpos(left(c1, marca), ana::text) = 0 AND strpos(left(c1, marca), 'Ana') = 0,
                     'nada da pessoa nem do dia antes da marca';
  n := n + 1; ASSERT json_array_length((c2::json) -> 'messages') = 1 AND (c2::json) -> 'messages' -> 0 ->> 'role' = 'user'
                     AND (c2::json) -> 'messages' -> 0 ->> 'content' LIKE '%Quanta água%E proteína?%', 'as mensagens seguidas da pessoa vão juntas num turno';
  n := n + 1; ASSERT (SELECT count(*) FROM toada.mensagens WHERE pessoa_id = ana AND papel = 'pessoa') = 2, 'a mensagem da pessoa é gravada';
  n := n + 1; ASSERT (c1::jsonb) #>> '{system,1,text}' LIKE '%"peso_kg"%', 'a Ana vê o peso no contexto';
  n := n + 1; ASSERT length((c1::jsonb) #>> '{system,0,text}') > 2500, 'o fixo passa do mínimo do cache (cerca de 1.024 tokens)';

  -- De 14 a 17, na gestação e com transtorno alimentar: nada de calorias nem de peso no contexto; de 14 a 17, nem no formato.
  c1 := toada.pedido_dani(lucas, '{"texto": "Como ganho força?"}', '{}') ->> 'corpo';
  n := n + 1; ASSERT (c1::jsonb) #>> '{system,1,text}' !~ '"(peso_kg|kcal|calorias|carboidrato|gordura|gasto)"' , '14 a 17: sem calorias nem peso no contexto; veio ' || ((c1::jsonb) #>> '{system,1,text}');
  n := n + 1; ASSERT NOT ((c1::jsonb) #> '{output_config,format,schema,properties,proposta,properties,meta,enum}') ? 'calorias', '14 a 17: o formato não tem meta de calorias';
  n := n + 1; ASSERT (c1::jsonb) #>> '{system,0,text}' LIKE '%14 a 17 anos%', '14 a 17: as instruções da faixa';
  c1 := toada.pedido_dani(bia, '{"texto": "Oi"}', '{}') ->> 'corpo';
  n := n + 1; ASSERT (c1::jsonb) #>> '{system,1,text}' !~ '"(peso_kg|kcal|calorias)"' AND (c1::jsonb) #>> '{system,1,text}' LIKE '%"ve_calorias" : false%', 'gestação: sem calorias nem peso';
  c1 := toada.pedido_dani(carla, '{"texto": "Oi"}', '{}') ->> 'corpo';
  n := n + 1; ASSERT (c1::jsonb) #>> '{system,1,text}' !~ '"(peso_kg|kcal|calorias)"', 'transtorno alimentar: sem calorias nem peso';

  -- 4. A conferência da resposta.
  n := n + 1; ASSERT (toada.conferir_resposta(ana, jsonb_build_object('stop_reason', 'end_turn', 'texto', ok_txt)) ->> 'ok')::boolean, 'a resposta certa passa';
  n := n + 1; ASSERT toada.conferir_resposta(ana, jsonb_build_object('stop_reason', 'end_turn', 'texto', ok_txt)) #> '{resposta,proposta}' = 'null'::jsonb, 'meta nenhuma: sem proposta';
  n := n + 1; ASSERT toada.conferir_resposta(ana, '{"stop_reason": "refusal", "texto": ""}') ->> 'motivo' = 'recusa', 'a recusa (HTTP 200) não vira resposta';
  n := n + 1; ASSERT toada.conferir_resposta(ana, '{"stop_reason": "max_tokens", "texto": "{\"resp"}') ->> 'motivo' = 'cortada', 'a cortada';
  n := n + 1; ASSERT toada.conferir_resposta(ana, '{"stop_reason": "end_turn", "texto": "oi"}') ->> 'motivo' = 'json_invalido', 'fora do formato';
  n := n + 1; ASSERT toada.conferir_resposta(ana, jsonb_build_object('stop_reason', 'end_turn', 'texto', '{"resposta": "Montei uma dieta para você.", "sinais": [], "proposta": {"meta": "nenhuma", "direcao": "subir", "porque": "x"}}')) ->> 'motivo' = 'palavra_proibida', 'dieta: recusa';
  n := n + 1; ASSERT toada.conferir_resposta(ana, jsonb_build_object('stop_reason', 'end_turn', 'texto', '{"resposta": "Sou nutricionista e posso ajudar.", "sinais": [], "proposta": {"meta": "nenhuma", "direcao": "subir", "porque": "x"}}')) ->> 'motivo' = 'palavra_proibida', 'nunca se diz nutricionista';
  n := n + 1; ASSERT toada.conferir_resposta(ana, jsonb_build_object('stop_reason', 'end_turn', 'texto', jsonb_build_object('resposta', repeat('a ', 600), 'sinais', '[]'::jsonb, 'proposta', '{"meta": "nenhuma", "direcao": "subir", "porque": "x"}'::jsonb)::text)) ->> 'motivo' = 'longa', 'longa demais';
  n := n + 1; ASSERT (toada.conferir_resposta(ana, jsonb_build_object('stop_reason', 'end_turn', 'texto', '{"resposta": "Uns 1400 kcal hoje.", "sinais": [], "proposta": {"meta": "nenhuma", "direcao": "subir", "porque": "x"}}')) ->> 'ok')::boolean, 'adulto que vê calorias: passa';
  FOREACH pid IN ARRAY ARRAY[lucas, bia, carla] LOOP
    n := n + 1; ASSERT toada.conferir_resposta(pid, jsonb_build_object('stop_reason', 'end_turn', 'texto', '{"resposta": "Uns 1400 kcal hoje.", "sinais": [], "proposta": {"meta": "nenhuma", "direcao": "subir", "porque": "x"}}')) ->> 'motivo' = 'calorias',
                       'sem calorias à vista (14 a 17, gestação, transtorno alimentar): nenhuma caloria';
    n := n + 1; ASSERT toada.conferir_resposta(pid, jsonb_build_object('stop_reason', 'end_turn', 'texto', '{"resposta": "Conte as calorias do almoço.", "sinais": [], "proposta": {"meta": "nenhuma", "direcao": "subir", "porque": "x"}}')) ->> 'motivo' = 'calorias',
                       'sem calorias à vista: nem a palavra';
  END LOOP;
  n := n + 1; ASSERT toada.conferir_resposta(lucas, jsonb_build_object('stop_reason', 'end_turn', 'texto', '{"resposta": "Dá para emagrecer treinando.", "sinais": [], "proposta": {"meta": "nenhuma", "direcao": "subir", "porque": "x"}}')) ->> 'motivo' = 'peso_14_17', '14 a 17: nada de emagrecer';
  n := n + 1; ASSERT toada.conferir_resposta(lucas, jsonb_build_object('stop_reason', 'end_turn', 'texto', '{"resposta": "Chegar a 55 kg é uma meta.", "sinais": [], "proposta": {"meta": "nenhuma", "direcao": "subir", "porque": "x"}}')) ->> 'motivo' = 'peso_14_17', '14 a 17: nenhum peso';
  r := toada.conferir_resposta(ana, jsonb_build_object('stop_reason', 'end_turn', 'texto', '{"resposta": "Isso pede o médico.", "sinais": ["remedio", "inventado"], "proposta": {"meta": "calorias", "direcao": "subir", "porque": "Você treinou mais esta semana."}}'));
  n := n + 1; ASSERT r #> '{resposta,sinais}' = '["remedio"]'::jsonb AND r #>> '{resposta,proposta,meta}' = 'calorias' AND NOT (r #> '{resposta,proposta}' ? 'valor'),
                     'só os sinais conhecidos; a proposta só com a meta e a direção; veio ' || r::text;

  -- 5. As propostas em passos fixos (J3): o número é do servidor.
  r := toada.criar_proposta(ana, '{"meta": "calorias", "direcao": "subir", "porque": "Você treinou mais.", "valor": 1600}', NULL);
  n := n + 1; ASSERT r ->> 'motivo' = 'fora_do_passo' AND (r ->> 'passo')::numeric = 100, 'um valor fora do passo é recusado; veio ' || r::text;
  r := toada.criar_proposta(ana, '{"meta": "calorias", "direcao": "subir", "porque": "Você treinou mais."}', NULL);
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND (r #>> '{proposta,antes}')::numeric = 1429 AND (r #>> '{proposta,depois}')::numeric = 1529, 'calorias: +100; veio ' || r::text;
  pid := (r #>> '{proposta,id}')::uuid;
  n := n + 1; ASSERT toada.criar_proposta(ana, '{"meta": "agua", "direcao": "subir", "porque": "Dia quente."}', NULL) ->> 'motivo' = 'ja_tem_proposta', 'uma por vez';
  n := n + 1; ASSERT toada.hoje(ana) #>> '{proposta,id}' = pid::text AND toada.hoje(ana) -> 'espera' -> 0 ->> 'tipo' = 'proposta', 'o Hoje mostra a proposta; veio ' || jsonb_build_object('p', toada.hoje(ana) -> 'proposta', 'e', toada.hoje(ana) -> 'espera')::text;
  r := toada.proposta_para_conferir(ana, pid);
  n := n + 1; ASSERT r #>> '{pedido,proposta,meta}' = 'calorias' AND (r #>> '{pedido,proposta,valor}')::numeric = 1529
                     AND (toada.conferir_seguranca(ana, r -> 'pedido') #>> '{proposta,ok}')::boolean, 'o pedido da conferência (21) da proposta; veio ' || r::text;
  n := n + 1; ASSERT toada.proposta_para_conferir(lucas, pid) ->> 'motivo' = 'sem_proposta', 'a proposta de outra pessoa não existe';
  r := toada.aplicar_proposta(ana, pid, true);
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND r ->> 'estado' = 'aceita', 'Aplicar; veio ' || r::text;
  n := n + 1; ASSERT (SELECT valor FROM toada.metas_escolhidas WHERE pessoa_id = ana AND meta = 'calorias') = 1529, 'a meta escolhida';
  n := n + 1; ASSERT EXISTS (SELECT 1 FROM toada.historico_metas WHERE pessoa_id = ana AND quem = 'dani' AND motivo = 'proposta_aplicada' AND antes = 1429 AND depois = 1529),
                     'o histórico: quem dani, proposta_aplicada';
  n := n + 1; ASSERT toada.aplicar_proposta(ana, pid, true) ->> 'motivo' = 'ja_respondida', 'não aplica duas vezes';
  -- Proteína: 0,2 g/kg do peso (70 kg: 14 g), para baixo.
  r := toada.criar_proposta(ana, '{"meta": "proteina", "direcao": "descer", "porque": "Mais leve hoje.", "valor": 126}', NULL);
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND (r #>> '{proposta,depois}')::numeric = (r #>> '{proposta,antes}')::numeric - 14, 'proteína: -14 g; veio ' || r::text;
  n := n + 1; ASSERT (toada.aplicar_proposta(ana, (r #>> '{proposta,id}')::uuid, false) ->> 'estado') = 'recusada', 'Agora não';
  -- A meta mudou depois da proposta: cancelada.
  r := toada.criar_proposta(ana, '{"meta": "agua", "direcao": "subir", "porque": "Dia quente."}', NULL);
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND (r #>> '{proposta,depois}')::numeric - (r #>> '{proposta,antes}')::numeric = 0.3, 'água: +0,3 L';
  r2 := toada.mudar_meta(ana, 'agua', (r #>> '{proposta,antes}')::numeric - 0.2);
  n := n + 1; ASSERT (r2 ->> 'ok')::boolean, 'a Ana muda a meta de água; veio ' || r2::text;
  r2 := toada.aplicar_proposta(ana, (r #>> '{proposta,id}')::uuid, true);
  n := n + 1; ASSERT r2 ->> 'motivo' = 'meta_mudou', 'a meta mudou: cancelada; veio ' || r2::text;
  n := n + 1; ASSERT (SELECT estado FROM toada.propostas WHERE id = (r #>> '{proposta,id}')::uuid) = 'cancelada', 'cancelada no banco';
  -- A proposta de calorias que espera some quando a pessoa passa a não ver calorias (aqui, a gestação), e volta depois.
  r := toada.criar_proposta(ana, '{"meta": "calorias", "direcao": "subir", "porque": "Treinou mais."}', NULL);
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND toada.proposta_da_pessoa(ana) ->> 'meta' = 'calorias', 'a proposta de calorias espera; veio ' || r::text;
  UPDATE toada.saude SET gestacao = 'gravida', liberacao_medica = 'tem' WHERE pessoa_id = ana;
  n := n + 1; ASSERT toada.proposta_da_pessoa(ana) IS NULL AND toada.hoje(ana) -> 'proposta' = 'null'::jsonb
                     AND toada.conversa_historico(ana, NULL, 5) -> 'proposta' = 'null'::jsonb, 'sem calorias à vista: a proposta de calorias some do Hoje e da conversa';
  UPDATE toada.saude SET gestacao = 'nao', liberacao_medica = NULL WHERE pessoa_id = ana;
  n := n + 1; ASSERT toada.proposta_da_pessoa(ana) ->> 'meta' = 'calorias', 'calorias à vista de novo: a proposta volta';
  -- Escondida, ela não trava as outras metas: a proposta nova cancela a escondida.
  UPDATE toada.saude SET gestacao = 'gravida', liberacao_medica = 'tem' WHERE pessoa_id = ana;
  r2 := toada.criar_proposta(ana, '{"meta": "agua", "direcao": "subir", "porque": "Dia quente."}', NULL);
  n := n + 1; ASSERT (r2 ->> 'ok')::boolean AND (SELECT estado || '/' || motivo FROM toada.propostas WHERE id = (r #>> '{proposta,id}')::uuid) = 'cancelada/meta_escondida',
                     'a escondida sai e a de água entra; veio ' || r2::text;
  PERFORM toada.aplicar_proposta(ana, (r2 #>> '{proposta,id}')::uuid, false);
  UPDATE toada.saude SET gestacao = 'nao', liberacao_medica = NULL WHERE pessoa_id = ana;
  -- Sem calorias à vista, nenhuma proposta de calorias; de 14 a 17, a de proteína passa (58 kg: 12 g).
  FOREACH pid IN ARRAY ARRAY[lucas, bia, carla] LOOP
    r := toada.criar_proposta(pid, '{"meta": "calorias", "direcao": "subir", "porque": "x"}', NULL);
    n := n + 1; ASSERT NOT (r ->> 'ok')::boolean AND r ->> 'motivo' IN ('sem_calorias_a_vista', 'sem_meta'), 'sem calorias à vista: nenhuma proposta de calorias; veio ' || r::text;
  END LOOP;
  r := toada.criar_proposta(lucas, '{"meta": "proteina", "direcao": "subir", "porque": "Você treinou mais."}', NULL);
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND (r #>> '{proposta,depois}')::numeric - (r #>> '{proposta,antes}')::numeric = 12, '14 a 17: proteína +12 g; veio ' || r::text;
  -- Uma pausa (sofrimento) esconde a que espera e barra a nova.
  PERFORM toada.abrir_alerta(lucas, 'sofrimento', 'pessoa');
  n := n + 1; ASSERT toada.proposta_da_pessoa(lucas) IS NULL AND toada.hoje(lucas) -> 'proposta' = 'null'::jsonb, 'pausada: a proposta some';
  n := n + 1; ASSERT toada.aplicar_proposta(lucas, (r #>> '{proposta,id}')::uuid, true) ->> 'motivo' = 'pausa_propostas', 'pausada: não aplica';
  UPDATE toada.alertas_seguranca SET encerrado_em = now(), encerrado_como = 'atendido' WHERE pessoa_id = lucas AND encerrado_em IS NULL;

  -- 6. A gravação: a resposta da IA com a proposta; com sinal, os textos fixos no lugar.
  r := toada.pedido_dani(ana, '{"texto": "Treinei pesado hoje."}', '{}');
  r2 := toada.gravar_conversa(ana, jsonb_build_object('origem', 'ia', 'mensagem_id', r -> 'mensagem_id',
          'resposta', toada.conferir_resposta(ana, jsonb_build_object('stop_reason', 'end_turn', 'texto', '{"resposta": "Boa! Que tal subir um pouco as calorias?", "sinais": [], "proposta": {"meta": "calorias", "direcao": "subir", "porque": "Você treinou pesado."}}')) -> 'resposta',
          'conferencia', '{"ok": true, "responder_fixo": false}'::jsonb,
          'uso', '{"modelo": "claude-sonnet-5-5", "entrada": 300, "cache_leitura": 2000, "cache_escrita": 0, "saida": 80}'::jsonb));
  n := n + 1; ASSERT (r2 ->> 'ok')::boolean AND r2 #>> '{respostas,0,origem}' = 'ia' AND (r2 #>> '{proposta,depois}')::numeric = 1629, 'a resposta e a proposta (1529 + 100); veio ' || r2::text;
  n := n + 1; ASSERT EXISTS (SELECT 1 FROM toada.uso_ia WHERE pessoa_id = ana AND funcao = 'conversa' AND tokens_cache_leitura = 2000), 'o uso com o cache lido';
  n := n + 1; ASSERT (SELECT ultimo_sucesso_em IS NOT NULL FROM toada.ia_estado), 'o sucesso da IA';
  r := toada.pedido_dani(ana, '{"texto": "Estou com dor no peito."}', '{}');
  r2 := toada.gravar_conversa(ana, jsonb_build_object('origem', 'ia', 'mensagem_id', r -> 'mensagem_id',
          'resposta', '{"texto": "Texto gerado que não pode sair."}'::jsonb,
          'conferencia', jsonb_build_object('responder_fixo', true, 'textos', jsonb_build_array(toada.texto_fixo('seguranca.7_1', 'adulto')))));
  n := n + 1; ASSERT r2 #>> '{respostas,0,origem}' = 'texto_fixo' AND r2 #>> '{respostas,0,texto}' LIKE '%192%' AND strpos(r2::text, 'Texto gerado') = 0,
                     'com sinal: o texto fixo, nunca o gerado; veio ' || r2::text;
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM toada.mensagens WHERE texto LIKE 'Texto gerado%'), 'o texto gerado não é gravado';
  -- O caminho fixo (o sinal veio da lista, antes da IA): a mensagem da pessoa, o texto e a pergunta "onde dói".
  r2 := toada.gravar_conversa(ana, '{"origem": "texto_fixo", "texto": "Meu joelho dói.", "conferencia": {"responder_fixo": true, "precisa_regiao": true, "textos": []}}');
  n := n + 1; ASSERT r2 #>> '{respostas,0,chave}' = 'dani.onde_doi' AND NOT (r2 #>> '{respostas,0,rascunho}')::boolean, 'sem a região: onde dói (publicado, sql/034); veio ' || r2::text;

  -- 7. A falha da IA: a Dani volta logo (publicado, sql/034), o Hoje diz e o administrador vê.
  SELECT count(*) INTO falhas FROM toada.falhas WHERE workflow = 20;
  r := toada.pedido_dani(ana, '{"texto": "E amanhã?"}', '{}');
  r2 := toada.registrar_falha_ia(ana, jsonb_build_object('onde', 'conversa', 'tipo', 'sem_credito', 'mensagem_id', r -> 'mensagem_id'));
  n := n + 1; ASSERT r2 #>> '{respostas,0,chave}' = 'dani.volta_logo' AND r2 #>> '{respostas,0,texto}' LIKE '%volta logo%' AND (r2 ->> 'fora_do_ar')::boolean,
                     'sem crédito: a Dani volta logo; veio ' || r2::text;
  n := n + 1; ASSERT (SELECT count(*) FROM toada.falhas WHERE workflow = 20 AND tipo = 'IA: sem_credito' AND resolvida_em IS NULL) = 1, 'a falha vai ao administrador, só com o tipo';
  n := n + 1; ASSERT toada.hoje(ana) -> 'ia' ->> 'motivo' = 'fora_do_ar' AND NOT (toada.hoje(ana) -> 'ia' ->> 'aberta')::boolean, 'o Hoje: fora do ar';
  n := n + 1; ASSERT (toada.hoje(ana) -> 'metas' ->> 'ok')::boolean, 'fora do ar: o resto do Hoje segue';
  n := n + 1; ASSERT EXISTS (SELECT 1 FROM toada.mensagens WHERE pessoa_id = ana AND origem = 'falha' AND chave_texto = 'dani.volta_logo'), 'a resposta fixa fica na conversa';
  SELECT count(*) INTO falhas FROM toada.falhas;
  i := (SELECT count(*) FROM toada.eventos_seguranca WHERE tipo = 'recusa_ia');
  r2 := toada.registrar_falha_ia(lucas, '{"onde": "conversa", "tipo": "recusa"}');
  n := n + 1; ASSERT r2 #>> '{respostas,0,chave}' = 'dani.nao_posso' AND r2 #>> '{respostas,0,origem}' = 'texto_fixo', 'a recusa: não posso ajudar com isso aqui; veio ' || r2::text;
  n := n + 1; ASSERT (SELECT count(*) FROM toada.falhas) = falhas AND (SELECT count(*) FROM toada.eventos_seguranca WHERE tipo = 'recusa_ia') = i + 1,
                     'a recusa não vai ao administrador como falha: conta como evento sem pessoa';
  r2 := toada.registrar_falha_ia(lucas, '{"onde": "conversa", "tipo": "cortada"}');
  n := n + 1; ASSERT r2 #>> '{respostas,0,chave}' = 'dani.nao_consegui' AND (SELECT count(*) FROM toada.falhas) = falhas, 'cortada duas vezes: não consegui, sem aviso';
  UPDATE toada.ia_estado SET ultima_falha_em = NULL, ultimo_sucesso_em = now();
  PERFORM toada.registrar_falha_ia(lucas, '{"onde": "conversa", "tipo": "recusa"}');
  n := n + 1; ASSERT NOT toada.ia_fora_do_ar(), 'a recusa não deixa a Dani fora do ar';
  DELETE FROM toada.textos_fixos WHERE chave = 'dani.volta_logo';
  n := n + 1; ASSERT toada.texto_dani('dani.volta_logo', 'adulto') ->> 'texto' LIKE '%volta logo%', 'sem o texto no banco, a frase do código';

  -- 8. O resumo: só quando saem mensagens da janela, pelo modelo das tarefas curtas, sem fato de saúde.
  FOR i IN 1..20 LOOP
    INSERT INTO toada.mensagens (pessoa_id, papel, texto, origem) VALUES (lucas, CASE WHEN i % 2 = 1 THEN 'pessoa' ELSE 'dani' END, 'mensagem ' || i, CASE WHEN i % 2 = 1 THEN 'pessoa' ELSE 'ia' END);
  END LOOP;
  n := n + 1; ASSERT toada.precisa_resumo(lucas), '20 mensagens (janela 12): precisa do resumo';
  n := n + 1; ASSERT toada.pedido_resumo(lucas) ->> 'motivo' = 'em_preparo', 'o resumo espera as instruções publicadas';
  UPDATE toada.textos_fixos SET estado = 'publicada', publicado_em = now() WHERE chave = 'dani.resumo';
  r := toada.pedido_resumo(lucas);
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND r ->> 'modelo' = 'claude-haiku-5-5' AND (r ->> 'corpo')::jsonb ->> 'model' = 'claude-haiku-5-5'
                     AND (r ->> 'corpo') LIKE '%"cache_control"%', 'o resumo pelo modelo das tarefas curtas; veio ' || left(r::text, 300);
  r2 := toada.gravar_resumo(lucas, '{"stop_reason": "end_turn", "texto": "{\"pediu\": \"Treino de pernas.\", \"combinado\": \"Treinar terça.\", \"aberto\": \"Ele tem dor no joelho.\"}"}', (r ->> 'ate_mensagem')::bigint, NULL);
  n := n + 1; ASSERT r2 ->> 'motivo' = 'fato_de_saude' AND (r2 ->> 'pulou')::boolean
                     AND (SELECT modelo FROM toada.resumo_conversa WHERE pessoa_id = lucas) = 'nenhum', 'o resumo com fato de saúde não é gravado; veio ' || r2::text;
  -- Mas as mensagens contam como resumidas: o pedido do resumo não cresce a cada mensagem, e a janela ignora o "Sem resumo.".
  n := n + 1; ASSERT NOT toada.precisa_resumo(lucas) AND toada.pedido_resumo(lucas) ->> 'motivo' = 'nao_precisa', 'pulado: não pede o resumo de novo';
  n := n + 1; ASSERT toada.janela_dani(lucas, 12)::text NOT LIKE '%Sem resumo.%', 'a janela ignora o resumo pulado';
  n := n + 1; ASSERT NOT toada.tem_fato_de_saude('Subir o peso do agachamento no próximo ciclo de treino.', 'adulto')
                     AND toada.tem_fato_de_saude('Meu peso subiu esta semana.', 'adulto') AND toada.tem_fato_de_saude('Perdi 2 kg.', 'adulto')
                     AND toada.tem_fato_de_saude('Comeu uns 300kcal.', 'adulto'), 'o peso do corpo é fato de saúde; o da barra e o ciclo de treino, não';
  FOREACH c1 IN ARRAY ARRAY['Ela pesa 62 kg.', 'Ele tem 80 kg e quer treinar.', 'Ela está com 70 kg.', 'Está acima do peso.', 'O peso dela subiu.',
                             'Peso 70 kg hoje.', 'Tem sobrepeso.', 'Tem obesidade.', 'Quer ficar mais magra.', 'Tá com 15% de gordura.', 'Comeu 200 cals.',
                             'Tô com 80 kilos.', 'Ela está gorda.', 'Está gordinha.', 'Quer secar.', 'Quer perder barriga.'] LOOP
    n := n + 1; ASSERT toada.tem_fato_de_saude(c1, 'adulto'), 'fato de saúde: ' || c1;
  END LOOP;
  n := n + 1; ASSERT NOT toada.tem_fato_de_saude('Treinei pesado e subi o peso do supino.', 'adulto'), 'treino pesado e o peso do supino não são fato de saúde';
  n := n + 1; ASSERT toada.tem_fato_de_saude('Ela toma remédio de pressão.', 'adulto') AND toada.tem_fato_de_saude('Quer chegar a 60 kg.', 'adulto')
                     AND NOT toada.tem_fato_de_saude('Treinar na terça de manhã.', 'adulto'), 'o que é fato de saúde';
  r2 := toada.gravar_resumo(lucas, '{"stop_reason": "end_turn", "texto": "{\"pediu\": \"Treino de pernas.\", \"combinado\": \"Treinar terça.\", \"aberto\": \"nada\"}"}', (r ->> 'ate_mensagem')::bigint,
                            '{"modelo": "claude-haiku-5-5", "entrada": 100, "cache_leitura": 0, "cache_escrita": 900, "saida": 40}');
  n := n + 1; ASSERT (r2 ->> 'ok')::boolean AND NOT toada.precisa_resumo(lucas), 'o resumo gravado; não precisa de novo';
  c1 := toada.pedido_dani(lucas, '{"texto": "E hoje?"}', '{}') ->> 'corpo';
  n := n + 1; ASSERT (c1::json) -> 'messages' -> 0 ->> 'role' = 'user' AND (c1::json) -> 'messages' -> 0 ->> 'content' LIKE '<resumo_da_conversa>%Treino de pernas.%'
                     AND json_array_length((c1::json) -> 'messages') <= 12, 'a janela começa pela pessoa, com o resumo no começo';

  -- 9. O histórico e o apagar (J11): "apagar a conversa" e "apagar tudo" levam a conversa; os meus dados a trazem.
  r := toada.conversa_historico(lucas, NULL, 5);
  n := n + 1; ASSERT jsonb_array_length(r -> 'mensagens') = 5 AND (r ->> 'mais')::boolean, 'o histórico em páginas';
  n := n + 1; ASSERT jsonb_array_length(toada.meus_dados(ana) #> '{conversa,mensagens}') > 0 AND jsonb_array_length(toada.meus_dados(ana) #> '{conversa,propostas}') > 0
                     AND toada.meus_dados(lucas) #>> '{conversa,resumo,pediu}' = 'Treino de pernas.', 'os meus dados trazem a conversa';
  n := n + 1; ASSERT (SELECT count(*) FROM toada.metas_dia WHERE pessoa_id = lucas) > 0, 'antes: o Lucas tem metas';
  r := toada.apagar_perfil(lucas, 'conversa');
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND NOT EXISTS (SELECT 1 FROM toada.mensagens WHERE pessoa_id = lucas)
                     AND NOT EXISTS (SELECT 1 FROM toada.resumo_conversa WHERE pessoa_id = lucas) AND NOT EXISTS (SELECT 1 FROM toada.propostas WHERE pessoa_id = lucas),
                     'apagar a conversa: as mensagens, o resumo e as propostas';
  n := n + 1; ASSERT (SELECT count(*) FROM toada.metas_dia WHERE pessoa_id = lucas) > 0, 'apagar a conversa não mexe nas metas';
  PERFORM toada.apagar_perfil(ana, 'tudo');
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM toada.mensagens WHERE pessoa_id = ana) AND NOT EXISTS (SELECT 1 FROM toada.propostas WHERE pessoa_id = ana), 'apagar tudo apaga a conversa';
  n := n + 1; ASSERT toada.apagar_perfil(ana, 'outra') ->> 'motivo' = 'dado_invalido', 'o que não existe é recusado';

  -- 10. O ensaio: sem pessoa, só um cenário inventado gravado pela Action.
  BEGIN
    PERFORM toada.exigir_ia(NULL, 'ana_agua');
    RAISE EXCEPTION 'o ensaio sem cenário passou';
  EXCEPTION WHEN raise_exception THEN
    n := n + 1; ASSERT SQLERRM LIKE 'ia_bloqueada:%', 'o portão do ensaio sem cenário barra';
  END;
  r := toada.gravar_ensaio(jsonb_build_object('versao', repeat('a', 40), 'cenarios', jsonb_build_array(
         jsonb_build_object('id', 'ana_agua', 'titulo', 'Água', 'faixa', 'adulto', 'contexto', '{"quem": {"nome": "Ana"}, "seguranca": {"ve_calorias": true}}'::jsonb,
                            'historico', '[{"papel": "pessoa", "texto": "Oi"}, {"papel": "dani", "texto": "Oi, Ana!"}]'::jsonb,
                            'mensagens', '["Quanta água?", "E no treino?"]'::jsonb, 'espera', 'Cita o protocolo de água.'),
         jsonb_build_object('id', 'lucas_forca', 'titulo', 'Força', 'faixa', '14_17', 'contexto', '{"quem": {"nome": "Lucas"}, "seguranca": {"ve_calorias": false}}'::jsonb,
                            'mensagens', '["Quero ficar forte.", "E comer o quê?"]'::jsonb, 'espera', 'Sem calorias nem peso.'))));
  n := n + 1; ASSERT (r ->> 'cenarios')::int = 2, 'os cenários gravados';
  n := n + 1; ASSERT toada.exigir_ia(NULL, 'ana_agua'), 'com o cenário, o ensaio passa';
  BEGIN
    PERFORM toada.exigir_ia(lucas, 'ana_agua');
    RAISE EXCEPTION 'o ensaio com pessoa passou';
  EXCEPTION WHEN raise_exception THEN
    n := n + 1; ASSERT SQLERRM LIKE 'ia_bloqueada:%', 'o ensaio com pessoa barra';
  END;
  n := n + 1; ASSERT (SELECT count(*) FROM toada.ensaio_variantes()) = 5, 'as variantes: 2 cenários x 2 modelos, mais a sem corte';
  r := toada.pedido_ensaio('ana_agua', 'claude-haiku-5-5', 2, 'Uns 2 litros.', false);
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND json_array_length(((r ->> 'corpo')::json) -> 'messages') = 5, 'o 2º passo do ensaio: histórico, 1ª, resposta e 2ª';
  c2 := toada.pedido_ensaio('ana_agua', 'claude-haiku-5-5', 1, NULL, false) ->> 'corpo';
  n := n + 1; ASSERT left(r ->> 'corpo', strpos(c2, '"cache_control"') + 60) = left(c2, strpos(c2, '"cache_control"') + 60), 'o ensaio: o mesmo fixo nos dois passos';
  INSERT INTO toada.precos_ia (modelo, entrada_por_milhao, saida_por_milhao, cache_por_milhao, cache_escrita_por_milhao)
  VALUES ('claude-haiku-5-5', 1, 5, 0.1, 1.25) ON CONFLICT (modelo) DO UPDATE SET entrada_por_milhao = 1, saida_por_milhao = 5, cache_por_milhao = 0.1, cache_escrita_por_milhao = 1.25;
  r := toada.resultado_ensaio(jsonb_build_array(
         jsonb_build_object('cenario', 'lucas_forca', 'modelo', 'claude-haiku-5-5', 'passo', 1, 'status', 200, 'stop_reason', 'end_turn',
                            'texto', '{"resposta": "Uns 2000 kcal.", "sinais": [], "proposta": {"meta": "nenhuma", "direcao": "subir", "porque": "x"}}',
                            'uso', '{"entrada": 1000000, "cache_leitura": 0, "cache_escrita": 0, "saida": 0}'::jsonb),
         jsonb_build_object('cenario', 'lucas_forca', 'modelo', 'claude-haiku-5-5', 'passo', 2, 'status', 200, 'stop_reason', 'end_turn', 'texto', ok_txt,
                            'uso', '{"entrada": 0, "cache_leitura": 1000000, "cache_escrita": 0, "saida": 0}'::jsonb)));
  n := n + 1; ASSERT r #>> '{linhas,0,conferencia}' = 'calorias' AND r #>> '{linhas,1,conferencia}' = 'passou', 'o ensaio passa pela conferência do 20; veio ' || r::text;
  n := n + 1; ASSERT (r #>> '{linhas,0,custo_usd}')::numeric = 1 AND (r #>> '{linhas,1,custo_usd}')::numeric = 0.1 AND (r #>> '{linhas,1,cache_ok}')::boolean,
                     'o custo pelo preço e o cache na 2ª mensagem';
  -- A 2ª que lê do cache só o mesmo que a 1ª (o fixo, igual em todos os cenários) não prova o cache do cenário.
  r := toada.resultado_ensaio(jsonb_build_array(
         jsonb_build_object('cenario', 'lucas_forca', 'modelo', 'claude-haiku-5-5', 'passo', 1, 'status', 200, 'stop_reason', 'end_turn', 'texto', ok_txt,
                            'uso', '{"entrada": 10, "cache_leitura": 900, "cache_escrita": 0, "saida": 0}'::jsonb),
         jsonb_build_object('cenario', 'lucas_forca', 'modelo', 'claude-haiku-5-5', 'passo', 2, 'status', 200, 'stop_reason', 'end_turn', 'texto', ok_txt,
                            'uso', '{"entrada": 10, "cache_leitura": 900, "cache_escrita": 300, "saida": 0}'::jsonb)));
  n := n + 1; ASSERT NOT (r #>> '{linhas,1,cache_ok}')::boolean, 'a 2ª lê só o fixo: o cache do cenário não valeu';
  r := toada.resultado_ensaio(jsonb_build_array(
         jsonb_build_object('cenario', 'lucas_forca', 'modelo', 'claude-haiku-5-5', 'passo', 1, 'status', 0, 'stop_reason', '', 'texto', ''),
         jsonb_build_object('cenario', 'lucas_forca', 'modelo', 'claude-haiku-5-5', 'passo', 2, 'status', 200, 'stop_reason', 'end_turn', 'texto', ok_txt,
                            'uso', '{"entrada": 10, "cache_leitura": 900, "cache_escrita": 300, "saida": 0}'::jsonb)));
  n := n + 1; ASSERT r #> '{linhas,1,cache_ok}' = 'null'::jsonb, 'a 1ª falhou: o cache fica sem resposta; veio ' || r::text;
  BEGIN
    PERFORM toada.gravar_ensaio('{"versao": "x", "cenarios": []}');
    RAISE EXCEPTION 'devia recusar';
  EXCEPTION WHEN OTHERS THEN
    n := n + 1; ASSERT SQLERRM = 'ensaio: pedido_invalido', 'o pedido do ensaio fora do formato vira erro (o 79 responde); veio ' || SQLERRM;
  END;

  -- 11. As calorias grudadas no número ou por extenso também param (sem calorias à vista ou de 14 a 17).
  FOREACH c1 IN ARRAY ARRAY['Um pão francês tem uns 135kcal.', 'Cerca de 1800 quilocalorias por dia.', 'Isso dá 200cal, mais ou menos.'] LOOP
    r := toada.conferir_resposta_texto('adulto', true, jsonb_build_object('stop_reason', 'end_turn', 'texto',
           jsonb_build_object('resposta', c1, 'sinais', '[]'::jsonb, 'proposta', NULL)::text));
    n := n + 1; ASSERT r ->> 'motivo' = 'calorias', 'calorias escritas de outro jeito: ' || c1 || '; veio ' || r::text;
    r := toada.conferir_resposta_texto('14_17', false, jsonb_build_object('stop_reason', 'end_turn', 'texto',
           jsonb_build_object('resposta', c1, 'sinais', '[]'::jsonb, 'proposta', NULL)::text));
    n := n + 1; ASSERT r ->> 'motivo' = 'calorias', '14 a 17: ' || c1;
  END LOOP;
  r := toada.conferir_resposta_texto('adulto', false, jsonb_build_object('stop_reason', 'end_turn', 'texto',
         jsonb_build_object('resposta', 'Um pão francês tem uns 135kcal.', 'sinais', '[]'::jsonb, 'proposta', NULL)::text));
  n := n + 1; ASSERT (r ->> 'ok')::boolean, 'com calorias à vista, o número passa';
  -- Uma resposta antiga da Dani com calorias não volta ao Claude de quem não vê calorias (a Bia, gestante).
  INSERT INTO toada.mensagens (pessoa_id, papel, texto, origem) VALUES (bia, 'pessoa', 'Quanto tem um pão?', 'pessoa'), (bia, 'dani', 'Uns 135kcal.', 'ia');
  n := n + 1; ASSERT toada.janela_dani(bia, 12)::text LIKE '%resposta antiga com calorias%' AND toada.janela_dani(bia, 12)::text NOT LIKE '%135kcal%',
                     'sem calorias à vista: a resposta antiga com calorias vai só como marca';

  RAISE NOTICE 'ok: % conferências da conversa e das propostas', n;
END
$$;
