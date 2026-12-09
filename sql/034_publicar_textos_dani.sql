-- 034_publicar_textos_dani.sql — A publicação dos 4 textos fixos da Dani, aprovados pelo Jean em 09/12/2026 (DEC-194).
--
-- O que é: o Jean aprovou, pelo orquestrador, os 4 textos fixos que a pessoa lê quando a IA não responde
--   (dani.volta_logo, dani.nao_consegui, dani.nao_posso e dani.onde_doi), como estão no rascunho do sql/031. Ele não
--   usa o administrador para isso: a publicação vem por este SQL, no lugar do "Publicar" de Textos fixos, e o registro
--   do administrador guarda quem aprovou e quando. Publica só o rascunho que ainda tem o texto aprovado, palavra por
--   palavra: se o rascunho mudou depois da aprovação, o arquivo falha e nada é publicado. As instruções da Dani, do
--   resumo e da foto (tipo instrucoes) ficam em rascunho até o ensaio (passo 3 de docs/fase3/ligar-dani-e-foto.md).
-- Quem usa: o 20 e o 21 (toada.texto_dani e toada.texto_fixo: a publicada vale antes do rascunho). O teste é o
--   testes/sql/publicar_textos_dani.sql.
-- Pode rodar de novo: sim (o que já está publicado fica; o registro entra uma vez).
-- Esquema: toada. Dono: toada_n8n. Sem BEGIN/COMMIT: o arquivo inteiro já roda numa transação.

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '60s';

DO $$
DECLARE
  aprovados CONSTANT jsonb := jsonb_build_object(
    'dani.volta_logo', $t$A Dani está fora do ar por alguns minutos e volta logo. Enquanto isso, o app segue funcionando: você pode registrar comida, água e treino normalmente.$t$,
    'dani.nao_consegui', $t$Não consegui montar uma boa resposta para isso agora. Pode me perguntar de outro jeito?$t$,
    'dani.nao_posso', $t$Não posso ajudar com isso aqui. Se quiser, me pergunte sobre o seu treino, a comida ou a água de hoje.$t$,
    'dani.onde_doi', $t$Onde está doendo? Me diga a região (joelho, ombro, lombar, tornozelo...) para eu tirar os exercícios dela. Enquanto isso, não treine por cima da dor.$t$);
  k text;
  r toada.textos_fixos%ROWTYPE;
BEGIN
  FOR k IN SELECT jsonb_object_keys(aprovados) LOOP
    -- Já publicado com o texto aprovado: nada a fazer (o arquivo pode rodar de novo).
    CONTINUE WHEN EXISTS (SELECT 1 FROM toada.textos_fixos WHERE chave = k AND faixa = 'todas' AND estado = 'publicada'
                            AND texto = aprovados ->> k);
    SELECT * INTO r FROM toada.textos_fixos WHERE chave = k AND faixa = 'todas' AND estado = 'rascunho' FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'publicar_textos_dani: % sem rascunho para publicar', k; END IF;
    IF r.texto IS DISTINCT FROM aprovados ->> k THEN
      RAISE EXCEPTION 'publicar_textos_dani: o rascunho de % mudou depois da aprovação do Jean; nada foi publicado', k;
    END IF;
    UPDATE toada.textos_fixos SET estado = 'publicada', publicado_em = now() WHERE id = r.id;
    INSERT INTO toada.admin_registro (evento, detalhe)
    VALUES ('texto_publicado', jsonb_build_object('chave', k, 'versao', r.versao, 'aprovado_por', 'Jean',
                                                  'aprovado_em', '2026-12-09', 'por', 'sql/034 (DEC-194)'));
  END LOOP;
END $$;
