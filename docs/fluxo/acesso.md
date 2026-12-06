# O pedido de acesso: gratuito e só por convite

Escrito em 05/12/2026 (DEC-150). Sem visual (ver [LEIA-ME.md](LEIA-ME.md)). O Toada é gratuito e só por convite: quem
quer usar pede pelo site, o Jean aceita ou recusa no administrador, e quem é aceito entra pelo caminho que já existe
(o e-mail, o código e o Começo de [entrada.md](entrada.md)). Os nomes dos dados entram em [dados.md](dados.md), as
telas em [arvore.md](arvore.md) e [administrador.md](administrador.md), e os workflows em
[arquitetura.md](arquitetura.md). O site em si (o que ele diz e a ordem das páginas) tem o fluxo dele no PR do site
(DEC-151).

## Quem usa e o que precisa resolver

| Quem | O que precisa | Onde é o lugar natural |
| --- | --- | --- |
| A pessoa que chega pelo site (14 anos ou mais) | Pedir para usar, sem criar conta nem responder nada além do mínimo, e saber o que acontece depois | O site, na ação principal "Pedir para entrar" |
| O Jean | Ver os pedidos confirmados e aceitar ou recusar cada um, rápido, sem ver nada além do e-mail e da data | O administrador: um número em "Espera por você" no Hoje e a lista "Pedidos de acesso" (AQ) |
| A pessoa aceita | Entrar sem refazer o pedido, pelo caminho de sempre | O e-mail de aceite, que abre o passo 1 do app com "Começar" |

## O fluxo, passo a passo

```mermaid
flowchart TD
    S["Site<br/>'Pedir para entrar'"] --> P["Pedido<br/>(o e-mail e 'Tenho 14 anos ou mais')"]
    P -->|"'Pedir para entrar'"| M["'Mandamos um e-mail para confirmar o pedido'"]
    M --> E1["E-mail: 'Confirmar o pedido'<br/>(vale 24 horas, Q-207)"]
    E1 --> PC["Site: a página de confirmação<br/>'Confirmar o pedido'"]
    PC --> C["'Pedido confirmado. Você recebe um e-mail quando ele for aceito.'"]
    C --> AH["Administrador: Hoje<br/>'Espera por você': N pedidos de acesso"]
    AH --> AQ["Pedidos de acesso (AQ)<br/>do mais antigo para o mais novo"]
    AQ -->|"'Aceitar'"| OK["E-mail de aceite<br/>'Começar' abre o app"]
    AQ -->|"'Recusar'"| NO["E-mail curto, sem motivo<br/>(Q-208)"]
    OK --> A1["App, passo 1: 'Começar'"]
    A1 --> CO["Começo (entrada.md)<br/>passo 15: o e-mail aceito recebe o código"]
```

### A pessoa: pedir (no site)

| # | O que a pessoa vê | O que ela faz | Dado | Toques |
| --- | --- | --- | --- | --- |
| 1 | O site (o que o Toada é, para quem, como funciona) | "Pedir para entrar" | — | 1 |
| 2 | O pedido: o e-mail; a caixa "Tenho 14 anos ou mais" (Q-209); em poucas linhas, para que o e-mail é usado (só para responder o pedido e, aceito, para entrar), por quanto tempo fica guardado, e o link da Política | Escreve o e-mail, marca a caixa, "Pedir para entrar" | `pedido_acesso` | 3 |
| 3 | "Mandamos um e-mail para confirmar o pedido." Com o e-mail escrito, "Não chegou? Mandar de novo" e "Trocar o e-mail" | Abre o e-mail (fora do site) | — | 0 |
| 4 | O e-mail: quem pediu (o próprio e-mail), o que é o Toada em uma frase e "Confirmar o pedido" (vale 24 horas). Se não foi a pessoa, é só ignorar | "Confirmar o pedido" (abre a página de confirmação do site) | — | 1 |
| 5 | A página de confirmação, com o e-mail escrito e "Confirmar o pedido". **Abrir o link não confirma nada:** o antivírus do e-mail abre links sozinho, e só o toque no botão confirma ([site.md](../pesquisa/site.md), seção 2) | "Confirmar o pedido" | — | 1 |
| 6 | "Pedido confirmado. Você recebe um e-mail quando ele for aceito." Nenhuma promessa de prazo | — | — | 0 |

