-- 018_responsavel_aviso.sql — O aviso ao responsável quando o administrador pausa ou reativa uma conta de 14 a 17 anos
-- (administrador.md; DEC-160).
--
-- O que é: a função que o workflow 76 chama depois de mandar o aviso à própria pessoa, para saber a quem mais avisar:
--   os responsáveis com o vínculo confirmado, só quando a pessoa tem de 14 a 17 anos. Devolve o e-mail de cada
--   responsável e o nome do adolescente. O aviso ao responsável nunca leva o motivo da pausa.
-- Quem usa: o workflow 76 (Admin - Ações), sempre depois da toada.admin_porteiro e da ação já feita.
-- Pode rodar de novo: sim. CREATE OR REPLACE.
-- Esquema: toada. Dono: toada_n8n. Dado pessoal: lê o e-mail do responsável e o nome do adolescente (comum); nada é
--   gravado aqui.
-- Sem BEGIN/COMMIT: o arquivo inteiro já roda numa transação.

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '60s';

CREATE OR REPLACE FUNCTION toada.admin_aviso_responsavel(p_pessoa uuid)
RETURNS jsonb
LANGUAGE sql
STABLE
SET search_path = toada, public
AS $fn$
  SELECT coalesce(
    (SELECT jsonb_build_object(
              'nome', p.nome,
              'emails', coalesce((SELECT jsonb_agg(DISTINCT r.email)
                                    FROM toada.vinculos v
                                    JOIN toada.responsaveis r ON r.id = v.responsavel_id
                                   WHERE v.adolescente_id = p.id AND v.estado = 'confirmado'), '[]'::jsonb))
       FROM toada.pessoas p
      WHERE p.id = p_pessoa AND toada.faixa_etaria(p.data_nascimento) = '14-17'),
    jsonb_build_object('nome', NULL, 'emails', '[]'::jsonb));
$fn$;
COMMENT ON FUNCTION toada.admin_aviso_responsavel(uuid) IS 'Workflow 76 (DEC-160): os e-mails dos responsáveis com o vínculo confirmado de quem tem de 14 a 17 anos, e o nome; fora dessa faixa, a lista vem vazia.';
REVOKE ALL ON FUNCTION toada.admin_aviso_responsavel(uuid) FROM PUBLIC;
