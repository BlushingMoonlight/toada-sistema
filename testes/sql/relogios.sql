-- testes/sql/relogios.sql — O teste da Polar (sql/055, DEC-253): conectar com o consentimento e o state de uso único,
-- o token cifrado (nunca em texto na tabela, nunca na tela), o mesmo relógio em outra conta, desconectar mantendo ou
-- apagando os dados, e quem não pode conectar.
--
-- O que é: pessoas inventadas, numa transação que volta atrás no fim (o scripts/testar_sql.mjs roda com ROLLBACK).
--   Nenhum dado de pessoa real nem token de verdade: e-mails @exemplo.test, a Camila de jornadas.md, a Bia e o Caio
--   inventados; o "token" é um texto qualquer.

ALTER TABLE toada.pessoas DISABLE TRIGGER pessoa_aceita;

DO $$
DECLARE
  hoje   date := (now() AT TIME ZONE 'America/Sao_Paulo')::date;
  camila uuid := gen_random_uuid();
  bia    uuid := gen_random_uuid();
  caio   uuid := gen_random_uuid();   -- 15 anos, à espera do responsável
  n      int := 0;
  r      jsonb;
  st     text;
  st2    text;
BEGIN
  INSERT INTO toada.pessoas (id, email, nome, data_nascimento, estado, rotina_trabalho)
  VALUES (camila, 'camila@exemplo.test', 'Camila', (hoje - interval '29 years')::date, 'ativa', 'sentado'),
         (bia, 'bia@exemplo.test', 'Bia', (hoje - interval '30 years')::date, 'ativa', 'sentado'),
         (caio, 'caio@exemplo.test', NULL, (hoje - interval '15 years')::date, 'aguardando_responsavel', NULL);

  -- Sem o consentimento de saúde ou à espera do responsável: não conecta.
  n := n + 1; ASSERT toada.relogio_conectar_comecar(camila, '{"versao": "polar-v1"}') ->> 'motivo' = 'sem_consentimento', 'sem consentimento: não conecta';
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto)
  VALUES (camila, 'saude', true, 't1'), (bia, 'saude', true, 't1'), (caio, 'saude', true, 't1');
  n := n + 1; ASSERT toada.relogio_conectar_comecar(caio, '{"versao": "polar-v1"}') ->> 'motivo' = 'sem_conta', 'à espera do responsável: não conecta';
  n := n + 1; ASSERT toada.relogio_conectar_comecar(camila, '{"versao": "Polar v1!"}') ->> 'motivo' = 'pedido_invalido', 'versão fora do formato';
  n := n + 1; ASSERT toada.relogios(camila) -> 'polar' ->> 'estado' = 'desconectada', 'antes: desconectada';

  -- Começar: o consentimento, o state (só o resumo fica).
  r := toada.relogio_conectar_comecar(camila, '{"versao": "polar-v1"}');
  st := r ->> 'state';
  n := n + 1; ASSERT r ->> 'ok' = 'true' AND st ~ '^[0-9a-f]{64}$', 'o state: ' || r::text;
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM toada.pedidos_relogio WHERE resumo = st), 'o state não fica, só o resumo';
  n := n + 1; ASSERT (SELECT dado FROM toada.consentimentos WHERE pessoa_id = camila AND tipo = 'relogio_polar' ORDER BY registrado_em DESC LIMIT 1), 'o consentimento do relógio';

  -- A volta: state errado não grava; o certo vale uma vez só.
  n := n + 1; ASSERT toada.relogio_conferir_volta(repeat('a', 64)) ->> 'ok' = 'false', 'state que não existe';
  n := n + 1; ASSERT toada.relogio_conferir_volta('nada') ->> 'ok' = 'false', 'state fora do formato';
  r := toada.relogio_conferir_volta(st);
  n := n + 1; ASSERT r ->> 'pessoa_id' = camila::text AND r ->> 'membro' ~ '^[0-9a-f]{32}$', 'a volta certa: ' || r::text;
  n := n + 1; ASSERT toada.relogio_conferir_volta(st) ->> 'ok' = 'false', 'o state é de uso único';
  -- Vencido (mais de 10 minutos).
  st2 := toada.relogio_conectar_comecar(camila, '{"versao": "polar-v1"}') ->> 'state';
  UPDATE toada.pedidos_relogio SET criado_em = now() - interval '11 minutes' WHERE pessoa_id = camila;
  n := n + 1; ASSERT toada.relogio_conferir_volta(st2) ->> 'ok' = 'false', 'state vencido';

  -- Guardar: o token cifrado; nada dele na tela.
  n := n + 1; ASSERT toada.relogio_guardar(camila, '{"token": "x", "id_externo": "123"}') ->> 'motivo' = 'pedido_invalido', 'token curto';
  r := toada.relogio_guardar(camila, '{"token": "tokeninventado-123456", "id_externo": "987654"}');
  n := n + 1; ASSERT r ->> 'ok' = 'true', 'guardar: ' || r::text;
  n := n + 1; ASSERT position('tokeninventado' IN encode((SELECT token_cifrado FROM toada.tokens_relogio WHERE pessoa_id = camila), 'escape')) = 0, 'o token não fica em texto';
  n := n + 1; ASSERT toada.relogio_token(camila) = 'tokeninventado-123456', 'o token decifra';
  r := toada.relogios(camila);
  n := n + 1; ASSERT r -> 'polar' ->> 'estado' = 'conectada' AND r -> 'polar' ->> 'versao_consentimento' = 'polar-v1'
              AND position('tokeninventado' IN r::text) = 0 AND position('987654' IN r::text) = 0, 'V9: conectada, sem o token nem o número: ' || r::text;

  -- O mesmo relógio em outra conta: a outra conexão cai.
  st := toada.relogio_conectar_comecar(bia, '{"versao": "polar-v1"}') ->> 'state';
  PERFORM toada.relogio_conferir_volta(st);
  PERFORM toada.relogio_guardar(bia, '{"token": "outrotoken-abcdef", "id_externo": "987654"}');
  n := n + 1; ASSERT toada.relogios(camila) -> 'polar' ->> 'estado' = 'desconectada' AND toada.relogio_token(camila) IS NULL, 'o relógio é de uma pessoa só';
  n := n + 1; ASSERT toada.relogios(bia) -> 'polar' ->> 'estado' = 'conectada', 'a outra conta conecta';

  -- Desconectar mantendo os dados; e apagando.
  INSERT INTO toada.atividades (pessoa_id, id_local, modalidade, iniciada_em, dia, distancia_km, duracao_min, fonte)
  VALUES (bia, 'polar-ativ-1', 'corrida', now(), hoje, 5, 30, 'polar'), (bia, 'mao-ativ-1', 'corrida', now(), hoje, 5, 30, 'pessoa');
  INSERT INTO toada.pesagens (pessoa_id, peso_kg, medido_em, fonte) VALUES (bia, 60, now(), 'polar');
  n := n + 1; ASSERT toada.relogio_para_desconectar(bia) ->> 'id_externo' = '987654' AND toada.relogio_para_desconectar(bia) ->> 'token' = 'outrotoken-abcdef', 'para desconectar na Polar';
  n := n + 1; ASSERT toada.relogio_desconectar(bia, '{"apagar_dados": "sim"}') ->> 'motivo' = 'pedido_invalido', 'a escolha é sim ou não';
  r := toada.relogio_desconectar(bia, '{"apagar_dados": false}');
  n := n + 1; ASSERT r ->> 'ok' = 'true' AND toada.relogio_token(bia) IS NULL AND (SELECT count(*) FROM toada.atividades WHERE pessoa_id = bia) = 2, 'desconectar e manter';
  n := n + 1; ASSERT EXISTS (SELECT 1 FROM toada.consentimentos WHERE pessoa_id = bia AND tipo = 'relogio_polar' AND NOT dado), 'o consentimento retirado (o registro da retirada)';
  r := toada.relogio_desconectar(bia, '{"apagar_dados": true}');
  n := n + 1; ASSERT (SELECT count(*) FROM toada.atividades WHERE pessoa_id = bia) = 1 AND NOT EXISTS (SELECT 1 FROM toada.pesagens WHERE pessoa_id = bia AND fonte = 'polar'),
              'apagar: só o que veio da Polar';

  -- Quem retirou o consentimento de saúde ainda desconecta.
  DELETE FROM toada.consentimentos WHERE pessoa_id = camila AND tipo = 'saude';
  n := n + 1; ASSERT toada.relogio_desconectar(camila, '{"apagar_dados": false}') ->> 'ok' = 'true', 'sem consentimento: desconecta';

  RAISE NOTICE 'ok: % conferências dos relógios', n;
END
$$;

ALTER TABLE toada.pessoas ENABLE TRIGGER pessoa_aceita;
