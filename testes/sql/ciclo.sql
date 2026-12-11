-- testes/sql/ciclo.sql — O teste do ciclo do treino, da semana leve e do teste de campo (sql/038, DEC-235 a DEC-237).
--
-- O que é: pessoas inventadas, numa transação que volta atrás no fim (o scripts/testar_sql.mjs roda com ROLLBACK).
--   Cada ASSERT confere uma regra. Nenhum dado de pessoa real: e-mails @exemplo.test, a Ana e o Lucas de jornadas.md.
--   O catálogo é o de conhecimento/exercicios.json, publicado como a Action publica.

ALTER TABLE toada.pessoas DISABLE TRIGGER pessoa_aceita;

\set catalogo `cat conhecimento/exercicios.json`
SELECT toada.publicar_conhecimento(jsonb_build_object('tipo', 'catalogo', 'arquivo', 'conhecimento/exercicios.json', 'resumo', repeat('a', 64),
  'dados', jsonb_build_object('id', 'treino.exercicios', 'versao', c ->> 'versao', 'titulo', c ->> 'titulo', 'area', 'treino',
                              'assina', '["CREF"]'::jsonb, 'vale_para', '{}'::jsonb, 'faixas', '["18+", "14-17"]'::jsonb,
                              'estado', c ->> 'estado', 'parametros', '{}'::jsonb, 'exercicios', '[]'::jsonb, 'texto', '',
                              'exercicios_catalogo', c -> 'exercicios')))
  FROM (SELECT :'catalogo'::jsonb AS c) x;

DO $$
DECLARE
  hoje  date := (now() AT TIME ZONE 'America/Sao_Paulo')::date;
  seg   date := date_trunc('week', (now() AT TIME ZONE 'America/Sao_Paulo')::date)::date;
  ana   uuid := gen_random_uuid();
  lucas uuid := gen_random_uuid();
  caio  uuid := gen_random_uuid();
  n     int := 0;
  r     jsonb;
  pl    bigint;
  ex1   text;
  k     int;
