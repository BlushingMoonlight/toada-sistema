# Área do administrador

Escrito em 19/11/2026. Atualizado em 20/11/2026 (frente profissional) e em 30/11/2026 (o servidor que cai: o n8n e o banco no Dokploy, DEC-096) e em 01/12/2026 (o banco do app no mesmo Postgres, DEC-110). Sem visual (ver [LEIA-ME.md](LEIA-ME.md)). É
a área **só do Jean**, no jeito da Central da RXSync (DEC-025). Entra na **entrega 1** (DEC-027). Os nomes dos dados
entram em [dados.md](dados.md) e os workflows em [arquitetura.md](arquitetura.md).

## Para que serve

Cuidar do Toada sem ver a vida de ninguém: as pessoas e os pedidos de acesso (o Toada é gratuito e só por convite,
DEC-150), quanto a IA custa, o que falhou nos
workflows, quantos alertas de segurança aconteceram, os textos fixos de segurança, os protocolos da base técnica
(DEC-051) e a chave do Modo profissional (DEC-052). É o **único lugar dos avisos de
falha** (DEC-018): nada vai por e-mail, Telegram ou aviso no aparelho.

## O que nunca entra aqui

- **Nenhum conteúdo de saúde:** conversa com a IA, refeições, fotos, peso, medidas, gordura, bioimpedância, exames,
  triagem, condições de saúde, gravidez, ciclo menstrual, lesões, sono, memória da IA. Nem de uma pessoa, nem somado
  por pessoa.
- **Nenhum plano de pessoa real nas Amostras dos protocolos:** as amostras saem só dos cenários de personas
  inventadas de `cenarios.md` (DEC-067).
- **Alertas de segurança só em número, somados** (por tipo e por semana), nunca ligados a uma pessoa.
- **Nenhum dado de pagamento:** o Toada não cobra (DEC-150).
- Nada de SQL livre, credenciais, conteúdo das execuções do n8n, ligar ou desligar workflow.

## Entrada e segurança

O mesmo esquema da Central da RXSync:

- **Quem entra:** só o e-mail do Jean, que fica num segredo do GitHub (`ADMIN_EMAIL`), fora do código: a Action
  "Publicar no banco e no n8n" grava o valor no banco, e trocar o e-mail é trocar o segredo e rodar a Action (DEC-146).
- **A primeira senha:** sem senha gravada, um código vai ao e-mail do administrador e, com ele, a tela pede a senha
  nova; "Esqueci a senha" é o mesmo caminho (DEC-146). O primeiro acesso é pelo link "Primeiro acesso ou esqueci a
  senha", e "Entrar" sem senha gravada responde "não confere", como qualquer erro (DEC-148).
- **Dois fatores:** senha (no mínimo 12 caracteres) e um código de 6 dígitos mandado ao e-mail do Jean, que vale 10
  minutos e uma vez só.
- **Lembrar o aparelho:** depois da primeira entrada, o aparelho é lembrado (30 dias sem uso, 90 dias no máximo).
- **Sessão:** 8 horas no máximo e 30 minutos sem uso; lista de aparelhos, "encerrar" um e "Sair de todos".
- **Bloqueio:** 5 tentativas erradas do mesmo lugar em 15 minutos bloqueiam por 15 minutos.
- **Registro (12 meses):** cada entrada, tentativa errada, bloqueio, ação e mudança (antes e depois). Nunca senha,
  código ou segredo.
- **Níveis de confirmação** (como na RXSync): 0 com "Desfazer"; 1 "Salvar"; 2 uma janela que diz o que acontece;
  3 digitar o nome da pessoa ou da coisa.
- **Onde fica:** um endereço próprio dentro do site do Toada, que não aparece em lugar nenhum do app. O site é
  público, mas tudo o que a área mostra vem do servidor, só com a sessão do Jean.

### A entrada, passo a passo (DEC-146)

