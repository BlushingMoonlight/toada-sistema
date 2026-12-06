# Incidente de 06/12/2026: o token de deploy mandado ao Resend

O que é: o registro do incidente em que o valor da credencial "Token do deploy (GitHub)" foi mandado à API do Resend
pelos nós de e-mail. Para quem: o Jean e as sessões que mexem nos workflows ou nas credenciais do n8n (DEC-163).
Sem dado de usuário: nenhum e-mail, código ou conteúdo de pessoa aparece aqui.

## O que aconteceu

- **Desde a primeira publicação dos workflows de e-mail:** os nós que chamam o Resend citavam a credencial só pelo nome
  ("Resend (Toada)"), sem o id. Na publicação, o n8n liga um nó sem id à primeira credencial do mesmo tipo
  (Header Auth). No n8n do Toada, essa era a "Token do deploy (GitHub)".
- **06/12/2026, à tarde:**
  - o Jean pediu para entrar pelo site, e o e-mail de confirmação não chegou;
  - o PR toada-sistema#143 (DEC-162) fez a recusa do Resend aparecer em Falhas;
  - às 14h27, a falha do 16 ("Mandar o e-mail") apareceu com HTTP 401, depois de o Jean trocar a chave do Resend;
  - na tela do n8n, o nó estava com a credencial "Token do deploy (GitHub)".

## O que vazou, para onde e quantas vezes

- **O quê:** o valor do `DEPLOY_TOKEN`, o mesmo da credencial "Token do deploy (GitHub)". Ele foi no cabeçalho da
  credencial, `X-Deploy-Token`, e não no `Authorization`; por isso o Resend respondia 401.
- **Para onde:** só para `api.resend.com`, por HTTPS. Os outros serviços não receberam nada. Nenhum nó de outro
  serviço manda com Header Auth (os outros que a usam são Webhooks, que só recebem), então a chave do Resend não saiu
  para fora.
- **Quem pode ter mandado:** todo nó de e-mail ligado à credencial errada, nos workflows:
  - o 02 (limpeza), o 10 (entrar), o 14 (excluir) e o 15 (responsável);
  - o 16 (pedido de acesso), o 75 (entrada do administrador) e o 76 (ações do administrador).

  No 16, a ligação errada foi confirmada na tela do n8n. Nos outros, a ligação vale para todo nó que foi publicado
  sem o id.
- **Quantas vezes:** uma vez por tentativa de e-mail de cada um desses nós. Antes de 06/12, os 4xx do 10, do 15 e do 16
  não iam a Falhas (DEC-162), e as execuções do n8n não ficam guardadas. Uma chamada sem chave válida não se liga a
  nenhuma conta do Resend, então provavelmente também não aparece no painel dele. **A contagem exata não se
  recupera:** Falhas mostra só uma parte, desde a tarde de 06/12.
- **O que o token abre:** sozinho, nada. O workflow 00 (aplicar SQL), o 04 (publicar conhecimento) e o 78 (Amostras)
  pedem o token **e** a prova do GitHub (OIDC) da Action na `main` (DEC-106, DEC-108, DEC-124).

## O que foi feito

1. Toda credencial de todo workflow em `n8n/` passou a ser citada pelo nome **e pelo id** de
   `scripts/credenciais.json` (94 nós em 13 workflows). Na publicação deste PR, o n8n liga cada nó à credencial certa.
2. O `conferir_n8n.mjs` barra:
   - a credencial sem id;
   - o id que não é o da lista;
   - a credencial usada fora do serviço dela: o token de deploy só em Webhook, e a chave do Resend só em
     `api.resend.com`.

   A regra pega o 16 de antes, sem o id, e também o caso do token ligado ao nó do Resend.
3. A publicação compara a credencial pelo nome e pelo id, e por isso republica o nó que ficou com o id errado.
4. A chave do Resend foi trocada pelo Jean em 06/12 (antes das 14h27).
5. O `DEPLOY_TOKEN` **não foi trocado**: o Jean aceitou o risco em 06/12/2026 (DEC-163). O token foi só para
   `api.resend.com`, por HTTPS; o Resend o recusou; e, sozinho, ele não abre nada (o 00, o 04 e o 78 também exigem a
   prova do GitHub). Se ele aparecer em outro lugar, é trocado.
6. Depois do Merge do toada-sistema#144 e da publicação, o pedido de acesso foi testado de ponta a ponta pelo Jean
   (06/12, à noite): o e-mail saiu, e a falha antiga do 16 (HTTP 401, 14h22 e 14h27) foi marcada como resolvida.

## O que conferir de novo

- Que o n8n do Toada tem só as 3 credenciais de `scripts/credenciais.json` (pelo conector "n8n Toada" ou pela tela).
- Que só existe uma credencial Postgres no n8n do Toada, a "Banco do Toada". Os nós do Postgres também iam sem id e
  ficaram ligados à primeira credencial do tipo; com uma só, a ligação estava certa. Agora todos levam o id.
