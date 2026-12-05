# Fase 3: o plano

Escrito em 21/11/2026, no fechamento da Fase 2 (DEC-092). Atualizado em 30/11/2026: o Merge é do orquestrador (DEC-094).
Atualizado em 01/12/2026: o item 1 da entrega 1, o sistema (DEC-106); a trilha de design, com as telas reais nascendo da
prancheta aprovada (DEC-115); e o banco no Postgres do Dokploy, com a saída do Supabase (DEC-110) e o fuso do n8n (passo 2.8).
Atualizado em 05/12/2026: a rodada de pranchetas fechou, com as 7 seções aprovadas e aplicadas (DEC-122), e o próximo passo
(abaixo, "O próximo passo"). A Fase 3 põe o Toada de
pé: o servidor (o n8n e o banco no Dokploy), a IA de verdade e as telas reais, desenhadas nas pranchetas em HTML a
partir do protótipo. **Este documento não começa o código:** diz o que entra em cada entrega, em que ordem, como se testa e o que
o Jean precisa fazer antes da entrega 1.

## O que a Fase 3 recebe pronto

- **O fluxo** (`docs/fluxo/`): a árvore, as jornadas, o dicionário de dados, o motor, a IA, a assinatura, o
  administrador, a arquitetura (os workflows de 00 a 78, as tabelas e os webhooks) e os 18 cenários de personas.
- **O desenho** (`docs/design/` e o protótipo no `toada`): 385 telas em HTML, com os estados, as versões de 14 a
  17, os tokens e os componentes. Cada tela declara o seu código da árvore (`data-tela`).
- **A conferência** (`scripts/conferir_fase2.mjs`): continua rodando em todo PR. Na Fase 3, ela segue conferindo o
  protótipo, que é a base das telas reais (DEC-115).
- **A trilha de design** (DEC-109 e DEC-115): a pesquisa de 01/12/2026 (`docs/pesquisa/design.md`, seção 9) e as pranchetas em HTML
  (`docs/design/pranchetas.md`), uma seção da árvore por vez. **As 7 seções foram aprovadas pelo Jean e aplicadas no
  protótipo (DEC-116 a DEC-122, de 03 a 05/12/2026):** o desenho das telas reais está pronto.
- **A base técnica** (`conhecimento/`): 47 protocolos em rascunho, esperando o CRN e o CREF (Q-155).

## Como cada entrega trabalha

```mermaid
flowchart LR
    A["SQL novo<br/>sql/NNN_assunto.sql"] --> B["Workflows<br/>n8n/NN - Área - Nome.json"]
    B --> C["Telas reais<br/>da prancheta aprovada"]
    C --> D["Testes<br/>cenários e jornadas"]
    D --> E["Merge do orquestrador, com a CI verde<br/>a Action publica no banco e no n8n"]
```

1. **SQL primeiro.** As tabelas da entrega, num arquivo novo `sql/NNN_assunto.sql` (o próximo número livre), com o
   cabeçalho (o que é, quem usa, se pode rodar de novo) e um comentário por coluna. Um arquivo aplicado nunca é editado.
   No Merge, a Action "Publicar no banco e no n8n" manda o SQL ao workflow 00, que aplica numa transação no banco do
   Postgres do Dokploy (DEC-005 e DEC-110).
2. **Os workflows.** Antes de editar um que já existe, uma cópia nova do n8n (Action "Cópia diária do n8n"). Um arquivo
   por workflow em `n8n/`, com o nome `NN - Área - Nome`. Todo webhook começa pelo porteiro (03); toda falha vai ao 01 e
   aparece só no administrador (DEC-018).