BEGIN
  INSERT INTO toada.pessoas (id, email, nome, data_nascimento, estado, rotina_trabalho)
  VALUES (ana, 'ana-ci@exemplo.test', 'Ana', (hoje - interval '32 years')::date, 'ativa', 'sentado'),
         (lucas, 'lucas-ci@exemplo.test', 'Lucas', (hoje - interval '15 years')::date, 'ativa', 'sentado'),
         (caio, 'caio-ci@exemplo.test', 'Caio', (hoje - interval '40 years')::date, 'ativa', 'sentado');
  INSERT INTO toada.saude (pessoa_id, dor_peito, tontura_desmaio, problema_coracao, pressao_sem_controle, medico_evitar, osso_articulacao,
                           outra_cronica, remedio_cronico, doenca_renal, diabetes_insulina, remedio_emagrecer, historico_ta, liberacao_medica, gestacao, gestacao_data)
  VALUES (ana, false, false, false, false, false, false, false, false, false, 'nao', 'nao', 'nao', NULL, 'nao', NULL),
         (lucas, false, false, false, false, false, false, false, false, false, NULL, NULL, NULL, NULL, 'nao', NULL),
         (caio, false, false, false, false, false, false, false, false, false, 'nao', 'nao', 'nao', NULL, 'nao', NULL);
  INSERT INTO toada.objetivos (pessoa_id, objetivo, modalidades, local_treino, dias_treino)
  VALUES (ana, 'ganhar_massa', ARRAY['musculacao', 'corrida'], 'academia_completa', 4),
         (lucas, 'ganhar_massa', ARRAY['musculacao', 'corrida'], 'academia_completa', 3),
         (caio, 'saude', ARRAY['musculacao'], 'academia_completa', 3);
  INSERT INTO toada.experiencias (pessoa_id, modalidade, experiencia, maior_treino_recente)
  VALUES (ana, 'musculacao', 'ja_treina', NULL), (ana, 'corrida', 'ja_treina', '5_10km'),
         (lucas, 'musculacao', 'comecando', NULL), (lucas, 'corrida', 'comecando', 'ate_3km'), (caio, 'musculacao', 'voltando', NULL);
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto) VALUES (ana, 'saude', true, 't1'), (lucas, 'saude', true, 't1'), (caio, 'saude', true, 't1');

  -- T10 da Ana, no começo do ciclo: semana 1 de 6, a leve na semana 6, a troca depois dela, as séries por grupo.
  r := toada.fase_treino(ana);
  n := n + 1; ASSERT (r ->> 'ok')::boolean, 'o ciclo da Ana';
  pl := (SELECT id FROM toada.planos_treino WHERE pessoa_id = ana AND encerrado_em IS NULL);
  UPDATE toada.planos_treino SET ciclo_inicio = seg WHERE id = pl;
  r := toada.fase_treino(ana);
  n := n + 1; ASSERT (r -> 'ciclo' ->> 'semana')::int = 1 AND (r -> 'ciclo' ->> 'semanas')::int = 6, 'semana 1 de 6';
  n := n + 1; ASSERT NOT (r -> 'ciclo' -> 'semana_leve' ->> 'leve')::boolean, 'a semana 1 não é leve';
  n := n + 1; ASSERT (r -> 'ciclo' -> 'proxima_leve' ->> 'semana')::date = seg + 35 AND r -> 'ciclo' -> 'proxima_leve' ->> 'porque' = 'calendario', 'a leve pelo calendário na semana 6';
  n := n + 1; ASSERT (r -> 'ciclo' ->> 'troca_em')::date = seg + 42, 'a troca do treino depois do ciclo';
  n := n + 1; ASSERT jsonb_array_length(r -> 'musculos') = 4 AND r -> 'musculos' -> 0 ->> 'grupo' = 'peito'
                AND (r -> 'musculos' -> 0 ->> 'min')::int = 10 AND (r -> 'musculos' -> 0 ->> 'max')::int = 20, 'quatro grupos, já treina: 10 a 20';
  n := n + 1; ASSERT r -> 'proposta' = 'null'::jsonb AND (r ->> 'rascunho')::boolean, 'sem sinais, sem proposta; o protocolo em rascunho';

  -- De 14 a 17: ciclo de 4 semanas e a faixa de 4 a 8.
  r := toada.fase_treino(lucas);
  n := n + 1; ASSERT (r -> 'ciclo' ->> 'semanas')::int = 4 AND (r -> 'ciclo' ->> 'adolescente')::boolean
                AND (r -> 'musculos' -> 0 ->> 'max')::int = 8, 'de 14 a 17: 4 semanas, até 8 séries por grupo';

  -- Os sinais: duas sessões com cansaço na semana viram a proposta para a semana seguinte, uma vez só.
  INSERT INTO toada.sessoes_treino (pessoa_id, id_local, plano_id, treino, titulo, dia, inicio, fim, estado, disposicao, como_foi, duracao_min)
  VALUES (ana, 'ci-ana-s0001', pl, 'ci_a', 'Treino A', hoje - 1, now() - interval '1 day', now() - interval '1 day' + interval '50 minutes', 'feita', 'cansada', 3, 50),
         (ana, 'ci-ana-s0002', pl, 'ci_b', 'Treino B', hoje - 3, now() - interval '3 days', now() - interval '3 days' + interval '50 minutes', 'feita', 'com_dor', 3, 50);
  n := n + 1; ASSERT toada.sinais_deload(ana) -> 0 ->> 'sinal' = 'disposicao', 'a disposição baixa é sinal';
  r := toada.fase_treino(ana);
  n := n + 1; ASSERT (r -> 'proposta' ->> 'semana')::date = seg + 7 AND r -> 'proposta' -> 'motivos' -> 0 ->> 'texto' = 'a disposição ficou baixa em 2 treinos', 'a proposta da semana leve';
  PERFORM toada.fase_treino(ana);
  n := n + 1; ASSERT (SELECT count(*) FROM toada.semanas_leves WHERE pessoa_id = ana) = 1, 'uma proposta por semana';
  n := n + 1; ASSERT toada.responder_semana_leve(ana, '{"aceita": "sim"}') ->> 'motivo' = 'dado_invalido', 'a resposta é sim ou não';
  r := toada.responder_semana_leve(ana, '{"aceita": true}');
  n := n + 1; ASSERT r -> 'proposta' = 'null'::jsonb AND (r -> 'ciclo' -> 'proxima_leve' ->> 'semana')::date = seg + 7
                AND r -> 'ciclo' -> 'proxima_leve' ->> 'porque' = 'sinais', '"Aplicar": a semana seguinte fica leve, pelos sinais';
  n := n + 1; ASSERT toada.responder_semana_leve(ana, '{"aceita": false}') ->> 'motivo' = 'sem_proposta', 'nada mais a responder';
  n := n + 1; ASSERT (toada.treino_semana(ana) -> 'plano' ->> 'proxima_leve')::boolean, 'a tela T diz que a próxima é leve';
  -- Duas semanas leves perto não: a do calendário é pulada quando uma pelos sinais veio nas 2 semanas antes.
  INSERT INTO toada.semanas_leves (pessoa_id, plano_id, semana, estado) VALUES (ana, pl, seg + 21, 'aceita');
  n := n + 1; ASSERT NOT (toada.semana_leve(ana, seg + 35) ->> 'leve')::boolean, 'a do calendário é pulada';
  DELETE FROM toada.semanas_leves WHERE pessoa_id = ana AND semana = seg + 21;
  n := n + 1; ASSERT toada.semana_leve(ana, seg + 35) ->> 'porque' = 'calendario', 'sem a outra, a do calendário volta';

  -- Na semana leve (a última do ciclo), o treino de hoje e o "Começar" ficam na versão mais leve (DEC-236).
  UPDATE toada.planos_treino SET ciclo_inicio = seg - 35 WHERE id = pl;
  UPDATE toada.dias_plano SET perna_leve = false WHERE plano_id = pl;
  n := n + 1; ASSERT (toada.treino_semana(ana) -> 'plano' ->> 'semana_leve')::boolean AND (toada.treino_semana(ana) -> 'plano' ->> 'rascunho')::boolean, 'a tela T diz semana leve';
  r := toada.treino_hoje(ana, '{"treino": "ci_a"}');
  n := n + 1; ASSERT (r ->> 'semana_leve')::boolean, 'o treino de hoje diz semana leve';
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM jsonb_array_elements(r -> 'exercicios') x WHERE x ->> 'porque' IS DISTINCT FROM 'sem_subir' OR x ->> 'antes_kg' IS NOT NULL), 'na semana leve, a carga não sobe';
  ex1 := r -> 'exercicios' -> 0 ->> 'exercicio_id';
  n := n + 1; ASSERT toada.trocas_exercicio(ana, ex1) -> 'trocas' -> 0 ? 'tem_carga' AND toada.trocas_exercicio(ana, ex1) -> 'trocas' -> 0 ? 'regiao_carga', 'as trocas trazem a carga e a região';
  r := toada.comecar_treino(ana, '{"id_local": "ci-ana-c0001", "treino": "ci_a"}');
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND (r -> 'sessao' ->> 'leve')::boolean
                AND (r -> 'sessao' -> 'exercicios' -> 0 ->> 'series')::int = 2, 'na semana leve, o "Começar" é leve: uma série a menos';
  n := n + 1; ASSERT toada.fase_treino(ana) -> 'proposta' = 'null'::jsonb, 'na semana leve, nenhuma proposta nova';
  UPDATE toada.sessoes_treino SET estado = 'feita', fim = now(), duracao_min = 40 WHERE pessoa_id = ana AND id_local = 'ci-ana-c0001';

  -- De 14 a 17, nunca até a falha: o "0" é recusado também no servidor.
  n := n + 1; ASSERT toada.registrar_serie(lucas, '{"id_local": "ci-luc-r0001", "sessao": "ci-luc-s0001", "exercicio_id": "agachamento-livre", "ordem": 1, "numero": 1, "repeticoes": 10, "rir": 0}') ->> 'motivo' = 'dado_invalido', 'de 14 a 17, sem rir 0';
  n := n + 1; ASSERT toada.registrar_serie(lucas, '{"id_local": "ci-luc-r0002", "sessao": "ci-luc-s0001", "exercicio_id": "agachamento-livre", "ordem": 1, "numero": 1, "repeticoes": 10, "rir": "00"}') ->> 'motivo' = 'dado_invalido', 'de 14 a 17, nem "00"';

  -- O Caio: a carga da semana 30% acima das 4 anteriores, as repetições caindo com a mesma carga e a dor.
  FOR k IN 1..4 LOOP
    INSERT INTO toada.sessoes_treino (pessoa_id, id_local, titulo, dia, inicio, fim, estado, como_foi, duracao_min)
    VALUES (caio, 'ci-cai-p000' || k, 'Treino A', hoje - 7 * k - 3, now() - (7 * k + 3) * interval '1 day', now() - (7 * k + 3) * interval '1 day' + interval '50 minutes', 'feita', 4, 50);
  END LOOP;
  INSERT INTO toada.sessoes_treino (pessoa_id, id_local, titulo, dia, inicio, fim, estado, como_foi, duracao_min)
  VALUES (caio, 'ci-cai-a0001', 'Treino A', hoje - 2, now() - interval '2 days', now() - interval '2 days' + interval '60 minutes', 'feita', 5, 60);
  n := n + 1; ASSERT toada.sinais_deload(caio) -> 0 ->> 'sinal' = 'carga' AND toada.sinais_deload(caio) -> 0 ->> 'texto' = 'a carga da semana está 50% acima das 4 anteriores', 'a carga da semana alta';
  INSERT INTO toada.series_treino (sessao_id, pessoa_id, id_local, exercicio_id, exercicio_nome, ordem, numero, carga_kg, repeticoes)
  SELECT s.id, caio, 'ci-cai-x' || s.id, 'agachamento-livre', 'Agachamento livre', 1, 1, 50,
         CASE s.id_local WHEN 'ci-cai-p0002' THEN 10 WHEN 'ci-cai-p0001' THEN 9 ELSE 8 END
    FROM toada.sessoes_treino s WHERE s.pessoa_id = caio AND s.id_local IN ('ci-cai-p0002', 'ci-cai-p0001', 'ci-cai-a0001');
  n := n + 1; ASSERT toada.sinais_deload(caio) @> '[{"sinal": "repeticoes", "texto": "o agachamento livre caiu de 10 para 8 repetições com a mesma carga"}]', 'as repetições caindo';
  INSERT INTO toada.lesoes (pessoa_id, regiao, piora_com_movimento) VALUES (caio, 'joelho', 'sim');
  n := n + 1; ASSERT toada.sinais_deload(caio) @> '[{"sinal": "dor"}]', 'a dor nova é sinal';

  -- O teste de campo (DEC-060, DEC-237): só depois de 2 semanas, de 18 ou mais, com corrida, sem lesão.
  n := n + 1; ASSERT NOT toada.teste_campo_cabe(ana), 'a conta nova ainda não recebe o teste';
  UPDATE toada.pessoas SET criada_em = now() - interval '20 days' WHERE id IN (ana, lucas, caio);
  n := n + 1; ASSERT toada.teste_campo_cabe(ana), 'depois de 2 semanas, cabe';
  n := n + 1; ASSERT NOT toada.teste_campo_cabe(lucas), 'de 14 a 17, nunca';
  n := n + 1; ASSERT NOT toada.teste_campo_cabe(caio), 'sem corrida (e com lesão), não';
  n := n + 1; ASSERT toada.teste_campo(lucas) ->> 'motivo' = 'teste_nao_cabe', 'a tela diz que não cabe';
  n := n + 1; ASSERT (toada.teste_campo_oferta(ana) ->> 'oferta')::boolean AND (toada.teste_campo_oferta(ana) ->> 'oferta')::boolean, 'a oferta fica até a resposta';
  n := n + 1; ASSERT toada.teste_campo(ana) ->> 'estado' = 'oferta', 'o estado é oferta';
  n := n + 1; ASSERT toada.responder_teste_campo(ana, '{"aceita": true}') ->> 'estado' = 'aceito', 'aceito';
  n := n + 1; ASSERT NOT (toada.teste_campo_oferta(ana) ->> 'oferta')::boolean, 'respondida, a oferta sai';
  n := n + 1; ASSERT toada.registrar_teste_campo(ana, '{"distancia_km": 9}') ->> 'motivo' = 'distancia_fora', 'mais de 5 km em 12 minutos não';
  n := n + 1; ASSERT toada.registrar_teste_campo(ana, '{"distancia_km": "x"}') ->> 'motivo' = 'dado_invalido', 'a distância é um número';
  r := toada.registrar_teste_campo(ana, '{"distancia_km": 1.6, "caminhou": false}');
  n := n + 1; ASSERT r ->> 'nivel' = 'voltando' AND r ->> 'nivel_antes' = 'ja_treina' AND (r ->> 'mudou')::boolean, '1,6 km (mulher de 32 anos, Cooper): voltando';
  n := n + 1; ASSERT (SELECT experiencia FROM toada.experiencias WHERE pessoa_id = ana AND modalidade = 'corrida') = 'voltando', 'o nível vira a experiência de corrida';
  n := n + 1; ASSERT toada.registrar_teste_campo(ana, '{"distancia_km": 2.5}') ->> 'motivo' = 'ja_feito', 'uma vez só';
  n := n + 1; ASSERT toada.teste_campo(ana) ->> 'estado' = 'feito' AND (toada.teste_campo(ana) -> 'resultado' ->> 'distancia_m')::int = 1600, 'o resultado fica';
  n := n + 1; ASSERT toada.nivel_teste_campo(1500, false, 'masculino', 25) = 'comecando' AND toada.nivel_teste_campo(2400, true, 'masculino', 25) = 'voltando'
                AND toada.nivel_teste_campo(2400, false, 'masculino', 25) = 'ja_treina', 'os cortes do nível (Cooper, homens de 20 a 29)';
  n := n + 1; ASSERT toada.nivel_teste_campo(1450, false, 'feminino', 25) = 'comecando' AND toada.nivel_teste_campo(1700, false, 'feminino', 25) = 'voltando'
                AND toada.nivel_teste_campo(1900, false, 'feminino', 25) = 'ja_treina', 'os cortes de Cooper, mulheres de 20 a 29';
  n := n + 1; ASSERT toada.nivel_teste_campo(1750, false, 'masculino', 45) = 'ja_treina' AND toada.nivel_teste_campo(1350, false, 'masculino', 45) = 'comecando'
                AND toada.nivel_teste_campo(1450, false, 'feminino', 55) = 'ja_treina', 'os cortes de Cooper ficam menores com a idade';
  n := n + 1; ASSERT toada.nivel_teste_campo(1900, false, 'nao_dizer', 25) = 'voltando' AND toada.nivel_teste_campo(1900, false, NULL, 19) = 'voltando',
                'sem o sexo, os cortes dos homens; de 18 a 19, a faixa de 20 a 29';

  -- LGPD: o "Meus dados" traz a semana leve e o teste; apagar a saúde leva os dois.
  r := toada.meus_dados(ana);
  n := n + 1; ASSERT jsonb_array_length(r -> 'treino' -> 'semanas_leves') = 1 AND r -> 'treino' -> 'teste_campo' ->> 'nivel' = 'voltando'
                AND r -> 'treino' ? 'sessoes', 'o "Meus dados" traz o ciclo e o teste, e o treino do sql/037 continua';
  r := toada.apagar_perfil(ana, 'saude');
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND NOT EXISTS (SELECT 1 FROM toada.semanas_leves WHERE pessoa_id = ana)
                AND NOT EXISTS (SELECT 1 FROM toada.testes_campo WHERE pessoa_id = ana), 'apagar a saúde leva a semana leve e o teste';
  n := n + 1; ASSERT toada.apagar_perfil(ana, 'nada') ->> 'motivo' = 'dado_invalido', 'a parte inválida continua recusada';

  RAISE NOTICE 'ok: % conferências do ciclo do treino e do teste de campo', n;
END
$$;

ALTER TABLE toada.pessoas ENABLE TRIGGER pessoa_aceita;