Três telas antes do Hoje do administrador. Nenhuma diz se um e-mail é ou não o do administrador: a resposta é a mesma
para qualquer e-mail, e só o e-mail certo recebe o código.

1. **Entrar:** e-mail e senha, e "Continuar" (num aparelho novo) ou "Entrar" (num aparelho lembrado).
   - Certo, num aparelho lembrado: entra direto no Hoje (0 toques a mais). O aparelho lembrado já sabe o e-mail, e a
     tela pede só a senha, com "Entrar" e "Esquecer este aparelho".
   - Certo, num aparelho novo: o código vai ao e-mail, preso a esta entrada (só vale para quem acertou a senha, por
     30 minutos), e a tela seguinte é "O código" (DEC-147).
   - Errado: "E-mail ou senha não conferem", com quantas tentativas faltam antes do bloqueio.
   - A 5ª errada do mesmo lugar em 15 minutos: a entrada fica bloqueada por 15 minutos, com a hora em que volta.
   - Embaixo, "Primeiro acesso ou esqueci a senha".
2. **O código:** os 6 números do e-mail (10 minutos, uma vez só), "Lembrar este aparelho" (marcado ou não) e
   "Entrar". "Reenviar código" manda outro (vale o último), até 5 códigos por hora, como na entrada do app
   (DEC-126); a senha nova tem a sua própria conta. Código errado conta como tentativa errada, no mesmo bloqueio da
   senha. "Lembrar este aparelho" vem marcado, como no protótipo aprovado (DEC-147).
3. **Criar a senha** (o primeiro acesso, sem senha gravada, e o "Esqueci a senha"): o e-mail e "Mandar o código";
   depois, na mesma tela, o código, a senha nova (no mínimo 12 caracteres) e "Criar a senha". "Mandar o código"
   responde igual para qualquer e-mail, antes de mandar, e só o e-mail certo recebe o código. Feito: a senha antiga
   (se havia) deixa de valer, as sessões e os aparelhos lembrados saem, e a tela volta para "Entrar". 20 códigos
   errados da senha nova em 24 horas fecham a senha nova até o dia seguinte (DEC-149).

| O que | Toques |
| --- | --- |
| Entrar num aparelho lembrado | 2 (a senha e "Entrar") |
| Entrar num aparelho novo | 5 (e-mail, senha, "Continuar", o código, "Entrar") |
| Primeiro acesso ou esqueci a senha | 6, mais a entrada (o link, o e-mail, "Mandar o código", o código, a senha nova, "Criar a senha") |

**O que fica guardado** ([dados.md](dados.md), seção 14): o e-mail do administrador (vem do segredo `ADMIN_EMAIL`), a
senha só como resumo que não se desfaz (bcrypt), os códigos só como resumo e por 1 dia, as sessões e os aparelhos
lembrados só como resumo do token, o lugar das tentativas só como resumo com segredo, e o registro (12 meses) com cada
entrada, tentativa errada, bloqueio, código pedido, senha criada e e-mail trocado, sem senha, código nem e-mail.

## A árvore

```mermaid
flowchart TD
    AE["Entrada<br/>(senha, código, lembrar o aparelho)"] --> AH
    AH["Hoje do administrador"]
    AP["Pessoas"]
    AQ["Pedidos de acesso<br/>(DEC-150)"]
    AI["Custo de IA"]
    AF["Falhas"]
    AS["Segurança das pessoas<br/>(só números)"]
    AT["Textos fixos"]
    AR["Protocolos<br/>(DEC-051)"]
    AG["Relógios<br/>(Polar e Zepp)"]
    AY["Sistema"]

    AH --- AP
    AH --- AQ
    AH --- AI
    AH --- AF
    AH --- AS
    AH --- AT
    AH --- AR
    AH --- AG
    AH --- AY

    AP --> AP2["Ficha da pessoa"]
    AI --> AI2["Por pessoa"]
    AF --> AF2["Falha"]
    AT --> AT2["Texto e versões"]
    AR --> AR2["Protocolo<br/>(texto, versões e Amostras)"]
    AG --> AG2["Um fabricante<br/>(Polar ou Zepp)"]
    AY --> AY2["Entrada e aparelhos"]
    AY --> AY3["Chaves<br/>(com o Modo profissional, DEC-052)"]
```

