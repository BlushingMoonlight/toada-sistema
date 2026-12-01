# Fase 3: o plano

Escrito em 21/11/2026, no fechamento da Fase 2 (DEC-092). Atualizado em 01/12/2026: o banco é o Supabase (DEC-093) e
o Merge é do orquestrador (DEC-094). A Fase 3 põe o Boora de pé: o servidor (o n8n no Dokploy e o banco no Supabase),
a IA de verdade e as telas reais, a partir do protótipo. **Este documento não começa o código:** diz o que
entra em cada entrega, em que ordem, como se testa e o que o Jean precisa fazer antes da entrega 1.

## O que a Fase 3 recebe pronto

- **O fluxo** (`docs/fluxo/`): a árvore, as jornadas, o dicionário de dados, o motor, a IA, a assinatura, o
  administrador, a arquitetura (os workflows de 00 a 78, as tabelas e os webhooks) e os 18 cenários de personas.
- **O desenho** (`docs/design/` e o protótipo no `boora`): cerca de 390 telas em HTML, com os estados, as versões de 14 a
  17, os tokens e os componentes. Cada tela declara o seu código da árvore (`data-tela`).
- **A conferência** (`scripts/conferir_fase2.mjs`): continua rodando em todo PR. Na Fase 3, ela segue conferindo o
  protótipo, que vira a referência das telas reais.
- **A base técnica** (`conhecimento/`): 47 protocolos em rascunho, esperando o CRN e o CREF (Q-155).

## Como cada entrega trabalha

