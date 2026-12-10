-- testes/sql/apagar_conversa.sql — O teste de "Apagar a conversa" em V7 (sql/047, DEC-217): saem as mensagens, o
-- resumo e as propostas, e as metas ficam; só a conversa da própria pessoa; o teto do dia continua contando com as
-- mensagens de hoje que saíram (também com "tudo"), e a de ontem não conta; os meus dados com a contagem; o arquivo
-- rodando de novo.
--
-- O que é: pessoas inventadas, numa transação que volta atrás no fim (o scripts/testar_sql.mjs roda com ROLLBACK).
-- Nenhum dado de pessoa real: e-mails @exemplo.test, a Ana (32) de jornadas.md e a Bia, inventada.

-- O arquivo roda de novo sem estragar nada.
\i sql/047_apagar_conversa.sql

ALTER TABLE toada.pessoas DISABLE TRIGGER pessoa_aceita;

DO $$
DECLARE
  hoje  date := (now() AT TIME ZONE 'America/Sao_Paulo')::date;
  ana   uuid := gen_random_uuid();
  bia   uuid := gen_random_uuid();
  n     int := 0;
  r     jsonb;
  m     bigint;
  k     int;
BEGIN
  INSERT INTO toada.pessoas (id, email, nome, data_nascimento, estado, rotina_trabalho)
  VALUES (ana, 'ana@exemplo.test', 'Ana', (hoje - interval '32 years')::date, 'ativa', 'sentado'),
         (bia, 'bia@exemplo.test', 'Bia', (hoje - interval '29 years')::date, 'ativa', 'sentado');
  INSERT INTO toada.corpo (pessoa_id, sexo_calculo, altura_cm) VALUES (ana, 'feminino', 168), (bia, 'feminino', 165);
  INSERT INTO toada.pesagens (pessoa_id, peso_kg, medido_em) VALUES (ana, 70, now() - interval '1 day'), (bia, 64, now() - interval '1 day');
  INSERT INTO toada.saude (pessoa_id, dor_peito, tontura_desmaio, problema_coracao, pressao_sem_controle, medico_evitar, osso_articulacao,
                           outra_cronica, remedio_cronico, doenca_renal, diabetes_insulina, remedio_emagrecer, historico_ta, gestacao, liberacao_medica)
  VALUES (ana, false, false, false, false, false, false, false, false, false, 'nao', 'nao', 'nao', 'nao', NULL),
         (bia, false, false, false, false, false, false, false, false, false, 'nao', 'nao', 'nao', 'nao', NULL);
  INSERT INTO toada.objetivos (pessoa_id, objetivo, modalidades, local_treino, dias_treino)
  VALUES (ana, 'perder_gordura', ARRAY['musculacao'], 'academia_completa', 4), (bia, 'saude', ARRAY['caminhada'], NULL, 3);
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, registrado_em)
  SELECT p, t, true, 't1', now() - interval '1 hour' FROM unnest(ARRAY[ana, bia]) p, unnest(ARRAY['saude', 'ia_fora_do_brasil']) t;
  UPDATE toada.textos_fixos SET estado = 'publicada', publicado_em = now() WHERE chave = 'dani.instrucoes' AND estado <> 'publicada';
  PERFORM toada.metas_do_dia(ana);
  n := n + 1; ASSERT (toada.porta_dani(ana) ->> 'aberta')::boolean, 'a porta da Ana abre; veio ' || toada.porta_dani(ana)::text;

  -- A conversa da Ana: duas mensagens de hoje e uma de ontem, as respostas, o resumo e uma proposta. A Bia tem a dela.
  m := (toada.pedido_dani(ana, jsonb_build_object('texto', 'Quanta água eu bebo hoje?', 'id_local', gen_random_uuid()), '{}') ->> 'mensagem_id')::bigint;
  PERFORM toada.gravar_conversa(ana, jsonb_build_object('origem', 'ia', 'mensagem_id', m, 'conferencia', '{}'::jsonb,
            'resposta', '{"texto": "Uns 2,4 L. Quer que eu suba a meta?", "proposta": {"meta": "agua", "direcao": "subir", "porque": "Você treinou 4 vezes nesta semana."}}'::jsonb));
  m := (toada.pedido_dani(ana, jsonb_build_object('texto', 'E o jantar?', 'id_local', gen_random_uuid()), '{}') ->> 'mensagem_id')::bigint;
  INSERT INTO toada.mensagens (pessoa_id, papel, texto, origem, em) VALUES (ana, 'pessoa', 'Mensagem de ontem', 'pessoa', now() - interval '1 day 2 hours');
  INSERT INTO toada.resumo_conversa (pessoa_id, pediu, combinado, aberto, ate_mensagem, modelo)
  SELECT ana, 'Água', 'Beber mais', 'Jantar', m, 'claude-haiku-5-5'
   WHERE NOT EXISTS (SELECT 1 FROM toada.resumo_conversa WHERE pessoa_id = ana);
  PERFORM toada.pedido_dani(bia, jsonb_build_object('texto', 'Oi, Dani', 'id_local', gen_random_uuid()), '{}');
  n := n + 1; ASSERT toada.mensagens_de_hoje(ana) = 2, 'antes: 2 mensagens da Ana hoje; veio ' || toada.mensagens_de_hoje(ana);
  n := n + 1; ASSERT EXISTS (SELECT 1 FROM toada.propostas WHERE pessoa_id = ana) AND EXISTS (SELECT 1 FROM toada.resumo_conversa WHERE pessoa_id = ana),
                     'antes: a proposta e o resumo da Ana';
  k := (SELECT count(*) FROM toada.metas_dia WHERE pessoa_id = ana);

  -- Apagar a conversa: saem as mensagens, o resumo e as propostas; as metas ficam.
  r := toada.apagar_perfil(ana, 'conversa');
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND (r ->> 'apagados')::int >= 6, 'apagou; veio ' || r::text;
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM toada.mensagens WHERE pessoa_id = ana) AND NOT EXISTS (SELECT 1 FROM toada.propostas WHERE pessoa_id = ana)
                     AND NOT EXISTS (SELECT 1 FROM toada.resumo_conversa WHERE pessoa_id = ana), 'as mensagens, o resumo e as propostas saíram';
  n := n + 1; ASSERT (SELECT count(*) FROM toada.metas_dia WHERE pessoa_id = ana) = k AND k > 0, 'as metas ficam';
  n := n + 1; ASSERT EXISTS (SELECT 1 FROM toada.mensagens WHERE pessoa_id = bia), 'a conversa da Bia fica';
  n := n + 1; ASSERT (toada.conversa_historico(ana, NULL, 50) -> 'mensagens') = '[]'::jsonb, 'a conversa abre vazia; veio ' || left(toada.conversa_historico(ana, NULL, 50)::text, 200);

  -- O teto do dia continua contando com as 2 de hoje (a de ontem não conta).
  n := n + 1; ASSERT toada.mensagens_de_hoje(ana) = 2 AND (SELECT mensagens FROM toada.conversa_apagada_dia WHERE pessoa_id = ana AND dia = hoje) = 2,
                     'depois: o teto do dia continua com 2; veio ' || toada.mensagens_de_hoje(ana);
  UPDATE toada.ia_config SET valor = '3' WHERE chave = 'mensagens_dia';
  PERFORM toada.pedido_dani(ana, jsonb_build_object('texto', 'Mais uma', 'id_local', gen_random_uuid()), '{}');
  n := n + 1; ASSERT toada.porta_dani(ana) ->> 'motivo' = 'limite_do_dia', 'apagar não abre o teto: 2 apagadas + 1 = 3, fecha; veio ' || toada.porta_dani(ana)::text;
  -- Apagar de novo, com "tudo": soma.
  r := toada.apagar_perfil(ana, 'tudo');
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND (SELECT mensagens FROM toada.conversa_apagada_dia WHERE pessoa_id = ana AND dia = hoje) = 3
                     AND toada.porta_dani(ana) ->> 'motivo' = 'limite_do_dia', '"tudo" também conta; veio ' || r::text;
  -- A linha de outro dia não conta e sai no próximo apagar.
  UPDATE toada.conversa_apagada_dia SET dia = hoje - 1 WHERE pessoa_id = ana;
  n := n + 1; ASSERT toada.mensagens_de_hoje(ana) = 0 AND toada.porta_dani(ana) ->> 'motivo' IS DISTINCT FROM 'limite_do_dia', 'ontem não conta hoje';
  PERFORM toada.apagar_perfil(ana, 'conversa');
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM toada.conversa_apagada_dia WHERE pessoa_id = ana), 'a linha de ontem sai; sem mensagem hoje, nada novo';
  UPDATE toada.ia_config SET valor = '200' WHERE chave = 'mensagens_dia';

  -- Outra parte (a comida) não mexe na conversa nem na contagem.
  PERFORM toada.apagar_perfil(bia, 'comida');
  n := n + 1; ASSERT EXISTS (SELECT 1 FROM toada.mensagens WHERE pessoa_id = bia) AND NOT EXISTS (SELECT 1 FROM toada.conversa_apagada_dia WHERE pessoa_id = bia),
                     'apagar a comida não mexe na conversa';
  n := n + 1; ASSERT toada.apagar_perfil(bia, 'outra') ->> 'motivo' = 'dado_invalido', 'parte que não existe: dado_invalido';

  -- Os meus dados com a contagem (só o número).
  PERFORM toada.apagar_perfil(bia, 'conversa');
  r := toada.meus_dados(bia);
  n := n + 1; ASSERT r -> 'conversa' -> 'apagadas_por_dia' -> 0 ->> 'mensagens' = '1' AND r -> 'conversa' -> 'mensagens' = '[]'::jsonb
                     AND r ? 'avisos' AND r -> 'conta' ->> 'email' = 'bia@exemplo.test',
                     'meus dados: a contagem, e o resto igual; veio ' || (r -> 'conversa')::text;
  n := n + 1; ASSERT toada.meus_dados(gen_random_uuid()) IS NULL, 'sem conta: nada';

  RAISE NOTICE 'ok: apagar_conversa (% conferências)', n;
END
$$;