### Hoje do administrador — 0 toques

- **Para que serve:** ver em segundos se precisa fazer algo.
- **Ação principal:** abrir a primeira coisa que espera o Jean.
- **O que mostra, nesta ordem:**
  1. **se o servidor não respondeu**, isso vem antes de tudo: "O servidor não respondeu às HH:MM", com a última vez que
     respondeu (ver "Falhas", abaixo);
  2. **as rotinas:** a última cópia diária do n8n e a última rodada de cada rotina (avisos, ajuste da semana,
     custo de IA, limpeza), com destaque quando uma atrasa **mais de 26 horas**;
  3. o que espera o Jean: falhas abertas (DEC-018), os pedidos de acesso confirmados ("N pedidos de acesso",
     [acesso.md](acesso.md)), versão de texto fixo esperando
     publicação, protocolo com a revisão anual vencendo nos próximos 30 dias (DEC-058), um relógio com problema (o
     webhook da Polar desligado, entregas falhando, o limite de uso perto do fim; seção "Relógios");
  4. os números do dia: pessoas ativas na semana, contas novas na semana, pausadas;
  5. o mês: pedidos de acesso aceitos e recusados, contas criadas, **custo de IA** (o total e a média por pessoa ativa);
  6. alertas de segurança da semana, em número (sem pessoa);
  7. o Modo profissional: ligado ou desligado (DEC-052).

### Pessoas — 1 toque

- **Para que serve:** achar uma pessoa e cuidar da conta dela.
- **Ação principal:** buscar pelo e-mail.
- **Filtros:** ativas, pausadas, sendo excluídas, de 14 a 17 anos.
- **Ficha da pessoa (2 toques):**
  - **conta:** e-mail, nome, faixa etária (não a data), data da conta, último uso, se o app está instalado e os avisos
    ligados;
  - **acesso:** quando o pedido foi aceito (DEC-150);
  - **uso:** dias com uso na semana e no mês, quantos registros por tipo (só a contagem: refeições, água, treinos,
    pesagens), quantas mensagens com a IA;
  - **custo de IA da pessoa no mês;**
  - **ações (até 3 à vista, o resto em "Mais"):** mandar os dados da pessoa ao e-mail dela (nível 1); pausar ou
    reativar o acesso (nível 2, com o motivo); e, em "Mais", no fim e separado, excluir a conta a pedido da pessoa
    (nível 3).
  - **pausar (DEC-090, sem a cobrança, DEC-150):** a conta fica só para ver: ver tudo, baixar os dados e excluir a
    conta continuam; registrar, conversar e os avisos param. A pessoa recebe um e-mail que diz o que mudou;
    "Reativar o acesso" devolve a conta ao estado de antes. A pausa não apaga nada. Só a conta ativa pausa; de 14 a 17
    sem vínculo confirmado, reativar volta a esperar o responsável (DEC-157). De 14 a 17, cada responsável com o
    vínculo confirmado também recebe o aviso da pausa e da volta, sem o motivo (DEC-160).
- A ficha **não** mostra nada de saúde, nem a conversa, nem os alertas de segurança da pessoa.

### Pedidos de acesso (AQ) — 1 toque

- **Para que serve:** aceitar ou recusar quem pediu para entrar (DEC-150; o fluxo inteiro em [acesso.md](acesso.md)).
- **Ação principal:** nenhuma única; cada pedido tem as duas ações rápidas, "Aceitar" e "Recusar".
- **O que mostra:** os pedidos confirmados, do mais antigo para o mais novo, cada um só com o e-mail e quando foi
  confirmado. Sem nome, idade nem objetivo (o pedido não pede).
