-- testes/sql/relogios_estado.sql — O teste do que impede conectar a Polar, visto antes de qualquer toque (sql/049,
-- DEC-304), e de quatro recusas da conexão que vieram da comparação com o rascunho da sessão C.
--
-- O que é: pessoas inventadas, numa transação que volta atrás no fim (o scripts/testar_sql.mjs roda com ROLLBACK).
-- Nenhum dado de pessoa real: e-mails @exemplo.test, a Ana (32) de jornadas.md e um adolescente de 15.

ALTER TABLE toada.pessoas DISABLE TRIGGER pessoa_aceita;

DO $$
DECLARE
  hoje date := (now() AT TIME ZONE 'America/Sao_Paulo')::date;
  ana  uuid := gen_random_uuid();
  bia  uuid := gen_random_uuid();
  leo  uuid := gen_random_uuid();
  r jsonb;
BEGIN
  INSERT INTO toada.pessoas (id, email, nome, data_nascimento, estado, rotina_trabalho) VALUES
    (ana, 'ana@exemplo.test', 'Ana', (hoje - interval '32 years')::date, 'ativa', 'sentado'),
    (bia, 'bia@exemplo.test', 'Bia', (hoje - interval '15 years')::date, 'aguardando_responsavel', 'sentado'),
    (leo, 'leo@exemplo.test', 'Leo', (hoje - interval '30 years')::date, 'ativa', 'sentado');
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, por) VALUES
    (ana, 'saude', true, 'saude-1', 'pessoa'), (bia, 'saude', true, 'saude-1', 'pessoa');
  PERFORM toada.relogio_definir_cliente('polar', '1a2b3c4d-0000-4000-8000-aaaabbbbcccc', 'https://exemplo.test/webhook/polar');

  -- O impedimento, antes de qualquer toque.
  ASSERT toada.relogio_estado(ana) #> '{relogios,0,impedimento}' = 'null'::jsonb, 'a Ana pode conectar';
  ASSERT toada.relogio_estado(bia) #>> '{relogios,0,impedimento}' = 'aguardando_responsavel', 'de 14 a 17, esperando o responsável';
  ASSERT toada.relogio_estado(leo) #>> '{relogios,0,impedimento}' = 'sem_consentimento', 'sem a permissão de saúde';
  ASSERT (toada.relogio_estado(gen_random_uuid()) ->> 'motivo') = 'sem_conta', 'sem conta';
  UPDATE toada.pessoas SET estado = 'pausada' WHERE id = leo;
  ASSERT toada.relogio_estado(leo) #>> '{relogios,0,impedimento}' = 'conta_pausada', 'a conta pausada';
  ASSERT (toada.relogio_polar_conectar(leo, 'relogio-polar-1') ->> 'motivo') = 'sem_conta', 'pausada não conecta';
  UPDATE toada.pessoas SET estado = 'ativa' WHERE id = leo;
  ASSERT toada.relogio_estado(ana) ? 'ok' AND NOT (toada.relogio_estado(ana)::text ~* 'token'), 'nunca o token';

  -- E a conexão recusa o mesmo que o estado mostra.
  ASSERT (toada.relogio_polar_conectar(bia, 'relogio-polar-1') ->> 'motivo') = 'sem_conta', 'esperando o responsável não conecta';
  ASSERT (toada.relogio_polar_conectar(leo, 'relogio-polar-1') ->> 'motivo') = 'sem_consentimento', 'sem a saúde não conecta';
  RAISE NOTICE 'ok: o impedimento antes do toque';

  -- O state mal formado, e o desconectar sem a escolha.
  ASSERT (toada.relogio_polar_volta(ana, 'nao-e-um-state') ->> 'motivo') = 'state_invalido', 'state mal formado';
  ASSERT (toada.relogio_polar_volta(ana, NULL) ->> 'motivo') = 'state_invalido', 'state vazio';
  ASSERT (toada.relogio_polar_desconectado(ana, NULL, true) ->> 'motivo') = 'escolha_invalida', 'desconectar sem escolher';

  -- Tirar a permissão de saúde depois de conectar: o impedimento aparece e a conexão cai.
  r := toada.relogio_polar_conectar(ana, 'relogio-polar-1');
  PERFORM toada.relogio_polar_volta(ana, substring(r ->> 'url' FROM 'state=([0-9a-f]{64})$'));
  PERFORM toada.relogio_polar_gravar(ana, 475, 'token-inventado-de-teste-0123456789', 31535999);
  ASSERT toada.relogio_estado(ana) #>> '{relogios,0,estado}' = 'conectada', 'conectada';
  PERFORM toada.mudar_consentimento(ana, 'saude', false, NULL);
  r := toada.relogio_estado(ana);
  ASSERT r #>> '{relogios,0,estado}' = 'desconectada' AND r #>> '{relogios,0,impedimento}' = 'sem_consentimento', 'sem a saúde: desconectada e o motivo';
  RAISE NOTICE 'ok: as recusas da conexão';
END
$$;

ALTER TABLE toada.pessoas ENABLE TRIGGER pessoa_aceita;