**6 toques** do site até o pedido confirmado (1 no site, 3 no pedido, 1 no e-mail, 1 na página de confirmação).

**A resposta é sempre a mesma** no passo 3, para qualquer e-mail: nem o site nem a resposta dizem se o e-mail já pediu,
já foi aceito ou já tem conta (como a DEC-147 no administrador). O que muda é **o e-mail** que chega:

- **E-mail novo:** o e-mail de "Confirmar o pedido".
- **Link vencido** (mais de 24 horas): a página de confirmação diz "Este link venceu. Peça para entrar de novo.", com
  "Pedir para entrar".
- **Já pediu e ainda espera:** o mesmo e-mail de confirmação; confirmar de novo não cria outro pedido.
- **Já aceito, sem conta:** o e-mail de aceite de novo ("Começar").
- **Já tem conta:** um e-mail que diz que a conta existe e leva a "Já tenho conta".
- **Recusado há menos de 30 dias:** nenhum e-mail (Q-208); a resposta da tela é a mesma.

**Limites** (os mesmos da entrada do app, DEC-126 e DEC-129): até 5 e-mails por hora para o mesmo endereço e o limite
da rede da DEC-129 ("Muitos pedidos desta rede agora. Espere alguns minutos e tente de novo."). A resposta sai **antes** do e-mail
(como no "Esqueci a senha" do administrador, DEC-147): o e-mail que não sai volta o pedido a como estava, a falha vai
para o administrador (DEC-018), e a pessoa usa "Não chegou? Mandar de novo".

**Menos de 14 anos:** sem a caixa marcada, o pedido não segue e diz que o Toada é a partir de 14 anos; nada é guardado
(como o passo 2 do Começo, DEC-012). De 14 a 17, o pedido é igual ao de qualquer pessoa: o modo de 14 a 17 e o
responsável continuam no Começo, depois do aceite (DEC-035).

### O Jean: aceitar ou recusar (no administrador)

| # | O que o Jean vê | O que ele faz | Toques |
| --- | --- | --- | --- |
| 1 | Hoje do administrador, em "Espera por você": "N pedidos de acesso" (só os confirmados) | Toca no item | 1 |
| 2 | Pedidos de acesso (AQ): cada pedido com o e-mail e quando foi confirmado, do mais antigo para o mais novo, e as duas ações rápidas do item | "Aceitar" ou "Recusar" | 1 |
| 3 | "Recusar" pede confirmação, nível 2 (uma janela que diz o que acontece: o e-mail curto e os 30 dias, Q-208). "Aceitar" é nível 1: a ação diz o que faz ("manda o e-mail de aceite") | "Recusar" de novo, na janela | 0 a 1 |

**2 toques para aceitar** (3 para recusar) a partir do Hoje. Se o e-mail do aceite não sai, o pedido volta à lista e
os Pedidos de acesso dizem "Não deu para mandar o e-mail de aceite. Tente de novo em alguns minutos."; se o da recusa
não sai, o pedido fica recusado (o e-mail já saiu do banco) e a falha vai para o Hoje. O pedido aceito ou recusado sai da lista e entra no
registro do administrador (quem, quando, aceito ou recusado; o e-mail só como resumo, DEC-147). Sem filtro, busca nem
paginação na primeira versão: a lista é curta, e o Hoje já diz quantos são.

**O que o Jean não vê:** nada além do e-mail e da data. O pedido não tem nome, idade, objetivo nem "como soube".

### A pessoa aceita: entrar (no app)

