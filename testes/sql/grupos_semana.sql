-- testes/sql/grupos_semana.sql — O teste dos grupos da semana (sql/029, DEC-185): a janela de 7 dias, os dias com
-- registro, o ferro, o cálcio, o feijão e as frutas e verduras, o tempero que não conta, as referências só de 18 ou
-- mais, o alerta de transtorno alimentar sem contagens, os textos 9.3 e 9.4 uma vez e a conta sem consentimento.
--
-- O que é: pessoas inventadas, numa transação que volta atrás no fim (o scripts/testar_sql.mjs roda com ROLLBACK).
--   Cada ASSERT confere uma regra. Nenhum dado de pessoa real: e-mails @exemplo.test, a Ana, o Lucas e a Bia de
--   jornadas.md.

ALTER TABLE toada.pessoas DISABLE TRIGGER pessoa_aceita;

\i sql/027_alimentos.sql

DO $$
DECLARE
  hoje  date := (now() AT TIME ZONE 'America/Sao_Paulo')::date;
  ana   uuid := gen_random_uuid();
  lucas uuid := gen_random_uuid();
  bia   uuid := gen_random_uuid();
  rui   uuid := gen_random_uuid();
  n     int := 0;
  r     jsonb;
  g     jsonb;
  arroz bigint; feijao bigint; leite bigint; banana bigint; salsa bigint; frango bigint;
  k     int := 0;
  -- Registra uma refeição num dia (meio-dia de Brasília).
  -- (feito com a toada.registrar_refeicao, como o app)