```mermaid
flowchart LR
    A["SQL novo<br/>sql/NNN_assunto.sql"] --> B["Workflows<br/>n8n/NN - Área - Nome.json"]
    B --> C["Telas reais<br/>a partir do protótipo"]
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
3. **As telas reais**, no `boora`, a partir do protótipo: a mesma tela (o mesmo `data-tela`), os mesmos textos e os
   mesmos tokens, trocando os dados de exemplo pelas chamadas aos webhooks de `arquitetura.md`. O protótipo fica como
   está, como referência. O `verificar_design.mjs` vale também para as telas reais.
4. **Os testes**, antes do Merge (ver "Os testes", abaixo).
5. **PR em par** (`boora` e `boora-sistema`), em português, com a ordem do Merge e os links dos PRs no fim. A sessão
   abre os PRs, roda os conferidores e o revisor e para; o orquestrador confere e dá o Merge com a CI verde (DEC-094).
   PR que apaga dado em produção espera o ok do Jean.

## As entregas

A ordem é a de `arvore.md` e `arquitetura.md` (DEC-010, DEC-027, DEC-084). Cada entrega só começa depois do Merge da
anterior e de o Jean testar num iPhone e num iPad de verdade (Q-060).

| Entrega | O que a pessoa ganha | Workflows | SQL (proposta de arquivos) |
| --- | --- | --- | --- |
| **1. Base** | O começo (com 14 a 17 e o responsável), o Hoje, a conversa com a Dani, a comida (foto, código, busca, repetir, texto), a água, as metas e o "Por que", a segurança, os avisos básicos, Você e privacidade, a assinatura e a área do administrador | 00 a 04; 10 a 15; 20 a 24; 30 a 36; 50 a 52; 70 e 71; 75 a 78 | `001_sistema` (os SQL aplicados, o estado dos workflows, as falhas, os textos fixos); `002_conta`; `003_corpo_saude`; `004_objetivos_metas`; `005_comida_agua`; `006_personal`; `007_avisos`; `008_assinatura`; `009_admin`; `010_base_tecnica` |
| **2. Musculação** | Os planos, o treino de hoje, o treino em andamento, o fim do treino, o histórico, o exercício, o plano da semana, o ciclo e o deload, o teste de campo | 40, 41 e 44 | `011_treino` (exercícios, planos, sessões, séries) |
| **3. Corrida, caminhada e bike** | Os planos até 21 km, o preparo do dia (água, sal e comida), registrar a atividade, o clima. A Polar inteira: conectar com o consentimento, o treino importado, a regra que junta, a análise da sessão, os padrões de risco, desconectar | 42 e 63; 43, 45, 47, 48 e 49 | `012_atividades_clima`; `013_relogios` (conexões, tokens cifrados numa tabela separada, treinos importados, amostras, dados do dia) |
| **4. Evolução** | O peso pela tendência, as medidas e a bioimpedância, a gordura estimada, a força, a corrida e a bike, o resumo e o ajuste da semana, os exames (e os do adolescente, pelo responsável), o retorno do mês e o relatório, os testes, os itens do Modo profissional | 60 a 62; 64 a 66; o Modo profissional no 35, 36 e 40 | `014_evolucao` (pesagens e medidas, se não vieram na 1); `015_exames`; `016_testes_retorno` |
| **5. Voz** | Registrar falando; entrar com a Apple ou o Google | a voz no 30; Apple e Google no 10 | — (as tabelas da 1 bastam) |
| **6. Zepp** (por último) | A Zepp, igual à Polar | 46; a parte da Zepp no 43 e no 49 | — (as tabelas da 3 bastam) |

### Entrega 1, em mais detalhe

É a maior, porque leva junto tudo o que as outras usam. A ordem dentro dela:

1. **O sistema (00 a 04):** a ligação com o GitHub de pé, antes de qualquer outro workflow (DEC-005). O primeiro PR da
   Fase 3 é só isto: o `001_sistema.sql`, os workflows 00 a 03 e as duas Actions. O 04 publica `conhecimento/` (só o
   que está `aprovado` vale para o motor e para a Dani).
2. **A conta (10 a 15):** entrar pelo código, o começo, os consentimentos, meus dados, excluir e o responsável.
3. **O administrador (75 a 78):** cedo, porque é o único lugar das falhas (DEC-018). A entrada com o código e o lembrar
   aparelho, o Hoje do administrador com "O servidor não respondeu" e as rotinas paradas.
4. **O personal (20 a 24)** e **a comida (30 a 36):** o Hoje, a conversa, a foto, as metas e o "Por que".
5. **Os avisos (50 a 52)** e **a assinatura (70 e 71):** com o Asaas em teste primeiro (a chave "Cobrança em teste" do
   administrador) e em produção só depois do teste de ponta a ponta.

### As telas reais

- **Onde:** no `boora`, numa pasta nova do app (o nome sai no primeiro PR de tela), servida pelo GitHub Pages em `app.`
  do domínio (DEC-015). O protótipo continua em `prototipo/`, com `noindex`.
- **Como:** cada tela real nasce da tela do protótipo com o mesmo `data-tela`: o mesmo HTML e os mesmos tokens; os
  números de exemplo viram chamadas aos webhooks (`arquitetura.md`, "Webhooks que o app chama"). O `prototipo.js` não
  vai para o app; o `boora.js` (datas e tema) vai.
- **O que entra junto:** o manifesto e o service worker (para instalar na Tela de Início e receber Web Push), a sessão
  por token guardado no aparelho, a fila do que foi registrado sem internet.

## Os testes

| Teste | O que confere | Quando |
| --- | --- | --- |
| **Cenários** (Action "Rodar os cenários", workflow 78) | Os 18 cenários de `cenarios.md`: cada persona entra no motor e o resultado bate com o esperado (gasto, metas, proteína, água, limites, alertas), com a margem escrita no cenário. Os `[limite]` não têm margem | Em todo PR que muda `conhecimento/`, o motor (21, 34, 35, 36, 40, 44, 47, 48, 61) ou o SQL das metas; antes do Merge |
| **Jornadas** | As 24 jornadas clicadas nas telas reais, com a mesma conta de toques do protótipo (o `conferir_fase2.mjs` estendido às telas reais) | Em todo PR de tela |
| **Design** | O `verificar_design.mjs`: tokens, contraste, alvos, texto, um botão principal, datas e palavras | Em todo PR do `boora` |
| **Segurança** | Os limites fixos (motor.md), as mensagens fixas (voz.md, seção 7; ia.md, seção 9) e as regras de 14 a 17: um teste por limite, sempre por cima do protocolo | Em todo PR que muda o 21 ou um texto fixo |
| **Webhooks** | Cada webhook sem sessão é recusado pelo porteiro; nenhum devolve dado de outra pessoa; o administrador nunca devolve conteúdo de saúde | Em todo PR de workflow |
| **No aparelho** | O Jean instala no iPhone e no iPad, faz as jornadas da entrega e liga os avisos (Q-060) | Antes do Merge de cada entrega |

Os cenários usam só as personas inventadas; nenhum teste usa dado de pessoa real.

## Antes da entrega 1: o que o Jean faz

Um passo a passo, na ordem. Nenhum destes passos põe senha, token ou chave no GitHub fora dos segredos das Actions, nem
em PR, Issue ou commit.

### 1. O domínio

1. Registrar o domínio (Q-009: `boora.com.br` se estiver livre; senão, `boora.app` ou parecido).
2. No DNS, criar:
   - `app` → GitHub Pages (um registro CNAME para `blushingmoonlight.github.io`);
   - `api` → o IP da VPS da Hostinger (um registro A).
3. Conferir no painel da Hostinger em que país fica a VPS (Q-061). O n8n passa os dados de saúde: fora do Brasil, é
   transferência internacional. A região do banco no Supabase é a Q-175.

### 2. O banco no Supabase e o n8n no Dokploy (DEC-003, DEC-093)

**Este passo só começa depois das respostas às Q-175 a Q-179** (no fim deste documento; a Q-180, jurídica, vale antes do primeiro usuário). Nenhum projeto no Supabase
foi criado ainda.

1. **Supabase:** criar o projeto **boora** na conta do Supabase, com a autenticação em dois fatores na conta, na região
   e no plano da Q-175. O banco do app é o Postgres desse projeto. Como o app chega a ele (só pelo n8n ou também
   direto, com as chaves e o RLS) é a Q-178; a entrada (a própria ou a do Supabase) é a Q-177; o backup, a Q-179.
2. **Dokploy:** no Dokploy da VPS, criar o projeto **boora**. O banco do próprio n8n (um Postgres no Dokploy, como na
   versão anterior deste plano, ou outro lugar) e o Adminer são a Q-176. Se houver um Postgres no Dokploy, ele fica
   **sem porta aberta para fora**, com uma senha forte gerada pelo Dokploy.
3. **n8n:** um serviço com a imagem oficial do n8n, numa versão fixa (não `latest`), com estas variáveis:
   - `DB_TYPE=postgresdb` e as `DB_POSTGRESDB_*` apontando para o banco do próprio n8n (Q-176);
   - `N8N_ENCRYPTION_KEY`: uma chave longa gerada uma vez e guardada fora da VPS (sem ela, as credenciais do n8n se
     perdem);
   - `N8N_HOST=api.<domínio>`, `N8N_PROTOCOL=https`, `WEBHOOK_URL=https://api.<domínio>/`;
   - `GENERIC_TIMEZONE=America/Sao_Paulo`;
   - `EXECUTIONS_DATA_SAVE_ON_SUCCESS=none` (as execuções que dão certo não guardam o conteúdo, que pode ter dado de
     saúde) e `EXECUTIONS_DATA_PRUNE=true`.
