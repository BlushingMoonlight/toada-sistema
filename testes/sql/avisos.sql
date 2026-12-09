-- testes/sql/avisos.sql — O teste dos avisos (sql/041, DEC-212): a chave VAPID, V8 (o estado e o salvar), a inscrição
-- com o consentimento e a confirmação, os serviços de push aceitos, o responsável que retirou, a agenda da água (a
-- janela da tarde, o silêncio das 21h às 8h, o limite do dia, o nada repetido, o tipo desligado, sem o consentimento de
-- saúde, a doença renal, de 14 a 17 com o limite do responsável e sem o vínculo), a anotação (2xx, 404 e 410, outra
-- pessoa, o não tentado do teto), os 90 dias, os meus dados sem as chaves, o apagar com a conta, e as inscrições que
-- saem com o "Sair de todos os aparelhos" e com o consentimento retirado (pela pessoa e pelo responsável), o "Nenhum"
-- do responsável que não deixa ligar e o avisos_dia ruim que não derruba a rodada.
--
-- O que é: pessoas inventadas, numa transação que volta atrás no fim (o scripts/testar_sql.mjs roda com ROLLBACK).
--   Cada ASSERT confere uma regra. Nenhum dado de pessoa real: e-mails @exemplo.test, a Ana, o Lucas e a Bia de
--   jornadas.md, e o Caio e o Rui inventados aqui. Os endereços de push são inventados.

ALTER TABLE toada.pessoas DISABLE TRIGGER pessoa_aceita;

DO $$
DECLARE
  hoje  date := (now() AT TIME ZONE 'America/Sao_Paulo')::date;
  -- 14h30 e 22h de hoje em Brasília.
  tarde timestamptz := ((now() AT TIME ZONE 'America/Sao_Paulo')::date + time '14:30') AT TIME ZONE 'America/Sao_Paulo';
  noite timestamptz := ((now() AT TIME ZONE 'America/Sao_Paulo')::date + time '22:00') AT TIME ZONE 'America/Sao_Paulo';
  manha timestamptz := ((now() AT TIME ZONE 'America/Sao_Paulo')::date + time '10:00') AT TIME ZONE 'America/Sao_Paulo';
  ana   uuid := gen_random_uuid();
  lucas uuid := gen_random_uuid();
  bia   uuid := gen_random_uuid();
  caio  uuid := gen_random_uuid();
  rui   uuid := gen_random_uuid();
  resp  uuid := gen_random_uuid();
  n     int := 0;
  r     jsonb;
  ins   jsonb;
  k64   text := repeat('A', 86) || 'Q';
  a22   text := repeat('b', 22);
  ep    text := 'https://web.push.apple.com/QGuQyavXutnMPa-exemplo';
  e     jsonb;
  ids   bigint[];
  aid   bigint;