BEGIN
  SELECT id INTO arroz FROM toada.alimentos WHERE codigo_taco = 3;
  SELECT id INTO feijao FROM toada.alimentos WHERE codigo_taco = 561;
  SELECT id INTO leite FROM toada.alimentos WHERE codigo_taco = 458;
  SELECT id INTO frango FROM toada.alimentos WHERE codigo_taco = 410;
  SELECT id INTO salsa FROM toada.alimentos WHERE codigo_taco = 153;
  SELECT id INTO banana FROM toada.alimentos WHERE fruta_verdura AND nome ILIKE 'Banana, prata%' LIMIT 1;
  ASSERT banana IS NOT NULL, 'a banana prata está na base';

  INSERT INTO toada.pessoas (id, email, nome, data_nascimento, estado, rotina_trabalho)
  VALUES (ana, 'ana-gs@exemplo.test', 'Ana', (hoje - interval '32 years')::date, 'ativa', 'sentado'),
         (lucas, 'lucas-gs@exemplo.test', 'Lucas', (hoje - interval '15 years')::date, 'ativa', 'sentado'),
         (bia, 'bia-gs@exemplo.test', 'Bia', (hoje - interval '30 years')::date, 'ativa', 'sentado'),
         (rui, 'rui-gs@exemplo.test', 'Rui', (hoje - interval '40 years')::date, 'ativa', 'sentado');
  INSERT INTO toada.corpo (pessoa_id, sexo_calculo, altura_cm) VALUES (ana, 'feminino', 168), (lucas, 'masculino', 172), (bia, 'feminino', 165);
  INSERT INTO toada.pesagens (pessoa_id, peso_kg, medido_em) VALUES (ana, 70, now() - interval '1 day'), (lucas, 58, now() - interval '1 day'), (bia, 68, now() - interval '1 day');
  INSERT INTO toada.saude (pessoa_id, dor_peito, tontura_desmaio, problema_coracao, pressao_sem_controle, medico_evitar, osso_articulacao,
                           outra_cronica, remedio_cronico, doenca_renal, diabetes_insulina, remedio_emagrecer, historico_ta, liberacao_medica, gestacao, gestacao_data)
  VALUES (ana, false, false, false, false, false, false, false, false, false, 'nao', 'nao', 'nao', NULL, 'nao', NULL),
         (lucas, false, false, false, false, false, false, false, false, false, NULL, NULL, NULL, NULL, 'nao', NULL),
         (bia, false, false, false, false, false, false, false, false, false, 'nao', 'nao', 'nao', NULL, 'gravida', hoje + 120);
  INSERT INTO toada.objetivos (pessoa_id, objetivo, modalidades, local_treino, dias_treino)
  VALUES (ana, 'perder_gordura', ARRAY['musculacao'], 'academia_completa', 4), (lucas, 'ganhar_massa', ARRAY['musculacao'], 'academia_completa', 3),
         (bia, 'manter', ARRAY['caminhada'], NULL, 3);
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto) VALUES (ana, 'saude', true, 't1'), (lucas, 'saude', true, 't1'), (bia, 'saude', true, 't1');

  n := n + 1; ASSERT toada.grupos_semana(rui) ->> 'motivo' = 'sem_consentimento', 'sem consentimento: nada';
  n := n + 1; ASSERT toada.grupos_semana(ana, '2999-01-01') ->> 'motivo' = 'dia_invalido', 'o futuro é recusado';
  r := toada.grupos_semana(ana);
  n := n + 1; ASSERT (r ->> 'dias_com_registro')::int = 0 AND jsonb_array_length(r -> 'grupos') = 0, 'sem registro: nenhum grupo (nunca zero)';

  -- A Ana registra em 4 dias da semana e num dia de 10 dias atrás (fora da janela).
  -- Dia -1: arroz, feijão, frango, salsa (tempero). Dia -2: leite, banana, banana. Dia -3: arroz e salsa. Hoje: feijão e banana.
  PERFORM toada.registrar_refeicao(ana, jsonb_build_object('id_local', 'gs-ana-0001', 'tipo', 'almoco', 'comida_em', (hoje - 1)::text || 'T12:00:00',
            'itens', jsonb_build_array(jsonb_build_object('alimento_id', arroz, 'medida', 'g', 'quantidade', 100), jsonb_build_object('alimento_id', feijao, 'medida', 'g', 'quantidade', 100),
                                       jsonb_build_object('alimento_id', frango, 'medida', 'g', 'quantidade', 100), jsonb_build_object('alimento_id', salsa, 'medida', 'g', 'quantidade', 5))));
  PERFORM toada.registrar_refeicao(ana, jsonb_build_object('id_local', 'gs-ana-0002', 'tipo', 'cafe', 'comida_em', (hoje - 2)::text || 'T08:00:00',
            'itens', jsonb_build_array(jsonb_build_object('alimento_id', leite, 'medida', 'ml', 'quantidade', 200), jsonb_build_object('alimento_id', banana, 'medida', 'g', 'quantidade', 80))));
  PERFORM toada.registrar_refeicao(ana, jsonb_build_object('id_local', 'gs-ana-0003', 'tipo', 'lanche', 'comida_em', (hoje - 2)::text || 'T16:00:00',
            'itens', jsonb_build_array(jsonb_build_object('alimento_id', banana, 'medida', 'g', 'quantidade', 80))));
  PERFORM toada.registrar_refeicao(ana, jsonb_build_object('id_local', 'gs-ana-0004', 'tipo', 'jantar', 'comida_em', (hoje - 3)::text || 'T20:00:00',
            'itens', jsonb_build_array(jsonb_build_object('alimento_id', arroz, 'medida', 'g', 'quantidade', 100), jsonb_build_object('alimento_id', salsa, 'medida', 'g', 'quantidade', 5))));
  PERFORM toada.registrar_refeicao(ana, jsonb_build_object('id_local', 'gs-ana-0005', 'tipo', 'almoco',
            'itens', jsonb_build_array(jsonb_build_object('alimento_id', feijao, 'medida', 'g', 'quantidade', 100), jsonb_build_object('alimento_id', banana, 'medida', 'g', 'quantidade', 80))));
  PERFORM toada.registrar_refeicao(ana, jsonb_build_object('id_local', 'gs-ana-0006', 'tipo', 'almoco', 'comida_em', (hoje - 10)::text || 'T12:00:00',
            'itens', jsonb_build_array(jsonb_build_object('alimento_id', leite, 'medida', 'ml', 'quantidade', 200))));
  n := n + 1; ASSERT (SELECT count(*) FROM toada.refeicoes WHERE pessoa_id = ana) = 6, 'as 6 refeições entraram';

  r := toada.grupos_semana(ana);
  n := n + 1; ASSERT (r ->> 'dias_com_registro')::int = 4 AND (r ->> 'inicio')::date = hoje - 6 AND (r ->> 'fim')::date = hoje, 'a janela de 7 dias: 4 dias com registro, veio ' || r::text;
  SELECT x INTO g FROM jsonb_array_elements(r -> 'grupos') x WHERE x ->> 'grupo' = 'ferro';
  n := n + 1; ASSERT (g ->> 'dias')::int = 2 AND (g ->> 'de')::int = 4 AND (g ->> 'referencia')::int = 4, 'ferro: feijão e frango em 2 dias; a salsa não conta, veio ' || g::text;
  SELECT x INTO g FROM jsonb_array_elements(r -> 'grupos') x WHERE x ->> 'grupo' = 'calcio';
  n := n + 1; ASSERT (g ->> 'dias')::int = 1, 'cálcio: o leite de 10 dias atrás fica fora da janela';
  SELECT x INTO g FROM jsonb_array_elements(r -> 'grupos') x WHERE x ->> 'grupo' = 'feijao';
  n := n + 1; ASSERT (g ->> 'dias')::int = 2 AND (g ->> 'referencia')::int = 4, 'feijão em 2 dias; a referência é 5 ou os dias com registro';
  SELECT x INTO g FROM jsonb_array_elements(r -> 'grupos') x WHERE x ->> 'grupo' = 'frutas_verduras';
  n := n + 1; ASSERT (g ->> 'porcoes')::int = 3 AND (g ->> 'dias')::int = 2 AND (g ->> 'por_dia')::numeric = 0.8 AND (g ->> 'referencia_por_dia')::int = 5,
                     'frutas e verduras: 3 porções em 2 dias, 0,8 por dia; a salsa não conta, veio ' || g::text;
  n := n + 1; ASSERT NOT (r::text ~ '"(kcal|sodio|ferro_mg|mg)"'), 'nenhum miligrama nem caloria';
  n := n + 1; ASSERT jsonb_array_length(r -> 'avisos') = 0, 'sem escolha vegetariana nem gestação: nenhum texto fixo';
  -- O sódio pela lupa da semana: o produto pelo nome e quantas vezes, sem miligramas; o de fora da janela não entra.
  n := n + 1; ASSERT r -> 'lupa' = '[]'::jsonb AND (r ->> 'sal_de_casa_fora')::boolean, 'sem lupa: a lista vazia, com o aviso do sal de casa';
  UPDATE toada.itens_refeicao i SET lupa_sodio = true, nome = 'Biscoito salgado (teste)'
    FROM toada.refeicoes f WHERE f.id = i.refeicao_id AND f.pessoa_id = ana AND i.id IN (SELECT i2.id FROM toada.itens_refeicao i2 JOIN toada.refeicoes f2 ON f2.id = i2.refeicao_id WHERE f2.pessoa_id = ana ORDER BY f2.dia DESC, i2.id LIMIT 2);
  r := toada.grupos_semana(ana);
  n := n + 1; ASSERT r -> 'lupa' -> 0 ->> 'nome' = 'Biscoito salgado (teste)' AND (r -> 'lupa' -> 0 ->> 'vezes')::int = 2 AND NOT (r::text ~ '"(sodio|mg)"'),
                     'a lupa da semana: o nome e as vezes, sem miligramas, veio ' || (r -> 'lupa')::text;

  -- Vegetariana: a B12 sai uma vez.
  INSERT INTO toada.preferencias_comida (pessoa_id, escolhas_alimentares) VALUES (ana, ARRAY['vegetariano'])
  ON CONFLICT (pessoa_id) DO UPDATE SET escolhas_alimentares = EXCLUDED.escolhas_alimentares;
  r := toada.grupos_semana(ana);
  n := n + 1; ASSERT r -> 'avisos' -> 0 ->> 'chave' = 'ia.9_3' AND r -> 'avisos' -> 0 ->> 'texto' LIKE '%B12%', 'vegetariana: a B12, veio ' || (r -> 'avisos')::text;
  n := n + 1; ASSERT jsonb_array_length(toada.grupos_semana(ana) -> 'avisos') = 0, 'a B12 sai uma vez só';

  -- O Lucas (15): as contagens sem as referências.
  PERFORM toada.registrar_refeicao(lucas, jsonb_build_object('id_local', 'gs-lucas-001', 'tipo', 'almoco',
            'itens', jsonb_build_array(jsonb_build_object('alimento_id', feijao, 'medida', 'g', 'quantidade', 100))));
  r := toada.grupos_semana(lucas);
  n := n + 1; ASSERT (r -> 'grupos' -> 2 ->> 'dias')::int = 1 AND NOT EXISTS (SELECT 1 FROM jsonb_array_elements(r -> 'grupos') x WHERE x ? 'referencia' OR x ? 'referencia_por_dia'),
                     'de 14 a 17: a contagem sem a referência da semana, veio ' || r::text;

  -- A janela anda: com o fim 8 dias atrás, nada desta semana entra.
  r := toada.grupos_semana(lucas, (hoje - 8)::text);
  n := n + 1; ASSERT (r ->> 'dias_com_registro')::int = 0 AND (r ->> 'fim')::date = hoje - 8, 'o fim no passado: a janela anda, veio ' || r::text;
  -- A conta à espera do responsável: nada.
  UPDATE toada.pessoas SET estado = 'aguardando_responsavel' WHERE id = lucas;
  n := n + 1; ASSERT NOT (toada.grupos_semana(lucas) ->> 'ok')::boolean, 'à espera do responsável: nada';
  UPDATE toada.pessoas SET estado = 'ativa' WHERE id = lucas;

  -- A Bia (gestante): o 9.4 uma vez.
  r := toada.grupos_semana(bia);
  n := n + 1; ASSERT r -> 'avisos' -> 0 ->> 'chave' = 'ia.9_4' AND jsonb_array_length(toada.grupos_semana(bia) -> 'avisos') = 0, 'gestante: o texto do pré-natal, uma vez';

  -- Com o alerta de transtorno alimentar: nenhuma contagem.
  INSERT INTO toada.alertas_seguranca (pessoa_id, motivo, origem) VALUES (ana, 'transtorno_alimentar', 'regra');
  r := toada.grupos_semana(ana);
  n := n + 1; ASSERT (r ->> 'sem_contagens')::boolean AND jsonb_array_length(r -> 'grupos') = 0 AND NOT r ? 'dias_com_registro', 'transtorno alimentar: nenhuma contagem, veio ' || r::text;

  RAISE NOTICE 'ok: % conferências dos grupos da semana', n;
END $$;

ALTER TABLE toada.pessoas ENABLE TRIGGER pessoa_aceita;
