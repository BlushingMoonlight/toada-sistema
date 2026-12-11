-- testes/sql/trocar_responsavel.sql — O teste do "Trocar e-mail" do responsável (sql/044, DEC-208, DEC-213): antes do
-- vínculo confirmado (o convite novo substitui o antigo), depois (a troca espera, o responsável de antes continua com
-- tudo, o código e a entrada da pessoa nova, a área dela, a confirmação com o aviso ao e-mail antigo, os ajustes que
-- ficam, as autorizações do de antes que deixam de valer e o que o adolescente retirou que continua retirado), o
-- reenviar e a troca para outro e-mail, o e-mail do responsável atual, o limite de 5 por dia somando a troca, o
-- convite que não saiu, a exclusão em andamento, a retirada do de antes com o adolescente por último (as fotos que
-- ele deu e a saúde que ele retirou), o vínculo de antes que acaba enquanto a troca espera e a limpeza.
--
-- O que é: pessoas inventadas, numa transação que volta atrás no fim (o scripts/testar_sql.mjs roda com ROLLBACK).
--   Cada ASSERT confere uma regra. Nenhum dado de pessoa real: e-mails @exemplo.test, o Lucas e a mãe dele de
--   jornadas.md, e a Bia, o pai e a tia inventados aqui.

ALTER TABLE toada.pessoas DISABLE TRIGGER pessoa_aceita;

DO $$
DECLARE
  hoje   date := (now() AT TIME ZONE 'America/Sao_Paulo')::date;
  lucas  uuid := gen_random_uuid();
  bia    uuid := gen_random_uuid();
  caio   uuid := gen_random_uuid();
  mae    uuid := gen_random_uuid();
  v_mae  uuid;
  v_novo uuid;
  tia    uuid;
  pai    uuid;
  n      int := 0;
  r      jsonb;
  e      jsonb;
  cod    text;
