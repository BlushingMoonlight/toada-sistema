# Assinatura e pagamento

> **Saiu pela DEC-150 (05/12/2026):** o Toada é gratuito e só por convite. Este documento fica só como registro do
> desenho antigo; o caminho de hoje está em [acesso.md](acesso.md). As telas V13, R6, AA e AA2 ficam no protótipo, fora do caminho.

Escrito em 19/11/2026. Sem visual (ver [LEIA-ME.md](LEIA-ME.md)). Os nomes dos dados entram em [dados.md](dados.md),
as telas em [arvore.md](arvore.md) e os workflows em [arquitetura.md](arquitetura.md). Entra na **entrega 1**
(DEC-027).

## O que está decidido

- **Assinatura com teste grátis de 7 dias**, tudo liberado no teste (DEC-013).
- **Planos:** R$ 19,90 por mês ou R$ 149,90 por ano (DEC-013). O anual sai a cerca de R$ 12,49 por mês.
- **Cobrança pelo Asaas**, como na RXSync: Pix e cartão recorrente (DEC-014).
- **De 14 a 17 anos, quem paga é o responsável** (contrato com menor), pela área do responsável (DEC-024, DEC-012).
- **Sem página de venda:** o site abre direto no começo do app (DEC-023). Preço e teste aparecem dentro do app, na hora
  certa.
- Teste **sem cartão** (DEC-032); conta pausada guarda os dados **90 dias** (DEC-033); devolução só nos **7 dias de
  arrependimento** (DEC-034); o responsável tem a mesma área **de 14 a 17** (DEC-035).
- Entra na entrega 1 (DEC-027).

## Fatos do Asaas (consulta de 19/11/2026)

