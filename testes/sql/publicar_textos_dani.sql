-- testes/sql/publicar_textos_dani.sql — O teste do sql/034 (DEC-194): os 4 textos fixos da Dani publicados, com o
-- registro de quem aprovou, valendo no lugar do rascunho; as instruções não saem com eles.
--
-- O que é: numa transação que volta atrás no fim (o scripts/testar_sql.mjs roda com ROLLBACK). Sem pessoa nenhuma.

DO $$
DECLARE
  n int := 0;
  k text;
BEGIN
  FOREACH k IN ARRAY ARRAY['dani.volta_logo', 'dani.nao_consegui', 'dani.nao_posso', 'dani.onde_doi'] LOOP
    n := n + 1; ASSERT (SELECT count(*) FROM toada.textos_fixos WHERE chave = k AND estado = 'publicada') = 1, k || ': publicado uma vez';
    n := n + 1; ASSERT (SELECT count(*) FROM toada.textos_fixos WHERE chave = k AND estado = 'rascunho') = 0, k || ': sem rascunho sobrando';
    n := n + 1; ASSERT NOT coalesce((toada.texto_fixo(k, 'adulto') ->> 'rascunho')::boolean, true), k || ': o que vale é o publicado';
    n := n + 1; ASSERT EXISTS (SELECT 1 FROM toada.admin_registro WHERE evento = 'texto_publicado' AND detalhe ->> 'chave' = k
                                 AND detalhe ->> 'aprovado_por' = 'Jean' AND detalhe ->> 'aprovado_em' = '2026-12-09'), k || ': o registro da aprovação';
  END LOOP;
  n := n + 1; ASSERT toada.texto_dani('dani.volta_logo', '14_17') ->> 'texto' LIKE 'A Dani está fora do ar por alguns minutos%', 'de 14 a 17 também';
  -- As instruções não saíram com os textos: as de adulto saíram depois, no sql/036 (o teste publicar_instrucoes_adulto.sql
  -- confere), e as de 14 a 17 seguem em rascunho.
  n := n + 1; ASSERT NOT EXISTS (SELECT 1 FROM toada.admin_registro WHERE evento = 'texto_publicado' AND detalhe ->> 'por' = 'sql/034 (DEC-194)'
                                   AND detalhe ->> 'chave' NOT IN ('dani.volta_logo', 'dani.nao_consegui', 'dani.nao_posso', 'dani.onde_doi')), 'o sql/034 não publicou instrução';
  n := n + 1; ASSERT toada.instrucoes_dani('dani.instrucoes', '14_17') IS NULL, 'de 14 a 17, a Dani segue em preparo';
  RAISE NOTICE 'ok: % conferências da publicação dos textos da Dani', n;
END $$;