BEGIN
  -- A chave VAPID: sorteada uma vez, a pública gravada uma vez só e nunca nos meus dados.
  n := n + 1; ASSERT (SELECT count(*) FROM toada.vapid) = 1 AND (SELECT privada ~ '^[0-9a-f]{64}$' FROM toada.vapid), 'a chave privada foi sorteada (64 dígitos hex)';
  n := n + 1; ASSERT NOT toada.vapid_publica_gravar('curta'), 'a pública fora do formato não grava';
  n := n + 1; ASSERT toada.vapid_publica_gravar(repeat('B', 87)) AND NOT toada.vapid_publica_gravar(repeat('C', 87)), 'a pública grava uma vez só';
  n := n + 1; ASSERT toada.vapid_chave() ->> 'publica' = repeat('B', 87), 'a vapid_chave devolve a pública gravada';

  INSERT INTO toada.pessoas (id, email, nome, data_nascimento, estado)
  VALUES (ana, 'ana@exemplo.test', 'Ana', (hoje - interval '32 years')::date, 'ativa'),
         (lucas, 'lucas@exemplo.test', 'Lucas', (hoje - interval '15 years')::date, 'ativa'),
         (bia, 'bia@exemplo.test', 'Bia', (hoje - interval '30 years')::date, 'ativa'),
         (caio, 'caio@exemplo.test', NULL, (hoje - interval '15 years')::date, 'aguardando_responsavel'),
         (rui, 'rui@exemplo.test', 'Rui', (hoje - interval '40 years')::date, 'ativa');
  INSERT INTO toada.responsaveis (id, email) VALUES (resp, 'mae.lucas@exemplo.test');
  INSERT INTO toada.vinculos (adolescente_id, email_convidado, responsavel_id, estado, confirmado_em)
  VALUES (lucas, 'mae.lucas@exemplo.test', resp, 'confirmado', now());
  INSERT INTO toada.corpo (pessoa_id, sexo_calculo, altura_cm) VALUES (ana, 'feminino', 168), (lucas, 'masculino', 172), (bia, 'feminino', 165), (rui, 'masculino', 180);
  INSERT INTO toada.pesagens (pessoa_id, peso_kg, medido_em) VALUES (ana, 70, now() - interval '1 day'), (lucas, 58, now() - interval '1 day'),
         (bia, 68, now() - interval '1 day'), (rui, 82, now() - interval '1 day');
  INSERT INTO toada.saude (pessoa_id, dor_peito, tontura_desmaio, problema_coracao, pressao_sem_controle, medico_evitar, osso_articulacao,
                           outra_cronica, remedio_cronico, doenca_renal, diabetes_insulina, remedio_emagrecer, historico_ta, liberacao_medica)
  VALUES (ana, false, false, false, false, false, false, false, false, false, 'nao', 'nao', 'nao', NULL),
         (lucas, false, false, false, false, false, false, false, false, false, NULL, NULL, NULL, NULL),
         (bia, false, false, false, false, false, false, false, false, false, 'nao', 'nao', 'nao', NULL),
         (rui, false, false, false, false, false, false, false, false, true, 'nao', 'nao', 'nao', NULL);
  INSERT INTO toada.objetivos (pessoa_id, objetivo, modalidades, local_treino, dias_treino)
  VALUES (ana, 'perder_gordura', ARRAY['musculacao'], 'academia_completa', 4), (lucas, 'ganhar_massa', ARRAY['musculacao'], 'academia_completa', 3),
         (bia, 'manter', ARRAY['caminhada'], NULL, 3), (rui, 'manter', ARRAY['musculacao'], 'academia_completa', 3);
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto)
  VALUES (ana, 'saude', true, 't1'), (lucas, 'saude', true, 't1'), (caio, 'saude', true, 't1'), (rui, 'saude', true, 't1');

  -- V8: sem nada escolhido, os valores de partida (ia.md, seção 3).
  r := toada.avisos_estado(ana);
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND r ->> 'fechados' = 'sem_consentimento' AND (r ->> 'limite_avisos')::int = 2
              AND r -> 'tipos' = '["treino", "agua", "resumo_semana", "pergunta_dia"]'::jsonb AND r ->> 'publica' = repeat('B', 87)
              AND (r ->> 'aparelhos')::int = 0, 'V8 de partida: até 2, sem bom dia, fechado sem o consentimento, com a chave pública';
  r := toada.avisos_estado(lucas);
  n := n + 1; ASSERT (r ->> 'limite_avisos')::int = 1 AND (r ->> 'limite_que_vale')::int = 1, 'de 14 a 17: até 1 por dia';
  n := n + 1; ASSERT toada.avisos_estado(caio) ->> 'fechados' = 'aguardando_responsavel', 'de 14 a 17 sem o responsável: fechado';

  -- Salvar.
  n := n + 1; ASSERT toada.avisos_salvar(ana, '{"limite_avisos": 4, "tipos": []}') ->> 'motivo' = 'limite_invalido', 'até 3 por dia';
  n := n + 1; ASSERT toada.avisos_salvar(ana, '{"limite_avisos": 1.5, "tipos": []}') ->> 'motivo' = 'limite_invalido', 'o limite é inteiro';
  n := n + 1; ASSERT toada.avisos_salvar(ana, '{"limite_avisos": 1, "tipos": ["agua", "outro"]}') ->> 'motivo' = 'tipo_invalido', 'só os tipos conhecidos';
  n := n + 1; ASSERT toada.avisos_salvar(lucas, '{"limite_avisos": 2, "tipos": ["agua"]}') ->> 'motivo' = 'limite_invalido', 'de 14 a 17, no máximo 1';
  n := n + 1; ASSERT toada.avisos_salvar(lucas, '{"limite_avisos": 1, "tipos": ["agua", "bom_dia"]}') ->> 'motivo' = 'tipo_invalido', 'de 14 a 17, sem bom dia';
  r := toada.avisos_salvar(ana, '{"limite_avisos": 3, "tipos": ["agua", "agua", "bom_dia"]}');
  n := n + 1; ASSERT (r ->> 'limite_avisos')::int = 3 AND r -> 'tipos' = '["agua", "bom_dia"]'::jsonb, 'salvar grava o limite e os tipos sem repetir';
  n := n + 1; ASSERT toada.avisos_salvar(ana, '{"limite_avisos": 2, "tipos": ["agua", "treino"]}') ->> 'ok' = 'true', 'salvar de novo troca';

  -- A inscrição.
  n := n + 1; ASSERT toada.avisos_inscrever(ana, jsonb_build_object('endpoint', 'https://push.exemplo.test/x', 'p256dh', k64, 'auth', a22, 'versao', 'avisos-v1')) ->> 'motivo' = 'inscricao_invalida', 'só os serviços de push conhecidos';
  n := n + 1; ASSERT toada.avisos_inscrever(ana, jsonb_build_object('endpoint', ep, 'p256dh', 'curta', 'auth', a22, 'versao', 'avisos-v1')) ->> 'motivo' = 'inscricao_invalida', 'a chave do aparelho no formato';
  n := n + 1; ASSERT toada.avisos_inscrever(ana, jsonb_build_object('endpoint', ep, 'p256dh', k64, 'auth', a22)) ->> 'motivo' = 'versao_invalida', 'ligar sem a versão do texto não dá o consentimento';
  n := n + 1; ASSERT toada.avisos_inscrever(ana, jsonb_build_object('endpoint', ep, 'p256dh', k64, 'auth', a22, 'versao', 'avisos-v2')) ->> 'motivo' = 'versao_invalida', 'só a versão do texto de V8 (avisos-v1)';
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM toada.inscricoes_push WHERE pessoa_id = ana), 'nada gravado nas recusas';
  ins := toada.avisos_inscrever(ana, jsonb_build_object('endpoint', ep, 'p256dh', k64, 'auth', a22, 'versao', 'avisos-v1'));
  n := n + 1; ASSERT (ins ->> 'ok')::boolean AND ins -> 'estado' ->> 'fechados' IS NULL AND (ins -> 'estado' ->> 'aparelhos')::int = 1, 'ligar: inscrito e aberto';
  n := n + 1; ASSERT (SELECT dado AND versao_texto = 'avisos-v1' FROM toada.consentimentos_atuais WHERE pessoa_id = ana AND tipo = 'avisos'), 'ligar dá o consentimento avisos com a versão';
  e := ins -> 'envios' -> 0;
  n := n + 1; ASSERT e ->> 'titulo' = 'Avisos ligados' AND e ->> 'tipo' = 'confirmacao' AND jsonb_array_length(e -> 'destinos') = 1
              AND e -> 'destinos' -> 0 ->> 'endpoint' = ep, 'ligar devolve o "Avisos ligados" para este aparelho';
  n := n + 1; ASSERT toada.avisos_inscrever(caio, jsonb_build_object('endpoint', 'https://fcm.googleapis.com/fcm/send/caio', 'p256dh', k64, 'auth', a22, 'versao', 'avisos-v1')) ->> 'motivo' = 'aguardando_responsavel', 'de 14 a 17 sem o responsável: não liga';
  -- O responsável retirou: só ele dá de novo (R3).
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, por, responsavel_id, registrado_em)
  VALUES (lucas, 'avisos', false, 'avisos-v1', 'responsavel', resp, clock_timestamp());
  n := n + 1; ASSERT toada.avisos_inscrever(lucas, jsonb_build_object('endpoint', 'https://fcm.googleapis.com/fcm/send/lucas', 'p256dh', k64, 'auth', a22, 'versao', 'avisos-v1')) ->> 'motivo' = 'responsavel_retirou', 'o que o responsável retirou o adolescente não liga';
  n := n + 1; ASSERT (toada.avisos_estado(lucas) ->> 'retirado_pelo_responsavel')::boolean, 'V8 diz que foi o responsável';
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, por, responsavel_id, registrado_em)
  VALUES (lucas, 'avisos', true, 'avisos-v1', 'responsavel', resp, clock_timestamp());
  n := n + 1; ASSERT toada.avisos_inscrever(lucas, jsonb_build_object('endpoint', 'https://fcm.googleapis.com/fcm/send/lucas', 'p256dh', k64, 'auth', a22, 'versao', 'avisos-v1')) ->> 'ok' = 'true', 'dado de novo pelo responsável, liga';
  -- O responsável retira em R3: as inscrições saem na hora.
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, por, responsavel_id, registrado_em)
  VALUES (lucas, 'avisos', false, 'avisos-v1', 'responsavel', resp, clock_timestamp());
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM toada.inscricoes_push WHERE pessoa_id = lucas), 'retirado pelo responsável: as inscrições saem';
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, por, responsavel_id, registrado_em)
  VALUES (lucas, 'avisos', true, 'avisos-v1', 'responsavel', resp, clock_timestamp());
  PERFORM toada.avisos_inscrever(lucas, jsonb_build_object('endpoint', 'https://fcm.googleapis.com/fcm/send/lucas', 'p256dh', k64, 'auth', a22, 'versao', 'avisos-v1'));
  -- O mesmo aparelho em outra conta passa para ela.
  PERFORM toada.avisos_inscrever(rui, jsonb_build_object('endpoint', 'https://updates.push.services.mozilla.com/wpush/v2/rui', 'p256dh', k64, 'auth', a22, 'versao', 'avisos-v1'));
  PERFORM toada.avisos_inscrever(bia, jsonb_build_object('endpoint', 'https://updates.push.services.mozilla.com/wpush/v2/rui', 'p256dh', k64, 'auth', a22, 'versao', 'avisos-v1'));
  n := n + 1; ASSERT (SELECT pessoa_id FROM toada.inscricoes_push WHERE endpoint LIKE '%/rui') = bia, 'o aparelho passa para quem ligou por último';
  PERFORM toada.avisos_inscrever(rui, jsonb_build_object('endpoint', 'https://wns2-par02p.notify.windows.com/w/?token=rui', 'p256dh', k64, 'auth', a22, 'versao', 'avisos-v1'));
  -- Até 10 aparelhos por pessoa.
  FOR i IN 1..11 LOOP
    PERFORM toada.avisos_inscrever(bia, jsonb_build_object('endpoint', 'https://fcm.googleapis.com/fcm/send/bia-' || i, 'p256dh', k64, 'auth', a22, 'versao', 'avisos-v1'));
  END LOOP;
  n := n + 1; ASSERT (SELECT count(*) FROM toada.inscricoes_push WHERE pessoa_id = bia) = 10, 'até 10 aparelhos por pessoa';
  -- A confirmação não conta no limite.
  n := n + 1; ASSERT (SELECT count(*) FROM toada.avisos_enviados WHERE pessoa_id = bia AND tipo = 'confirmacao') = 12, 'uma confirmação por vez que liga';

  -- A agenda. Fora da janela da água (10h) e no silêncio (22h): nada; marca a rodada.
  n := n + 1; ASSERT jsonb_array_length(toada.avisos_agenda(manha) -> 'envios') = 0, 'às 10h, a água ainda não';
  n := n + 1; ASSERT jsonb_array_length(toada.avisos_agenda(noite) -> 'envios') = 0, 'às 22h, silêncio';
  n := n + 1; ASSERT toada.avisos_silencio(noite) AND toada.avisos_silencio(((now() AT TIME ZONE 'America/Sao_Paulo')::date + time '07:59') AT TIME ZONE 'America/Sao_Paulo')
              AND NOT toada.avisos_silencio(((now() AT TIME ZONE 'America/Sao_Paulo')::date + time '08:00') AT TIME ZONE 'America/Sao_Paulo')
              AND toada.avisos_silencio(((now() AT TIME ZONE 'America/Sao_Paulo')::date + time '21:00') AT TIME ZONE 'America/Sao_Paulo'), 'o silêncio vai das 21h às 8h';
  n := n + 1; ASSERT EXISTS (SELECT 1 FROM toada.estado_workflows WHERE workflow = 50 AND chave = 'ultima_rodada'), 'a agenda marca a rodada';

  -- Às 14h30: a Ana não bebeu nada, o Lucas bebeu bastante, a Bia não tem consentimento de saúde, o Rui tem doença renal.
  INSERT INTO toada.registros_agua (pessoa_id, id_local, dia, bebido_em, ml) VALUES (lucas, 'agua-lucas-1', hoje, now(), 2000);
  r := toada.avisos_agenda(tarde);
  n := n + 1; ASSERT jsonb_array_length(r -> 'envios') = 1 AND r -> 'envios' -> 0 ->> 'tipo' = 'agua', 'às 14h30, só a Ana recebe a água: '|| (r -> 'envios')::text;
  e := r -> 'envios' -> 0;
  n := n + 1; ASSERT e ->> 'titulo' = 'Água' AND e ->> 'texto' = 'Ainda não tem água registrada hoje. Um copo agora ajuda.' AND e ->> 'url' = 'comida/agua.html'
              AND (SELECT pessoa_id FROM toada.avisos_enviados WHERE id = (e ->> 'aviso_id')::bigint) = ana, 'o texto fixo da água, sem número de peso nem caloria';
  n := n + 1; ASSERT jsonb_array_length(toada.avisos_agenda(tarde + interval '15 minutes') -> 'envios') = 0, 'nada repetido no mesmo dia';
  n := n + 1; ASSERT (SELECT texto IS NULL FROM (SELECT NULL::text AS texto) x) AND NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema = 'toada' AND table_name = 'avisos_enviados' AND column_name = 'texto'), 'o texto do aviso não fica guardado';

  -- O texto com o número da água (de outro dia, sem o aviso de hoje).
  DELETE FROM toada.avisos_enviados WHERE pessoa_id = ana AND tipo = 'agua';
  INSERT INTO toada.registros_agua (pessoa_id, id_local, dia, bebido_em, ml) VALUES (ana, 'agua-ana-1', hoje, now(), 600);
  r := toada.avisos_agenda(tarde);
  n := n + 1; ASSERT r -> 'envios' -> 0 ->> 'texto' ~ '^Até agora foram 600 ml de [0-9],[0-9] L\. Um copo agora ajuda\.$', 'a água com o número: ' || coalesce(r -> 'envios' -> 0 ->> 'texto', '(nada)');
  n := n + 1; ASSERT toada.avisos_litros(1250) = '1,3 L' AND toada.avisos_litros(999) = '999 ml', 'o número da água como no app';

  -- O tipo desligado: nada.
  DELETE FROM toada.avisos_enviados WHERE pessoa_id = ana AND tipo = 'agua';
  PERFORM toada.avisos_salvar(ana, '{"limite_avisos": 2, "tipos": ["treino"]}');
  n := n + 1; ASSERT jsonb_array_length(toada.avisos_agenda(tarde) -> 'envios') = 0, 'a água desligada em V8: nada';
  -- O limite do dia: com 0, nada.
  PERFORM toada.avisos_salvar(ana, '{"limite_avisos": 0, "tipos": ["agua"]}');
  n := n + 1; ASSERT jsonb_array_length(toada.avisos_agenda(tarde) -> 'envios') = 0, 'limite 0: nada';
  -- Com 1 e um aviso de outro tipo hoje: nada.
  PERFORM toada.avisos_salvar(ana, '{"limite_avisos": 1, "tipos": ["agua"]}');
  INSERT INTO toada.avisos_enviados (pessoa_id, tipo, dia, titulo) VALUES (ana, 'treino', hoje, 'Treino em 1 hora');
  n := n + 1; ASSERT jsonb_array_length(toada.avisos_agenda(tarde) -> 'envios') = 0, 'o limite do dia conta os outros avisos';
  DELETE FROM toada.avisos_enviados WHERE pessoa_id = ana AND tipo = 'treino';
  -- Sem o consentimento avisos (retirado em V10): nada.
  PERFORM toada.mudar_consentimento(ana, 'avisos', false, NULL);
  n := n + 1; ASSERT jsonb_array_length(toada.avisos_agenda(tarde) -> 'envios') = 0, 'retirado o consentimento avisos: nada';
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM toada.inscricoes_push WHERE pessoa_id = ana), 'retirado pela pessoa em V10: as inscrições saem';
  PERFORM toada.avisos_inscrever(ana, jsonb_build_object('endpoint', ep, 'p256dh', k64, 'auth', a22, 'versao', 'avisos-v1'));

  -- De 14 a 17: o Lucas com pouca água recebe; com o responsável em "Nenhum", nada.
  DELETE FROM toada.registros_agua WHERE pessoa_id = lucas;
  r := toada.avisos_agenda(tarde);
  n := n + 1; ASSERT (SELECT count(*) FROM jsonb_array_elements(r -> 'envios') x WHERE (SELECT pessoa_id FROM toada.avisos_enviados WHERE id = (x ->> 'aviso_id')::bigint) = lucas) = 1, 'de 14 a 17, a água sai (não é peso, corpo nem caloria)';
  DELETE FROM toada.avisos_enviados WHERE tipo = 'agua';
  UPDATE toada.vinculos SET configuracoes = '{"avisos_dia": 0}' WHERE adolescente_id = lucas;
  n := n + 1; ASSERT toada.avisos_limite(lucas) = 0, 'o responsável em "Nenhum": limite 0';
  r := toada.avisos_agenda(tarde);
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM toada.avisos_enviados WHERE pessoa_id = lucas AND tipo = 'agua'), 'de 14 a 17 com "Nenhum" do responsável: nada';
  n := n + 1; ASSERT toada.avisos_inscrever(lucas, jsonb_build_object('endpoint', 'https://fcm.googleapis.com/fcm/send/lucas-2', 'p256dh', k64, 'auth', a22, 'versao', 'avisos-v1')) ->> 'motivo' = 'responsavel_nenhum'
              AND NOT EXISTS (SELECT 1 FROM toada.inscricoes_push WHERE endpoint LIKE '%lucas-2')
              AND (SELECT count(*) FROM toada.avisos_enviados WHERE pessoa_id = lucas AND tipo = 'confirmacao') = 2, 'com "Nenhum" do responsável: não liga nem manda o "Avisos ligados"';
  -- Um avisos_dia ruim vale 1 (o padrão protetor) e não derruba a rodada.
  UPDATE toada.vinculos SET configuracoes = '{"avisos_dia": "muitos"}' WHERE adolescente_id = lucas;
  n := n + 1; ASSERT toada.avisos_limite(lucas) = 1, 'avisos_dia fora do esperado (texto): vale 1';
  UPDATE toada.vinculos SET configuracoes = '{"avisos_dia": 7}' WHERE adolescente_id = lucas;
  n := n + 1; ASSERT toada.avisos_limite(lucas) = 1, 'avisos_dia fora do esperado (7): vale 1';
  UPDATE toada.vinculos SET configuracoes = '{"avisos_dia": 1.5}' WHERE adolescente_id = lucas;
  r := toada.avisos_agenda(tarde);
  n := n + 1; ASSERT toada.avisos_limite(lucas) = 1 AND EXISTS (SELECT 1 FROM toada.avisos_enviados WHERE pessoa_id = lucas AND tipo = 'agua'), 'avisos_dia ruim: a rodada segue e o Lucas recebe 1';
  DELETE FROM toada.avisos_enviados WHERE tipo = 'agua';
  -- O vínculo encerrado: fechado.
  UPDATE toada.vinculos SET configuracoes = '{}', estado = 'encerrado', encerrado_em = now() WHERE adolescente_id = lucas;
  n := n + 1; ASSERT toada.avisos_fechados(lucas) = 'aguardando_responsavel', 'de 14 a 17 sem o vínculo confirmado: fechado';

  -- A anotação: 201 recebeu; 410 apaga a inscrição; o de outra pessoa não mexe.
  ins := toada.avisos_inscrever(ana, jsonb_build_object('endpoint', 'https://fcm.googleapis.com/fcm/send/ana-2', 'p256dh', k64, 'auth', a22, 'versao', 'avisos-v1'));
  e := ins -> 'envios' -> 0;
  SELECT array_agg(id ORDER BY id) INTO ids FROM toada.inscricoes_push WHERE pessoa_id = ana;
  r := toada.avisos_anotar(jsonb_build_array(
    jsonb_build_object('aviso_id', (e ->> 'aviso_id')::bigint, 'inscricao_id', ids[1], 'status', 410),
    jsonb_build_object('aviso_id', (e ->> 'aviso_id')::bigint, 'inscricao_id', ids[2], 'status', 201),
    jsonb_build_object('aviso_id', (e ->> 'aviso_id')::bigint, 'inscricao_id', (SELECT min(id) FROM toada.inscricoes_push WHERE pessoa_id = bia), 'status', 404)));
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND NOT EXISTS (SELECT 1 FROM toada.inscricoes_push WHERE id = ids[1]), '410: a inscrição sai';
  n := n + 1; ASSERT (SELECT ultimo_envio_em IS NOT NULL FROM toada.inscricoes_push WHERE id = ids[2]), '2xx: anota o envio';
  n := n + 1; ASSERT (SELECT count(*) FROM toada.inscricoes_push WHERE pessoa_id = bia) = 10, 'o resultado não mexe na inscrição de outra pessoa';
  n := n + 1; ASSERT (SELECT estado = 'enviado' AND entregues = 1 FROM toada.avisos_enviados WHERE id = (e ->> 'aviso_id')::bigint), 'o aviso fica enviado';
  -- 500 em todos: falhou, e a falha é contada.
  e := toada.avisos_inscrever(rui, jsonb_build_object('endpoint', 'https://wns2-par02p.notify.windows.com/w/?token=rui', 'p256dh', k64, 'auth', a22, 'versao', 'avisos-v1')) -> 'envios' -> 0;
  PERFORM toada.avisos_anotar(jsonb_build_array(jsonb_build_object('aviso_id', (e ->> 'aviso_id')::bigint, 'inscricao_id', (e -> 'destinos' -> 0 ->> 'inscricao_id')::bigint, 'status', 500)));
  n := n + 1; ASSERT (SELECT estado = 'falhou' FROM toada.avisos_enviados WHERE id = (e ->> 'aviso_id')::bigint)
              AND (SELECT falhas FROM toada.inscricoes_push WHERE endpoint LIKE '%token=rui') = 1, 'nenhum recebeu: falhou, e a falha conta';
  n := n + 1; ASSERT toada.avisos_anotar('{}') ->> 'motivo' = 'pedido_invalido', 'a anotação só aceita uma lista';
  -- O que passou do teto do 51 (-1, não tentado) sai, e a rodada seguinte separa de novo.
  INSERT INTO toada.avisos_enviados (pessoa_id, tipo, dia, titulo) VALUES (bia, 'agua', hoje, 'Água') RETURNING id INTO aid;
  PERFORM toada.avisos_anotar(jsonb_build_array(jsonb_build_object('aviso_id', aid, 'inscricao_id', (SELECT min(id) FROM toada.inscricoes_push WHERE pessoa_id = bia), 'status', -1)));
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM toada.avisos_enviados WHERE id = aid)
              AND (SELECT falhas FROM toada.inscricoes_push WHERE id = (SELECT min(id) FROM toada.inscricoes_push WHERE pessoa_id = bia)) = 0, 'o não tentado não vira falhou nem conta falha';

  -- O pendente de mais de 1 hora vira falhou; os de mais de 90 dias saem.
  INSERT INTO toada.avisos_enviados (pessoa_id, tipo, dia, titulo, criado_em) VALUES (ana, 'pergunta_dia', hoje - 1, 'Uma pergunta rápida', now() - interval '2 hours');
  INSERT INTO toada.avisos_enviados (pessoa_id, tipo, dia, titulo, criado_em, estado) VALUES (ana, 'resumo_semana', hoje - 91, 'Seu resumo está pronto', now() - interval '91 days', 'enviado');
  PERFORM toada.avisos_agenda(now());
  n := n + 1; ASSERT (SELECT estado FROM toada.avisos_enviados WHERE pessoa_id = ana AND tipo = 'pergunta_dia') = 'falhou', 'o pendente esquecido vira falhou';
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM toada.avisos_enviados WHERE pessoa_id = ana AND tipo = 'resumo_semana'), 'os de mais de 90 dias saem';

  -- Desligar neste aparelho: só o da própria pessoa.
  r := toada.avisos_desinscrever(bia, 'https://fcm.googleapis.com/fcm/send/ana-2');
  n := n + 1; ASSERT EXISTS (SELECT 1 FROM toada.inscricoes_push WHERE endpoint = 'https://fcm.googleapis.com/fcm/send/ana-2'), 'desligar não apaga o aparelho de outra pessoa';
  r := toada.avisos_desinscrever(ana, 'https://fcm.googleapis.com/fcm/send/ana-2');
  n := n + 1; ASSERT (r ->> 'aparelhos')::int = 0, 'desligar apaga a inscrição deste aparelho';

  -- Os meus dados: os avisos, sem o endereço nem as chaves; o resto continua.
  PERFORM toada.avisos_inscrever(ana, jsonb_build_object('endpoint', ep, 'p256dh', k64, 'auth', a22, 'versao', 'avisos-v1'));
  r := toada.meus_dados(ana);
  n := n + 1; ASSERT r ->> 'formato' = 'toada-meus-dados-1' AND r ? 'perfil' AND r -> 'conta' ->> 'email' = 'ana@exemplo.test', 'os meus dados de antes continuam';
  n := n + 1; ASSERT r -> 'avisos' -> 'aparelhos' -> 0 ->> 'servico' = 'web.push.apple.com' AND position(k64 IN r::text) = 0 AND position(ep IN r::text) = 0
              AND position((SELECT privada FROM toada.vapid) IN r::text) = 0, 'os meus dados: o serviço, sem o endereço, as chaves do aparelho nem a do servidor';
  n := n + 1; ASSERT jsonb_array_length(r -> 'avisos' -> 'enviados') >= 1 AND r -> 'avisos' -> 'preferencias' ->> 'limite_avisos' = '1', 'os meus dados: as preferências e os avisos mandados';
  n := n + 1; ASSERT toada.meus_dados(gen_random_uuid()) IS NULL, 'sem conta, nada';

  -- "Sair" deste aparelho não mexe nas inscrições; "Sair de todos os aparelhos" apaga as da pessoa.
  INSERT INTO toada.sessoes (pessoa_id, hash_token, vale_ate) VALUES (bia, toada.hash_hex(repeat('s', 43)), now() + interval '1 day'),
                                                                     (bia, toada.hash_hex(repeat('t', 43)), now() + interval '1 day');
  PERFORM toada.sair(repeat('s', 43), false);
  n := n + 1; ASSERT (SELECT count(*) FROM toada.inscricoes_push WHERE pessoa_id = bia) = 10, 'sair só deste aparelho: as inscrições ficam';
  n := n + 1; ASSERT toada.sair(repeat('t', 43), true) = 1, 'sair de todos encerra a outra sessão';
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM toada.inscricoes_push WHERE pessoa_id = bia)
              AND EXISTS (SELECT 1 FROM toada.inscricoes_push WHERE pessoa_id = rui), 'sair de todos os aparelhos: as inscrições da pessoa saem, só as dela';

  -- A conta apagada leva tudo.
  DELETE FROM toada.pessoas WHERE id = ana;
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM toada.inscricoes_push WHERE pessoa_id = ana) AND NOT EXISTS (SELECT 1 FROM toada.avisos_enviados WHERE pessoa_id = ana)
              AND NOT EXISTS (SELECT 1 FROM toada.preferencias_avisos WHERE pessoa_id = ana), 'a conta apagada leva as inscrições, as preferências e os avisos';

  RAISE NOTICE 'ok: % casos dos avisos', n;
END
$$;

ALTER TABLE toada.pessoas ENABLE TRIGGER pessoa_aceita;