3. **As telas reais**, no `toada`, a partir da **prancheta aprovada** da seção (DEC-115 e DEC-116), já aplicada nas telas do
   protótipo daquela seção: o desenho aprovado, a mesma tela
   da árvore (o mesmo `data-tela`), os textos de `voz.md` e os tokens, com as chamadas aos webhooks de `arquitetura.md`
   no lugar dos dados de exemplo. Todas as seções estão aprovadas (DEC-122); uma mudança de layout depois daqui passa
   de novo por uma prancheta antes da tela real. O `verificar_design.mjs` vale também para as telas reais.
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
- **Como:** cada tela real nasce da tela **aprovada na prancheta** (`docs/design/pranchetas.md`), com o mesmo `data-tela`
  do protótipo, os mesmos tokens e os mesmos componentes; o HTML do protótipo serve de base só no que a prancheta não
  mudou. Os números de exemplo
  viram chamadas aos webhooks (`arquitetura.md`, "Webhooks que o app chama"). O `prototipo.js` não
  vai para o app; o `toada.js` (datas e tema) vai.
- **O que entra junto:** o manifesto e o service worker (para instalar na Tela de Início e receber Web Push), a sessão
  por token guardado no aparelho e mandado no cabeçalho, a fila do que foi registrado sem internet.
- **O caminho `/toada/` (DEC-103):** o manifesto com `start_url` e `scope` relativos (`./`), o service worker
  registrado por caminho relativo (o escopo fica no `/toada/`), e todos os links e arquivos com caminho relativo, como
  já é no protótipo. Nenhum caminho começa na raiz do domínio.

## O próximo passo (05/12/2026)

Com o desenho pronto (DEC-122), o trabalho volta para a **entrega 1**, na ordem de "Entrega 1, em mais detalhe":

1. **O fim do item 1:** o workflow 04 (publica `conhecimento/`) junto com o `011_base_tecnica`. Só o que está
   `aprovado` vale para o motor e para a Dani, então os 47 protocolos entram no banco ainda em rascunho.
2. **O item 2, a conta (10 a 15)**, com o `003_conta` (as sessões que o porteiro, o 03, espera), e as telas reais do
   Começo, de Você e do responsável.
3. **O item 3, o administrador (75 a 78)**, com as telas reais da seção 7; depois, os itens 4 e 5.

**O que o Jean faz à mão, na ordem em que cada coisa é usada:**

- **Já, se ainda não fez:** o passo 2.8 (o fuso do n8n no Dokploy, de Europe/Berlin para America/Sao_Paulo; uma
  arrumação, sem apagar dado).
- **Antes do item 2 (a conta):** a chave do Resend do e-mail do código, que vem pelo orquestrador (passo 5,
  DEC-111).
- **Antes do item 4 (o personal e a comida):** a conta da OpenAI do Toada, com o pedido de retenção zero (Q-156) e as
  cláusulas-padrão da ANPD (tarefa jurídica).
- **Antes do item 5 (a assinatura):** a conta do Asaas do Toada, em teste.
- **No fim da entrega, antes do Merge dela:** instalar no iPhone e no iPad e fazer as jornadas da entrega (Q-060).
- **Para os protocolos valerem:** levar `conhecimento/` ao CRN e ao CREF (Q-155). Até lá, a Dani não usa nenhum
  protocolo como aprovado.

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
em PR, Issue ou commit. Os passos 1 a 4 estão feitos (01/12/2026; o 2 com a DEC-110, o banco no Postgres do Dokploy), menos a
arrumação do fuso (2.8), se ainda não foi feita; falta o 5, conta a conta, com a entrega que usa cada uma, e o 6, antes do primeiro
usuário de verdade.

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
   os dados de saúde, fica no Brasil, como o banco do app, na mesma VPS (DEC-110): nenhum dos dois é transferência
   internacional. A VPS é compartilhada com o RXSync: o que mexe nela é recurso compartilhado (bloco do
   `saas-standards`).

### 2. O banco no Postgres do Dokploy e o n8n (DEC-110)

O banco do app é o banco `toada` do Postgres do modelo "n8n with Postgres", no projeto **toada** do Dokploy (ADR 0012
do `saas-standards`). O Supabase, usado de 30/11 a 01/12/2026, saiu (DEC-110); o projeto dele é apagado pelo
orquestrador depois do item 2.5.

