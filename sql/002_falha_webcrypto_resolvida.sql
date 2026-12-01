-- 002_falha_webcrypto_resolvida.sql — Marca como resolvida a falha da prova do GitHub não conferida (DEC-108).
--
-- O que é: no primeiro deploy, o workflow 00 aplicou o SQL só com o token de publicação, porque o Code node do n8n
--   2.40.5 não tinha o crypto, e registrou a falha aberta "prova_nao_conferida:sem_webcrypto" (00 › "Conferir
--   origem"). Com a variável NODE_FUNCTION_ALLOW_BUILTIN=crypto no n8n e o "Conferir origem" usando o crypto do Node,
--   a prova volta a ser conferida. Este arquivo marca aquela falha como resolvida.
-- Quem usa: a área do administrador (a falha some das abertas). Se a prova voltar a não ser conferida, o 00 abre uma
--   falha nova com o mesmo tipo.
-- Pode rodar de novo: sim. Só mexe na falha aberta daquele tipo; rodando de novo, não acha nada.
-- Não apaga nada: só preenche o resolvida_em.

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '60s';

UPDATE toada.falhas
   SET resolvida_em = now()
 WHERE resolvida_em IS NULL
   AND workflow_nome = '00 - Sistema - Aplicar SQL (GitHub)'
   AND no = 'Conferir origem'
   AND tipo = 'prova_nao_conferida:sem_webcrypto';