- **Aceitar** (nível 1): a ação diz o que faz ("manda o e-mail de aceite"); o pedido sai da lista.
- **Recusar** (nível 2): uma janela diz o que acontece (o e-mail curto, sem motivo, e os 30 dias para pedir de novo,
  DEC-153); o pedido sai da lista.
- Os dois entram no registro (quem, quando, aceito ou recusado; o e-mail só como resumo).
- **Vazio:** "Nenhum pedido esperando."

### Custo de IA — 1 toque

- **Para que serve:** ver quanto a IA custa, por função e por pessoa ([tecnico.md](../pesquisa/tecnico.md), seção 8),
  agora que o Toada é gratuito (DEC-150).
- **Ação principal:** abrir as pessoas que mais gastam.
- **O que mostra:** o total do mês em dólar e em real; por função (conversa, fotos,
  resumo da semana, avisos e, na entrega 4, a leitura de laudos de exame e de relatórios de bioimpedância e o retorno
  do mês, DEC-065 e DEC-066); por modelo; a média por pessoa ativa; a evolução por semana.
- **Por pessoa (2 toques):** as que mais gastaram no mês, com o número de fotos e de mensagens (só a contagem).
- **O cache do mês:** quantos tokens vieram do cache, quantos foram escritos nele e quantos entraram sem cache, só a
  soma (DEC-178, DEC-186). É o jeito de ver que o cache está funcionando.
- **Preço por milhão de tokens** de cada modelo (entrada, leitura do cache, escrita no cache e saída): um ajuste que o
  Jean muda quando a Anthropic muda o preço (nível 2). A conta usa os tokens que a Anthropic devolve em cada resposta
  (a entrada, a leitura e a escrita no cache e a saída vêm separadas), com o preço do dia (DEC-157, DEC-186); sem o
  preço da leitura ou da escrita, vale o da entrada.
- **O dólar em real:** outro ajuste do Jean (nível 2); sem ele, o custo aparece só em dólar.

### Falhas — 1 toque

- **Para que serve:** o único lugar dos avisos de falha (DEC-018).
- **Ação principal:** abrir a falha mais recente sem resolver.
- **O que mostra:** cada falha com o workflow (pelo número), o tipo do erro, quando aconteceu e quantas vezes repetiu.
  Nunca o conteúdo da execução (pode ter dado de saúde).
- **Falha (2 toques):** o detalhe técnico sem dado pessoal e "Marcar como resolvida" (nível 0, com "Desfazer").
- **Quando o próprio servidor cai** (o n8n ou o Postgres, que guarda o banco dele e o do app, no Dokploy; DEC-110): a
  área não consegue pedir nada ao servidor, então não daria para mostrar a pior falha. Por isso:
  - a página do administrador é estática (no GitHub Pages, como o app) e, ao abrir, **tenta falar com o servidor**.
    Sem resposta, ela mostra primeiro, no Hoje: "O servidor não respondeu às HH:MM", com a última vez que respondeu,
    guardada no próprio aparelho;
  - as rotinas com mais de 26 horas sem rodar aparecem em destaque no Hoje (item 2 acima), mesmo quando o servidor
    responde: é o sinal de que algo parou sem dar erro;
  - continua sem e-mail e sem Telegram (DEC-018): o aviso aparece quando o Jean abre a área.

### Segurança das pessoas — 1 toque

