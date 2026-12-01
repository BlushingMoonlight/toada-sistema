# Fase 3: o plano

Escrito em 21/11/2026, no fechamento da Fase 2 (DEC-092). Atualizado em 30/11/2026: o banco é o Supabase (DEC-093), como
ele fica montado (DEC-095 a DEC-099) e o Merge é do orquestrador (DEC-094). Atualizado em 01/12/2026: os passos 2 a 4
de "Antes da entrega 1" feitos e o item 1 da entrega 1, o sistema (DEC-106); e a trilha de design: as telas reais nascem
do Figma aprovado (DEC-109). A Fase 3 põe o Toada de pé: o servidor (o n8n no Dokploy e o banco no Supabase), a IA de
verdade e as telas reais, desenhadas no Figma a partir do protótipo. **Este documento não começa o código:** diz o
que entra em cada entrega, em que ordem, como se testa e o que o Jean precisa fazer antes da entrega 1.

## O que a Fase 3 recebe pronto

- **O fluxo** (`docs/fluxo/`): a árvore, as jornadas, o dicionário de dados, o motor, a IA, a assinatura, o
  administrador, a arquitetura (os workflows de 00 a 78, as tabelas e os webhooks) e os 18 cenários de personas.
- **O desenho** (`docs/design/` e o protótipo no `toada`): 384 telas em HTML, com os estados, as versões de 14 a
  17, os tokens e os componentes. Cada tela declara o seu código da árvore (`data-tela`).
- **A conferência** (`scripts/conferir_fase2.mjs`): continua rodando em todo PR. Na Fase 3, ela segue conferindo o
  protótipo, que é o ponto de partida do Figma (DEC-109).
- **A trilha de design** (DEC-109): a pesquisa de 01/12/2026 (`docs/pesquisa/design.md`, seção 9) e o arquivo do Toada
  no Figma (`docs/design/figma.md`), uma seção da árvore por vez, com o antes e o depois, para o Jean aprovar.
- **A base técnica** (`conhecimento/`): 47 protocolos em rascunho, esperando o CRN e o CREF (Q-155).

## Como cada entrega trabalha

```mermaid
flowchart LR
    A["SQL novo<br/>sql/NNN_assunto.sql"] --> B["Workflows<br/>n8n/NN - Área - Nome.json"]
    B --> C["Telas reais<br/>do Figma aprovado"]
    C --> D["Testes<br/>cenários e jornadas"]
    D --> E["Merge do orquestrador, com a CI verde<br/>a Action publica no banco e no n8n"]
```

1. **SQL primeiro.** As tabelas da entrega, num arquivo novo `sql/NNN_assunto.sql` (o próximo número livre), com o
   cabeçalho (o que é, quem usa, se pode rodar de novo) e um comentário por coluna. Um arquivo aplicado nunca é editado.
   No Merge, a Action "Publicar no banco e no n8n" manda o SQL ao workflow 00, que aplica numa transação no banco do
   Supabase (DEC-005 e DEC-093).
2. **Os workflows.** Antes de editar um que já existe, uma cópia nova do n8n (Action "Cópia diária do n8n"). Um arquivo
   por workflow em `n8n/`, com o nome `NN - Área - Nome`. Todo webhook começa pelo porteiro (03); toda falha vai ao 01 e
   aparece só no administrador (DEC-018).
3. **As telas reais**, no `toada`, a partir da seção **aprovada no Figma** (DEC-109): o desenho do Figma, a mesma tela
   da árvore (o mesmo `data-tela`), os textos de `voz.md` e os tokens, com as chamadas aos webhooks de `arquitetura.md`
   no lugar dos dados de exemplo. Seção ainda não aprovada não ganha tela real. O protótipo fica como está, como
   referência. O `verificar_design.mjs` vale também para as telas reais.
4. **Os testes**, antes do Merge (ver "Os testes", abaixo).
5. **PR em par** (`toada` e `toada-sistema`), em português, com a ordem do Merge e os links dos PRs no fim. A sessão
   abre os PRs, roda os conferidores e o revisor e para; o orquestrador confere e dá o Merge com a CI verde (DEC-094).
   PR que apaga dado em produção espera o ok do Jean.

## As entregas

A ordem é a de `arvore.md` e `arquitetura.md` (DEC-010, DEC-027, DEC-084). Cada entrega só começa depois do Merge da
anterior e de o Jean testar num iPhone e num iPad de verdade (Q-060).