- **Assinatura com cartão:** o Asaas gera as cobranças futuras sozinho; o sistema só acompanha a criação e o pagamento
  de cada uma. ([Asaas, assinaturas](https://docs.asaas.com/docs/assinaturas-recorrência);
  [cartão](https://docs.asaas.com/docs/criando-assinatura-com-cartao-de-credito))
- **Pix Automático:** precisa da autorização do pagador, dada no pagamento da primeira cobrança (QR Code de
  autorização). Desde 19/05/2026, o Asaas cria sozinho as cobranças seguintes de uma autorização ativa.
  ([Asaas, Pix Automático](https://docs.asaas.com/docs/automatic-pix);
  [diferença entre Pix Automático e assinatura](https://docs.asaas.com/docs/diferença-entre-pix-automático-e-assinaturas);
  [novidade](https://docs.asaas.com/changelog/pix-automático-cobranças-recorrentes-automatizadas))
- **Avisos do Asaas (webhooks):** `PAYMENT_CREATED`, `PAYMENT_RECEIVED`, `PAYMENT_CONFIRMED`, `PAYMENT_OVERDUE`,
  `PAYMENT_DELETED`, `PAYMENT_REFUNDED`; no Pix Automático, também os eventos da autorização. O Asaas recomenda não
  confiar só na resposta imediata da API para dar um pagamento como feito. ([Asaas, FAQ de assinaturas](https://docs.asaas.com/docs/faq-assinaturas))
- **Tarifas do Asaas para 2026:** não confirmadas nesta sessão. Conferir no painel do Asaas.
- **Na RXSync** (referência, `rxsync-sistema/docs/mapa/financeiro.md`): um workflow cria o cliente e a assinatura e
  manda o link de pagamento; o mesmo workflow recebe os avisos do Asaas, com o token conferido; outro faz a gestão
  diária (atraso, suspensão, reativação, cancelamento).
- **Direito de arrependimento (CDC, art. 49):** numa compra feita fora do estabelecimento (pela internet), a pessoa
  pode desistir em 7 dias e receber tudo de volta (conhecimento consolidado; a aplicação a assinaturas com teste grátis
  é tarefa jurídica do Jean, DEC-036).

## Os estados da assinatura

```mermaid
stateDiagram-v2
    [*] --> Teste: conta criada (de 14 a 17 anos, com o responsável confirmado)
    Teste --> Ativa: pagou no teste ou no fim dele
    Teste --> Pausada: o teste acabou sem pagamento
    Ativa --> Atrasada: cobrança vencida (cartão recusado, Pix não pago)
    Atrasada --> Ativa: pagou
    Atrasada --> Pausada: 7 dias de atraso
    Ativa --> Cancelada: pediu para cancelar
    Cancelada --> Pausada: acabou o período pago
    Pausada --> Ativa: assinou de novo
    Pausada --> Apagada: 90 dias pausada (DEC-033)
    Ativa --> Apagada: excluiu a conta (7 dias para desfazer, DEC-030)
    Pausada --> Apagada: excluiu a conta
```

| Estado | O que a pessoa pode fazer | O que o app mostra |
| --- | --- | --- |
| **Teste** | Tudo | Quantos dias faltam, só a partir do dia 5; "Assinar" em Você › Assinatura a qualquer momento |
| **Ativa** | Tudo | Nada no dia a dia; em Você › Assinatura: o plano, o próximo pagamento e a forma |
| **Atrasada** | Tudo, por até 7 dias | No Hoje, primeiro: o pagamento não passou, com "Pagar agora" ou "Trocar a forma de pagamento" |
| **Cancelada** | Tudo, até o fim do período pago | Em Você › Assinatura: até quando vale e "Voltar a assinar" |
| **Pausada** | Ver tudo, baixar os dados, excluir a conta, assinar de novo. Não registra nada novo e não conversa com a IA; os avisos param | No Hoje: a conta está pausada, o que dá para fazer, "Assinar" e até quando os dados ficam guardados |
| **Apagada** | — | A conta não existe mais |

## O teste de 7 dias

- **Quando começa:** na criação da conta (passo 16 da [entrada.md](entrada.md), DEC-061). De 14 a 17 anos, quando o
  responsável confirma o vínculo, porque antes disso a IA, as fotos e os avisos ficam fechados.
- **Sem cartão no começo** (DEC-032, como na RXSync): a pessoa não paga nada para testar e escolhe o plano no
  fim do teste.
- **Tudo liberado** (DEC-013).
- **Avisos do fim do teste**, dentro dos limites de [ia.md](ia.md):
  - **dia 5:** a IA conta o que a pessoa fez na semana, diz que o teste acaba em 2 dias e mostra os dois planos;
  - **dia 7:** o teste acaba hoje; "Assinar";
  - **dia 8, sem pagamento:** a conta fica pausada e a IA explica o que muda, sem culpa.

  Pelo canal da pessoa (aviso no aparelho ou e-mail, DEC-028). De 14 a 17 anos, o aviso de cobrança vai ao responsável,
  não ao adolescente.

## Assinar (18 anos ou mais)

| # | Onde | O que acontece | Toques |
| --- | --- | --- | --- |
| 1 | Hoje, no fim do teste (ou Você › Assinatura) | "Assinar" | 1 (do Hoje) ou 2 (por Você) |
| 2 | Assinatura | Os dois planos: R$ 19,90 por mês ou R$ 149,90 por ano (cerca de R$ 12,49 por mês). Escolhe um | 1 |
| 3 | Assinatura | A forma: Pix ou cartão. Escolhe uma | 1 |
| 4 | Assinatura | Nome e CPF de quem paga (o Asaas pede o CPF para emitir a cobrança); "Ir para o pagamento" | 2 |
| 5 | Página de pagamento do Asaas | Pix: o código para copiar ou o QR Code (com a autorização do Pix Automático). Cartão: os dados do cartão, digitados **na página do Asaas**, nunca no Toada | fora do app |
| 6 | Hoje | Quando o Asaas confirma, a assinatura fica ativa e a IA agradece em uma frase | 0 |

**Total: 5 toques no Toada** (do Hoje), mais o pagamento no Asaas.

**O que o Toada guarda e o que não guarda:**
- guarda: o plano, o estado, as datas, a forma (Pix ou cartão, sem número), os códigos do cliente e da assinatura no
  Asaas e a lista de pagamentos (data, valor, estado, link do recibo);
- **não guarda** o número do cartão (só passa pelo Asaas) nem o CPF: o CPF vai ao Asaas para criar o cliente, e o
  Toada fica só com o código do cliente.

## De 14 a 17 anos: o responsável paga (DEC-024)

- O adolescente **nunca** vê a tela de pagamento nem digita dados de pagamento.
- **De 14 a 17, igual em toda a faixa (DEC-035):** o responsável já está vinculado desde o começo (o mesmo vínculo e a
  mesma área, aos 17 também). No fim do teste, ele recebe o aviso e assina pela área do responsável (R6, em
  [arvore.md](arvore.md)): escolhe o plano e a forma, digita o nome e o CPF **dele** e paga no Asaas.
- **O teste só começa com o responsável confirmado**, porque antes disso a IA, as fotos e os avisos ficam fechados
  (DEC-035).
- **O que o adolescente vê:** o estado da assinatura (teste, ativa, pausada) e quem paga. Nunca valores de cartão nem
  dados do responsável.
- **Atraso e cancelamento:** os avisos de cobrança vão ao responsável. O adolescente vê só que a conta vai pausar e
  pode pedir ao responsável, num toque, que olhe a assinatura.
- **Aos 18 anos:** a assinatura paga pelo responsável vale até o fim do período pago. Antes de acabar, o app pergunta à
  pessoa se ela quer assumir a assinatura (assinar com os dados dela) e avisa o responsável. Se ninguém assinar, a conta
  fica pausada como qualquer outra.

## Atraso

- O Asaas avisa a cobrança vencida (`PAYMENT_OVERDUE`). A assinatura fica **atrasada**.
- **Por 7 dias, tudo continua funcionando.** No Hoje, primeiro: o pagamento não passou, com "Pagar agora" (abre a
  cobrança no Asaas) e "Trocar a forma de pagamento".
- Um aviso no dia do atraso e outro no dia 5, pelo canal da pessoa, dentro do limite de avisos do dia e sem culpa.
- **No dia 8 sem pagamento,** a conta fica **pausada**. Pagou depois: volta a ficar ativa na hora, sem perder nada.
- O cartão é recusado de novo no ciclo seguinte: o mesmo caminho.

## Cancelar

| # | Onde | O que acontece | Toques |
| --- | --- | --- | --- |
| 1 | Hoje | "Você" | 1 |
| 2 | Você | "Assinatura" | 1 |
| 3 | Assinatura | No fim e separado: "Cancelar assinatura" | 1 |
| 4 | Cancelar | O que acontece: vale até o fim do período pago (a data); depois, a conta fica pausada; os dados ficam guardados por 90 dias (DEC-033); dá para voltar a assinar. Dentro dos 7 dias da primeira cobrança: a devolução do valor inteiro (CDC, art. 49; DEC-034). Uma pergunta opcional: por que está saindo (uma escolha) | 0 a 1 |
| 5 | Cancelar | "Cancelar assinatura" (o Toada cancela no Asaas) | 1 |

**Total: 4 a 5 toques.** Cancelar pela conversa ("quero cancelar") leva direto ao passo 4.

- A IA **não** tenta segurar a pessoa com desconto nem insiste. Ela pode perguntar uma vez o motivo, e só.
- **Plano anual cancelado depois dos 7 dias:** vale até o fim do ano pago, sem devolução proporcional (DEC-034; o texto
  é tarefa jurídica do Jean, Q-006, DEC-036).
- **Dentro dos 7 dias:** a devolução é do valor inteiro, pedida em Você › Assinatura ou pela conversa; o Toada pede a
  devolução ao Asaas, e a conta fica pausada.
- **Excluir a conta** ([jornadas.md](jornadas.md), jornada 9) também cancela a assinatura no Asaas.

## Trocar de plano ou de forma de pagamento

- **Mensal para anual, ou o contrário:** vale a partir do próximo ciclo. Em Você › Assinatura › "Trocar de plano";
  3 toques e a confirmação.
- **Trocar a forma (Pix ou cartão) ou atualizar o cartão:** abre a página do Asaas para a nova forma; o Toada não vê os
  dados.
- **Ver os pagamentos:** em Você › Assinatura, a lista com data, valor, estado e o recibo do Asaas.

## Pausada: o que fica

- A pessoa vê tudo o que já registrou, baixa os dados e pode excluir a conta.
- Não registra nada novo, não conversa com a IA, e a IA não manda avisos (só os e-mails sobre os dados, abaixo).
- **Os dados ficam guardados 90 dias** depois de pausada (DEC-033), com um e-mail 30 dias e outro 7 dias antes
  de apagar. Assinou de novo: volta tudo como estava.
- De 14 a 17 anos, os e-mails vão ao responsável e ao adolescente.

## O que roda por trás

Detalhe em [arquitetura.md](arquitetura.md) (faixa 70–79, DEC-030):

- **70 - Assinatura - Cobrança:** cria o cliente e a assinatura no Asaas, devolve o link de pagamento e recebe os
  avisos do Asaas (com o token do webhook conferido), mudando o estado da assinatura.
- **71 - Assinatura - Rotina diária:** fim do teste, atraso de 7 dias, pausa, avisos do fim do teste e dos dados, e a
  exclusão dos dados depois de 90 dias pausada.
- **O administrador** vê as assinaturas, os testes, os atrasos e a receita ([administrador.md](administrador.md)).

## Questões abertas para o Jean

Todas respondidas:

1. ~~Q-068 Teste sem cartão~~ → sim (DEC-032).
2. ~~Q-069 Conta pausada~~ → 90 dias, com e-mails 30 e 7 dias antes (DEC-033).
3. ~~Q-070 Devolução~~ → só nos 7 dias de arrependimento; o anual vale até o fim, sem devolução proporcional (DEC-034).
4. ~~Q-071 Responsável aos 17~~ → a mesma área de 14 a 16; o vínculo vale de 14 a 17 (DEC-035).
