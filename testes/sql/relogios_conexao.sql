-- testes/sql/relogios_conexao.sql — O teste da conexão da Polar (sql/069, DEC-300): o client id, o consentimento antes
-- do endereço, o state de uso único e de 10 minutos, o token cifrado numa tabela separada, o estado de V9, o desconectar
-- (com e sem a Polar revogar), o retirar em Privacidade e a fila de revogar na exclusão da conta.
--
-- O que é: pessoas inventadas, numa transação que volta atrás no fim (o scripts/testar_sql.mjs roda com ROLLBACK).
-- Nenhum dado de pessoa real nem token de verdade: e-mails @exemplo.test, a Ana (32) e o Lucas (15) de jornadas.md.

ALTER TABLE toada.pessoas DISABLE TRIGGER pessoa_aceita;

DO $$
DECLARE
  hoje  date := (now() AT TIME ZONE 'America/Sao_Paulo')::date;
  ana   uuid := gen_random_uuid();
  lucas uuid := gen_random_uuid();
  r jsonb;
  url text;
  st text;
  v jsonb;
BEGIN
  INSERT INTO toada.pessoas (id, email, nome, data_nascimento, estado, rotina_trabalho)
  VALUES (ana, 'ana@exemplo.test', 'Ana', (hoje - interval '32 years')::date, 'ativa', 'sentado'),
         (lucas, 'lucas@exemplo.test', 'Lucas', (hoje - interval '15 years')::date, 'ativa', 'sentado');

  -- Sem o client id, a Polar não está disponível.
  r := toada.relogio_estado(ana);
  ASSERT (r -> 'relogios' -> 0 ->> 'disponivel')::boolean = false, 'sem client id, indisponível: ' || r;
  ASSERT r -> 'relogios' -> 0 ->> 'estado' = 'desconectada', 'nunca conectou: desconectada';
  ASSERT (toada.relogio_polar_conectar(ana, 'relogio-polar-1') ->> 'motivo') = 'polar_indisponivel', 'sem client id, recusa';

  ASSERT (toada.relogio_definir_cliente('polar', 'abc 123', 'https://exemplo.test/webhook/polar') ->> 'motivo') = 'client_id_invalido', 'client id com espaço recusado';
  ASSERT (toada.relogio_definir_cliente('polar', '1a2b3c4d-0000-4000-8000-aaaabbbbcccc', 'https://exemplo.test/webhook/polar') ->> 'mudou')::boolean, 'grava o client id';
  ASSERT NOT (toada.relogio_definir_cliente('polar', '1a2b3c4d-0000-4000-8000-aaaabbbbcccc', 'https://exemplo.test/webhook/polar') ->> 'mudou')::boolean, 'o mesmo não muda';
  ASSERT (toada.relogio_definir_cliente('polar', '1a2b3c4d-0000-4000-8000-aaaabbbbcccc', 'http://exemplo.test/webhook/polar') ->> 'motivo') = 'webhook_url_invalido', 'só https';
  RAISE NOTICE 'ok: o client id';

  -- Sem o consentimento dos dados de saúde, não conecta.
  ASSERT (toada.relogio_polar_conectar(ana, 'relogio-polar-1') ->> 'motivo') = 'sem_consentimento', 'sem saúde, recusa';
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, por) VALUES
    (ana, 'saude', true, 'saude-1', 'pessoa'), (lucas, 'saude', true, 'saude-1', 'pessoa');
  ASSERT (toada.relogio_polar_conectar(ana, 'versão errada') ->> 'motivo') = 'versao_invalida', 'versão inválida recusada';

  r := toada.relogio_polar_conectar(ana, 'relogio-polar-1');
  ASSERT (r ->> 'ok')::boolean, 'conectar: ' || r;
  url := r ->> 'url';
  ASSERT url LIKE 'https://flow.polar.com/oauth2/authorization?response_type=code&scope=accesslink.read_all&client_id=1a2b3c4d-0000-4000-8000-aaaabbbbcccc&state=%', 'o endereço: ' || url;
  st := substring(url FROM 'state=([0-9a-f]{64})$');
  ASSERT st IS NOT NULL, 'o state no endereço';
  ASSERT (SELECT c.dado AND c.versao_texto = 'relogio-polar-1' FROM toada.consentimentos_atuais c WHERE c.pessoa_id = ana AND c.tipo = 'relogio_polar'), 'o consentimento gravado com a versão';
  ASSERT NOT EXISTS (SELECT 1 FROM toada.relogio_estados_oauth e WHERE e.estado_hash = st), 'o state mesmo não fica, só o resumo';
  RAISE NOTICE 'ok: o consentimento antes do endereço';

  -- O state: falso, usado e vencido são recusados.
  ASSERT (toada.relogio_polar_volta(ana, repeat('a', 64)) ->> 'motivo') = 'state_invalido', 'state falso';
  ASSERT (toada.relogio_polar_volta(lucas, st) ->> 'motivo') = 'state_invalido', 'o state de outra pessoa (a volta trocada) é recusado';
  v := toada.relogio_polar_volta(ana, st);
  ASSERT (v ->> 'ok')::boolean AND (v ->> 'pessoa_id')::uuid = ana, 'a volta: ' || v;
  ASSERT v ->> 'membro' ~ '^[0-9a-f]{32}$' AND position(ana::text IN v ->> 'membro') = 0, 'o member-id é um resumo';
  ASSERT (toada.relogio_polar_volta(ana, st) ->> 'motivo') = 'state_invalido', 'o state usado não vale de novo';
  r := toada.relogio_polar_conectar(lucas, 'relogio-polar-1');
  UPDATE toada.relogio_estados_oauth SET vale_ate = now() - interval '1 second' WHERE pessoa_id = lucas;
  ASSERT (toada.relogio_polar_volta(lucas, substring(r ->> 'url' FROM 'state=([0-9a-f]{64})$')) ->> 'motivo') = 'state_invalido', 'o state vencido';
  RAISE NOTICE 'ok: o state de uso único e de 10 minutos (de 14 a 17, conecta sozinho)';

  -- O token: cifrado, separado, nunca na resposta.
  ASSERT (toada.relogio_polar_gravar(ana, 475, 'curto', 31535999) ->> 'motivo') = 'token_invalido', 'token curto recusado';
  r := toada.relogio_polar_gravar(ana, 475, 'token-inventado-de-teste-0123456789', 31535999);
  ASSERT r = '{"ok": true}'::jsonb, 'gravar devolve só ok: ' || r;
  ASSERT (SELECT position('token-inventado' IN t.token_cifrado) = 0 FROM toada.tokens_relogio t WHERE t.pessoa_id = ana), 'o token está cifrado';
  ASSERT toada.relogio_decifrar((SELECT t.token_cifrado FROM toada.tokens_relogio t WHERE t.pessoa_id = ana)) = 'token-inventado-de-teste-0123456789', 'decifra';
  r := toada.relogio_estado(ana);
  ASSERT r -> 'relogios' -> 0 ->> 'estado' = 'conectada' AND position('token' IN r::text) = 0 AND position('475' IN r::text) = 0, 'o estado sem token nem id: ' || r;
  UPDATE toada.conexoes_relogio SET vence_em = now() - interval '1 minute' WHERE pessoa_id = ana;
  ASSERT toada.relogio_estado(ana) -> 'relogios' -> 0 ->> 'estado' = 'venceu', 'o token vencido: venceu';
  UPDATE toada.conexoes_relogio SET vence_em = now() + interval '300 days' WHERE pessoa_id = ana;
  RAISE NOTICE 'ok: o token cifrado numa tabela separada';

  -- Desconectar com a Polar revogando: nada vai à fila; mantém os dados.
  r := toada.relogio_polar_para_desconectar(ana);
  ASSERT (r ->> 'tem_token')::boolean AND r ->> 'token' = 'token-inventado-de-teste-0123456789' AND (r ->> 'usuario')::bigint = 475, 'para desconectar';
  r := toada.relogio_polar_desconectado(ana, false, true);
  ASSERT (r ->> 'ok')::boolean AND r -> 'relogios' -> 0 ->> 'estado' = 'desconectada', 'desconectada: ' || r;
  ASSERT NOT EXISTS (SELECT 1 FROM toada.tokens_relogio WHERE pessoa_id = ana), 'o token apagado na hora';
  ASSERT NOT EXISTS (SELECT 1 FROM toada.relogio_revogar), 'revogou: nada na fila';
  ASSERT NOT (SELECT c.dado FROM toada.consentimentos_atuais c WHERE c.pessoa_id = ana AND c.tipo = 'relogio_polar'), 'o consentimento retirado';
  ASSERT (SELECT dados_apagados = false FROM toada.conexoes_relogio WHERE pessoa_id = ana), 'manteve os dados';
  ASSERT NOT (toada.relogio_polar_para_desconectar(ana) ->> 'tem_token')::boolean, 'sem token depois';
  RAISE NOTICE 'ok: desconectar com a Polar revogando';

  -- Conectar de novo; desconectar com a Polar fora do ar: o token vai à fila do 49.
  r := toada.relogio_polar_conectar(ana, 'relogio-polar-1');
  PERFORM toada.relogio_polar_volta(ana, substring(r ->> 'url' FROM 'state=([0-9a-f]{64})$'));
  PERFORM toada.relogio_polar_gravar(ana, 475, 'token-inventado-de-teste-0123456789', 31535999);
  PERFORM toada.relogio_polar_desconectado(ana, true, false);
  ASSERT (SELECT count(*) FROM toada.relogio_revogar WHERE usuario_fabricante = 475) = 1, 'sem revogar: a fila';
  ASSERT (SELECT dados_apagados FROM toada.conexoes_relogio WHERE pessoa_id = ana), 'escolheu apagar';
  DELETE FROM toada.relogio_revogar;
  RAISE NOTICE 'ok: desconectar com a Polar fora do ar';

  -- Retirar em Privacidade (o 12) desconecta e manda o token à fila.
  r := toada.relogio_polar_conectar(ana, 'relogio-polar-1');
  PERFORM toada.relogio_polar_volta(ana, substring(r ->> 'url' FROM 'state=([0-9a-f]{64})$'));
  PERFORM toada.relogio_polar_gravar(ana, 475, 'token-inventado-de-teste-0123456789', 31535999);
  PERFORM toada.mudar_consentimento(ana, 'relogio_polar', false, NULL);
  ASSERT toada.relogio_estado(ana) -> 'relogios' -> 0 ->> 'estado' = 'desconectada', 'retirar desconecta';
  ASSERT NOT EXISTS (SELECT 1 FROM toada.tokens_relogio WHERE pessoa_id = ana) AND (SELECT count(*) FROM toada.relogio_revogar) = 1, 'retirar: o token à fila';
  DELETE FROM toada.relogio_revogar;
  RAISE NOTICE 'ok: retirar o consentimento desconecta';

  -- Retirar o de saúde (a pessoa ou o responsável) também desconecta; e o token que chega sem os consentimentos não fica.
  r := toada.relogio_polar_conectar(ana, 'relogio-polar-1');
  PERFORM toada.relogio_polar_volta(ana, substring(r ->> 'url' FROM 'state=([0-9a-f]{64})$'));
  PERFORM toada.relogio_polar_gravar(ana, 475, 'token-inventado-de-teste-0123456789', 31535999);
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, por, registrado_em) VALUES (ana, 'saude', false, 'saude-1', 'responsavel', clock_timestamp());
  ASSERT toada.relogio_estado(ana) -> 'relogios' -> 0 ->> 'estado' = 'desconectada' AND (SELECT count(*) FROM toada.relogio_revogar) = 1, 'retirar a saúde desconecta';
  DELETE FROM toada.relogio_revogar;
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, por, registrado_em) VALUES (ana, 'saude', true, 'saude-1', 'pessoa', clock_timestamp());
  r := toada.relogio_polar_conectar(ana, 'relogio-polar-1');
  PERFORM toada.relogio_polar_volta(ana, substring(r ->> 'url' FROM 'state=([0-9a-f]{64})$'));
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, por, registrado_em) VALUES (ana, 'relogio_polar', false, 'relogio-polar-1', 'pessoa', clock_timestamp());
  ASSERT (toada.relogio_polar_gravar(ana, 475, 'token-inventado-de-teste-0123456789', 31535999) ->> 'motivo') = 'sem_consentimento', 'retirou no meio: o token não fica';
  ASSERT NOT EXISTS (SELECT 1 FROM toada.tokens_relogio WHERE pessoa_id = ana), 'sem token';
  RAISE NOTICE 'ok: retirar a saúde desconecta, e o token sem consentimento não fica';

  -- A mesma conta da Polar em outra pessoa: a primeira fica desconectada.
  r := toada.relogio_polar_conectar(ana, 'relogio-polar-1');
  PERFORM toada.relogio_polar_volta(ana, substring(r ->> 'url' FROM 'state=([0-9a-f]{64})$'));
  PERFORM toada.relogio_polar_gravar(ana, 475, 'token-inventado-de-teste-0123456789', 31535999);
  r := toada.relogio_polar_conectar(lucas, 'relogio-polar-1');
  PERFORM toada.relogio_polar_volta(lucas, substring(r ->> 'url' FROM 'state=([0-9a-f]{64})$'));
  PERFORM toada.relogio_polar_gravar(lucas, 475, 'token-inventado-de-teste-9876543210', 31535999);
  ASSERT toada.relogio_estado(ana) -> 'relogios' -> 0 ->> 'estado' = 'desconectada' AND toada.relogio_estado(lucas) -> 'relogios' -> 0 ->> 'estado' = 'conectada', 'a mesma conta: fica com o último';
  ASSERT NOT (SELECT c.dado FROM toada.consentimentos_atuais c WHERE c.pessoa_id = ana AND c.tipo = 'relogio_polar'), 'a primeira perde o relogio_polar junto';
  RAISE NOTICE 'ok: a mesma conta da Polar em duas pessoas';

  -- A conta pedida para excluir: desconecta na hora.
  UPDATE toada.pessoas SET estado = 'excluindo' WHERE id = lucas;
  ASSERT NOT EXISTS (SELECT 1 FROM toada.tokens_relogio WHERE pessoa_id = lucas) AND (SELECT count(*) FROM toada.relogio_revogar WHERE usuario_fabricante = 475) = 1, 'excluindo: o token à fila';
  DELETE FROM toada.relogio_revogar;
  UPDATE toada.pessoas SET estado = 'ativa' WHERE id = lucas;
  r := toada.relogio_polar_conectar(lucas, 'relogio-polar-1');
  PERFORM toada.relogio_polar_volta(lucas, substring(r ->> 'url' FROM 'state=([0-9a-f]{64})$'));
  PERFORM toada.relogio_polar_gravar(lucas, 475, 'token-inventado-de-teste-9876543210', 31535999);
  RAISE NOTICE 'ok: a conta pedida para excluir desconecta';

  -- A conta excluída: o token vai à fila (o 49 revoga).
  DELETE FROM toada.pessoas WHERE id = lucas;
  ASSERT (SELECT count(*) FROM toada.relogio_revogar WHERE usuario_fabricante = 475) = 1, 'conta excluída: o token à fila';
  ASSERT NOT EXISTS (SELECT 1 FROM toada.conexoes_relogio WHERE pessoa_id = lucas), 'a conexão em cascata';
  RAISE NOTICE 'ok: a conta excluída vai à fila de revogar';
END
$$;

ALTER TABLE toada.pessoas ENABLE TRIGGER pessoa_aceita;