| Entrega | O que a pessoa ganha | Workflows | SQL (proposta de arquivos) |
| --- | --- | --- | --- |
| **1. Base** | O começo (com 14 a 17 e o responsável), o Hoje, a conversa com a Dani, a comida (foto, código, busca, repetir, texto), a água, as metas e o "Por que", a segurança, os avisos básicos, Você e privacidade, a assinatura e a área do administrador | 00 a 04; 10 a 15; 20 a 24; 30 a 36; 50 a 52; 70 e 71; 75 a 78 | `001_sistema` (os SQL aplicados, o estado dos workflows, as falhas, os textos fixos); `003_conta`; `004_corpo_saude`; `005_objetivos_metas`; `006_comida_agua`; `007_personal`; `008_avisos`; `009_assinatura`; `010_admin`; `011_base_tecnica` |
| **2. Musculação** | Os planos, o treino de hoje, o treino em andamento, o fim do treino, o histórico, o exercício, o plano da semana, o ciclo e o deload, o teste de campo | 40, 41 e 44 | `012_treino` (exercícios, planos, sessões, séries) |
| **3. Corrida, caminhada e bike** | Os planos até 21 km, o preparo do dia (água, sal e comida), registrar a atividade, o clima. A Polar inteira: conectar com o consentimento, o treino importado, a regra que junta, a análise da sessão, os padrões de risco, desconectar | 42 e 63; 43, 45, 47, 48 e 49 | `013_atividades_clima`; `014_relogios` (conexões, tokens cifrados numa tabela separada, treinos importados, amostras, dados do dia) |
| **4. Evolução** | O peso pela tendência, as medidas e a bioimpedância, a gordura estimada, a força, a corrida e a bike, o resumo e o ajuste da semana, os exames (e os do adolescente, pelo responsável), o retorno do mês e o relatório, os testes, os itens do Modo profissional | 60 a 62; 64 a 66; o Modo profissional no 35, 36 e 40 | `015_evolucao` (pesagens e medidas, se não vieram na 1); `016_exames`; `017_testes_retorno` |
| **5. Voz** | Registrar falando; entrar com a Apple ou o Google | a voz no 30; Apple e Google no 10 | — (as tabelas da 1 bastam) |
| **6. Zepp** (por último) | A Zepp, igual à Polar | 46; a parte da Zepp no 43 e no 49 | — (as tabelas da 3 bastam) |

### Entrega 1, em mais detalhe

É a maior, porque leva junto tudo o que as outras usam. A ordem dentro dela:

1. **O sistema (00 a 04):** a ligação com o GitHub de pé, antes de qualquer outro workflow (DEC-005). **Feito em
   01/12/2026 (DEC-106; o primeiro deploy corrigido pela DEC-107):** o `001_sistema.sql`, os workflows 00 a 03, as Actions "Publicar no banco e no n8n" e "Cópia
   diária do n8n" e o conferidor `conferir_n8n.mjs`. A regra fica no banco; o porteiro (03) recusa tudo até o
   `003_conta` trazer as sessões. Falta o 04, que publica `conhecimento/` (só o que está `aprovado` vale para o motor e
   para a Dani): entra junto com as tabelas da base técnica.
2. **A conta (10 a 15):** entrar pelo código, o começo, os consentimentos, meus dados, excluir e o responsável.
3. **O administrador (75 a 78):** cedo, porque é o único lugar das falhas (DEC-018). A entrada com o código e o lembrar
   aparelho, o Hoje do administrador com "O servidor não respondeu" e as rotinas paradas.
4. **O personal (20 a 24)** e **a comida (30 a 36):** o Hoje, a conversa, a foto, as metas e o "Por que".
5. **Os avisos (50 a 52)** e **a assinatura (70 e 71):** com o Asaas em teste primeiro (a chave "Cobrança em teste" do
   administrador) e em produção só depois do teste de ponta a ponta.

### As telas reais

- **Onde:** no `toada`, numa pasta nova do app (o nome sai no primeiro PR de tela), servida pelo GitHub Pages em
  `https://blushingmoonlight.github.io/toada/`, sem domínio próprio por enquanto (DEC-015, DEC-103). O protótipo
  continua em `prototipo/`, com `noindex`.
