-- testes/sql/medidas.sql — O teste das medidas do corpo (sql/049, DEC-271).
--
-- O que é: pessoas inventadas, numa transação que volta atrás no fim (o scripts/testar_sql.mjs roda com ROLLBACK).
-- Nenhum dado de pessoa real: e-mails @exemplo.test, a Ana e o Lucas de jornadas.md.

ALTER TABLE toada.pessoas DISABLE TRIGGER pessoa_aceita;

DO $$
DECLARE
  hoje  date := (now() AT TIME ZONE 'America/Sao_Paulo')::date;
  ana   uuid := gen_random_uuid();
  lucas uuid := gen_random_uuid();
  n     int := 0;
  r     jsonb;
  c     jsonb;
BEGIN
  INSERT INTO toada.pessoas (id, email, nome, data_nascimento, estado, rotina_trabalho)
  VALUES (ana, 'ana@exemplo.test', 'Ana', (hoje - interval '32 years')::date, 'ativa', 'sentado'),
         (lucas, 'lucas@exemplo.test', 'Lucas', (hoje - interval '15 years')::date, 'ativa', 'sentado');
  INSERT INTO toada.corpo (pessoa_id, sexo_calculo, altura_cm, altura_em) VALUES (ana, 'feminino', 168, now()), (lucas, 'masculino', 172, '2026-09-20T10:00:00-03:00');

  n := n + 1; ASSERT toada.registrar_medidas_e6(ana, '{"medidas": [{"tipo": "quadril", "valor_cm": 100}]}') ->> 'motivo' = 'sem_consentimento', 'sem consentimento: não grava';
  n := n + 1; ASSERT toada.medidas_do_corpo(ana) ->> 'motivo' = 'sem_consentimento', 'sem consentimento: não lê';
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto) VALUES (ana, 'saude', true, 't1'), (lucas, 'saude', true, 't1');

  -- Vazio: a cintura aparece sugerida, sem número.
  r := toada.medidas_do_corpo(ana);
  n := n + 1; ASSERT jsonb_array_length(r -> 'medidas') = 1 AND r -> 'medidas' -> 0 ->> 'tipo' = 'cintura' AND r -> 'medidas' -> 0 -> 'ultima' = 'null'::jsonb,
                 'vazio: só a cintura sugerida; veio ' || r::text;
  n := n + 1; ASSERT (r ->> 'registradas')::int = 0 AND r ->> 'lado' = 'direito', 'vazio: nenhuma registrada, o lado direito';

  -- As 11 abertas (na entrega 1, só a cintura), todas ou nenhuma, cada tipo uma vez.
  r := toada.registrar_medidas_e6(ana, '{"medidas": [{"tipo": "quadril", "valor_cm": 100}, {"tipo": "braco_contraido", "valor_cm": 30.04}], "lado": "esquerdo"}');
  n := n + 1; ASSERT (r ->> 'gravadas')::int = 2 AND r ->> 'lado' = 'esquerdo', 'quadril e braço: gravadas, o lado esquerdo; veio ' || r::text;
  n := n + 1; ASSERT (SELECT lado FROM toada.medidas WHERE pessoa_id = ana AND tipo = 'braco_contraido') = 'esquerdo'
                 AND (SELECT lado FROM toada.medidas WHERE pessoa_id = ana AND tipo = 'quadril') IS NULL, 'o lado só no braço';
  n := n + 1; ASSERT jsonb_array_length(r -> 'medidas') = 3, 'acompanha a cintura, o quadril e o braço';
  n := n + 1; ASSERT toada.registrar_medidas_e6(ana, '{"medidas": [{"tipo": "pescoco", "valor_cm": 33}, {"tipo": "coxa", "valor_cm": 50}]}') ->> 'motivo' = 'dado_invalido', 'um tipo que não existe: recusa tudo';
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM toada.medidas WHERE pessoa_id = ana AND tipo = 'pescoco'), 'todas ou nenhuma';
  n := n + 1; ASSERT toada.registrar_medidas_e6(ana, '{"medidas": [{"tipo": "pescoco", "valor_cm": "33"}]}') ->> 'motivo' = 'dado_invalido', 'valor em texto: recusa';
  n := n + 1; ASSERT toada.registrar_medidas_e6(ana, '{"medidas": [{"tipo": "pescoco", "valor_cm": 300}]}') ->> 'motivo' = 'dado_invalido', 'acima de 250 cm: recusa';
  n := n + 1; ASSERT toada.registrar_medidas_e6(ana, '{"medidas": []}') ->> 'motivo' = 'nenhuma_medida', 'nenhuma: recusa';
  -- A cintura de V2 (o workflow 11) continua igual.
  n := n + 1; ASSERT toada.registrar_medidas(ana, '{"medidas": [{"tipo": "cintura", "valor_cm": 80}]}') ->> 'ok' = 'true', 'a cintura de V2 continua';

  -- O "mudou" (mudou.md): a reta pelas 3 últimas da série, 2 cm de corte.
  DELETE FROM toada.medidas WHERE pessoa_id = ana AND tipo = 'cintura';
  INSERT INTO toada.medidas (pessoa_id, tipo, valor_cm, medido_em) VALUES
    (ana, 'cintura', 84, now() - interval '60 days'), (ana, 'cintura', 80, now() - interval '28 days'),
    (ana, 'cintura', 79.5, now() - interval '14 days'), (ana, 'cintura', 79.5, now() - interval '1 day');
  c := toada.mudou_medida(ana, 'cintura', NULL);
  n := n + 1; ASSERT NOT (c ->> 'mudou')::boolean AND c ->> 'sentido' = 'igual', '80, 79,5, 79,5: ficou igual; veio ' || c::text;
  INSERT INTO toada.medidas (pessoa_id, tipo, valor_cm, medido_em) VALUES (ana, 'cintura', 75, now());
  c := toada.mudou_medida(ana, 'cintura', NULL);
  n := n + 1; ASSERT (c ->> 'mudou')::boolean AND c ->> 'sentido' = 'caiu' AND (c ->> 'cm')::numeric < -2, '79,5, 79,5, 75: caiu 2,6; veio ' || c::text;
  n := n + 1; ASSERT toada.mudou_medida(ana, 'quadril', NULL) IS NULL, 'uma medida só: sem "mudou"';
  -- Trocar de lado começa uma série nova.
  INSERT INTO toada.medidas (pessoa_id, tipo, valor_cm, lado, medido_em) VALUES
    (ana, 'braco_contraido', 28, 'esquerdo', now() - interval '40 days'), (ana, 'braco_contraido', 29, 'esquerdo', now() - interval '20 days');
  n := n + 1; ASSERT toada.mudou_medida(ana, 'braco_contraido', 'esquerdo') IS NOT NULL AND toada.mudou_medida(ana, 'braco_contraido', 'direito') IS NULL, 'a série é a do lado';
  r := toada.medidas_do_corpo(ana);
  n := n + 1; ASSERT (r -> 'medidas' -> 0 -> 'ultima' ->> 'cm')::numeric = 75 AND jsonb_array_length(r -> 'medidas' -> 0 -> 'ultimas') = 3
                 AND (r -> 'medidas' -> 0 -> 'ultimas' -> 2 ->> 'cm')::numeric = 75, 'E6: a última e as 3 últimas, da mais antiga para a mais nova';
  n := n + 1; ASSERT r -> 'medidas' -> 0 -> 'mudou' ->> 'sentido' = 'caiu', 'E6: o "mudou" da cintura';

  -- As acompanhadas na ordem do dicionário (a cintura primeiro, o braço depois).
  n := n + 1; ASSERT r -> 'medidas' -> 0 ->> 'tipo' = 'cintura' AND r -> 'medidas' -> (jsonb_array_length(r -> 'medidas') - 1) ->> 'tipo' = 'braco_contraido',
                 'E6: na ordem do dicionário; veio ' || (r -> 'medidas')::text;
  -- O mesmo tipo duas vezes no pedido de E6: recusa.
  n := n + 1; ASSERT toada.registrar_medidas_e6(ana, '{"medidas": [{"tipo": "quadril", "valor_cm": 100}, {"tipo": "quadril", "valor_cm": 101}]}') ->> 'motivo' = 'dado_invalido',
                 'E6: o mesmo tipo duas vezes, recusa';

  -- O histórico de transtorno alimentar da triagem: os números fechados, só os nomes (pontos-e-guia.md).
  INSERT INTO toada.saude (pessoa_id, dor_peito, tontura_desmaio, problema_coracao, pressao_sem_controle, medico_evitar, osso_articulacao,
                           outra_cronica, remedio_cronico, doenca_renal, diabetes_insulina, remedio_emagrecer, historico_ta)
  VALUES (ana, false, false, false, false, false, false, false, false, false, 'nao', 'nao', 'sim');
  r := toada.medidas_do_corpo(ana);
  n := n + 1; ASSERT (r ->> 'fechado_por_alerta')::boolean AND r -> 'medidas' -> 0 ->> 'tipo' = 'cintura' AND NOT (r -> 'medidas' -> 0) ? 'ultima'
                 AND NOT (r -> 'medidas' -> 0) ? 'ultimas' AND NOT (r -> 'medidas' -> 0) ? 'mudou', 'histórico de transtorno alimentar: só os nomes; veio ' || r::text;
  n := n + 1; ASSERT toada.evolucao(ana) -> 'medidas' -> 'cintura' = 'null'::jsonb, 'histórico de transtorno alimentar: E sem a cintura';
  DELETE FROM toada.saude WHERE pessoa_id = ana;

  -- Com o alerta de transtorno alimentar: os números fechados também.
  PERFORM toada.abrir_alerta(ana, 'transtorno_alimentar', 'pessoa');
  r := toada.medidas_do_corpo(ana);
  n := n + 1; ASSERT (r ->> 'fechado_por_alerta')::boolean AND NOT (r -> 'medidas' -> 0) ? 'ultima' AND NOT (r -> 'medidas' -> 0) ? 'mudou', 'transtorno alimentar: só os nomes';

  -- De 14 a 17: só a altura, com a próxima em 3 meses; nada se grava.
  r := toada.medidas_do_corpo(lucas);
  n := n + 1; ASSERT r ->> 'faixa_etaria' = '14-17' AND (r -> 'altura' ->> 'cm')::numeric = 172 AND r -> 'altura' ->> 'proxima' = '2026-12-20'
                 AND NOT r ? 'medidas', '14 a 17: só a altura e a próxima; veio ' || r::text;
  n := n + 1; ASSERT toada.registrar_medidas_e6(lucas, '{"medidas": [{"tipo": "cintura", "valor_cm": 70}]}') ->> 'motivo' = 'so_18_ou_mais', '14 a 17: não grava medida';
  n := n + 1; ASSERT toada.evolucao(lucas) -> 'altura' ->> 'cm' = '172.0', '14 a 17: E mostra a altura';

  -- A conta à espera do responsável: nada se lê nem se grava.
  UPDATE toada.pessoas SET estado = 'aguardando_responsavel' WHERE id = lucas;
  n := n + 1; ASSERT toada.medidas_do_corpo(lucas) ->> 'ok' = 'false' AND toada.registrar_medidas_e6(lucas, '{"medidas": [{"tipo": "cintura", "valor_cm": 70}]}') ->> 'ok' = 'false',
                 'à espera do responsável: não lê nem grava';

  RAISE NOTICE 'ok: % conferências das medidas do corpo', n;
END
$$;

ALTER TABLE toada.pessoas ENABLE TRIGGER pessoa_aceita;