1. **Dokploy:** o projeto **toada**, do modelo "n8n with Postgres". O mesmo Postgres guarda dois bancos separados: o do
   próprio n8n (credenciais, execuções) e o `toada` (os dados do app). **Sem porta pública e sem Adminer**: no Compose,
   o serviço do Postgres não tem `ports:`, só a rede interna.
2. **O usuário e o banco (o Jean faz, uma vez, antes do Merge do PR da DEC-110).**
   1. Antes de tudo, o snapshot do dia da VPS na Hostinger (ADR 0012, item 4).
   2. A senha nova do `toada_n8n`: o Jean gera no gerenciador de senhas (Bitwarden), longa e aleatória, só com letras e
      números, e guarda lá. Ela não vai para o GitHub, nem para PR, nem para o chat.
   3. Dokploy › projeto **toada** › o serviço Compose (o "n8n with Postgres") › aba **Docker** › na lista dos
      contêineres, o do **Postgres** (o nome termina com o do serviço do banco, como `postgres` ou `db`; não o do n8n) ›
      **Terminal** › `sh` › **Connect**. Entrar no Postgres com o usuário do próprio modelo:

      ```sh
      psql -U "$POSTGRES_USER" -d "$POSTGRES_DB"
      ```

   4. Em **três colagens**, nesta ordem, uma de cada vez, olhando o resultado de cada uma antes da próxima: nenhuma
      linha pode mostrar `ERROR`. Se mostrar, parar e chamar o orquestrador.
      - **Colagem A** — o usuário:

        ```sql
        \set ON_ERROR_STOP on
        -- O usuário do n8n para os dados do app (DEC-110): sem superusuário, sem criar banco nem usuário.
        CREATE ROLE toada_n8n LOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE;
        ```

      - **Digitar** (não colar junto com mais nada) a linha abaixo e, quando pedir, a senha nova duas vezes (ela não
        aparece na tela nem fica no histórico):

        ```sql
        \password toada_n8n
        ```

      - **Colagem B** — o banco do app:

        ```sql
        \set ON_ERROR_STOP on
        -- O banco do app, separado do banco do n8n, com o toada_n8n como dono.
        CREATE DATABASE toada OWNER toada_n8n;
        REVOKE ALL ON DATABASE toada FROM PUBLIC;
        -- O banco do n8n fica como está: o n8n pode entrar com um usuário que não é o dono, e tirar a entrada de todos
        -- poderia derrubá-lo. O toada_n8n até conecta lá, mas não lê nem grava nada (as tabelas são do usuário do n8n).
        -- O 001_sistema.sql foi escrito para o Supabase e tira permissões de "anon" e "authenticated": os dois existem
        -- aqui só para ele rodar sem ser editado. Valem para o Postgres inteiro, sem entrada e sem permissão nenhuma.
        CREATE ROLE anon NOLOGIN;
        CREATE ROLE authenticated NOLOGIN;
        \c toada
        ```

        Conferir que o começo da linha mudou para `toada=#`. Se não mudou, parar aqui e chamar o orquestrador.
      - **Colagem C** — o esquema, já dentro do banco `toada`:

        ```sql
        \set ON_ERROR_STOP on
        CREATE SCHEMA toada AUTHORIZATION toada_n8n;
        REVOKE ALL ON SCHEMA public FROM PUBLIC;
        ALTER ROLE toada_n8n IN DATABASE toada SET search_path = toada, public;
        ALTER DEFAULT PRIVILEGES FOR ROLE toada_n8n IN SCHEMA toada REVOKE ALL ON TABLES FROM PUBLIC;
        ALTER DEFAULT PRIVILEGES FOR ROLE toada_n8n IN SCHEMA toada REVOKE ALL ON SEQUENCES FROM PUBLIC;
        ALTER DEFAULT PRIVILEGES FOR ROLE toada_n8n REVOKE EXECUTE ON FUNCTIONS FROM PUBLIC;
        ```

   5. Conferir, ainda no `psql`, e sair:

      ```sql
      \l toada
      \dn toada
      \q
      ```

      O `\l` mostra o banco `toada` com o dono `toada_n8n`; o `\dn`, o esquema `toada` com o mesmo dono. Depois, no n8n
      › **Executions**, conferir que o n8n segue abrindo (o banco dele continua com o dono de sempre).