4. **HTTPS:** no Dokploy, o domínio `api.<domínio>` no n8n, com o certificado do Let's Encrypt pelo Traefik.
5. **Adminer** (se ficar, Q-176): um serviço Adminer, **parado**. Só ligar quando precisar olhar o banco, com o domínio
   e o HTTPS, e parar de novo logo depois.

### 3. O n8n

1. Criar a conta de dono do n8n, com a autenticação em dois fatores.
2. Em Configurações › n8n API, criar uma **chave da API** (vai para o GitHub, no passo 4).
3. Criar as credenciais (ficam só no n8n, nunca no repositório):
   - o Postgres do Supabase (o banco do app), com um usuário que não é o dono do banco e a conexão com SSL (direta
     ou pelo pooler, Q-178);
   - a OpenAI (a chave da API da conta do Boora);
   - o e-mail de envio (SMTP), para os códigos de entrada e os avisos;
   - as chaves VAPID do Web Push (como na RXSync);
   - o Asaas, em teste (sandbox) primeiro;
   - o `DEPLOY_TOKEN` (o mesmo do passo 4), que o workflow 00 confere.

### 4. O GitHub

1. No `boora-sistema`, em Settings › Secrets and variables › Actions, criar os segredos (DEC-005):
   - `N8N_URL` = `https://api.<domínio>`;
   - `N8N_API_KEY` = a chave do passo 3.2;
   - `DEPLOY_TOKEN` = um texto aleatório longo, o mesmo da credencial do workflow 00.
2. Proteger a `main` do `boora-sistema` e do `boora`: Merge só por PR, com as Actions passando ("Conferir a Fase 2",
   "Verificar conhecimento" e "Verificar design").
