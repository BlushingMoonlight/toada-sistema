-- testes/sql/metas_e_refeicao.sql — O teste do sql/033 (DEC-191): o /metas sem as chaves das calorias (gasto,
-- calorias, carboidrato e gordura) de 14 a 17, na gestação e com transtorno alimentar; o "Mudar meta" sem a chave das
-- calorias nos limites; e o "Mudar refeição" que trava a pessoa antes da refeição, como o registrar.
--
-- O que é: pessoas inventadas, numa transação que volta atrás no fim (o scripts/testar_sql.mjs roda com ROLLBACK).
--   Cada ASSERT confere uma regra. A corrida entre duas sessões não cabe numa transação só: aqui se confere a trava
--   no texto da função e que o "Mudar refeição" segue igual.
-- Nenhum dado de pessoa real: e-mails @exemplo.test, a Ana e o Lucas de jornadas.md, a Carla e a Bia inventadas aqui.

ALTER TABLE toada.pessoas DISABLE TRIGGER pessoa_aceita;

DO $$
DECLARE
  hoje  date := (now() AT TIME ZONE 'America/Sao_Paulo')::date;
  ana   uuid := gen_random_uuid();
  lucas uuid := gen_random_uuid();
  bia   uuid := gen_random_uuid();
  carla uuid := gen_random_uuid();
  arroz bigint; frango bigint;
  n     int := 0;
  r jsonb;
  l jsonb;
  ref1 uuid;
  def text;
