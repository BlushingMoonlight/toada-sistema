-- testes/sql/relogios_analise.sql — O teste da análise da sessão (sql/052, DEC-305): a regra fixa (as parecidas, as
-- diferenças acima da menor mudança que importa, o contexto), o portão da IA, o pedido, a conferência e a gravação.
--
-- O que é: pessoas e treinos inventados, numa transação que volta atrás no fim (o scripts/testar_sql.mjs roda com
-- ROLLBACK). Nenhum dado de pessoa real: e-mails @exemplo.test, a Ana (32) de jornadas.md e um adolescente de 15.

ALTER TABLE toada.pessoas DISABLE TRIGGER pessoa_aceita;

DO $$
DECLARE
  hoje date := (now() AT TIME ZONE 'America/Sao_Paulo')::date;
  ana  uuid := gen_random_uuid();
  bia  uuid := gen_random_uuid();
  atv  uuid;
  atb  uuid;
  r jsonb; i integer; h text;
  boa  jsonb := jsonb_build_object('stop_reason', 'end_turn', 'texto', '{"o_que_foi": "Corrida leve de 8 km, a 6:00/km (Polar).", "mudou": ["No mesmo ritmo das últimas corridas leves, a sua FC ficou 8 bpm mais alta (Polar)."], "explica": "", "fazer": "Nada muda no plano."}');
  uso  jsonb := '{"modelo": "claude-sonnet-5-5", "entrada": 1000, "cache_leitura": 0, "cache_escrita": 900, "saida": 200}';