BEGIN
  INSERT INTO toada.pessoas (id, email, nome, data_nascimento, estado)
  VALUES (lucas, 'lucas@exemplo.test', 'Lucas', (hoje - interval '15 years')::date, 'ativa'),
         (bia, 'bia@exemplo.test', NULL, (hoje - interval '16 years')::date, 'aguardando_responsavel'),
         (caio, 'caio@exemplo.test', 'Caio', (hoje - interval '15 years')::date, 'ativa');
  INSERT INTO toada.responsaveis (id, email) VALUES (mae, 'mae.lucas@exemplo.test');
  INSERT INTO toada.vinculos (adolescente_id, email_convidado, responsavel_id, estado, confirmado_em, configuracoes)
  VALUES (lucas, 'mae.lucas@exemplo.test', mae, 'confirmado', now() - interval '30 days', '{"conversa": false, "limite_minutos_dia": 90}')
  RETURNING id INTO v_mae;
  -- A mãe deu a saúde e as fotos na confirmação; o Lucas deu a dele dos avisos.
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, por, responsavel_id, registrado_em)
  VALUES (lucas, 'saude', true, 'responsavel-v3-rascunho', 'responsavel', mae, now() - interval '30 days'),
         (lucas, 'fotos', true, 'responsavel-v3-rascunho', 'responsavel', mae, now() - interval '30 days');

  -- Antes do vínculo confirmado (DEC-137): o convite novo substitui o que espera.
  r := toada.convidar_responsavel(bia, 'pai.bia@exemplo.test', 'Bia');
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND NOT (r ->> 'troca')::boolean, 'o primeiro convite sai, sem troca';
  r := toada.convidar_responsavel(bia, 'tia.bia@exemplo.test', '');
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND NOT (r ->> 'troca')::boolean, 'antes de confirmar, trocar o e-mail substitui o convite';
  n := n + 1; ASSERT (SELECT count(*) FROM toada.vinculos WHERE adolescente_id = bia) = 1
              AND (SELECT email_convidado FROM toada.vinculos WHERE adolescente_id = bia) = 'tia.bia@exemplo.test', 'um vínculo só, com o e-mail novo';

  -- Depois do vínculo confirmado: a troca espera, e a mãe continua com tudo.
  n := n + 1; ASSERT toada.convidar_responsavel(lucas, '', '') ->> 'motivo' = 'ja_confirmado', 'sem e-mail e sem troca: nada a reenviar';
  n := n + 1; ASSERT toada.convidar_responsavel(lucas, 'MAE.lucas@exemplo.test', '') ->> 'motivo' = 'ja_e_o_responsavel', 'o e-mail do responsável atual não vira troca';
  n := n + 1; ASSERT toada.convidar_responsavel(lucas, 'lucas@exemplo.test', '') ->> 'motivo' = 'email_do_proprio', 'o e-mail do próprio não vale';
  r := toada.convidar_responsavel(lucas, 'pai.lucas@exemplo.test', 'Qualquer');
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND (r ->> 'troca')::boolean AND r ->> 'nome' = 'Lucas' AND r ->> 'codigo' ~ '^\d{6}$',
              'a troca sai, com o nome da conta e o código (veio ' || r::text || ')';
  n := n + 1; ASSERT (SELECT estado FROM toada.vinculos WHERE id = v_mae) = 'confirmado'
              AND (SELECT count(*) FROM toada.vinculos WHERE adolescente_id = lucas AND estado = 'trocando') = 1, 'a mãe continua, e a troca espera ao lado';
  e := toada.meu_responsavel(lucas);
  n := n + 1; ASSERT e ->> 'estado' = 'confirmado' AND e ->> 'email' = 'm***@exemplo.test' AND e -> 'troca' ->> 'email' = 'p***@exemplo.test',
              'V12 mostra o responsável de antes e a troca que espera (veio ' || e::text || ')';
  n := n + 1; ASSERT (toada.area_responsavel(mae) -> 'adolescentes' -> 0 ->> 'estado') = 'confirmado', 'a mãe segue vendo o Lucas confirmado';

  -- Reenviar: o mesmo e-mail da troca. Outro e-mail: substitui a troca.
  r := toada.convidar_responsavel(lucas, '', '');
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND r ->> 'email' = 'pai.lucas@exemplo.test', 'reenviar manda à troca que espera';
  r := toada.convidar_responsavel(lucas, 'tia.lucas@exemplo.test', '');
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND (SELECT email_convidado FROM toada.vinculos WHERE adolescente_id = lucas AND estado = 'trocando') = 'tia.lucas@exemplo.test',
              'outro e-mail substitui a troca';
  -- O limite de 5 por dia soma o vínculo e a troca: o vínculo da mãe já teve 1 convite hoje e a troca, 3; o 5º passa e o
  -- 6º não.
  UPDATE toada.vinculos SET convites_dia = hoje, convites_no_dia = 1 WHERE id = v_mae;
  n := n + 1; ASSERT (toada.convidar_responsavel(lucas, 'tia.lucas@exemplo.test', '') ->> 'ok')::boolean, 'o 5º convite do dia passa';
  n := n + 1; ASSERT toada.convidar_responsavel(lucas, 'tia.lucas@exemplo.test', '') ->> 'motivo' = 'muitos_convites', 'o 6º não passa';
  UPDATE toada.vinculos SET convites_no_dia = 1 WHERE adolescente_id = lucas AND estado = 'trocando';

  -- O convite da troca que não saiu: a troca volta ao que era (o e-mail da tia).
  r := toada.convidar_responsavel(lucas, 'outro.lucas@exemplo.test', '');
  PERFORM toada.convite_nao_saiu(lucas, 'outro.lucas@exemplo.test', false, r -> 'antes');
  n := n + 1; ASSERT (SELECT email_convidado FROM toada.vinculos WHERE adolescente_id = lucas AND estado = 'trocando') = 'tia.lucas@exemplo.test',
              'o convite que não saiu devolve a troca de antes';

  -- A tia pede o código, entra e vê o Lucas como um convite, sem os ajustes nem as permissões da mãe.
  -- Na mesma transação, todos os códigos têm a mesma hora: os dos convites ficam um minuto antes.
  UPDATE toada.codigos_entrada SET criado_em = criado_em - interval '1 minute' WHERE email = 'tia.lucas@exemplo.test';
  e := toada.pedir_codigo_responsavel('tia.lucas@exemplo.test');
  n := n + 1; ASSERT (e ->> 'enviar')::boolean AND e ->> 'codigo' ~ '^\d{6}$', 'o e-mail da troca recebe o código';
  cod := e ->> 'codigo';
  r := toada.entrar_responsavel('tia.lucas@exemplo.test', cod, 'teste');
  n := n + 1; ASSERT (r ->> 'ok')::boolean, 'a tia entra pelo código (veio ' || r::text || ')';
  SELECT id INTO tia FROM toada.responsaveis WHERE email = 'tia.lucas@exemplo.test';
  n := n + 1; ASSERT (toada.porteiro(r ->> 'token') ->> 'ok')::boolean, 'o porteiro deixa a sessão de quem espera a troca';
  e := toada.area_responsavel(tia) -> 'adolescentes' -> 0;
  n := n + 1; ASSERT e ->> 'estado' = 'convidado' AND (e ->> 'troca')::boolean AND e -> 'ajustes' = 'null'::jsonb AND e -> 'consentimentos' = 'null'::jsonb,
              'a área da tia mostra o convite, sem os ajustes nem as permissões (veio ' || e::text || ')';
  SELECT id INTO v_novo FROM toada.vinculos WHERE adolescente_id = lucas AND estado = 'trocando';
  n := n + 1; ASSERT toada.salvar_ajustes_responsavel(tia, v_novo, '{"conversa": true}') ->> 'ok' = 'false', 'antes de confirmar, a tia não ajusta nada';

  -- Com a exclusão em andamento, nada muda: nem convite nem confirmação.
  UPDATE toada.pessoas SET estado = 'excluindo' WHERE id = lucas;
  n := n + 1; ASSERT toada.convidar_responsavel(lucas, 'pai.lucas@exemplo.test', '') ->> 'motivo' = 'exclusao_em_andamento', 'sem troca com a exclusão em andamento';
  n := n + 1; ASSERT toada.confirmar_vinculo(tia, v_novo, true, true, 'responsavel-v3-rascunho', false, NULL) ->> 'motivo' = 'sem_vinculo',
              'a troca não confirma com a exclusão em andamento';
  UPDATE toada.pessoas SET estado = 'ativa' WHERE id = lucas;

  -- O Lucas retira as fotos; a tia confirma sem marcar as fotos e sem a IA.
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, por, registrado_em) VALUES (lucas, 'fotos', false, 'privacidade-v1', 'pessoa', now());
  n := n + 1; ASSERT toada.confirmar_vinculo(tia, v_novo, false, true, 'responsavel-v3-rascunho', false, NULL) ->> 'motivo' = 'sem_autorizacao', 'sem a saúde, não confirma';
  r := toada.confirmar_vinculo(tia, v_novo, true, true, 'responsavel-v3-rascunho', false, NULL);
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND r -> 'aviso_troca' ->> 'email' = 'mae.lucas@exemplo.test' AND r -> 'aviso_troca' ->> 'nome' = 'Lucas',
              'a troca vale, com o aviso ao e-mail antigo (veio ' || r::text || ')';
  n := n + 1; ASSERT (SELECT estado FROM toada.vinculos WHERE id = v_mae) = 'encerrado' AND (SELECT estado FROM toada.vinculos WHERE id = v_novo) = 'confirmado',
              'o vínculo da mãe acaba, e o da tia é o confirmado';
  n := n + 1; ASSERT (toada.area_responsavel(mae) -> 'adolescentes') = '[]'::jsonb, 'a mãe perde o Lucas na área';
  n := n + 1; ASSERT toada.ajustes_vinculo((SELECT configuracoes FROM toada.vinculos WHERE id = v_novo)) = '{"conversa": false, "avisos_dia": 1, "limite_minutos_dia": 90}'::jsonb,
              'os ajustes da mãe ficam com a tia';
  n := n + 1; ASSERT (SELECT dado AND responsavel_id = tia FROM toada.consentimentos WHERE pessoa_id = lucas AND tipo = 'saude' ORDER BY registrado_em DESC, id LIMIT 1),
              'a saúde agora é a da tia';
  n := n + 1; ASSERT (SELECT count(*) FROM toada.consentimentos WHERE pessoa_id = lucas AND tipo = 'saude' AND NOT dado AND versao_texto = 'troca-de-responsavel' AND responsavel_id = mae) = 1,
              'a saúde da mãe deixou de valer, com o registro';
  n := n + 1; ASSERT (SELECT NOT dado AND por = 'pessoa' FROM toada.consentimentos WHERE pessoa_id = lucas AND tipo = 'fotos' ORDER BY registrado_em DESC, id LIMIT 1),
              'as fotos que o Lucas retirou continuam retiradas, mesmo com a tia marcando';
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM toada.vinculos WHERE adolescente_id = lucas AND estado = 'trocando'), 'não sobra troca esperando';
  e := toada.meu_responsavel(lucas);
  n := n + 1; ASSERT e ->> 'email' = 't***@exemplo.test' AND e -> 'troca' = 'null'::jsonb, 'V12 mostra a tia, sem troca';

  -- As fotos dadas pela mãe deixam de valer quando o adolescente não as retirou (o Caio, com o pai e a troca para a mãe).
  INSERT INTO toada.responsaveis (email) VALUES ('pai.caio@exemplo.test') RETURNING id INTO pai;
  INSERT INTO toada.vinculos (adolescente_id, email_convidado, responsavel_id, estado, confirmado_em)
  VALUES (caio, 'pai.caio@exemplo.test', pai, 'confirmado', now() - interval '10 days');
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, por, responsavel_id, registrado_em)
  VALUES (caio, 'saude', true, 'responsavel-v3-rascunho', 'responsavel', pai, now() - interval '10 days'),
         (caio, 'fotos', true, 'responsavel-v3-rascunho', 'responsavel', pai, now() - interval '10 days');
  PERFORM toada.convidar_responsavel(caio, 'mae.lucas@exemplo.test', '');
  -- A mãe do Lucas já é responsável (uma conta só por e-mail): a troca liga a ela quando ela entra.
  UPDATE toada.vinculos SET responsavel_id = mae WHERE adolescente_id = caio AND estado = 'trocando' RETURNING id INTO v_novo;
  r := toada.confirmar_vinculo(mae, v_novo, true, false, 'responsavel-v3-rascunho', false, NULL);
  n := n + 1; ASSERT (r ->> 'ok')::boolean AND r -> 'aviso_troca' ->> 'email' = 'pai.caio@exemplo.test', 'a troca do Caio vale';
  n := n + 1; ASSERT (SELECT NOT dado AND responsavel_id = pai FROM toada.consentimentos WHERE pessoa_id = caio AND tipo = 'fotos' ORDER BY registrado_em DESC, id LIMIT 1),
              'as fotos dadas pelo pai fecham até a mãe dar as dela';
  n := n + 1; ASSERT toada.responsavel_pode_dar(mae, caio, 'fotos'), 'e a mãe pode dar as fotos depois, em R3';

  -- O último registro das fotos é do próprio adolescente (ele deu as dele depois do pai): a retirada das fotos do pai
  -- é gravada mesmo assim.
  INSERT INTO toada.pessoas (id, email, nome, data_nascimento, estado) VALUES (bia, 'bia2@exemplo.test', 'Bia', (hoje - interval '16 years')::date, 'ativa')
  ON CONFLICT (id) DO UPDATE SET estado = 'ativa', nome = 'Bia';
  DELETE FROM toada.vinculos WHERE adolescente_id = bia;
  INSERT INTO toada.responsaveis (email) VALUES ('pai.bia@exemplo.test') RETURNING id INTO pai;
  INSERT INTO toada.vinculos (adolescente_id, email_convidado, responsavel_id, estado, confirmado_em)
  VALUES (bia, 'pai.bia@exemplo.test', pai, 'confirmado', now() - interval '20 days');
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, por, responsavel_id, registrado_em)
  VALUES (bia, 'saude', true, 'responsavel-v3-rascunho', 'responsavel', pai, now() - interval '10 days'),
         (bia, 'fotos', true, 'responsavel-v3-rascunho', 'responsavel', pai, now() - interval '10 days');
  INSERT INTO toada.consentimentos (pessoa_id, tipo, dado, versao_texto, por, registrado_em)
  VALUES (bia, 'fotos', true, 'fotos-v1-rascunho', 'pessoa', now() - interval '5 days'),
  -- e retirou a saúde depois do pai.
         (bia, 'saude', false, 'saude-v2-rascunho', 'pessoa', now() - interval '3 days');
  PERFORM toada.convidar_responsavel(bia, 'tia2.bia@exemplo.test', '');
  INSERT INTO toada.responsaveis (email) VALUES ('tia2.bia@exemplo.test') RETURNING id INTO tia;
  UPDATE toada.vinculos SET responsavel_id = tia WHERE adolescente_id = bia AND estado = 'trocando' RETURNING id INTO v_novo;
  r := toada.confirmar_vinculo(tia, v_novo, true, true, 'responsavel-v3-rascunho', false, NULL);
  n := n + 1; ASSERT (r ->> 'ok')::boolean, 'a troca da Bia vale (veio ' || r::text || ')';
  n := n + 1; ASSERT (SELECT count(*) FROM toada.consentimentos WHERE pessoa_id = bia AND tipo = 'fotos' AND NOT dado AND versao_texto = 'troca-de-responsavel' AND responsavel_id = pai) = 1,
              'com as fotos do adolescente por último, a retirada das fotos do pai é gravada';
  n := n + 1; ASSERT (SELECT dado AND responsavel_id = tia FROM toada.consentimentos WHERE pessoa_id = bia AND tipo = 'fotos' ORDER BY registrado_em DESC, id LIMIT 1),
              'e as fotos da tia entram depois';
  n := n + 1; ASSERT toada.adolescente_retirou(bia, 'saude'), 'a saúde que a Bia retirou depois do pai continua retirada por ela';
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM toada.consentimentos WHERE pessoa_id = bia AND tipo = 'saude' AND registrado_em > now() - interval '1 day'),
              'nem a retirada do pai nem a saúde da tia passam por cima da retirada da Bia';
  n := n + 1; ASSERT NOT toada.responsavel_pode_dar(tia, bia, 'saude'), 'e a tia não pode dar a saúde que a Bia retirou';

  -- O vínculo de antes acaba enquanto a troca espera: ela vira o convite.
  PERFORM toada.convidar_responsavel(caio, 'avo.caio@exemplo.test', '');
  PERFORM toada.encerrar_vinculo(mae, (SELECT id FROM toada.vinculos WHERE adolescente_id = caio AND estado = 'confirmado'));
  n := n + 1; ASSERT (SELECT estado FROM toada.vinculos WHERE adolescente_id = caio AND email_convidado = 'avo.caio@exemplo.test') = 'convidado',
              'encerrado o vínculo, a troca vira o convite';
  n := n + 1; ASSERT (SELECT estado FROM toada.pessoas WHERE id = caio) = 'aguardando_responsavel', 'e a conta espera o responsável';

  -- A limpeza guarda quem espera a troca e, aos 18, a troca acaba junto.
  PERFORM toada.convidar_responsavel(lucas, 'pai.lucas@exemplo.test', '');
  INSERT INTO toada.responsaveis (email, criado_em) VALUES ('pai.lucas@exemplo.test', now() - interval '3 days') RETURNING id INTO pai;
  UPDATE toada.vinculos SET responsavel_id = pai WHERE adolescente_id = lucas AND estado = 'trocando';
  PERFORM toada.limpeza_diaria();
  n := n + 1; ASSERT EXISTS (SELECT 1 FROM toada.responsaveis WHERE id = pai), 'a limpeza guarda quem espera a troca';
  UPDATE toada.pessoas SET data_nascimento = (hoje - interval '18 years')::date WHERE id = lucas;
  PERFORM toada.limpeza_diaria();
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM toada.vinculos WHERE adolescente_id = lucas AND estado IN ('convidado', 'confirmado', 'trocando')),
              'aos 18, o vínculo e a troca acabam';

  RAISE NOTICE 'ok: % regras do trocar responsável', n;
END
$$;

ALTER TABLE toada.pessoas ENABLE TRIGGER pessoa_aceita;