3. **A credencial do n8n (logo antes do Merge).** No n8n › **Credentials** › "Banco do Toada (Supabase)" › editar:
   - **Name:** `Banco do Toada` (sem o "(Supabase)": os workflows 00 a 03 já usam o nome novo);
   - **Host:** o mesmo valor de `DB_POSTGRESDB_HOST` que está no `environment:` do serviço `n8n` no Compose (o nome
     interno do serviço do Postgres; o n8n já usa esse endereço para o banco dele);
   - **Database:** `toada`; **User:** `toada_n8n`; **Password:** a senha nova; **Port:** `5432`;
   - **SSL:** `disable` (a conexão não sai da rede interna do Docker);
   - **Save**: o n8n testa a conexão e mostra "Connection tested successfully".

   Entre este passo e o Merge, os workflows 01 a 03 apontam para um banco ainda vazio: não usar o app nessa janela, e
   o Merge vem logo em seguida. Por isso, este passo só começa quando o orquestrador disser que está pronto para o
   Merge (a senha antiga do Supabase fica só na credencial, então não há volta simples).
4. **O Merge aplica o SQL.** O Jean avisa o orquestrador que os passos 2 e 3 estão feitos, e o orquestrador dá o Merge.
   A Action "Publicar no banco e no n8n" roda sozinha (o PR muda `n8n/`): publica os workflows com o nome novo da
   credencial e manda os `sql/` ao workflow 00. Como o banco novo começa sem `sql_aplicados`, o 00 aceita primeiro só o
   `001_sistema.sql` (cria o aplicador e depois aplica o 001, DEC-107) e em seguida o `002`. O resumo da Action mostra
   "001_sistema.sql aplicado" e "002_falha_webcrypto_resolvida.sql aplicado".
   - **Se a Action não rodar ou falhar:** GitHub › `toada-sistema` › **Actions** › "Publicar no banco e no n8n" ›
     **Run workflow** (pode deixar "Publicar TODOS" desmarcado). Ela manda de novo o que faltar.
5. **Conferir e avisar.** No n8n › **Executions**: o 00 com sucesso nas duas chamadas; na manhã seguinte, o 02
   (Limpeza, às 3h30) com sucesso. O Jean avisa o orquestrador que o 00 a 03 rodam no banco novo, e o orquestrador
   apaga o projeto `toada` do Supabase e tira o conector do Supabase (DEC-110).
6. **A cópia (DEC-110):** o backup da VPS inteira da Hostinger, com a restauração testada, e o snapshot do dia antes de
   mudança grande. Não há plano de banco a assinar.
7. **n8n:** a versão fixa **2.40.5**, o fuso de Brasília (`GENERIC_TIMEZONE=America/Sao_Paulo`),
   `EXECUTIONS_DATA_SAVE_ON_SUCCESS=none`, `EXECUTIONS_DATA_PRUNE=true` e `NODE_FUNCTION_ALLOW_BUILTIN=crypto` (o
   `crypto` do Node nos Code nodes, para conferir a prova do GitHub, DEC-108), no endereço do passo 1.2, com o HTTPS do
   Traefik. A `N8N_ENCRYPTION_KEY` fica guardada fora da VPS.
   - **Como uma variável entra no n8n do Toada:** o modelo "n8n with Postgres" lista as variáveis uma a uma no
     `environment:` do serviço `n8n`, no próprio Compose. A aba Environment do Dokploy só chega ao n8n quando o Compose
     a cita com `${NOME}` (ex.: `- GENERIC_TIMEZONE=${GENERIC_TIMEZONE}`); o que vale é o que o `environment:` diz.
     Então: Dokploy › projeto
     **toada** › o serviço Compose › a aba do Compose (o editor do `docker-compose.yml`) › dentro de `n8n:` ›
     `environment:`, acrescentar a linha (ex.: `- NODE_FUNCTION_ALLOW_BUILTIN=crypto`) › **Save** › **Deploy**. Conferir
     que a imagem continua fixa em `n8nio/n8n:2.40.5` (o modelo vem com `latest`). O task runner do n8n 2.x roda dentro
     do mesmo serviço, então a variável basta ali.
