-- testes/sql/dani_reenvio.sql — O teste do "Tentar de novo" da conversa sem mensagem em dobro (sql/037, DEC-210): o
-- reenvio com o mesmo id_local não grava outra mensagem nem conta de novo no teto do dia; com a resposta já gravada,
-- devolve a resposta (e a proposta que veio com ela) sem montar o pedido à IA; sem id_local, funciona como antes; o
-- mesmo id_local de outra pessoa não colide; o texto fixo também não grava em dobro; a mensagem sem resposta que já
-- não é a última da pessoa não vai à IA (reenvio_antigo); o reenvio já respondido depois de a pessoa retirar o
-- consentimento devolve o que já está no histórico; a conta em exclusão não lê nada.
--
-- O que é: pessoas inventadas, numa transação que volta atrás no fim (o scripts/testar_sql.mjs roda com ROLLBACK).
--   As instruções de adulto já estão publicadas (sql/036, DEC-197). A corrida entre dois pedidos ao mesmo tempo não cabe
--   numa transação só: aqui se confere a trava no texto das funções e o segundo a gravar que encontra a resposta.
-- Nenhum dado de pessoa real: e-mails @exemplo.test, a Ana de jornadas.md e a Bia, inventada.

ALTER TABLE toada.pessoas DISABLE TRIGGER pessoa_aceita;