- **Como:** cada tela real nasce da tela **aprovada no Figma** (`docs/design/figma.md`), com o mesmo `data-tela` do
  protótipo e os mesmos tokens; o HTML do protótipo serve de base só no que o Figma não mudou. Os números de exemplo
  viram chamadas aos webhooks (`arquitetura.md`, "Webhooks que o app chama"). O `prototipo.js` não
  vai para o app; o `toada.js` (datas e tema) vai.
- **O que entra junto:** o manifesto e o service worker (para instalar na Tela de Início e receber Web Push), a sessão
  por token guardado no aparelho e mandado no cabeçalho, a fila do que foi registrado sem internet.
- **O caminho `/toada/` (DEC-103):** o manifesto com `start_url` e `scope` relativos (`./`), o service worker
  registrado por caminho relativo (o escopo fica no `/toada/`), e todos os links e arquivos com caminho relativo, como
  já é no protótipo. Nenhum caminho começa na raiz do domínio.

## Os testes

| Teste | O que confere | Quando |
| --- | --- | --- |
| **Cenários** (Action "Rodar os cenários", workflow 78) | Os 18 cenários de `cenarios.md`: cada persona entra no motor e o resultado bate com o esperado (gasto, metas, proteína, água, limites, alertas), com a margem escrita no cenário. Os `[limite]` não têm margem | Em todo PR que muda `conhecimento/`, o motor (21, 34, 35, 36, 40, 44, 47, 48, 61) ou o SQL das metas; antes do Merge |
| **Jornadas** | As 24 jornadas clicadas nas telas reais, com a mesma conta de toques do protótipo (o `conferir_fase2.mjs` estendido às telas reais) | Em todo PR de tela |
| **Design** | O `verificar_design.mjs`: tokens, contraste, alvos, texto, um botão principal, datas e palavras | Em todo PR do `toada` |
| **Segurança** | Os limites fixos (motor.md), as mensagens fixas (voz.md, seção 7; ia.md, seção 9) e as regras de 14 a 17: um teste por limite, sempre por cima do protocolo | Em todo PR que muda o 21 ou um texto fixo |
| **Webhooks** | Cada webhook sem sessão é recusado pelo porteiro; nenhum devolve dado de outra pessoa; o administrador nunca devolve conteúdo de saúde | Em todo PR de workflow |
| **No aparelho** | O Jean instala no iPhone e no iPad, faz as jornadas da entrega e liga os avisos (Q-060) | Antes do Merge de cada entrega |

Os cenários usam só as personas inventadas; nenhum teste usa dado de pessoa real.

## Antes da entrega 1: o que o Jean faz

Um passo a passo, na ordem. Nenhum destes passos põe senha, token ou chave no GitHub fora dos segredos das Actions, nem
em PR, Issue ou commit. Os passos 1 a 4 estão feitos (01/12/2026); falta o 5, conta a conta, com a entrega que usa cada
uma, e o 6, antes do primeiro usuário de verdade.

### 1. O nome e os endereços (DEC-102, DEC-103)

O app se chama **Toada** (DEC-102). **Sem domínio por enquanto** (DEC-103): ele fica meses em teste como PWA no GitHub
Pages, e a API no endereço automático do Dokploy. O domínio, a marca no INPI e o @ ficam para antes do lançamento
(Q-183). Mudar de endereço um dia muda a origem do app (a pessoa entra de novo e reinstala): a troca se faz antes de ter
usuário de verdade.

1. **O app:** `https://blushingmoonlight.github.io/toada/` (o GitHub Pages do repositório `toada`, passo 4.3).
2. **A API:** o endereço automático que o Dokploy deu ao n8n,
   `https://toada-n8nwithpostgres-21aa04-187-127-49-110.sslip.io`, com o HTTPS do Traefik. É esse endereço que está no
   `N8N_HOST`, no `WEBHOOK_URL` e no segredo `N8N_URL`. Ele fica só aqui (repositório privado) e nunca vai para o
   `toada` (público): o app recebe o endereço da API na configuração da publicação.
3. **A VPS** (Q-061, respondida em 01/12/2026): é a mesma do RXSync, na Hostinger, em **São Paulo**. O n8n, que passa
   os dados de saúde, fica no Brasil, como o banco do app no Supabase (DEC-095): nenhum dos dois é transferência
   internacional. A VPS é compartilhada com o RXSync: o que mexe nela é recurso compartilhado (bloco do
   `saas-standards`).

