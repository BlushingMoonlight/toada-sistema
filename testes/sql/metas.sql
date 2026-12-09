-- testes/sql/metas.sql — O teste das metas (sql/021, DEC-174): a conta, os limites de "Mudar meta", o histórico, o PQ,
-- os 14 a 17 anos e o apagar.
--
-- O que é: pessoas inventadas, numa transação que volta atrás no fim (o scripts/testar_sql.mjs roda com ROLLBACK).
--   Cada ASSERT confere uma regra. A conta contra o motor do app, cenário por cenário, é o scripts/testar_metas.mjs.
-- Nenhum dado de pessoa real: e-mails @exemplo.test, a Ana e o Lucas de jornadas.md.

ALTER TABLE toada.pessoas DISABLE TRIGGER pessoa_aceita;

DO $$
DECLARE
  hoje  date := (now() AT TIME ZONE 'America/Sao_Paulo')::date;
  ana   uuid := gen_random_uuid();
  lucas uuid := gen_random_uuid();
  bia   uuid := gen_random_uuid();
  n     int := 0;
  r jsonb;
  l jsonb;
  k int;
BEGIN
  -- A Ana (jornadas.md): 32 anos, 168 cm, 70 kg, sentada, perder gordura, sem nada na triagem.
  INSERT INTO toada.pessoas (id, email, nome, data_nascimento, estado, rotina_trabalho)
  VALUES (ana, 'ana@exemplo.test', 'Ana', (hoje - interval '32 years')::date, 'ativa', 'sentado'),
         (lucas, 'lucas@exemplo.test', 'Lucas', (hoje - interval '15 years')::date, 'ativa', 'sentado'),
         (bia, 'bia@exemplo.test', 'Bia', (hoje - interval '30 years')::date, 'ativa', 'sentado');
  INSERT INTO toada.corpo (pessoa_id, sexo_calculo, altura_cm) VALUES (ana, 'feminino', 168), (lucas, 'masculino', 172), (bia, 'feminino', 165);
  INSERT INTO toada.pesagens (pessoa_id, peso_kg, medido_em) VALUES (ana, 70, now() - interval '1 day'), (lucas, 58, now() - interval '1 day'), (bia, 68, now() - interval '1 day');
  INSERT INTO toada.saude (pessoa_id, dor_peito, tontura_desmaio, problema_coracao, pressao_sem_controle, medico_evitar, osso_articulacao,
                           outra_cronica, remedio_cronico, doenca_renal, diabetes_insulina, remedio_emagrecer, historico_ta)
  VALUES (ana, false, false, false, false, false, false, false, false, false, 'nao', 'nao', 'nao'),
         (lucas, false, false, false, false, false, false, false, false, false, NULL, NULL, NULL),
         (bia, false, false, false, false, false, false, false, false, false, 'nao', 'nao', 'sim');
  INSERT INTO toada.objetivos (pessoa_id, objetivo, modalidades, local_treino, dias_treino)
  VALUES (ana, 'perder_gordura', ARRAY['musculacao'], 'academia_completa', 4),
         (lucas, 'ganhar_massa', ARRAY['musculacao'], 'academia_completa', 3),
         (bia, 'perder_gordura', ARRAY['caminhada'], NULL, 3);

  -- Sem o consentimento de saúde, nada se calcula (DEC-135).
  n := n + 1; ASSERT toada.metas_do_dia(ana) ->> 'motivo' = 'sem_consentimento', 'sem o consentimento de saúde: não calcula';
  n := n + 1; ASSERT toada.mudar_meta(ana, 'calorias', 1600) ->> 'motivo' = 'sem_consentimento', 'sem o consentimento: não muda';
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto) VALUES (ana, 'saude', true, 't1'), (lucas, 'saude', true, 't1'), (bia, 'saude', true, 't1');

  -- A conta da Ana (cenário 01): repouso 1.429, gasto 1.715, meta cortada pelo piso em 1.429, proteína 140, água 2,4.
  r := toada.metas_do_dia(ana);
  n := n + 1; ASSERT (r ->> 'ok')::boolean, 'Ana: devia calcular';
  n := n + 1; ASSERT (r -> 'metas' ->> 'gasto')::int = 1715, 'Ana: gasto 1715, veio ' || (r -> 'metas' ->> 'gasto');
  n := n + 1; ASSERT (r -> 'metas' ->> 'calorias')::int = 1429, 'Ana: calorias 1429 (o piso), veio ' || (r -> 'metas' ->> 'calorias');
  n := n + 1; ASSERT (r -> 'metas' ->> 'proteina')::int = 140, 'Ana: proteína 140, veio ' || (r -> 'metas' ->> 'proteina');
  n := n + 1; ASSERT (r -> 'metas' ->> 'agua')::numeric = 2.4, 'Ana: água 2,4, veio ' || (r -> 'metas' ->> 'agua');
  n := n + 1; ASSERT (SELECT count(*) FROM toada.metas_dia WHERE pessoa_id = ana AND dia = hoje) = 1, 'Ana: o dia gravado';
  n := n + 1; ASSERT (SELECT count(*) FROM toada.historico_metas WHERE pessoa_id = ana) = 0, 'o primeiro cálculo não entra no histórico';
  n := n + 1; ASSERT (SELECT protocolo_usado -> 'calorias' FROM toada.metas_dia WHERE pessoa_id = ana) = '{"regra": "fixa"}'::jsonb,
                     'sem protocolo aprovado: a regra fixa';
  -- Pedir de novo no mesmo dia não duplica nada.
  PERFORM toada.metas_do_dia(ana);
  n := n + 1; ASSERT (SELECT count(*) FROM toada.metas_dia WHERE pessoa_id = ana) = 1, 'mesmo dia: uma linha só';

  -- Os limites de "Mudar meta": calorias de 1.429 (o piso) a 2.100 (ganho de 0,5% do peso por semana).
  l := toada.limites_metas(ana);
  n := n + 1; ASSERT (l -> 'calorias' ->> 'min')::int = 1429 AND l -> 'calorias' ->> 'regra_min' = 'piso', 'Ana: mínimo 1429 pelo piso, veio ' || (l -> 'calorias')::text;
  n := n + 1; ASSERT (l -> 'calorias' ->> 'max')::int = 2100, 'Ana: máximo 2100, veio ' || (l -> 'calorias' ->> 'max');
  n := n + 1; ASSERT (l -> 'proteina' ->> 'min')::int = 56 AND (l -> 'proteina' ->> 'max')::int = 168, 'Ana: proteína de 56 a 168, veio ' || (l -> 'proteina')::text;
  r := toada.mudar_meta(ana, 'calorias', 1300);
  n := n + 1; ASSERT r ->> 'motivo' = 'abaixo_do_limite' AND r ->> 'regra' = 'piso' AND (r ->> 'limite')::int = 1429,
                     'abaixo do piso: recusa com a regra e o limite, veio ' || r::text;
  r := toada.mudar_meta(ana, 'proteina', 200);
  n := n + 1; ASSERT r ->> 'motivo' = 'acima_do_limite' AND r ->> 'regra' = 'proteina_teto', 'proteína acima de 2,4 g/kg: recusa, veio ' || r::text;
  r := toada.mudar_meta(ana, 'agua', 3.5);
  n := n + 1; ASSERT r ->> 'motivo' = 'acima_do_limite', 'água fora da faixa: recusa';
  r := toada.mudar_meta(ana, 'sono', 8);
  n := n + 1; ASSERT r ->> 'motivo' = 'meta_invalida', 'meta que não existe: recusa';
  n := n + 1; ASSERT (SELECT count(*) FROM toada.historico_metas WHERE pessoa_id = ana) = 0, 'recusa não grava nada';

  -- Dentro do limite: vale, entra no histórico com quem e o porquê, e o dia mostra a escolhida.
  r := toada.mudar_meta(ana, 'calorias', 1600);
  n := n + 1; ASSERT (r -> 'metas' ->> 'calorias')::int = 1600 AND (r -> 'escolhidas' ->> 'calorias')::boolean, 'calorias 1600: vale, veio ' || r::text;
  n := n + 1; ASSERT (SELECT count(*) FROM toada.historico_metas WHERE pessoa_id = ana AND meta = 'calorias' AND quem = 'pessoa'
                       AND motivo = 'mudada_pela_pessoa' AND antes = 1429 AND depois = 1600) = 1, 'a mudança no histórico, com o antes e o depois';
  -- A proteína não muda com a escolha das calorias (a conta continua a calculada).
  n := n + 1; ASSERT (r -> 'metas' ->> 'proteina')::int = 140, 'a proteína continua a calculada';
  -- O mesmo número de novo não grava outra linha.
  PERFORM toada.mudar_meta(ana, 'calorias', 1600);
  n := n + 1; ASSERT (SELECT count(*) FROM toada.historico_metas WHERE pessoa_id = ana) = 1, 'o mesmo número: nada novo no histórico';

  -- O PQ das calorias: a conta, a regra fixa, que foi escolhida e a última mudança.
  r := toada.por_que(ana, 'calorias');
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND (r ->> 'valor')::int = 1600 AND (r ->> 'escolhida')::boolean, 'PQ calorias: ok, 1600, escolhida; veio ' || r::text;
  n := n + 1; ASSERT (r -> 'conta' ->> 'peso_kg')::numeric = 70 AND r -> 'conta' ? 'peso_em' AND (r ->> 'gasto')::int = 1715, 'PQ: o peso com a data e o gasto';
  n := n + 1; ASSERT r -> 'regra' = '{"regra": "fixa"}'::jsonb AND r -> 'ultima_mudanca' ->> 'quem' = 'pessoa', 'PQ: a regra fixa e a última mudança';
  n := n + 1; ASSERT toada.por_que(ana, 'sono') ->> 'motivo' = 'numero_invalido', 'PQ de número que não existe: recusa';

  -- Um limite que muda corta a escolhida no dia seguinte e conta no histórico (o peso caiu: o teto cai).
  PERFORM toada.mudar_meta(ana, 'calorias', 2100);
  INSERT INTO toada.pesagens (pessoa_id, peso_kg, medido_em) VALUES (ana, 60, now());
  r := toada.metas_do_dia(ana);
  k := (toada.limites_metas(ana) -> 'calorias' ->> 'max')::int;
  n := n + 1; ASSERT (r -> 'metas' ->> 'calorias')::int = k AND r -> 'limitadas' ->> 'calorias' = 'ganho_maximo',
                     'o peso caiu: a escolhida é cortada no máximo novo (' || k || '), veio ' || r::text;
  n := n + 1; ASSERT (SELECT count(*) FROM toada.historico_metas WHERE pessoa_id = ana AND quem = 'sistema' AND motivo = 'limitada') = 1, 'o corte no histórico';
  n := n + 1; ASSERT (SELECT valor FROM toada.metas_escolhidas WHERE pessoa_id = ana AND meta = 'calorias') = 2100, 'o corte vale só no dia: a escolha da pessoa fica 2100';
  PERFORM toada.metas_do_dia(ana);
  n := n + 1; ASSERT (SELECT count(*) FROM toada.historico_metas WHERE pessoa_id = ana AND motivo = 'limitada') = 1, 'pedir de novo: o corte não entra outra vez';
  n := n + 1; ASSERT (SELECT count(*) FROM toada.historico_metas WHERE pessoa_id = ana AND quem = 'sistema' AND motivo = 'recalculada' AND meta = 'proteina') = 1,
                     'a proteína recalculada com o peso novo entra no histórico';

  -- Voltar ao cálculo.
  r := toada.mudar_meta(ana, 'calorias', NULL);
  n := n + 1; ASSERT NOT (r -> 'escolhidas' ? 'calorias') AND NOT EXISTS (SELECT 1 FROM toada.metas_escolhidas WHERE pessoa_id = ana),
                     'voltar ao cálculo: a escolhida sai';
  n := n + 1; ASSERT (SELECT count(*) FROM toada.historico_metas WHERE pessoa_id = ana AND motivo = 'voltou_ao_calculo') = 1, 'a volta no histórico';
  n := n + 1; ASSERT (SELECT count(*) FROM toada.historico_metas WHERE pessoa_id = ana AND meta = 'calorias' AND motivo = 'recalculada') = 0,
                     'voltar ao cálculo entra uma vez só (não também como recalculada)';
  n := n + 1; ASSERT (toada.metas_do_dia(ana) -> 'ultimas' -> 'calorias' ->> 'motivo') = 'voltou_ao_calculo', 'a última mudança das calorias é a volta';

  -- O modo cuidado (pediu liberação e não tem): sem déficit, a meta fica no gasto.
  UPDATE toada.saude SET dor_peito = true WHERE pessoa_id = ana;
  r := toada.metas_do_dia(ana);
  n := n + 1; ASSERT (r -> 'metas' ->> 'calorias') = (r -> 'metas' ->> 'gasto'), 'modo cuidado: sem déficit, veio ' || r::text;
  n := n + 1; ASSERT (toada.limites_metas(ana) -> 'calorias' ->> 'regra_min') = 'sem_deficit', 'modo cuidado: o mínimo é o gasto';
  UPDATE toada.saude SET dor_peito = false WHERE pessoa_id = ana;
  -- Quem passa a contar transtorno alimentar não vê nem a última mudança das calorias e do gasto.
  UPDATE toada.saude SET historico_ta = 'sim' WHERE pessoa_id = ana;
  r := toada.metas_do_dia(ana);
  n := n + 1; ASSERT NOT (r -> 'ultimas' ? 'calorias') AND NOT (r -> 'ultimas' ? 'gasto') AND r -> 'ultimas' ? 'proteina',
                     'transtorno alimentar: sem a mudança das calorias nem do gasto; veio ' || (r -> 'ultimas')::text;
  UPDATE toada.saude SET historico_ta = 'nao' WHERE pessoa_id = ana;

  -- De 14 a 17 (o Lucas, 15, ganhar massa): proteína 1,2 g/kg, 4 refeições e água; nada de calorias, nem no PQ.
  r := toada.metas_do_dia(lucas);
  n := n + 1; ASSERT NOT (r -> 'metas' ? 'calorias') AND NOT (r -> 'metas' ? 'gasto') AND NOT (r -> 'metas' ? 'carboidrato') AND NOT (r -> 'metas' ? 'gordura'), '14 a 17: sem calorias nem gasto, veio ' || r::text;
  n := n + 1; ASSERT (r -> 'metas' ->> 'proteina')::int = 70 AND (r -> 'metas' ->> 'refeicoes')::int = 4 AND (r -> 'metas' ->> 'agua')::numeric = 2.5,
                     '14 a 17: proteína 70, 4 refeições e água 2,5; veio ' || r::text;
  n := n + 1; ASSERT toada.mudar_meta(lucas, 'calorias', 2500) ->> 'motivo' = 'sem_calorias_a_vista', '14 a 17: não muda calorias';
  n := n + 1; ASSERT toada.por_que(lucas, 'calorias') ->> 'motivo' = 'sem_calorias_a_vista', '14 a 17: PQ das calorias recusa';
  n := n + 1; ASSERT toada.por_que(lucas, 'gasto') ->> 'motivo' = 'sem_calorias_a_vista', '14 a 17: PQ do gasto recusa';
  r := toada.mudar_meta(lucas, 'proteina', 120);
  n := n + 1; ASSERT r ->> 'motivo' = 'acima_do_limite' AND r ->> 'regra' = 'teto_14_17' AND (r ->> 'limite')::int = 104, '14 a 17: proteína até 1,8 g/kg (104), veio ' || r::text;
  r := toada.por_que(lucas, 'proteina');
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND NOT (r -> 'conta' ? 'deficit') AND NOT (r -> 'conta' ? 'piso'), '14 a 17: PQ da proteína sem déficit nem piso; veio ' || r::text;

  -- Transtorno alimentar (a Bia): sem calorias à vista, 4 refeições, proteína e água; PQ sem déficit.
  r := toada.metas_do_dia(bia);
  n := n + 1; ASSERT NOT (r -> 'metas' ? 'calorias') AND (r -> 'metas' ->> 'refeicoes')::int = 4 AND (r -> 'metas' ->> 'proteina')::int = 109,
                     'transtorno alimentar: sem calorias, 4 refeições, proteína 1,6 g/kg; veio ' || r::text;
  n := n + 1; ASSERT NOT (toada.por_que(bia, 'proteina') -> 'conta' ? 'deficit'), 'transtorno alimentar: PQ sem déficit';

  -- Doença renal: sem meta de proteína nem de água (DEC-068).
  UPDATE toada.saude SET doenca_renal = true, liberacao_medica = 'tem' WHERE pessoa_id = bia;
  r := toada.metas_do_dia(bia);
  n := n + 1; ASSERT (r -> 'metas' -> 'proteina') = 'null'::jsonb AND (r -> 'metas' -> 'agua') = 'null'::jsonb, 'doença renal: sem proteína nem água; veio ' || r::text;
  n := n + 1; ASSERT toada.mudar_meta(bia, 'proteina', 90) ->> 'motivo' = 'sem_meta', 'doença renal: não muda proteína';

  -- Os meus dados levam as metas; o apagar das pesagens leva as metas do dia (que guardam o peso); "metas" leva tudo das metas.
  n := n + 1; ASSERT jsonb_array_length(toada.meus_dados(ana) -> 'metas' -> 'historico') >= 3, 'meus dados: o histórico das metas';
  PERFORM toada.mudar_meta(ana, 'agua', 2.5);
  PERFORM toada.apagar_perfil(ana, 'pesagens');
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM toada.metas_dia WHERE pessoa_id = ana), 'apagar as pesagens: as metas do dia saem';
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM toada.historico_metas WHERE pessoa_id = ana), 'apagar as pesagens: o histórico das metas sai (a proteína em g/kg devolve o peso)';
  n := n + 1; ASSERT EXISTS (SELECT 1 FROM toada.metas_escolhidas WHERE pessoa_id = ana), 'apagar as pesagens: a escolhida da pessoa fica';
  PERFORM toada.apagar_perfil(ana, 'metas');
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM toada.metas_escolhidas WHERE pessoa_id = ana), 'apagar as metas: as escolhidas saem';
  n := n + 1; ASSERT EXISTS (SELECT 1 FROM toada.corpo WHERE pessoa_id = ana), 'apagar as metas: o corpo fica';
  -- Sem peso: a água no começo da faixa, sem calorias nem proteína.
  r := toada.metas_do_dia(ana);
  n := n + 1; ASSERT (r -> 'metas' -> 'calorias') = 'null'::jsonb AND (r -> 'metas' ->> 'agua')::numeric = 2.0, 'sem peso: só a água, 2,0; veio ' || r::text;
  n := n + 1; ASSERT toada.mudar_meta(ana, 'calorias', 1600) ->> 'motivo' = 'sem_peso', 'sem peso: não muda calorias';

  RAISE NOTICE 'ok: % conferências das metas', n;
END $$;