- **Para que serve:** ver se as regras de segurança estão funcionando, sem ver ninguém.
- **Ação principal:** nenhuma; é só leitura.
- **O que mostra:** por semana, quantos alertas de cada tipo ([ia.md](ia.md), seção 7): dor no peito, triagem com
  cuidado, lesão, sinais de transtorno alimentar, gravidez, adolescente pedindo perda de peso, palavras de risco e os
  sinais novos da frente profissional: energia disponível baixa (DEC-055), valor crítico de exame (DEC-065, entrega 4),
  suplemento acima do teto (DEC-056) e IMC por idade abaixo do corte, de 14 a 17 (DEC-066); e, com os relógios, os
  padrões de risco (SpO2 baixa repetida, FC de repouso alta, ritmo irregular indicado pelo relógio, DEC-082). Quantos estão ativos. **Sem nome, sem e-mail, sem conteúdo.** Números abaixo de 5 aparecem como "menos de 5", para
  ninguém ser identificado.

### Textos fixos — 1 toque

- **Para que serve:** cuidar das mensagens de segurança e da lista de palavras de risco, que são texto fixo e não são
  geradas pela IA (DEC-011).
- **Ação principal:** abrir um texto.
- **Os textos novos da frente profissional** (rascunho para o Jean, como a seção 7 de `voz.md`):
  - os textos por marcador de exame: o que mede, o que mexe nele, a faixa do laudo e o profissional, um por marcador,
    sem "você tem" (DEC-065, entrega 4);
  - o valor crítico de exame: procurar o médico na hora; revisado por um médico (DEC-058, DEC-065, entrega 4);
  - a B12 para vegetarianos e veganos, revisado pelo CRN (DEC-064);
  - a gestação e os micronutrientes: o pré-natal cuida de ferro, ácido fólico e cálcio, sem número (DEC-054, DEC-064);
  - o suplemento acima do teto (DEC-056);
  - a energia disponível baixa (DEC-055);
  - a mensagem do passo "Antes do déficit" do começo (DEC-061) e a resposta fixa de suplementos de 14 a 17 (DEC-056).
- **Texto e versões (2 toques):** a versão em uso, as anteriores (com data) e "Nova versão". A versão nova fica como
  **rascunho** até "Publicar" (nível 3); quem revisa o texto antes de publicar é a tarefa Q-016 (e, nos textos acima, o
  CRN ou o médico, DEC-058). Publicar grava no registro quem e quando.

### Protocolos — 1 toque

- **Para que serve:** ver o que a base técnica de `conhecimento/` diz e o que vale hoje, sem abrir o GitHub (DEC-051).
  A área **só mostra**: aprovar é feito no GitHub, num PR que muda o `estado` do protocolo e assina o cabeçalho
  (`aprovado_por`, `aprovado_em`). Quem assina o quê está na DEC-058 (o CREF no treino e no catálogo; o CRN na
  nutrição).
- **Ação principal:** abrir um protocolo.
- **O que mostra, nesta ordem:**
  1. a lista por área (nutrição, treino, com o catálogo de exercícios, micronutrientes, medidas e exames);
  2. em cada protocolo: o estado (rascunho, em revisão, aprovado), a versão em uso, quem aprovou (nome, CRN ou CREF)
     e quando, e a data da próxima revisão anual (DEC-058);
  3. quantos itens do Modo profissional o protocolo libera, quando aprovado (DEC-052).
- **Protocolo (2 toques):**
  - o texto da versão em uso, com as regras, os números e as fontes;
  - o histórico de versões, com o estado, quem aprovou e quando; um rascunho fica guardado e aparece aqui, mas não vale
    para o motor nem para a Dani (DEC-053);
  - **"Amostras":** os planos gerados para os cenários de `cenarios.md` com esta versão (metas, ideias do dia, treino
    da semana, alertas), e se cada cenário passou no teste, para o profissional auditar antes de assinar (DEC-067).
    Nunca de pessoas reais.
- **Dados:** `protocolo`, `trecho_protocolo` e `amostra_plano`, gravados pelos workflows 04 e 78
  ([arquitetura.md](arquitetura.md)).

### Relógios — 1 toque (DEC-084, DEC-086)