### 2. O banco no Supabase e o n8n no Dokploy (DEC-093 a DEC-101) — feito em 01/12/2026

1. **Supabase (DEC-095):** o projeto **toada** (código `uswkzmlrlhialtynklfw`), na **região de São Paulo** e no
   **plano grátis**, com a autenticação em dois fatores na conta. O banco do app é o Postgres desse projeto; ele é
   olhado pelo painel do Supabase (DEC-096).
2. **A API de dados fechada (DEC-098):** "Enable Data API" desligado. O app nunca fala com o Supabase, só com o n8n, e
   não guarda chave nenhuma dele.
3. **O usuário do n8n (DEC-098, DEC-101):** o `toada_n8n`, **um usuário só**, que não é o `postgres` nem o dono do
   projeto, e é o **dono do esquema `toada`** (`search_path` `toada, public`); `anon`, `authenticated` e `PUBLIC` sem
   nada no esquema. Foi criado pelo orquestrador, fora dos `sql/` (o passo zero, com o SQL, em `sql/LEIA-ME.md`). O n8n
   usa esse usuário no dia a dia, e o workflow 00 aplica os `sql/` com ele. Risco aceito: se a credencial do n8n vazar,
   ela também pode criar e apagar tabelas.
4. **A entrada (DEC-097):** nada a ligar no Supabase. A entrada é a própria, pelo n8n.
5. **Backup (DEC-099):** no grátis, sem cópia própria (só há dados inventados). A cópia diária vem com o plano pago,
   no passo 6.
6. **Dokploy (DEC-096):** o projeto **toada**, do modelo "n8n with Postgres": o Postgres é só o banco do próprio n8n,
   separado dos dados de saúde e sem porta aberta para fora. Sem Adminer.
7. **n8n:** a versão fixa **2.40.5**, o fuso de Brasília (`GENERIC_TIMEZONE=America/Sao_Paulo`),
   `EXECUTIONS_DATA_SAVE_ON_SUCCESS=none`, `EXECUTIONS_DATA_PRUNE=true` e `NODE_FUNCTION_ALLOW_BUILTIN=crypto` (o
   `crypto` do Node nos Code nodes, para conferir a prova do GitHub, DEC-108), no endereço do passo 1.2, com o HTTPS do
   Traefik. A `N8N_ENCRYPTION_KEY` fica guardada fora da VPS.
   - **Como uma variável entra no n8n do Toada:** o modelo "n8n with Postgres" lista as variáveis uma a uma no
     `environment:` do serviço `n8n`, no próprio Compose (não lê a aba Environment do Dokploy). Então: Dokploy › projeto
     **toada** › o serviço Compose › a aba do Compose (o editor do `docker-compose.yml`) › dentro de `n8n:` ›
     `environment:`, acrescentar a linha (ex.: `- NODE_FUNCTION_ALLOW_BUILTIN=crypto`) › **Save** › **Deploy**. Conferir
     que a imagem continua fixa em `n8nio/n8n:2.40.5` (o modelo vem com `latest`). O task runner do n8n 2.x roda dentro
     do mesmo serviço, então a variável basta ali.

### 3. O n8n — feito em 01/12/2026

1. A conta de dono do n8n, com a autenticação em dois fatores.
2. A **chave da API** (Configurações › n8n API), no segredo `N8N_API_KEY` (passo 4).
3. O conector **"n8n Toada"** no Claude, só para ler: o orquestrador confere os workflows por ele. Nenhum workflow fica
   com "Available in MCP" (DEC-106).
4. As credenciais (ficam só no n8n, nunca no repositório; os workflows as usam pelo nome):
   - **"Banco do Toada (Supabase)"** (Postgres): o pooler em modo sessão `aws-1-sa-east-1.pooler.supabase.com`, porta
     5432, banco `postgres`, usuário `toada_n8n.uswkzmlrlhialtynklfw`, SSL `require` (DEC-098);
   - **"Token do deploy (GitHub)"** (Header Auth, cabeçalho `X-Deploy-Token`, o valor do `DEPLOY_TOKEN`): a que o
     Webhook do workflow 00 confere (DEC-106), criada pelo Jean antes do primeiro deploy;
   - as outras entram com a entrega que as usa: a OpenAI, o e-mail de envio (SMTP, Q-184), as chaves VAPID do Web Push
     e o Asaas, em teste primeiro.