8. **O fuso do n8n: arrumação (01/12/2026).** Na aba Environment do projeto **toada** no Dokploy está
   `GENERIC_TIMEZONE=Europe/Berlin` (o padrão do modelo), e o item 7 pede `America/Sao_Paulo`.
   - **O que já está certo:** os workflows 00 a 03 fixam o fuso de Brasília em `settings.timezone`
     (`America/Sao_Paulo`), e o fuso do workflow vence o `GENERIC_TIMEZONE`. A publicação manda o `timezone` ao n8n e
     republica o workflow se ele estiver diferente lá (`scripts/n8n_api.mjs`, DEC-108). O único gatilho com hora é o do
     02 (Limpeza): todo dia às 3h30 no fuso do workflow, ou seja, **3h30 de Brasília** (6h30 em UTC), mesmo com Berlim
     no Dokploy. O `001_sistema.sql` grava a última rodada com `AT TIME ZONE 'America/Sao_Paulo'`, sem depender do n8n.
   - **Por que corrigir mesmo assim:** o `GENERIC_TIMEZONE` é o fuso de qualquer workflow que não diga o seu (um
     criado na tela do n8n, por exemplo) e o fuso padrão que a tela mostra. Com Brasília lá também, um esquecimento não
     vira um horário quatro horas errado (cinco no horário de verão da Europa).
   - **O passo a passo (o Jean, uma vez):**
     1. Fora das 3h30 e sem nenhuma Action "Publicar no banco e no n8n" rodando (GitHub › `toada-sistema` ›
        **Actions**). Não precisa do snapshot: nada no banco muda.
     2. Dokploy › projeto **toada** › o serviço Compose (o "n8n with Postgres") › a aba do Compose (o editor do
        `docker-compose.yml`) › dentro de `n8n:` › `environment:`, procurar a linha do `GENERIC_TIMEZONE`:
        - se ela diz `- GENERIC_TIMEZONE=Europe/Berlin` (ou outro fuso escrito ali), trocar por
          `- GENERIC_TIMEZONE=America/Sao_Paulo`;
        - se ela diz `- GENERIC_TIMEZONE=${GENERIC_TIMEZONE}`, deixar a linha como está (o valor vem da aba
          Environment, passo 3);
        - se não há a linha, acrescentar `- GENERIC_TIMEZONE=America/Sao_Paulo` junto das outras do `environment:`
          do `n8n:` (não no do Postgres).
     3. Na aba **Environment** do mesmo serviço, trocar `GENERIC_TIMEZONE=Europe/Berlin` por
        `GENERIC_TIMEZONE=America/Sao_Paulo`, para as duas telas dizerem o mesmo (mesmo quando o Compose não lê esta aba).
     4. Antes de salvar, conferir que nada mais mudou no Compose: a imagem continua `n8nio/n8n:2.40.5`, e seguem lá o
        `NODE_FUNCTION_ALLOW_BUILTIN=crypto`, o `EXECUTIONS_DATA_SAVE_ON_SUCCESS=none` e o
        `EXECUTIONS_DATA_PRUNE=true`.
     5. **Save** (no editor do Compose e na aba Environment) › **Deploy**. O n8n reinicia em alguns segundos; nesse
        tempo, os webhooks não respondem. O Postgres e os dois bancos (o do n8n e o `toada`) ficam como estão: **nenhum
        dado é apagado**.
   - **O que conferir depois:**
     1. O n8n abre e pede a entrada de sempre; em **Overview**, os workflows 00 a 03 continuam ligados.
     2. Abrir o 02 › **⋯** › **Settings** › **Timezone**: ele continua `America/Sao_Paulo`. Abrir a lista do campo
        (sem mudar nada): a primeira opção agora diz "Default - America/Sao_Paulo". Fechar sem salvar (o X no canto).
     3. Em **Executions**, na manhã seguinte: o 02 rodou com sucesso às 3h30 (a lista mostra a hora no fuso do iPad,
        o de Brasília).
     4. Se o n8n não abrir depois do Deploy: Dokploy › o serviço Compose › **Logs** do `n8n`, e chamar o orquestrador
        com a mensagem (sem copiar nenhuma senha ou chave que apareça ali).

