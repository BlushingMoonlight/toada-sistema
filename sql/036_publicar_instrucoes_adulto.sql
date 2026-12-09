-- 036_publicar_instrucoes_adulto.sql — A publicação das instruções de adulto da Dani e do resumo, aprovadas pelo Jean
-- em 09/12/2026 (DEC-194, DEC-197).
--
-- O que é: o passo 4 de docs/fase3/ligar-dani-e-foto.md. O Jean aprovou, pelo orquestrador, os textos do passo 2
--   (DEC-194) e o texto da regra das calorias (DEC-197), depois do 3º ensaio (o Sonnet passou em 15 de 15). A publicação
--   vem por este SQL, no lugar do "Publicar" de Textos fixos, e o registro do administrador guarda quem aprovou e quando.
--   Publica só as duas de adulto: a dani.instrucoes (o rascunho do sql/031 com a troca do sql/035) e a dani.resumo (a do
--   sql/031). As instruções são longas, então o arquivo guarda o md5 do texto aprovado de cada uma: se o rascunho mudou
--   depois da aprovação, o arquivo falha e nada é publicado. As de 14 a 17 seguem em rascunho (a conversa de 14 a 17
--   também espera a chave ia_14_a_17), e as da foto (foto.instrucoes, sql/032) ficam para o passo 8.
-- Quem usa: o 20 (a conversa e o resumo), pela toada.instrucoes_dani (só a publicada vale, J8) e pela toada.porta_dani: com a de adulto
--   publicada, a porta do adulto deixa de dizer em_preparo. O teste é o testes/sql/publicar_instrucoes_adulto.sql.
-- Pode rodar de novo: sim (o que já está publicado com o texto aprovado fica; o registro entra uma vez).
-- Esquema: toada. Dono: toada_n8n. Sem BEGIN/COMMIT: o arquivo inteiro já roda numa transação.

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '60s';

DO $$
DECLARE
  -- O md5 do texto aprovado de cada uma, calculado no banco de teste com todos os sql/ até o 035.
  aprovados CONSTANT jsonb := jsonb_build_object(
    'dani.instrucoes', '557e0ba30d0dbc320bf07452fd660cd0',
    'dani.resumo',     'c573e1516da2fb65bec2fc86010135d1');
  k text;
  r toada.textos_fixos%ROWTYPE;
BEGIN
  FOR k IN SELECT jsonb_object_keys(aprovados) LOOP
    -- Já publicado com o texto aprovado: nada a fazer (o arquivo pode rodar de novo).
    CONTINUE WHEN EXISTS (SELECT 1 FROM toada.textos_fixos WHERE chave = k AND faixa = 'adulto' AND tipo = 'instrucoes'
                            AND estado = 'publicada' AND md5(texto) = aprovados ->> k);
    SELECT * INTO r FROM toada.textos_fixos WHERE chave = k AND faixa = 'adulto' AND tipo = 'instrucoes' AND estado = 'rascunho'
     ORDER BY versao DESC, id DESC LIMIT 1 FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'publicar_instrucoes_adulto: % de adulto sem rascunho para publicar', k; END IF;
    IF md5(r.texto) IS DISTINCT FROM aprovados ->> k THEN
      RAISE EXCEPTION 'publicar_instrucoes_adulto: o rascunho de % de adulto mudou depois da aprovação do Jean; nada foi publicado', k;
    END IF;
    UPDATE toada.textos_fixos SET estado = 'publicada', publicado_em = now() WHERE id = r.id;
    INSERT INTO toada.admin_registro (evento, detalhe)
    VALUES ('texto_publicado', jsonb_build_object('chave', k, 'faixa', 'adulto', 'versao', r.versao, 'aprovado_por', 'Jean',
                                                  'aprovado_em', '2026-12-09', 'por', 'sql/036 (DEC-197)'));
  END LOOP;
END $$;