| # | O que a pessoa vê | O que ela faz | Toques |
| --- | --- | --- | --- |
| 1 | O e-mail de aceite: "Seu acesso ao Toada foi liberado", o que fazer agora (o Começo leva uns 2 minutos) e "Começar" (vale 90 dias, Q-208) | "Começar" | 1 |
| 2 | O passo 1 do app, com "Começar" | "Começar" | 1 |
| 3 | O Começo inteiro ([entrada.md](entrada.md)); no passo 15, o mesmo e-mail do pedido recebe o código | — | os do Começo |

O link do e-mail não leva nome, e-mail nem código: só abre o passo 1 do app com "Começar" como ação principal. **Quem
decide é o servidor:** no passo 15, o workflow 10 só manda o código de conta nova a um e-mail aceito. O e-mail sem
aceite recebe, na tela, "Este e-mail ainda não tem acesso ao Toada. Peça para entrar pelo site.", com "Pedir para
entrar" (como "Não achamos uma conta com esse e-mail" da DEC-126, que já diz se há conta).

**O passo 1 do app sem o link do aceite** (quem abre o app direto): a ação principal é "Pedir para entrar" (abre o
pedido no site), com "Já fui aceito" (segue para o passo 2, como "Começar") e "Já tenho conta".

## O que fica guardado e por quanto tempo

| O quê | Quanto tempo | Por quê |
| --- | --- | --- |
| O pedido não confirmado (o e-mail e o resumo do link) | 24 horas | Só para confirmar (Q-207) |
| O pedido confirmado, esperando o Jean | Até a resposta | O Jean precisa ver |
| O pedido aceito, sem conta | 90 dias depois do aceite (Q-208) | Para entrar sem pedir de novo |
| O pedido aceito, com conta | Sai quando a conta é criada (a conta guarda só "aceita em" a data) | A conta já é o registro |
| O pedido recusado | 30 dias, só como resumo do e-mail (Q-208) | Para não receber o mesmo pedido de novo na hora |
| O registro do administrador (aceito, recusado) | 12 meses, sem o e-mail | Como o resto do registro (DEC-147) |

O pedido coleta um dado pessoal (o e-mail), por isso a **Política de Privacidade** diz o que é guardado, para quê e
por quanto tempo antes do site ir ao ar (tarefa do Jean, como a dos outros textos jurídicos, DEC-036).

## Os workflows e os dados

- **16 - Conta - Pedir acesso** (novo, faixa 10 da DEC-030): `POST /acesso/pedir` { email, tem_14 } e
  `POST /acesso/confirmar` { codigo, confirmar }, chamados pelo site; o limite da rede da DEC-129; não guarda execução.
- **10 - Conta - Entrar:** o código de conta nova só vai a um e-mail aceito (`motivo: 'sem_acesso'`); a conta nasce
  com a data do aceite, e o pedido sai.
- **76 - Admin - Telas e ações:** a contagem no Hoje, a lista AQ, "Aceitar" e "Recusar" (com o e-mail pelo Resend,
  como os outros).
- **02 - Sistema - Limpeza diária:** apaga o que passou dos prazos da tabela acima.
- **Dados:** `pedido_acesso` em [dados.md](dados.md), seção 13.

## Questões abertas para o Jean

- **Q-207** Confirmar o e-mail do pedido. **Sugestão:** sim, um link que vale 24 horas e abre a página com o botão
  "Confirmar o pedido"; só o confirmado aparece ao Jean. Até a resposta, fica assim.
- **Q-208** A recusa e o prazo do aceite. **Sugestão:** a recusa manda um e-mail curto, sem motivo, e a pessoa pode
  pedir de novo depois de 30 dias; o aceite vale 90 dias para criar a conta. Até a resposta, fica assim.
- **Q-209** A idade no pedido. **Sugestão:** só a caixa "Tenho 14 anos ou mais"; a data de nascimento fica no Começo.
  Até a resposta, fica assim.