### 4. O GitHub — feito em 01/12/2026

1. No `toada-sistema`, os segredos das Actions (DEC-005): `N8N_URL` (o endereço do passo 1.2), `N8N_API_KEY` (passo
   3.2) e `DEPLOY_TOKEN` (um texto aleatório longo, o mesmo da credencial "Token do deploy (GitHub)"; o Jean guarda uma
   cópia no Bitwarden).
2. A proteção da `main`: o `toada-sistema` é privado, e o plano grátis do GitHub não deixa proteger; no `toada`
   (público) dá para ligar (Merge só por PR, com "Verificar design" passando). Ligar ou não é decisão do Jean, marcada
   para antes da fase dos agentes autônomos (ADR 0007 e "Precisa do Jean" no `BACKLOG.md` do `saas-standards`); até lá,
   a regra "nunca push na `main`" do `CLAUDE.md` faz esse papel.
3. O GitHub Pages do `toada` ligado na `main`, na raiz, sem domínio próprio, com HTTPS:
   `https://blushingmoonlight.github.io/toada/` (DEC-103).

### 5. As contas de fora

- **OpenAI:** a conta do Toada, com o pedido de retenção zero para os dados de saúde (Q-156) e as cláusulas-padrão da
  ANPD (tarefa jurídica).
- **Asaas:** a conta do Toada, primeiro em teste. A produção só depois do teste de ponta a ponta da assinatura.
- **E-mail de envio:** um serviço de SMTP com o domínio verificado (SPF e DKIM), para o código chegar na caixa de
  entrada e não no spam. Sem domínio próprio por enquanto (DEC-103), de qual domínio sai o e-mail no teste é a Q-184.
- **Polar** (antes da entrega 3) e **Zepp** (na entrega 6): as tarefas de `questoes-abertas.md`.

### 6. Antes do primeiro usuário de verdade

1. **Passar o Supabase para o plano pago** (DEC-095): o grátis pausa o projeto parado e não tem cópia diária. Com o
   pago, vale a cópia diária do plano (DEC-099). Nenhum usuário de verdade entra antes disto.
2. As tarefas jurídicas de `questoes-abertas.md` que valem para o lançamento: a revisão geral de dados e saúde (Q-006)
   e, junto com ela, com o advogado (DEC-100), o acordo com o Supabase (Q-180); a aferição de idade (Q-064), o que o
   responsável vê (Q-065), o encarregado de dados (Q-013), os textos fixos de segurança (Q-016) e a licença do n8n para
   os tokens dos relógios (Q-173, antes da entrega 3).

## Questões abertas para o Jean

As Q-175 a Q-179, a Q-181, a Q-182 e a Q-185 foram respondidas (DEC-095 a DEC-099, DEC-101, DEC-102 e DEC-105), e a
Q-061 também (a VPS fica em São Paulo). Ficam três, também em [questoes-abertas.md](../questoes-abertas.md):

1. **Q-180 (com o advogado, junto da Q-006; DEC-100) O Supabase como operador.** O acordo de tratamento de dados com o
   Supabase e o que a Política de Privacidade do Toada diz sobre onde ficam os dados. A região é São Paulo (DEC-095),
   e a VPS do n8n também (Q-061). Antes do primeiro usuário de verdade.
2. **Q-183 Antes do lançamento: a marca, o @ e o domínio** (DEC-103). A busca e o pedido de "Toada" no INPI (classes
   9, 41, 42 e 44), o @ no Instagram e o domínio (o `toada.app` e o `toadaapp.com.br` estavam livres em
   01/12/2026; [pesquisa/marca.md](../pesquisa/marca.md)). Tarefa do Jean.
3. **Q-184 O e-mail dos códigos sem domínio próprio.** A entrada é pelo código no e-mail (DEC-097), e o e-mail precisa
   sair de um domínio verificado (SPF e DKIM) para não cair no spam. Sem domínio do Toada (DEC-103), no teste: usar um
   domínio que o Jean já tem (o que mexe em outro SaaS é recurso compartilhado), registrar só o domínio do e-mail agora,
   ou testar só com o Jean e poucas pessoas aceitando o risco do spam? Antes do item 2 da entrega 1 (a conta).