BEGIN
  SELECT id INTO arroz FROM toada.alimentos WHERE codigo_taco = 3;     -- Arroz, tipo 1, cozido
  SELECT id INTO frango FROM toada.alimentos WHERE codigo_taco = 410;  -- Frango, peito, sem pele, grelhado

  INSERT INTO toada.pessoas (id, email, nome, data_nascimento, estado, rotina_trabalho)
  VALUES (ana, 'ana@exemplo.test', 'Ana', (hoje - interval '32 years')::date, 'ativa', 'sentado'),
         (lucas, 'lucas@exemplo.test', 'Lucas', (hoje - interval '15 years')::date, 'ativa', 'sentado'),
         (bia, 'bia@exemplo.test', 'Bia', (hoje - interval '30 years')::date, 'ativa', 'sentado'),
         (carla, 'carla@exemplo.test', 'Carla', (hoje - interval '29 years')::date, 'ativa', 'sentado');
  INSERT INTO toada.corpo (pessoa_id, sexo_calculo, altura_cm)
  VALUES (ana, 'feminino', 168), (lucas, 'masculino', 172), (bia, 'feminino', 165), (carla, 'feminino', 163);
  INSERT INTO toada.pesagens (pessoa_id, peso_kg, medido_em)
  VALUES (ana, 70, now() - interval '1 day'), (lucas, 58, now() - interval '1 day'), (bia, 68, now() - interval '1 day'), (carla, 64, now() - interval '1 day');
  INSERT INTO toada.saude (pessoa_id, dor_peito, tontura_desmaio, problema_coracao, pressao_sem_controle, medico_evitar, osso_articulacao,
                           outra_cronica, remedio_cronico, doenca_renal, diabetes_insulina, remedio_emagrecer, historico_ta)
  VALUES (ana, false, false, false, false, false, false, false, false, false, 'nao', 'nao', 'nao'),
         (lucas, false, false, false, false, false, false, false, false, false, NULL, NULL, NULL),
         (bia, false, false, false, false, false, false, false, false, false, 'nao', 'nao', 'sim'),
         (carla, false, false, false, false, false, false, false, false, false, 'nao', 'nao', 'nao');
  UPDATE toada.saude SET gestacao = 'gravida', gestacao_data = hoje - 60 WHERE pessoa_id = carla;
  INSERT INTO toada.objetivos (pessoa_id, objetivo, modalidades, local_treino, dias_treino)
  VALUES (ana, 'perder_gordura', ARRAY['musculacao'], 'academia_completa', 4),
         (lucas, 'ganhar_massa', ARRAY['musculacao'], 'academia_completa', 3),
         (bia, 'perder_gordura', ARRAY['caminhada'], NULL, 3),
         (carla, 'manter', ARRAY['caminhada'], NULL, 3);
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto)
  VALUES (ana, 'saude', true, 't1'), (lucas, 'saude', true, 't1'), (bia, 'saude', true, 't1'), (carla, 'saude', true, 't1');

  -- Adulto (a Ana): as quatro chaves das calorias seguem no /metas, e o "Mudar meta" tem os limites das calorias.
  r := toada.metas_do_dia(ana);
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND (r -> 'metas') ?& ARRAY['gasto', 'calorias', 'carboidrato', 'gordura', 'proteina', 'agua', 'refeicoes'],
                     'adulto: todas as chaves, veio ' || r::text;
  n := n + 1; ASSERT (r -> 'metas' ->> 'calorias')::int = 1429 AND (r -> 'metas' ->> 'gasto')::int = 1715, 'adulto: a conta não mudou, veio ' || r::text;
  l := toada.limites_metas(ana);
  n := n + 1; ASSERT l ? 'calorias' AND (l -> 'calorias' ->> 'min')::int = 1429, 'adulto: os limites das calorias, veio ' || l::text;

  -- De 14 a 17 (o Lucas): nem a chave das calorias vai ao app, nem vazia (DEC-191).
  r := toada.metas_do_dia(lucas);
  n := n + 1; ASSERT (r ->> 'ok')::boolean, '14 a 17: calcula, veio ' || r::text;
  n := n + 1; ASSERT NOT ((r -> 'metas') ?| ARRAY['gasto', 'calorias', 'carboidrato', 'gordura']), '14 a 17: sem as chaves das calorias, veio ' || r::text;
  n := n + 1; ASSERT (r -> 'metas') ?& ARRAY['proteina', 'agua', 'refeicoes'] AND (r -> 'metas' ->> 'proteina')::int = 70, '14 a 17: proteína, água e refeições, veio ' || r::text;
  n := n + 1; ASSERT position('kcal' in r::text) = 0 AND (r -> 'sem_meta' ->> 'calorias_a_vista')::boolean,
                     '14 a 17: nenhum número de calorias, só o aviso ao app de que elas não aparecem; veio ' || r::text;
  l := toada.limites_metas(lucas);
  n := n + 1; ASSERT NOT (l ? 'calorias'), '14 a 17: os limites sem calorias, veio ' || l::text;
  n := n + 1; ASSERT l ? 'proteina', '14 a 17: os outros limites seguem, veio ' || l::text;
  -- O que fica no banco não muda: o gasto e as calorias nem são gravados de 14 a 17.
  n := n + 1; ASSERT (SELECT gasto IS NULL AND calorias IS NULL FROM toada.metas_dia WHERE pessoa_id = lucas AND dia = hoje), '14 a 17: nada de calorias gravado';

  -- Transtorno alimentar (a Bia) e gestação (a Carla): o mesmo.
  r := toada.metas_do_dia(bia);
  n := n + 1; ASSERT NOT ((r -> 'metas') ?| ARRAY['gasto', 'calorias', 'carboidrato', 'gordura']), 'transtorno alimentar: sem as chaves, veio ' || r::text;
  n := n + 1; ASSERT NOT (toada.limites_metas(bia) ? 'calorias'), 'transtorno alimentar: os limites sem calorias';
  r := toada.metas_do_dia(carla);
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND NOT ((r -> 'metas') ?| ARRAY['gasto', 'calorias', 'carboidrato', 'gordura']), 'gestação: sem as chaves, veio ' || r::text;
  n := n + 1; ASSERT NOT (toada.limites_metas(carla) ? 'calorias'), 'gestação: os limites sem calorias';

  -- "Mudar refeição": trava a pessoa antes da refeição (a mesma ordem do registrar, sem a corrida do teto de 50).
  def := pg_get_functiondef('toada.mudar_refeicao(uuid, jsonb)'::regprocedure);
  n := n + 1; ASSERT position('FROM toada.pessoas WHERE id = p_pessoa FOR NO KEY UPDATE' in def) > 0
                     AND position('FROM toada.pessoas WHERE id = p_pessoa FOR NO KEY UPDATE' in def) < position('FROM toada.refeicoes' in def),
                     'mudar_refeicao: a pessoa travada antes da refeição';
  def := pg_get_functiondef('toada.registrar_refeicao(uuid, jsonb)'::regprocedure);
  n := n + 1; ASSERT position('FOR NO KEY UPDATE' in def) > 0, 'registrar_refeicao: a mesma trava';

  r := toada.registrar_refeicao(ana, jsonb_build_object('id_local', 'ana-mr-0001', 'tipo', 'almoco', 'itens', jsonb_build_array(
         jsonb_build_object('alimento_id', arroz, 'medida', 'colher de sopa', 'quantidade', 4))));
  n := n + 1; ASSERT (r ->> 'ok')::boolean, 'registra, veio ' || r::text;
  ref1 := (r -> 'refeicao' ->> 'id')::uuid;
  r := toada.mudar_refeicao(ana, jsonb_build_object('id', ref1, 'itens', jsonb_build_array(
         jsonb_build_object('alimento_id', arroz, 'medida', 'colher de sopa', 'quantidade', 2),
         jsonb_build_object('alimento_id', frango, 'medida', 'filé', 'quantidade', 1))));
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND jsonb_array_length(r -> 'refeicao' -> 'itens') = 2, 'muda a refeição, veio ' || r::text;
  n := n + 1; ASSERT toada.mudar_refeicao(ana, jsonb_build_object('id', ref1, 'itens', '[]'::jsonb)) ->> 'motivo' = 'sem_itens', 'tirar tudo segue sendo "Apagar refeição"';
  n := n + 1; ASSERT toada.mudar_refeicao(lucas, jsonb_build_object('id', ref1, 'tipo', 'jantar')) ->> 'motivo' = 'refeicao_invalida', 'a refeição de outra pessoa: nem muda';

  RAISE NOTICE 'ok: % conferências do /metas sem as calorias e do "Mudar refeição"', n;
END $$;

ALTER TABLE toada.pessoas ENABLE TRIGGER pessoa_aceita;