BEGIN
  INSERT INTO toada.pessoas (id, email, nome, data_nascimento, estado, rotina_trabalho) VALUES
    (ana, 'ana@exemplo.test', 'Ana', (hoje - interval '32 years')::date, 'ativa', 'sentado'),
    (bia, 'bia@exemplo.test', 'Bia', (hoje - interval '15 years')::date, 'ativa', 'sentado');
  -- Quatro corridas leves parecidas (8 km a 6:00/km, FC 150) e a de hoje, com a FC 8 mais alta.
  FOR i IN 1..4 LOOP
    INSERT INTO toada.atividades (pessoa_id, id_local, modalidade, tipo, iniciada_em, dia, distancia_km, duracao_min, fc_media, esforco)
    VALUES (ana, 'teste-corrida-' || i, 'corrida', 'leve', now() - make_interval(days => i * 3), hoje - i * 3, 8 + (i % 2) * 0.2, 48, 150, 4);
  END LOOP;
  INSERT INTO toada.atividades (pessoa_id, id_local, modalidade, tipo, iniciada_em, dia, distancia_km, duracao_min, fc_media, esforco, gasto_toada)
  VALUES (ana, 'teste-corrida-hoje', 'corrida', 'leve', now() - interval '1 hour', hoje, 8, 48, 158, 4, 600) RETURNING id INTO atv;
  -- Uma corrida rápida não é parecida.
  INSERT INTO toada.atividades (pessoa_id, id_local, modalidade, tipo, iniciada_em, dia, distancia_km, duracao_min, fc_media)
  VALUES (ana, 'teste-corrida-rapida', 'corrida', 'leve', now() - interval '2 days', hoje - 2, 8, 38, 170);

  r := toada.analise_sessao_regras(ana, atv);
  ASSERT (r #>> '{parecidas,quantas}')::int = 4, 'as quatro parecidas, sem a rápida: ' || r;
  ASSERT (r ->> 'pode_falar_em_tendencia')::boolean, 'quatro: pode falar em tendência';
  ASSERT r #>> '{diferencas,0,dado}' = 'fc_media_mesmo_ritmo' AND (r #>> '{diferencas,0,diferenca}')::int = 8, 'a FC 8 bpm mais alta';
  ASSERT jsonb_array_length(r -> 'diferencas') = 1, 'o esforço igual não passa';
  ASSERT (r #>> '{sessao,calorias,toada}')::int = 600, 'adulto: as calorias';
  ASSERT (r #>> '{sessao,ritmo_min_km}')::numeric = 6, 'o ritmo';
  ASSERT toada.analise_sessao_regras(bia, atv) ->> 'motivo' = 'nao_encontrado', 'a atividade de outra pessoa: nada';
  RAISE NOTICE 'ok: a regra fixa escolhe, mede e junta o contexto';

  -- O portão: sem a IA fora do Brasil, o texto; sem as instruções publicadas, em_preparo.
  ASSERT toada.pedido_analise(ana, atv) ->> 'motivo' = 'sem_ia' AND toada.pedido_analise(ana, atv) ->> 'texto' LIKE 'A análise do treino usa a IA%', 'sem a IA: o texto';
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, registrado_em)
  SELECT p, t, true, 'ia-fora-v2-rascunho', now() - interval '1 hour' FROM unnest(ARRAY[ana, bia]) p, unnest(ARRAY['saude', 'ia_fora_do_brasil']) t;
  ASSERT toada.pedido_analise(ana, atv) ->> 'motivo' = 'em_preparo', 'instruções em rascunho: em preparo';
  UPDATE toada.textos_fixos SET estado = 'publicada', publicado_em = now() WHERE chave = 'analise.instrucoes';
  r := toada.pedido_analise(ana, atv);
  ASSERT (r ->> 'ok')::boolean AND (r ->> 'corpo')::jsonb ->> 'model' = 'claude-sonnet-5-5', 'o pedido: ' || left(r::text, 300);
  ASSERT (r ->> 'corpo')::jsonb #>> '{messages,0,content}' LIKE '%fc_media_mesmo_ritmo%', 'a regra vai na mensagem';
  ASSERT (r ->> 'corpo')::jsonb #>> '{system,0,text}' NOT LIKE '%Ana%', 'nada da pessoa no fixo';
  h := r ->> 'regras_hash';
  ASSERT h ~ '^[0-9a-f]{32}$', 'o resumo da regra';
  RAISE NOTICE 'ok: o portão e o pedido';

  -- A conferência: o que não serve não grava; o bom grava, e a segunda vez vem pronta.
  ASSERT toada.conferir_analise(ana, atv, '{"stop_reason": "refusal", "texto": ""}', uso, 1, h) ->> 'motivo' = 'recusa', 'recusa';
  ASSERT toada.conferir_analise(ana, atv, '{"stop_reason": "end_turn", "texto": "não é json"}', uso, 1, h) ->> 'motivo' = 'json_invalido', 'json inválido';
  ASSERT NOT EXISTS (SELECT 1 FROM toada.analises_sessao WHERE atividade_id = atv), 'nada gravado';
  ASSERT toada.conferir_analise(ana, atv, boa, uso, 1, 'outra-regra') ->> 'motivo' = 'mudou', 'a regra mudou durante a chamada: não grava';
  ASSERT toada.conferir_analise(ana, atv, jsonb_build_object('stop_reason', 'end_turn', 'texto',
    '{"o_que_foi": "Corrida leve.", "mudou": [], "explica": "", "fazer": "Siga esta dieta."}'), uso, 1, h) ->> 'motivo' = 'palavra_proibida', 'a palavra que a Dani nunca usa';
  r := toada.conferir_analise(ana, atv, boa, uso, 1, h);
  ASSERT r #>> '{pronta,texto,o_que_foi}' LIKE 'Corrida leve%' AND r #> '{pronta,texto,explica}' = 'null'::jsonb, 'gravou: ' || r;
  ASSERT (toada.pedido_analise(ana, atv) #>> '{pronta,regras,sessao,calorias,toada}')::int = 600, 'a segunda vez vem pronta, com a sessão';
  ASSERT (SELECT count(*) FROM toada.uso_ia WHERE pessoa_id = ana) >= 3, 'o uso anotado';
  -- A pessoa corrigiu a atividade: a análise antiga sai.
  UPDATE toada.atividades SET esforco = 7 WHERE id = atv;
  ASSERT NOT EXISTS (SELECT 1 FROM toada.analises_sessao WHERE atividade_id = atv), 'a atividade mudou: a análise sai';
  -- A observação com dor no peito: nada vai ao Claude, vale o texto fixo.
  UPDATE toada.atividades SET observacao = 'senti dor no peito no fim' WHERE id = atv;
  r := toada.pedido_analise(ana, atv);
  ASSERT r ->> 'motivo' = 'sinal_de_risco' AND r ->> 'texto' LIKE '%SAMU, 192%' AND NOT r ? 'corpo', 'sinal de risco: o texto fixo; veio ' || r;
  RAISE NOTICE 'ok: a conferência e a gravação';

  -- De 14 a 17: sem calorias na regra, e um texto que fale delas não serve.
  INSERT INTO toada.atividades (pessoa_id, id_local, modalidade, tipo, iniciada_em, dia, distancia_km, duracao_min, gasto_toada)
  VALUES (bia, 'teste-bike-bia', 'bike', 'rua', now() - interval '1 hour', hoje, 20, 60, 400) RETURNING id INTO atb;
  ASSERT toada.analise_sessao_regras(bia, atb) #> '{sessao,calorias}' IS NULL, '14 a 17: sem calorias';
  ASSERT (toada.analise_sessao_regras(bia, atb) #>> '{sessao,velocidade_kmh}')::numeric = 20, 'a bike: a velocidade';
  ASSERT toada.conferir_analise(bia, atb, jsonb_build_object('stop_reason', 'end_turn', 'texto',
    '{"o_que_foi": "Pedalada de 20 km.", "mudou": [], "explica": "", "fazer": "Você gastou 400 calorias."}'), uso, 1, h) ->> 'motivo' = 'calorias', '14 a 17: calorias não';
  ASSERT toada.conferir_analise(bia, atb, jsonb_build_object('stop_reason', 'end_turn', 'texto',
    '{"o_que_foi": "Pedalada de 20 km.", "mudou": ["Você perdeu 1 kg."], "explica": "", "fazer": "Nada muda."}'), uso, 1, h) ->> 'motivo' = 'peso_14_17', '14 a 17: peso não';
  RAISE NOTICE 'ok: de 14 a 17';
END
$$;

ALTER TABLE toada.pessoas ENABLE TRIGGER pessoa_aceita;