- **Para que serve:** saber se a Polar e a Zepp estão entregando, sem ver o dado de ninguém.
- **Ação principal:** abrir o fabricante com problema (ou a Polar, se tudo estiver bem).
- **O que mostra, por fabricante** (a Polar desde a entrega 3; a Zepp só na entrega 6):
  1. **o estado da ligação:** o cliente da API ativo; na Polar, o webhook ativo ou desligado (ela desliga sozinha
     depois de 7 dias de falha) e a última entrega recebida;
  2. **as entregas:** quantas chegaram nas últimas 24 horas e na semana, quantas falharam e por quê (assinatura do
     webhook errada, token vencido, erro do fabricante), quantas a conferência diária (49) achou que o webhook perdeu;
  3. **o limite de uso:** o uso e o limite da Polar nos últimos 15 minutos e 24 horas, que crescem com o número de
     pessoas conectadas (500 + 20 por pessoa a cada 15 minutos; 5.000 + 100 por pessoa a cada 24 horas);
  4. **as conexões, em número:** pessoas conectadas, novas na semana, desconectadas na semana (e quantas escolheram
     apagar os dados), autorizações que vencem nos próximos 30 dias;
  5. **os pedidos de desconexão** que ainda não foram até o fim (a revogação no fabricante falhou): é o que o acordo
     da Polar mais cobra (seção 3.3).
- **Um fabricante (2 toques):**
  - o histórico das entregas e das falhas;
  - "Religar o webhook" (nível 1, com registro), quando a Polar o desligou;
  - "Tentar de novo as desconexões pendentes" (nível 1).
- **Nunca:** nome, e-mail, token, treino, sono, ECG ou qualquer dado de saúde. Números abaixo de 5 aparecem como "menos
  de 5". As falhas dos workflows 43 e 45 a 49 também aparecem em Falhas (DEC-018).

### Sistema — 1 toque

- **Entrada e aparelhos (2 toques):** os aparelhos lembrados, as sessões, "Sair de todos" e o registro.
- **Chaves (2 toques):** liga e desliga, com nível 2 e registro. Por exemplo: desligar a foto do prato numa emergência de custo (o app explica que a foto está indisponível e oferece a
  busca e o código de barras).
- **A chave Modo profissional (DEC-052):** começa desligada e só o Jean liga. Ligar e desligar são de **nível 3**
  (digitar "Modo profissional"), com registro (quem e quando, `modo_profissional`).
  - Antes de confirmar, a área mostra **quantos itens têm protocolo aprovado** (e vão aparecer) e **quais ficam
    escondidos** por falta de aprovação, cada um com o protocolo que falta. Ex.: "plano de refeições com
    substituições: falta o protocolo de equivalentes".
  - Com a chave ligada, cada item só aparece quando o protocolo dele está `aprovado` (DEC-052). Os limites fixos e as
    regras de 14 a 17 continuam por cima (DEC-051).
  - Desligar devolve todos às regras de fora do Modo profissional (ideias por grupos, sem dose, sem miligramas), na
    próxima vez que o app abrir, com uma mensagem da Dani explicando a troca (DEC-068).
- O estado dos workflows (o resumo também está no Hoje): a última execução de cada rotina (cópia do n8n, avisos, ajuste da
  semana).

## Toques

| O que | Toques do Hoje do administrador |
| --- | --- |
| Ver se há falha nova | 0 (está no Hoje) |
| Ver se o servidor caiu | 0 (é a primeira coisa do Hoje quando não responde) |
| Ver se uma rotina parou (mais de 26 horas) | 0 (está no Hoje) |
| Abrir uma falha e marcar como resolvida | 2 |
| Aceitar um pedido de acesso | 2 (o item em "Espera por você", "Aceitar"; 3 para recusar) |
| Achar uma pessoa e pausar o acesso | 4 (Pessoas, buscar, "Pausar o acesso", confirmar) |
| Ver o custo de IA do mês | 1 |
| Publicar uma versão nova de um texto fixo | 5 (Textos fixos, o texto, "Nova versão", digitar o nome e "Publicar"; DEC-089) |
| Ver em que estado está um protocolo | 1 (Protocolos) |
| Ver as Amostras de um protocolo | 2 (Protocolos, o protocolo) |
| Ligar ou desligar o Modo profissional | 5 (Sistema, Chaves, a chave, digitar o nome, confirmar) |
| Ver se a Polar está entregando | 0 (um problema aparece no Hoje); 1 para os números (Relógios) |
| Religar o webhook da Polar | 3 (Relógios, Polar, "Religar o webhook") |

