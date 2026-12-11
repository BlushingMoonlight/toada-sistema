-- testes/sql/treino.sql — O teste da musculação (sql/037, DEC-230 a DEC-234 e DEC-238): o plano pelo modelo do app, o molde e o
-- catálogo pelo local, pela faixa e pelas lesões, a carga sugerida (dupla progressão), começar, a série, a dor, o fim,
-- o histórico, o exercício e o "Mudar o dia".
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
  ana   uuid := gen_random_uuid();
  lucas uuid := gen_random_uuid();
  rui   uuid := gen_random_uuid();
  sem   uuid := gen_random_uuid();
  n     int := 0;
  r     jsonb;
  t     jsonb;
  x     jsonb;
  ids   text[];
  ex1   text;
  k     int;
BEGIN
  INSERT INTO toada.pessoas (id, email, nome, data_nascimento, estado, rotina_trabalho)
  VALUES (ana, 'ana-tr@exemplo.test', 'Ana', (hoje - interval '32 years')::date, 'ativa', 'sentado'),
         (lucas, 'lucas-tr@exemplo.test', 'Lucas', (hoje - interval '15 years')::date, 'ativa', 'sentado'),
         (rui, 'rui-tr@exemplo.test', 'Rui', (hoje - interval '40 years')::date, 'ativa', 'sentado'),
         (sem, 'sem-tr@exemplo.test', 'Bia', (hoje - interval '30 years')::date, 'ativa', 'sentado');
  INSERT INTO toada.saude (pessoa_id, dor_peito, tontura_desmaio, problema_coracao, pressao_sem_controle, medico_evitar, osso_articulacao,
                           outra_cronica, remedio_cronico, doenca_renal, diabetes_insulina, remedio_emagrecer, historico_ta, liberacao_medica, gestacao, gestacao_data)
  VALUES (ana, false, false, false, false, false, false, false, false, false, 'nao', 'nao', 'nao', NULL, 'nao', NULL),
         (lucas, false, false, false, false, false, false, false, false, false, NULL, NULL, NULL, NULL, 'nao', NULL),
         (rui, false, false, false, false, false, false, false, false, false, 'nao', 'nao', 'nao', NULL, 'nao', NULL);
  INSERT INTO toada.objetivos (pessoa_id, objetivo, modalidades, local_treino, dias_treino)
  VALUES (ana, 'ganhar_massa', ARRAY['musculacao', 'corrida'], 'academia_completa', 4),
         (lucas, 'ganhar_massa', ARRAY['musculacao'], 'academia_completa', 3),
         (rui, 'saude', ARRAY['musculacao'], 'casa', 2),
         (sem, 'saude', ARRAY['musculacao'], 'academia_completa', 3);
  INSERT INTO toada.experiencias (pessoa_id, modalidade, experiencia, maior_treino_recente)
  VALUES (ana, 'musculacao', 'ja_treina', NULL), (ana, 'corrida', 'ja_treina', '5_10km'),
         (lucas, 'musculacao', 'comecando', NULL), (rui, 'musculacao', 'comecando', NULL);
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto) VALUES (ana, 'saude', true, 't1'), (lucas, 'saude', true, 't1'), (rui, 'saude', true, 't1');

  -- Sem o consentimento de saúde: nada.
  n := n + 1; ASSERT toada.treino_semana(sem) ->> 'motivo' = 'sem_consentimento', 'sem consentimento: nada';
  n := n + 1; ASSERT toada.treino_hoje(sem) ->> 'motivo' = 'sem_consentimento', 'sem consentimento: sem treino de hoje';

  -- O catálogo em rascunho vale até o CREF (DEC-232).
  n := n + 1; ASSERT (SELECT count(*) FROM toada.exercicios_em_uso) > 50, 'o catálogo em rascunho está em uso';
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM toada.exercicios_vigentes), 'nada aprovado: o vigente continua vazio';

  -- A semana da Ana, a mesma do modelo do app: já treina, 4 dias, musculação e corrida de 5 a 10 km (3 de musculação,
  -- corpo inteiro A, B, A, com a perna leve antes da corrida longa, até 5,5 km).
  r := toada.treino_semana(ana);
  n := n + 1; ASSERT (r ->> 'ok')::boolean, 'a semana da Ana';
  n := n + 1; ASSERT r -> 'plano' ->> 'divisao' = 'corpo_inteiro' AND (r -> 'plano' ->> 'ciclo_semanas')::int = 6, 'corpo inteiro, ciclo de 6 semanas';
  t := toada.plano_semana(ana);
  n := n + 1; ASSERT jsonb_array_length(t -> 'dias') = 4, 'quatro dias no plano';
  n := n + 1; ASSERT t -> 'dias' -> 0 ->> 'titulo' = 'Treino A · musculação' AND (t -> 'dias' -> 0 ->> 'dia_semana')::int = 1, 'segunda: Treino A';
  n := n + 1; ASSERT t -> 'dias' -> 2 ->> 'titulo' = 'Treino A, perna leve · musculação' AND (t -> 'dias' -> 2 ->> 'perna_leve')::boolean, 'a perna leve antes do longo';
  n := n + 1; ASSERT t -> 'dias' -> 3 ->> 'sub' = 'até 5,5 km, pela fala' AND (t -> 'dias' -> 3 ->> 'longo')::boolean, 'a corrida longa por último, até 5,5 km';
  n := n + 1; ASSERT (t -> 'plano' ->> 'rascunho')::boolean, 'o plano diz rascunho';
  n := n + 1; ASSERT (toada.treino_semana(ana) -> 'plano' ->> 'id') = (r -> 'plano' ->> 'id'), 'a mesma base: o mesmo plano';

  -- O Treino A da Ana: um exercício por padrão, na ordem do molde, com 3 séries de 8 a 12 (já treina). O dia pedido
  -- depende do dia da semana em que o teste roda: tira a perna leve para a conta não mudar com o calendário.
  UPDATE toada.dias_plano SET perna_leve = false WHERE plano_id = (r -> 'plano' ->> 'id')::bigint;
  r := toada.treino_hoje(ana, '{"treino": "ci_a"}');
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND jsonb_array_length(r -> 'exercicios') = 5, 'o Treino A tem 5 exercícios';
  n := n + 1; ASSERT r -> 'exercicios' -> 0 ->> 'padrao' = 'agachamento' AND r -> 'exercicios' -> 4 ->> 'padrao' = 'core', 'a ordem do molde';
  n := n + 1; ASSERT (r -> 'exercicios' -> 0 ->> 'series')::int = 3 AND (r -> 'exercicios' -> 0 ->> 'rep_max')::int = 12, '3 séries de 8 a 12';
  n := n + 1; ASSERT r -> 'exercicios' -> 0 -> 'carga_kg' = 'null'::jsonb AND r -> 'exercicios' -> 0 ->> 'porque' = 'primeira_vez', 'a primeira vez: sem carga sugerida';
  n := n + 1; ASSERT r -> 'exercicios' -> 4 ->> 'segundos' IS NOT NULL AND r -> 'exercicios' -> 4 ->> 'repeticoes' IS NULL, 'a prancha é por tempo';
  n := n + 1; ASSERT (r ->> 'minutos')::int BETWEEN 20 AND 60, 'o tempo estimado';
  -- A perna leve: sem a dobradiça de quadril, e o agachamento com 2 séries.
  x := toada.montar_treino(ana, 'ci_a', true);
  n := n + 1; ASSERT NOT (x -> 'exercicios') @> '[{"padrao": "dobradica_quadril"}]' AND (x -> 'exercicios' -> 0 ->> 'series')::int = 2, 'a perna leve';

  -- O Lucas, de 15 anos: só os liberados de 14 a 17, 2 séries de 10 a 15, ciclo de 4 semanas.
  r := toada.treino_semana(lucas);
  n := n + 1; ASSERT (r -> 'plano' ->> 'ciclo_semanas')::int = 4, 'de 14 a 17, ciclo de 4 semanas';
  FOREACH t IN ARRAY ARRAY[toada.montar_treino(lucas, 'ci_a'), toada.montar_treino(lucas, 'ci_b')] LOOP
    n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM jsonb_array_elements(t -> 'exercicios') e JOIN toada.exercicios_em_uso c ON c.id = e ->> 'exercicio_id'
                                    WHERE NOT c.adolescentes OR c.nivel <> 'iniciante'), 'de 14 a 17, só os liberados e do nível iniciante';
    n := n + 1; ASSERT (t -> 'exercicios' -> 0 ->> 'series')::int = 2 AND (t -> 'exercicios' -> 0 ->> 'rep_max')::int = 15, 'de 14 a 17, 2 × 10 a 15';
  END LOOP;

  -- O Rui, em casa: sem puxar, o padrão vira core; nenhum exercício fora do local.
  t := toada.montar_treino(rui, 'ci_a');
  n := n + 1; ASSERT jsonb_array_length(t -> 'exercicios') >= 4, 'em casa, o treino existe';
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM jsonb_array_elements(t -> 'exercicios') e JOIN toada.exercicios_em_uso c ON c.id = e ->> 'exercicio_id'
                                  WHERE NOT ('casa' = ANY (c.locais))), 'em casa, só o que existe em casa';

  -- A lesão no joelho tira os exercícios do joelho e diz o que saiu.
  PERFORM toada.mudar_lesao(ana, '{"acao": "registrar", "regiao": "joelho", "piora_com_movimento": "sim"}');
  t := toada.treino_hoje(ana, '{"treino": "ci_a"}');
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM jsonb_array_elements(t -> 'exercicios') e WHERE e -> 'regiao_carga' ? 'joelho'), 'com a lesão, nada que carrega o joelho';
  n := n + 1; ASSERT jsonb_array_length(t -> 'saiu_por_lesao') > 0, 'o aviso do que saiu por causa do joelho';
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM jsonb_array_elements(toada.trocas_exercicio(ana, 'leg-press') -> 'trocas') e
                                  JOIN toada.exercicios_em_uso c ON c.id = e ->> 'exercicio_id' WHERE 'joelho' = ANY (c.regiao_carga)), 'as trocas também sem o joelho';
  UPDATE toada.lesoes SET melhorou_em = now() WHERE pessoa_id = ana;

  -- Começar: a troca fora do padrão é recusada; o "Encurtar" não tira o básico; a versão leve tira uma série.
  r := toada.treino_hoje(ana, '{"treino": "ci_a"}');
  ex1 := r -> 'exercicios' -> 0 ->> 'exercicio_id';
  n := n + 1; ASSERT toada.comecar_treino(ana, jsonb_build_object('id_local', 'tr-ana-0001', 'treino', 'ci_a', 'trocas', jsonb_build_object(ex1, 'prancha'))) ->> 'motivo' = 'troca_invalida', 'a troca fora do padrão é recusada';
  r := toada.comecar_treino(ana, jsonb_build_object('id_local', 'tr-ana-0001', 'treino', 'ci_a', 'leve', true, 'disposicao', 'cansada',
                                                     'sem', jsonb_build_array(ex1, r -> 'exercicios' -> 4 ->> 'exercicio_id')));
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND jsonb_array_length(r -> 'sessao' -> 'exercicios') = 4, 'o encurtar tirou só o core, o básico ficou';
  n := n + 1; ASSERT (r -> 'sessao' -> 'exercicios' -> 0 ->> 'series')::int = 2, 'a versão leve: uma série a menos';
  n := n + 1; ASSERT (toada.comecar_treino(ana, '{"id_local": "tr-ana-0001", "treino": "ci_a"}') -> 'sessao' ->> 'id') = (r -> 'sessao' ->> 'id'), 'o mesmo id_local devolve a mesma sessão';
  n := n + 1; ASSERT toada.treino_hoje(ana) -> 'em_andamento' ->> 'id_local' = 'tr-ana-0001', 'a sessão em andamento volta';
  -- Desfaz essa sessão do teste e começa a de verdade, há 3 semanas (o histórico e a progressão).
  DELETE FROM toada.sessoes_treino WHERE pessoa_id = ana;

  FOR k IN 1 .. 2 LOOP
    r := toada.comecar_treino(ana, jsonb_build_object('id_local', 'tr-ana-s' || k || '00000', 'treino', 'ci_a', 'inicio', (now() - interval '1 hour')::text));
    UPDATE toada.sessoes_treino SET inicio = now() - make_interval(days => 15 - k * 7), dia = hoje - (15 - k * 7) WHERE pessoa_id = ana AND id_local = 'tr-ana-s' || k || '00000';
    FOR i IN 1 .. 3 LOOP
      n := n + 1; ASSERT (toada.registrar_serie(ana, jsonb_build_object('id_local', 'tr-ana-s' || k || '0' || i || '000', 'sessao', 'tr-ana-s' || k || '00000',
                          'exercicio_id', ex1, 'ordem', 1, 'numero', i, 'carga_kg', 60 + (k - 1) * 2.5, 'repeticoes', 12, 'rir', 2,
                          'feita_em', (now() - make_interval(days => 15 - k * 7))::text)) ->> 'ok')::boolean, 'a série entra';
    END LOOP;
    r := toada.terminar_treino(ana, jsonb_build_object('sessao', 'tr-ana-s' || k || '00000', 'como_foi', 4,
                                                       'fim', (now() - make_interval(days => 15 - k * 7) + interval '50 minutes')::text));
    n := n + 1; ASSERT (r ->> 'ok')::boolean AND (r -> 'sessao' ->> 'carga_sessao')::int = 4 * 2 * (r -> 'sessao' ->> 'duracao_min')::int, 'a carga da sessão: (como foi × 2) × minutos';
  END LOOP;
  n := n + 1; ASSERT jsonb_array_length(r -> 'recordes') = 1 AND (r -> 'recordes' -> 0 ->> 'carga_kg')::numeric = 62.5, 'o recorde do dia';
  n := n + 1; ASSERT (toada.registrar_serie(ana, jsonb_build_object('id_local', 'tr-ana-s201000', 'sessao', 'tr-ana-s200000', 'exercicio_id', ex1,
                       'ordem', 1, 'numero', 1, 'carga_kg', 50, 'repeticoes', 12)) ->> 'repetida')::boolean, 'a mesma série de novo não duplica';
  n := n + 1; ASSERT toada.registrar_serie(ana, jsonb_build_object('id_local', 'tr-ana-s29900', 'sessao', 'tr-ana-s200000', 'exercicio_id', ex1,
                       'ordem', 1, 'numero', 4, 'carga_kg', 50, 'repeticoes', 12)) ->> 'motivo' = 'sessao_fechada', 'a sessão salva não recebe série';

  -- A dupla progressão: as 3 séries no topo (12) com folga: a carga sobe um degrau e as repetições voltam ao início.
  x := toada.carga_sugerida(ana, ex1, 8, 12, false);
  n := n + 1; ASSERT x ->> 'porque' = 'subiu' AND (x ->> 'carga_kg')::numeric > 62.5 AND (x ->> 'carga_kg')::numeric <= 62.5 * 1.05
              AND (x ->> 'repeticoes')::int = 8, 'a carga sobe um degrau (até ~5%)';
  n := n + 1; ASSERT toada.carga_sugerida(ana, ex1, 8, 12, false, true) ->> 'porque' = 'sem_subir', 'sem subir (alerta, semana leve): a mesma carga';
  -- De 14 a 17, com 2 de folga, não sobe (pede 3 ou mais).
  n := n + 1; ASSERT toada.carga_sugerida(ana, ex1, 8, 12, true) ->> 'porque' <> 'subiu', 'de 14 a 17, só com 3 ou mais de folga';
  -- De 14 a 17, com 3 de folga: a técnica antes da carga (3 semanas) e a carga no máximo a cada 2 semanas.
  UPDATE toada.series_treino SET rir = 3 WHERE pessoa_id = ana AND exercicio_id = ex1;
  n := n + 1; ASSERT toada.carga_sugerida(ana, ex1, 8, 12, true) ->> 'porque' <> 'subiu', 'de 14 a 17, nas 3 primeiras semanas, não sobe';
  UPDATE toada.series_treino SET feita_em = feita_em - interval '30 days' WHERE pessoa_id = ana AND exercicio_id = ex1 AND carga_kg = 60;
  n := n + 1; ASSERT toada.carga_sugerida(ana, ex1, 8, 12, true) ->> 'porque' <> 'subiu', 'de 14 a 17, a carga atual chegou há menos de 14 dias: espera';
  UPDATE toada.series_treino SET feita_em = feita_em - interval '20 days' WHERE pessoa_id = ana AND exercicio_id = ex1;
  -- De 14 a 17, com só 2 séries até aqui: primeiro a série a mais, com a mesma carga (DEC-238).
  UPDATE toada.series_treino SET exercicio_id = 'prancha' WHERE pessoa_id = ana AND exercicio_id = ex1 AND numero = 3;
  x := toada.carga_sugerida(ana, ex1, 8, 12, true);
  n := n + 1; ASSERT x ->> 'porque' = 'serie_a_mais' AND (x ->> 'series')::int = 3 AND (x ->> 'carga_kg')::numeric = 62.5, 'de 14 a 17, a série a mais antes da carga';
  UPDATE toada.series_treino SET exercicio_id = ex1 WHERE pessoa_id = ana AND exercicio_id = 'prancha' AND numero = 3;
  n := n + 1; ASSERT toada.series_adolescente(ana, ex1) = 3, 'a terceira série, conquistada, fica';
  -- A terceira série pulada não conta como feita: a carga não sobe (o bloqueio da revisão).
  UPDATE toada.series_treino SET pulada = true WHERE pessoa_id = ana AND exercicio_id = ex1 AND numero = 3;
  n := n + 1; ASSERT toada.series_adolescente(ana, ex1) = 2 AND toada.carga_sugerida(ana, ex1, 8, 12, true) ->> 'porque' = 'serie_a_mais', 'a terceira série pulada não libera a carga';
  UPDATE toada.series_treino SET pulada = false WHERE pessoa_id = ana AND exercicio_id = ex1 AND numero = 3;
  n := n + 1; ASSERT toada.carga_sugerida(ana, ex1, 8, 12, true) ->> 'porque' = 'subiu', 'de 14 a 17, depois das 2 semanas, sobe';
  UPDATE toada.series_treino SET rir = 2, feita_em = feita_em + interval '20 days' WHERE pessoa_id = ana AND exercicio_id = ex1;
  UPDATE toada.series_treino SET feita_em = feita_em + interval '30 days' WHERE pessoa_id = ana AND exercicio_id = ex1 AND carga_kg = 60;

  -- O histórico, a sessão e o exercício.
  r := toada.historico_treino(ana);
  n := n + 1; ASSERT jsonb_array_length(r -> 'sessoes') = 2 AND r -> 'sessoes' -> 0 ->> 'fonte' = 'Toada', 'o histórico, do mais novo ao mais antigo';
  n := n + 1; ASSERT jsonb_array_length(toada.sessao_treino(ana, jsonb_build_object('id', r -> 'sessoes' -> 0 -> 'id')) -> 'sessao' -> 'series') = 3, 'a sessão com as séries';
  n := n + 1; ASSERT toada.sessao_treino(lucas, jsonb_build_object('id', r -> 'sessoes' -> 0 -> 'id')) ->> 'motivo' = 'sem_sessao_treino', 'nunca a sessão de outra pessoa';
  r := toada.exercicio_visto(ana, jsonb_build_object('id', ex1));
  n := n + 1; ASSERT (r -> 'recorde' ->> 'carga_kg')::numeric = 62.5 AND jsonb_array_length(r -> 'cargas') = 2 AND jsonb_array_length(r -> 'exercicio' -> 'como_fazer') > 0, 'o exercício: o recorde, as cargas e como fazer';

  -- "Mudar o dia": o treino de segunda vai para a quarta (vazia); depois para a terça, e o de terça vai para a quarta.
  r := toada.mudar_dia_treino(ana, '{"ordem": 1, "dia_semana": 3, "hora": "18:00"}');
  n := n + 1; ASSERT r -> 'dias' -> 0 ->> 'titulo' = 'Treino B · musculação' AND r -> 'dias' -> 1 ->> 'hora' = '18:00', 'o treino mudou de dia, com a hora';
  r := toada.mudar_dia_treino(ana, '{"ordem": 1, "dia_semana": 2}');
  n := n + 1; ASSERT (SELECT dia_semana FROM toada.dias_plano d JOIN toada.planos_treino p ON p.id = d.plano_id WHERE p.pessoa_id = ana AND p.encerrado_em IS NULL AND d.ordem = 2) = 3, 'os dois treinos trocaram de dia';
  n := n + 1; ASSERT toada.mudar_dia_treino(ana, '{"ordem": 1, "dia_semana": 9}') ->> 'motivo' = 'dado_invalido', 'dia fora da semana';

  -- A base mudou (5 dias): a semana é montada de novo e o ciclo continua.
  UPDATE toada.objetivos SET dias_treino = 6 WHERE pessoa_id = ana;
  r := toada.treino_semana(ana);
  n := n + 1; ASSERT r -> 'plano' ->> 'divisao' = 'superior_inferior', 'com mais dias, superior e inferior';
  n := n + 1; ASSERT (SELECT count(*) FROM toada.planos_treino WHERE pessoa_id = ana AND encerrado_em IS NULL) = 1, 'um plano em uso';

  -- A dor na articulação (7.3): a região entra nas lesões, o texto com a região e o que sai da sessão.
  r := toada.comecar_treino(ana, '{"id_local": "tr-ana-dor0001", "treino": "inf_a"}');
  r := toada.dor_no_treino(ana, '{"sessao": "tr-ana-dor0001", "onde": "joelho", "como": "articulacao"}');
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND r ->> 'texto' LIKE '%exercícios do joelho%' AND r ->> 'chave_texto' = 'seguranca.7_3', 'a 7.3 com a região';
  n := n + 1; ASSERT jsonb_array_length(r -> 'tirar') > 0, 'os exercícios do joelho saem da sessão';
  n := n + 1; ASSERT EXISTS (SELECT 1 FROM toada.lesoes WHERE pessoa_id = ana AND regiao = 'joelho' AND melhorou_em IS NULL), 'a lesão ficou gravada';
  x := (SELECT e FROM toada.sessoes_treino s, jsonb_array_elements(s.exercicios) e WHERE s.id_local = 'tr-ana-dor0001' AND e -> 'regiao_carga' ? 'joelho' LIMIT 1);
  n := n + 1; ASSERT (x ->> 'tirado')::boolean, 'o exercício do joelho saiu da sessão';
  n := n + 1; ASSERT toada.registrar_serie(ana, jsonb_build_object('id_local', 'tr-ana-dor-s1', 'sessao', 'tr-ana-dor0001', 'exercicio_id', x ->> 'exercicio_id',
                       'ordem', (x ->> 'ordem')::int, 'numero', 1, 'carga_kg', 40, 'repeticoes', 10)) ->> 'motivo' = 'regiao_com_lesao', 'a série do joelho é recusada';
  n := n + 1; ASSERT (toada.comecar_treino(ana, '{"id_local": "tr-ana-outra01", "treino": "inf_b"}') ->> 'ja_tinha')::boolean, 'nunca duas sessões abertas';
  r := toada.dor_no_treino(ana, '{"sessao": "tr-ana-dor0001", "onde": "outro", "como": "articulacao"}');
  n := n + 1; ASSERT r ->> 'texto' IS NULL AND (r ->> 'precisa_regiao')::boolean, 'sem região, a 7.3 não sai';
  -- Em "Outro lugar", a região vem da lista curta (DEC-238): o punho entra nas lesões, com a 7.3.
  r := toada.dor_no_treino(ana, '{"sessao": "tr-ana-dor0001", "onde": "punho", "como": "articulacao"}');
  n := n + 1; ASSERT r ->> 'regiao' = 'punho' AND r ->> 'texto' LIKE '%do punho%' AND NOT (r ->> 'precisa_regiao')::boolean, 'a região da lista curta, com a 7.3';
  UPDATE toada.lesoes SET melhorou_em = now() WHERE pessoa_id = ana AND regiao = 'punho';
  r := toada.dor_no_treino(ana, '{"sessao": "tr-ana-dor0001", "onde": "ombro", "como": "musculo"}');
  n := n + 1; ASSERT (SELECT 'ombro' = ANY (dor_muscular) FROM toada.sessoes_treino WHERE id_local = 'tr-ana-dor0001'), 'o cansaço do músculo fica anotado';
  n := n + 1; ASSERT toada.dor_no_treino(ana, '{"onde": "pe", "como": "peito"}') ->> 'motivo' = 'dado_invalido', 'onde fora da lista';

  -- A dor no peito (7.1): o alerta, a sessão termina, o treino fica pausado.
  r := toada.dor_no_treino(ana, '{"sessao": "tr-ana-dor0001", "onde": "outro", "como": "peito"}');
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND r ->> 'chave_texto' = 'seguranca.7_1' AND (r ->> 'alerta_aberto')::boolean, 'a 7.1 e o alerta';
  n := n + 1; ASSERT EXISTS (SELECT 1 FROM toada.eventos_seguranca WHERE tipo = 'dor_peito' AND origem = 'pessoa' AND em > now() - interval '1 minute'), 'a dor no peito conta nos eventos de segurança (DEC-238)';
  n := n + 1; ASSERT (SELECT estado FROM toada.sessoes_treino WHERE id_local = 'tr-ana-dor0001') = 'feita', 'a sessão terminou';
  n := n + 1; ASSERT toada.treino_hoje(ana) ->> 'motivo' = 'treino_pausado', 'o treino fica pausado';
  n := n + 1; ASSERT toada.comecar_treino(ana, '{"id_local": "tr-ana-dor0002"}') ->> 'motivo' = 'treino_pausado', 'não começa com o treino pausado';
  n := n + 1; ASSERT (toada.treino_semana(ana) -> 'estado' ->> 'treino_pausado')::boolean, 'a semana mostra o treino pausado';

  -- A conta pausada só vê.
  UPDATE toada.pessoas SET estado = 'pausada', pausada_em = now() WHERE id = lucas;
  n := n + 1; ASSERT (toada.treino_semana(lucas) ->> 'ok')::boolean, 'a conta pausada vê a semana';
  n := n + 1; ASSERT toada.comecar_treino(lucas, '{"id_local": "tr-lucas-0001", "treino": "ci_a"}') ->> 'motivo' IN ('conta_pausada', 'sem_conta'), 'a conta pausada não começa';

  -- "Baixar meus dados" leva a musculação; "Apagar a saúde" a apaga (LGPD).
  r := toada.meus_dados(ana);
  n := n + 1; ASSERT jsonb_array_length(r -> 'treino' -> 'sessoes') >= 3 AND jsonb_array_length(r -> 'treino' -> 'sessoes' -> 0 -> 'series') > 0
              AND jsonb_array_length(r -> 'treino' -> 'planos') >= 1, 'os treinos no baixar meus dados';
  PERFORM toada.apagar_perfil(ana, 'saude');
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM toada.sessoes_treino WHERE pessoa_id = ana) AND NOT EXISTS (SELECT 1 FROM toada.series_treino WHERE pessoa_id = ana)
              AND NOT EXISTS (SELECT 1 FROM toada.planos_treino WHERE pessoa_id = ana), 'apagar a saúde leva os treinos';

  -- O resumo para o Hoje.
  n := n + 1; ASSERT toada.treino_do_hoje(rui) ? 'hoje', 'o resumo para o Hoje';
  n := n + 1; ASSERT toada.treino_do_hoje(sem) IS NULL, 'sem consentimento: nada no Hoje';

  RAISE NOTICE 'ok: % conferências da musculação', n;
END
$$;