3. No `boora`, em Settings › Pages, o domínio `app.<domínio>`, com "Enforce HTTPS".

### 5. As contas de fora

- **OpenAI:** a conta do Boora, com o pedido de retenção zero para os dados de saúde (Q-156) e as cláusulas-padrão da
  ANPD (tarefa jurídica).
- **Asaas:** a conta do Boora, primeiro em teste. A produção só depois do teste de ponta a ponta da assinatura.
- **E-mail de envio:** um serviço de SMTP com o domínio verificado (SPF e DKIM), para o código chegar na caixa de
  entrada e não no spam.
- **Polar** (antes da entrega 3) e **Zepp** (na entrega 6): as tarefas de `questoes-abertas.md`.

### 6. Antes do primeiro usuário de verdade

As tarefas jurídicas de `questoes-abertas.md` que valem para o lançamento: a revisão geral de dados e saúde (Q-006), a
aferição de idade (Q-064), o que o responsável vê (Q-065), o encarregado de dados (Q-013), os textos fixos de segurança
(Q-016), a licença do n8n para os tokens dos relógios (Q-173, antes da entrega 3) e o acordo com o Supabase (Q-180).

## Questões abertas para o Jean

Nenhuma de produto. Com o Supabase (DEC-093), o passo 2 de "Antes da entrega 1" depende destas respostas, que não
foram decididas sozinhas. Ficam também em [questoes-abertas.md](../questoes-abertas.md), com as outras tarefas.

1. **Q-175 A região e o plano do Supabase.** Em que região fica o projeto (sugestão: São Paulo, para os dados de saúde
   não saírem do Brasil) e em que plano (o gratuito pausa o projeto parado e não tem a cópia diária do plano pago; o pago
   tem custo fixo por mês). Muda o passo 2 e a Q-180.
2. **Q-176 O banco do próprio n8n e o Adminer.** Antes, o n8n guardava as suas credenciais e execuções num banco `n8n`
   no Postgres do Dokploy, e o Adminer servia para olhar o banco do app. Com o app no Supabase: o banco do n8n fica num
   Postgres no Dokploy (como antes) ou vai para outro lugar? E o Adminer ainda é preciso, já que o Supabase tem o
   próprio painel? (Sugestão: o banco do n8n no Dokploy, separado dos dados de saúde, e sem Adminer.)
3. **Q-177 A entrada.** O desenho prevê a entrada própria: o código de 6 dígitos no e-mail, a sessão por token com só
   o hash no banco, o porteiro (workflow 03) e, na entrega 5, a Apple e o Google pelo workflow 10. O Supabase tem uma
   entrada pronta que faz isso (código no e-mail, Apple e Google). Manter a própria, no n8n, ou usar a do Supabase?
   Muda os workflows 03 e 10 a 15, a sessão no app e a área do administrador; falta conferir se as telas e os toques
   ficam iguais.
4. **Q-178 Por onde o app chega ao banco.** Só pelo n8n (como desenhado: o app nunca fala com o banco) ou também
   direto ao Supabase (com a chave pública no app e o RLS em toda tabela)? (Sugestão: só pelo n8n, que mantém o
   porteiro e a área do administrador como estão.) Mesmo só pelo n8n, o Supabase não fica fechado sozinho: a API de
   dados vem ligada para o esquema `public`, e é preciso desligá-la, usar outro esquema ou ligar o RLS sem regras.
   Muda também como o n8n se conecta: a conexão direta do Supabase é só IPv6 (sem o adicional de IPv4), e da VPS
   pode ser preciso o pooler em modo sessão, para o workflow 00 aplicar o SQL numa transação.
5. **Q-179 O backup.** Antes, a cópia diária do Dokploy, com o destino fora da VPS. No Supabase: basta a cópia do
   próprio plano (Q-175) ou também uma cópia (dump) guardada fora do Supabase, com prazo de guarda? Quem roda a cópia
   (uma Action, o n8n) e onde ela fica, já que tem dado de saúde?
6. **Q-180 (tarefa jurídica) O Supabase como operador.** O acordo de tratamento de dados com o Supabase, a
   transferência internacional se a região for fora do Brasil (Q-175) e o que a Política de Privacidade do Boora diz
   sobre onde ficam os dados.