## O que roda por trás

Detalhe em [arquitetura.md](arquitetura.md) (faixa 70–79, DEC-030):

- **75 - Admin - Entrada:** senha, código, lembrança do aparelho, sessão e bloqueio; o primeiro acesso e o "Esqueci a
  senha" (DEC-146).
- **00 - Sistema - Aplicar SQL:** recebe da Action o e-mail do segredo `ADMIN_EMAIL` e o grava no banco (DEC-146).
- **76 - Admin - Telas e ações:** lê as telas e faz as ações, com o nível de confirmação e o registro; inclui a chave
  Modo profissional (DEC-052) e os pedidos de acesso ("Aceitar" e "Recusar", com o e-mail, DEC-150).
- **16 - Conta - Pedir acesso:** o pedido e a confirmação do e-mail, chamados pelo site ([acesso.md](acesso.md)).
- **77 - Admin - Custo de IA:** todo dia às 4h10, soma os tokens de cada chamada à IA (gravados por quem chamou) vezes o preço
  do modelo.
- **78 - Admin - Protocolos:** o estado, as versões, quem aprovou e o histórico; grava as Amostras que a Action calcula
  no Merge com o motor do app (DEC-067, DEC-158).
- **04 - Sistema - Publicar conhecimento:** grava os protocolos de `conhecimento/` no banco, no Merge (DEC-051).
- **01 - Sistema - Falhas:** grava cada falha só com o tipo do erro; a área do administrador lê dali.
- **43, 45 a 49 - Treino - Relógios:** a conexão, o webhook da Polar, a Zepp, a regra que junta, a análise e a
  conferência diária; a área lê só os números deles (entregas, falhas, limite de uso, conexões).

## Questões abertas para o Jean

Quem revisa os textos fixos de segurança antes de "Publicar" é a tarefa Q-016, tarefa jurídica do Jean (DEC-031,
DEC-036); os textos novos de exame e de micronutrientes passam também pelo CRN ou pelo médico (DEC-058).

- ~~Q-215 Pausa e reativação de 14 a 17~~ → o responsável confirmado recebe o mesmo aviso, sem o motivo (DEC-160).
- ~~Q-207 a Q-209 O pedido de acesso~~ → a confirmação, a recusa, os prazos e a idade (DEC-153).
- ~~Q-205 O primeiro acesso~~ → pelo link "Primeiro acesso ou esqueci a senha" (DEC-148).
- ~~Q-206 Um teto do dia na senha nova~~ → 20 códigos errados em 24 horas fecham até o dia seguinte (DEC-149).
- ~~Q-201 Onde fica o e-mail do administrador~~ → num segredo do GitHub (DEC-146).
- ~~Q-202 Como a primeira senha é criada~~ → por um código no e-mail, como na Central da RXSync (DEC-146).
- ~~Q-174 Digitar o nome conta como toque?~~ → conta sempre (DEC-089).
- ~~Q-162 Ao desligar o Modo profissional~~ → volta na próxima abertura, com uma mensagem da Dani (DEC-068).

Em aberto (do PR 19b, DEC-188; também em [questoes-abertas.md](../questoes-abertas.md)):

- **Q-260** A recusa do modelo conta em Segurança como `recusa_ia`, sem a pessoa e sem o texto. **Sugestão:** manter;
  se as recusas subirem, o "Ensaio da Dani" mostra qual cenário recusa.