DO $$
DECLARE
  hoje  date := (now() AT TIME ZONE 'America/Sao_Paulo')::date;
  ana   uuid := gen_random_uuid();
  bia   uuid := gen_random_uuid();
  u1    uuid := gen_random_uuid();
  u2    uuid := gen_random_uuid();
  u3    uuid := gen_random_uuid();
  u4    uuid := gen_random_uuid();
  u5    uuid := gen_random_uuid();
  ma    bigint;
  mb    bigint;
  n     int := 0;
  r     jsonb;
  m1    bigint;
  m2    bigint;
  qtd   int;
  usos  int;
  def   text;
  pub   bigint;
  -- O que o 20 manda à toada.gravar_conversa quando a IA respondeu (a resposta conferida, sem sinal).
  resp  constant jsonb := '{"texto": "Boa! Beber água ao longo do dia ajuda no treino.", "proposta": null}';
  uso   constant jsonb := '{"modelo": "claude-sonnet-5-5", "entrada": 100, "cache_leitura": 2000, "cache_escrita": 0, "saida": 40}';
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
  n := n + 1; ASSERT (toada.porta_dani(ana) ->> 'aberta')::boolean, 'a porta da Ana abre; veio ' || toada.porta_dani(ana)::text;

  -- 1. O id_local: vazio é o app antigo; um uuid, com ou sem os hífens; o resto é pedido inválido, e nada se grava.
  n := n + 1; ASSERT toada.id_local_dani('{}') = '{"ok": true, "id_local": null}' AND toada.id_local_dani('{"id_local": ""}') = '{"ok": true, "id_local": null}'
                     AND toada.id_local_dani('{"id_local": null}') = '{"ok": true, "id_local": null}', 'vazio, ausente ou nulo: o app antigo';
  n := n + 1; ASSERT toada.id_local_dani(jsonb_build_object('id_local', upper(replace(u1::text, '-', '')))) ->> 'id_local' = u1::text, 'sem os hífens e em maiúsculas: o mesmo uuid';
  n := n + 1; ASSERT NOT (toada.id_local_dani('{"id_local": "abc"}') ->> 'ok')::boolean AND NOT (toada.id_local_dani('{"id_local": 12345678}') ->> 'ok')::boolean,
                     'outra coisa não serve';
  n := n + 1; ASSERT toada.pedido_dani(ana, '{"texto": "Oi, Dani", "id_local": "abc"}', '{}') ->> 'motivo' = 'pedido_invalido'
                     AND toada.reenvio_dani(ana, '{"id_local": "abc"}') ->> 'motivo' = 'pedido_invalido', 'id_local inválido: pedido_invalido';
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM toada.mensagens WHERE pessoa_id = ana), 'id_local inválido: nada gravado';

  -- 2. A primeira vez: grava a mensagem com o id_local.
  n := n + 1; ASSERT toada.reenvio_dani(ana, jsonb_build_object('id_local', u1)) = '{"ok": true, "repetida": false, "respondida": false}', 'antes de gravar: não é reenvio';
  r := toada.pedido_dani(ana, jsonb_build_object('texto', 'Quanta água eu bebo hoje?', 'tela', 'hoje', 'id_local', u1), '{}');
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND NOT (r ->> 'repetida')::boolean AND NOT (r ->> 'respondida')::boolean AND r ? 'corpo', 'a primeira vez; veio ' || left(r::text, 300);
  m1 := (r ->> 'mensagem_id')::bigint;
  n := n + 1; ASSERT (SELECT id_local FROM toada.mensagens WHERE id = m1) = u1, 'o id_local fica gravado na mensagem';

  -- 3. O reenvio sem resposta: aproveita a mensagem, não grava outra e manda à IA a conversa com ela uma vez só.
  n := n + 1; ASSERT toada.reenvio_dani(ana, jsonb_build_object('id_local', u1)) = jsonb_build_object('ok', true, 'repetida', true, 'respondida', false, 'mensagem_id', m1),
                     'gravada sem resposta: o 20 segue o caminho de sempre; veio ' || toada.reenvio_dani(ana, jsonb_build_object('id_local', u1))::text;
  r := toada.pedido_dani(ana, jsonb_build_object('texto', 'Quanta água eu bebo hoje?', 'id_local', u1), '{}');
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND (r ->> 'repetida')::boolean AND NOT (r ->> 'respondida')::boolean AND (r ->> 'mensagem_id')::bigint = m1,
                     'o reenvio aproveita a mensagem; veio ' || left(r::text, 300);
  n := n + 1; ASSERT (SELECT count(*) FROM toada.mensagens WHERE pessoa_id = ana) = 1, 'o reenvio não grava outra mensagem';
  n := n + 1; ASSERT json_array_length((r ->> 'corpo')::json -> 'messages') = 1
                     AND (r ->> 'corpo')::json -> 'messages' -> 0 ->> 'content' = 'Quanta água eu bebo hoje?', 'a Dani lê a mensagem uma vez só';
  n := n + 1; ASSERT (r ->> 'corpo')::jsonb #>> '{system,1,text}' LIKE '%"tela" : "hoje"%', 'sem a tela no reenvio, vale a tela gravada';
  r := toada.pedido_dani(ana, jsonb_build_object('texto', 'Quanta água eu bebo hoje?', 'id_local', upper(replace(u1::text, '-', ''))), '{}');
  n := n + 1; ASSERT (r ->> 'mensagem_id')::bigint = m1 AND (SELECT count(*) FROM toada.mensagens WHERE pessoa_id = ana) = 1, 'o id_local sem os hífens é o mesmo';
  r := toada.pedido_dani(ana, jsonb_build_object('texto', 'Outra coisa', 'id_local', u1), '{}');
  n := n + 1; ASSERT r ->> 'motivo' = 'id_local_repetido' AND (SELECT count(*) FROM toada.mensagens WHERE pessoa_id = ana) = 1,
                     'o mesmo id_local com outro texto não é reenvio; veio ' || r::text;

  -- 4. O teto do dia: o reenvio não conta de novo (a mensagem já está contada); uma mensagem nova, sim.
  UPDATE toada.ia_config SET valor = '1' WHERE chave = 'mensagens_dia';
  n := n + 1; ASSERT toada.porta_dani(ana) ->> 'motivo' = 'limite_do_dia', 'no teto: a porta diz limite_do_dia';
  r := toada.pedido_dani(ana, jsonb_build_object('texto', 'Quanta água eu bebo hoje?', 'id_local', u1), '{}');
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND (r ->> 'mensagem_id')::bigint = m1, 'no teto, o reenvio passa; veio ' || left(r::text, 300);
  r := toada.pedido_dani(ana, jsonb_build_object('texto', 'E proteína?', 'id_local', u2), '{}');
  n := n + 1; ASSERT r ->> 'motivo' = 'limite_do_dia' AND (SELECT count(*) FROM toada.mensagens WHERE pessoa_id = ana) = 1, 'no teto, a mensagem nova fecha';
  SELECT id INTO pub FROM toada.textos_fixos WHERE chave = 'dani.instrucoes' AND faixa = 'adulto' AND tipo = 'instrucoes' AND estado = 'publicada';
  UPDATE toada.textos_fixos SET estado = 'rascunho' WHERE id = pub;
  n := n + 1; ASSERT toada.pedido_dani(ana, jsonb_build_object('texto', 'Quanta água eu bebo hoje?', 'id_local', u1), '{}') ->> 'motivo' = 'em_preparo',
                     'no teto, o reenvio ainda pede as instruções publicadas';
  UPDATE toada.textos_fixos SET estado = 'publicada' WHERE id = pub;
  UPDATE toada.ia_config SET valor = '200' WHERE chave = 'mensagens_dia';

  -- 5. Com a resposta já gravada: o reenvio devolve a resposta, sem o corpo (o 20 não chama a IA) e sem gravar nada.
  r := toada.gravar_conversa(ana, jsonb_build_object('origem', 'ia', 'mensagem_id', m1, 'resposta', resp, 'conferencia', '{}'::jsonb, 'uso', uso));
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND NOT (r ->> 'repetida')::boolean AND r -> 'respostas' = jsonb_build_array(jsonb_build_object('texto', resp ->> 'texto', 'origem', 'ia')),
                     'a resposta da IA gravada; veio ' || r::text;
  qtd := (SELECT count(*) FROM toada.mensagens WHERE pessoa_id = ana);
  r := toada.reenvio_dani(ana, jsonb_build_object('id_local', u1));
  n := n + 1; ASSERT (r ->> 'respondida')::boolean AND (r ->> 'repetida')::boolean AND (r ->> 'mensagem_id')::bigint = m1
                     AND r -> 'respostas' = jsonb_build_array(jsonb_build_object('texto', resp ->> 'texto', 'origem', 'ia')) AND r -> 'proposta' = 'null'::jsonb,
                     'o reenvio já respondido: a resposta gravada; veio ' || r::text;
  r := toada.pedido_dani(ana, jsonb_build_object('texto', 'Quanta água eu bebo hoje?', 'id_local', u1), '{}');
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND (r ->> 'respondida')::boolean AND NOT r ? 'corpo' AND NOT r ? 'corpo_repeticao'
                     AND r -> 'respostas' -> 0 ->> 'texto' = resp ->> 'texto', 'a toada.pedido_dani também devolve a resposta, sem o corpo; veio ' || left(r::text, 300);
  n := n + 1; ASSERT (SELECT count(*) FROM toada.mensagens WHERE pessoa_id = ana) = qtd, 'o reenvio respondido não grava nada';
  -- Dois pedidos ao mesmo tempo: o segundo a gravar encontra a resposta do primeiro, anota o uso e não grava outra.
  usos := (SELECT count(*) FROM toada.uso_ia WHERE pessoa_id = ana);
  r := toada.gravar_conversa(ana, jsonb_build_object('origem', 'ia', 'mensagem_id', m1, 'resposta', '{"texto": "Outra resposta."}'::jsonb, 'conferencia', '{}'::jsonb, 'uso', uso));
  n := n + 1; ASSERT (r ->> 'repetida')::boolean AND r -> 'respostas' -> 0 ->> 'texto' = resp ->> 'texto'
                     AND (SELECT count(*) FROM toada.mensagens WHERE pessoa_id = ana) = qtd AND (SELECT count(*) FROM toada.uso_ia WHERE pessoa_id = ana) = usos + 1,
                     'a segunda resposta não entra, e o uso fica anotado; veio ' || r::text;
  SELECT pg_get_functiondef('toada.pedido_dani(uuid, jsonb, jsonb)'::regprocedure) INTO def;
  n := n + 1; ASSERT def LIKE '%FROM toada.pessoas WHERE id = p_pessoa FOR NO KEY UPDATE%', 'o mesmo id_local ao mesmo tempo: uma de cada vez por pessoa';

  -- 6. A proposta que veio com a resposta volta no reenvio, enquanto espera.
  r := toada.pedido_dani(ana, jsonb_build_object('texto', 'Treinei mais esta semana.', 'id_local', u2), '{}');
  m2 := (r ->> 'mensagem_id')::bigint;
  r := toada.gravar_conversa(ana, jsonb_build_object('origem', 'ia', 'mensagem_id', m2, 'conferencia', '{}'::jsonb,
         'resposta', '{"texto": "Dá para subir um pouco.", "proposta": {"meta": "calorias", "direcao": "subir", "porque": "Você treinou mais."}}'::jsonb));
  n := n + 1; ASSERT r #>> '{proposta,meta}' = 'calorias', 'a proposta nasceu; veio ' || r::text;
  n := n + 1; ASSERT toada.reenvio_dani(ana, jsonb_build_object('id_local', u2)) #>> '{proposta,id}' = r #>> '{proposta,id}', 'o reenvio traz a proposta que espera';
  PERFORM toada.aplicar_proposta(ana, (r #>> '{proposta,id}')::uuid, false);
  n := n + 1; ASSERT toada.reenvio_dani(ana, jsonb_build_object('id_local', u2)) -> 'proposta' = 'null'::jsonb, 'a proposta respondida não volta';

  -- 7. Sem id_local (o app antigo): como antes, cada pedido grava uma mensagem.
  qtd := (SELECT count(*) FROM toada.mensagens WHERE pessoa_id = ana AND papel = 'pessoa');
  PERFORM toada.pedido_dani(ana, '{"texto": "Oi"}', '{}');
  r := toada.pedido_dani(ana, '{"texto": "Oi", "id_local": ""}', '{}');
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND NOT (r ->> 'repetida')::boolean AND (SELECT count(*) FROM toada.mensagens WHERE pessoa_id = ana AND papel = 'pessoa') = qtd + 2
                     AND (SELECT count(*) FROM toada.mensagens WHERE pessoa_id = ana AND papel = 'pessoa' AND id_local IS NULL) = 2,
                     'sem id_local: grava cada uma, sem o id_local';
  n := n + 1; ASSERT toada.reenvio_dani(ana, '{"texto": "Oi"}') = '{"ok": true, "repetida": false, "respondida": false}', 'sem id_local: nunca é reenvio';

  -- 7b. A mensagem sem resposta que já não é a última (reenvio_antigo): a falha na rede em A, a pessoa manda B, que é
  --     respondida, e toca "Tentar de novo" em A. A não vai à IA nem recebe resposta gravada, e B continua com a dela.
  ma := (toada.pedido_dani(ana, jsonb_build_object('texto', 'Mensagem A', 'id_local', u4), '{}') ->> 'mensagem_id')::bigint;
  mb := (toada.pedido_dani(ana, jsonb_build_object('texto', 'Mensagem B', 'id_local', u5), '{}') ->> 'mensagem_id')::bigint;
  r := toada.gravar_conversa(ana, jsonb_build_object('origem', 'ia', 'mensagem_id', mb, 'resposta', '{"texto": "Resposta de B."}'::jsonb, 'conferencia', '{}'::jsonb));
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND mb > ma, 'B respondida; veio ' || r::text;
  qtd := (SELECT count(*) FROM toada.mensagens WHERE pessoa_id = ana);
  r := toada.reenvio_dani(ana, jsonb_build_object('id_local', u4));
  n := n + 1; ASSERT NOT (r ->> 'ok')::boolean AND r ->> 'motivo' = 'reenvio_antigo' AND NOT (r ->> 'respondida')::boolean,
                     'o 20 já para o reenvio de A antes da porta; veio ' || r::text;
  r := toada.pedido_dani(ana, jsonb_build_object('texto', 'Mensagem A', 'id_local', u4), '{}');
  n := n + 1; ASSERT NOT (r ->> 'ok')::boolean AND r ->> 'motivo' = 'reenvio_antigo' AND NOT r ? 'corpo' AND NOT r ? 'corpo_repeticao'
                     AND (SELECT count(*) FROM toada.mensagens WHERE pessoa_id = ana) = qtd, 'o reenvio de A volta sem o corpo e sem gravar nada; veio ' || left(r::text, 200);
  usos := (SELECT count(*) FROM toada.uso_ia WHERE pessoa_id = ana);
  r := toada.gravar_conversa(ana, jsonb_build_object('origem', 'ia', 'mensagem_id', ma, 'resposta', '{"texto": "Resposta atrasada de A."}'::jsonb, 'conferencia', '{}'::jsonb, 'uso', uso));
  n := n + 1; ASSERT r ->> 'motivo' = 'reenvio_antigo' AND (SELECT count(*) FROM toada.mensagens WHERE pessoa_id = ana) = qtd
                     AND (SELECT count(*) FROM toada.uso_ia WHERE pessoa_id = ana) = usos + 1,
                     'a resposta da IA a A, que já não é a última, só anota o uso; veio ' || r::text;
  r := toada.reenvio_dani(ana, jsonb_build_object('id_local', u5));
  n := n + 1; ASSERT (r ->> 'respondida')::boolean AND r -> 'respostas' = '[{"texto": "Resposta de B.", "origem": "ia"}]'::jsonb,
                     'o reenvio de B devolve só a resposta de B; veio ' || r::text;
  n := n + 1; ASSERT toada.gravar_conversa(ana, jsonb_build_object('origem', 'texto_fixo', 'texto', 'Mensagem A', 'id_local', u4,
                       'conferencia', '{"responder_fixo": true, "textos": [{"texto": "Pare o treino.", "chave": "seguranca.7_1"}]}'::jsonb)) ->> 'motivo' = 'reenvio_antigo'
                     AND (SELECT count(*) FROM toada.mensagens WHERE pessoa_id = ana) = qtd, 'o texto fixo de A, que já não é a última, também não grava';

  -- 8. O mesmo id_local de outra pessoa não colide.
  n := n + 1; ASSERT NOT (toada.reenvio_dani(bia, jsonb_build_object('id_local', u1)) ->> 'repetida')::boolean, 'o id_local da Ana não é da Bia';
  r := toada.pedido_dani(bia, jsonb_build_object('texto', 'Quanta água eu bebo hoje?', 'id_local', u1), '{}');
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND NOT (r ->> 'repetida')::boolean AND (r ->> 'mensagem_id')::bigint <> m1
                     AND (SELECT count(*) FROM toada.mensagens WHERE id_local = u1) = 2, 'a Bia grava a dela com o mesmo id_local; veio ' || left(r::text, 200);
  n := n + 1; ASSERT jsonb_array_length((r ->> 'corpo')::jsonb -> 'messages') = 1, 'a conversa da Bia não leva nada da Ana';

  -- 9. O texto fixo (o sinal veio da lista, antes da IA) também não grava em dobro.
  r := toada.gravar_conversa(bia, jsonb_build_object('origem', 'texto_fixo', 'texto', 'Estou com dor no peito', 'id_local', u3,
         'conferencia', '{"responder_fixo": true, "textos": [{"texto": "Pare o treino e procure atendimento.", "chave": "seguranca.7_1"}]}'::jsonb));
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND NOT (r ->> 'repetida')::boolean AND r -> 'respostas' -> 0 ->> 'chave' = 'seguranca.7_1', 'o texto fixo; veio ' || r::text;
  qtd := (SELECT count(*) FROM toada.mensagens WHERE pessoa_id = bia);
  r := toada.gravar_conversa(bia, jsonb_build_object('origem', 'texto_fixo', 'texto', 'Estou com dor no peito', 'id_local', u3,
         'conferencia', '{"responder_fixo": true, "textos": []}'::jsonb));
  n := n + 1; ASSERT (r ->> 'repetida')::boolean AND r -> 'respostas' = '[{"texto": "Pare o treino e procure atendimento.", "origem": "texto_fixo", "chave": "seguranca.7_1"}]'::jsonb
                     AND (SELECT count(*) FROM toada.mensagens WHERE pessoa_id = bia) = qtd, 'o reenvio do texto fixo devolve o que saiu, sem gravar; veio ' || r::text;
  n := n + 1; ASSERT toada.reenvio_dani(bia, jsonb_build_object('id_local', u3)) -> 'respostas' -> 0 ->> 'chave' = 'seguranca.7_1', 'o 20 acha a resposta fixa antes da segurança';
  n := n + 1; ASSERT toada.gravar_conversa(bia, jsonb_build_object('origem', 'texto_fixo', 'texto', 'Outra', 'id_local', u3, 'conferencia', '{}'::jsonb)) ->> 'motivo' = 'id_local_repetido'
                     AND toada.gravar_conversa(bia, jsonb_build_object('origem', 'texto_fixo', 'texto', 'Outra', 'id_local', 'x', 'conferencia', '{}'::jsonb)) ->> 'motivo' = 'pedido_invalido',
                     'o texto fixo com outro texto ou id_local inválido não grava';

  -- 10. A tabela: o id_local é único por pessoa e só na mensagem da pessoa.
  BEGIN
    INSERT INTO toada.mensagens (pessoa_id, papel, texto, origem, id_local) VALUES (ana, 'pessoa', 'Oi', 'pessoa', u1);
    RAISE EXCEPTION 'devia recusar';
  EXCEPTION WHEN unique_violation THEN n := n + 1;
  END;
  BEGIN
    INSERT INTO toada.mensagens (pessoa_id, papel, texto, origem, id_local) VALUES (ana, 'dani', 'Oi', 'ia', gen_random_uuid());
    RAISE EXCEPTION 'devia recusar';
  EXCEPTION WHEN check_violation THEN n := n + 1;
  END;

  -- 11. A pessoa retirou o consentimento da IA depois da resposta: o reenvio já respondido devolve o que já está no
  --     histórico (nada vai à IA, e o histórico ela continua vendo); um pedido novo para no portão.
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, registrado_em) VALUES (ana, 'ia_fora_do_brasil', false, 't1', now());
  r := toada.reenvio_dani(ana, jsonb_build_object('id_local', u5));
  n := n + 1; ASSERT (r ->> 'respondida')::boolean AND r -> 'respostas' -> 0 ->> 'texto' = 'Resposta de B.', 'sem o consentimento, o já respondido volta do histórico; veio ' || r::text;
  BEGIN
    PERFORM toada.pedido_dani(ana, jsonb_build_object('texto', 'Mensagem C', 'id_local', gen_random_uuid()), '{}');
    RAISE EXCEPTION 'devia barrar';
  EXCEPTION WHEN OTHERS THEN
    n := n + 1; ASSERT SQLERRM LIKE 'ia_bloqueada:%', 'sem o consentimento, a mensagem nova para no portão; veio ' || SQLERRM;
  END;

  -- 12. A conta em exclusão não lê nada, como na toada.conversa_historico.
  UPDATE toada.pessoas SET estado = 'excluindo' WHERE id = bia;
  n := n + 1; ASSERT toada.reenvio_dani(bia, jsonb_build_object('id_local', u3)) = '{"ok": false, "motivo": "sem_conta"}', 'a conta em exclusão: sem_conta';

  RAISE NOTICE 'ok: % conferências do reenvio da conversa', n;
END
$$;
