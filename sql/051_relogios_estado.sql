-- sql/051_relogios_estado.sql — Apps conectados (V9) diz antes de qualquer toque o que impede conectar a Polar (DEC-304).
--
-- O que é: a toada.relogio_estado (sql/047) ganha o campo "impedimento": a conta de 14 a 17 que ainda espera o
--   responsável (aguardando_responsavel), a conta pausada pelo administrador (conta_pausada) ou a permissão dos dados de saúde
--   que falta (sem_consentimento). Assim a tela
--   mostra o motivo logo ao abrir, e não só depois do "Autorizo". O resto da resposta não muda.
-- Quem usa: o workflow 43 (/relogios), para V9.
-- Pode rodar de novo: sim (CREATE OR REPLACE).
-- Esquema: toada. Dono: toada_n8n. Nunca devolve o token (DEC-086).
-- Sem BEGIN/COMMIT: o arquivo inteiro já roda numa transação.

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '60s';

CREATE OR REPLACE FUNCTION toada.relogio_estado(p_pessoa uuid)
RETURNS jsonb
LANGUAGE sql STABLE
SET search_path = toada, public
AS $fn$
  SELECT CASE WHEN pe.id IS NULL
    THEN jsonb_build_object('ok', false, 'motivo', 'sem_conta')
    ELSE jsonb_build_object('ok', true, 'relogios', jsonb_build_array(jsonb_build_object(
      'fabricante', 'polar',
      'disponivel', EXISTS (SELECT 1 FROM toada.relogio_cliente k WHERE k.fabricante = 'polar'),
      'estado', CASE WHEN c.estado IS NULL OR c.estado = 'conectando' THEN 'desconectada'
                     WHEN c.estado = 'conectada' AND NOT EXISTS (SELECT 1 FROM toada.tokens_relogio t WHERE t.pessoa_id = c.pessoa_id AND t.fabricante = c.fabricante) THEN 'venceu'
                     WHEN c.estado = 'conectada' AND c.vence_em IS NOT NULL AND c.vence_em <= now() THEN 'venceu'
                     ELSE c.estado END,
      -- O que impede conectar agora (o mesmo que a toada.relogio_polar_conectar recusaria), ou nulo.
      'impedimento', CASE WHEN pe.estado = 'aguardando_responsavel' THEN 'aguardando_responsavel'
                          WHEN pe.estado <> 'ativa' THEN 'conta_pausada'
                          WHEN NOT toada.saude_consentida(p_pessoa) THEN 'sem_consentimento' END,
      'conectada_em', c.conectada_em,
      'ultima_sincronizacao_em', c.ultima_sincronizacao_em,
      'vence_em', c.vence_em,
      'desconectada_em', c.desconectada_em,
      'versao_consentimento', c.versao_consentimento)))
  END
  FROM (SELECT 1) um
  LEFT JOIN toada.pessoas pe ON pe.id = p_pessoa AND pe.estado <> 'excluindo'
  LEFT JOIN toada.conexoes_relogio c ON c.pessoa_id = p_pessoa AND c.fabricante = 'polar';
$fn$;
COMMENT ON FUNCTION toada.relogio_estado(uuid) IS 'Workflow 43 (/relogios): a Polar da pessoa para V9 e V9b: se está disponível, o estado (conectada, venceu ou desconectada), o que impede conectar agora (aguardando_responsavel, conta_pausada ou sem_consentimento, DEC-304), as datas e a versão do consentimento. Nunca o token (DEC-086).';

REVOKE ALL ON FUNCTION toada.relogio_estado(uuid) FROM PUBLIC;