### 3. O n8n — feito em 01/12/2026

1. A conta de dono do n8n, com a autenticação em dois fatores.
2. A **chave da API** (Configurações › n8n API), no segredo `N8N_API_KEY` (passo 4).
3. O conector **"n8n Toada"** no Claude, só para ler: o orquestrador confere os workflows por ele. Nenhum workflow fica
   com "Available in MCP" (DEC-106).
4. As credenciais (ficam só no n8n, nunca no repositório; os workflows as usam pelo nome):
   - **"Banco do Toada"** (Postgres): o nome interno do serviço do Postgres no Compose (o mesmo `DB_POSTGRESDB_HOST`
     do n8n), porta 5432, banco `toada`, usuário `toada_n8n`, SSL `disable` (DEC-110, passo 2.3);
   - **"Token do deploy (GitHub)"** (Header Auth, cabeçalho `X-Deploy-Token`, o valor do `DEPLOY_TOKEN`): a que o
     Webhook do workflow 00 confere (DEC-106), criada pelo Jean antes do primeiro deploy;
   - as outras entram com a entrega que as usa: a OpenAI, o envio de e-mail (a chave do Resend, DEC-111), as chaves VAPID do Web Push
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
- **E-mail de envio (DEC-111):** o Resend, com o domínio **duartecavalheiro.com**, que o Jean já tem verificado, até o
  Toada ter domínio próprio (DEC-103). A chave vem pelo orquestrador quando o fluxo da conta for
  construído (entrega 1, item 2).
- **Polar** (antes da entrega 3) e **Zepp** (na entrega 6): as tarefas de `questoes-abertas.md`.

### 6. Antes do primeiro usuário de verdade

1. **A restauração do backup da VPS testada** (DEC-110): o banco do app vai junto com a cópia da VPS inteira da
   Hostinger. Nenhum usuário de verdade entra antes de uma restauração de teste dar certo.
2. **O e-mail do código no domínio do Toada** (DEC-111), quando houver o domínio (Q-183): a troca muda o remetente que
   a pessoa vê, então vem antes do primeiro usuário de verdade.
3. As tarefas jurídicas de `questoes-abertas.md` que valem para o lançamento: a revisão geral de dados e saúde (Q-006)
   com um advogado (DEC-110); o Resend na Política de Privacidade e, se for o caso, nas cláusulas-padrão (DEC-111);
   a aferição de idade (Q-064), o que o responsável vê (Q-065), o encarregado de dados (Q-013), os textos fixos de
   segurança (Q-016) e a licença do n8n para os tokens dos relógios (Q-173, antes da entrega 3).

## Questões abertas para o Jean

As Q-175 a Q-179, a Q-181, a Q-182 e a Q-185 foram respondidas (DEC-095 a DEC-099, DEC-101, DEC-102 e DEC-105), e a
Q-061 também (a VPS fica em São Paulo). A Q-180 (o Supabase como operador) saiu com o Supabase (DEC-110), e a Q-184
(o e-mail dos códigos) virou a DEC-111. Fica uma, também em [questoes-abertas.md](../questoes-abertas.md):

1. **Q-183 Antes do lançamento: a marca, o @ e o domínio** (DEC-103). A busca e o pedido de "Toada" no INPI (classes
   9, 41, 42 e 44), o @ no Instagram e o domínio (o `toada.app` e o `toadaapp.com.br` estavam livres em
   01/12/2026; [pesquisa/marca.md](../pesquisa/marca.md)). Tarefa do Jean.
