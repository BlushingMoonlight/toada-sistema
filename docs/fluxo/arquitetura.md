# Arquitetura (rascunho)

Escrito em 19/11/2026. Atualizado em 20/11/2026 (frente profissional) e em 01/12/2026 (o sistema no ar: os workflows 00 a 03 e as tabelas do grupo Sistema, DEC-106; o banco no Postgres do Dokploy, DEC-110). **O resto é rascunho.** Serve para ver se o esqueleto cabe na infraestrutura
decidida (DEC-003: o n8n no Dokploy da VPS da Hostinger; DEC-110: o banco no Postgres do mesmo projeto) e na ligação com o GitHub (DEC-005) e para a Fase 3 começar com um mapa. As escolhas técnicas vêm de
[tecnico.md](../pesquisa/tecnico.md); os nomes dos dados, de [dados.md](dados.md).

## O desenho

```mermaid
flowchart LR
    A["App no iPhone ou iPad<br/>(site na Tela de Início)"]
    GP["GitHub Pages<br/>repositório toada (DEC-015)"]

    subgraph VPS["VPS Hostinger com Dokploy"]
        API["Traefik do Dokploy<br/>endereço automático, HTTPS (DEC-103)"]
        N["n8n"]
        subgraph PG["Postgres do modelo, sem porta pública (DEC-110)"]
            N8DB[("banco do n8n<br/>(sem dado de saúde)")]
            DB[("banco toada, esquema toada<br/>(dados do app)")]
        end
    end

    subgraph GH["GitHub: toada-sistema"]
        CP["Action: Cópia diária do n8n"]
        PB["Action: Publicar no banco e no n8n"]
        KB["conhecimento/<br/>(protocolos, DEC-051)"]
        RC["Action: Rodar os cenários<br/>(PR que muda conhecimento/)"]
    end

    IA["Anthropic: o Claude<br/>(texto e visão, DEC-186)"]
    SITE["Site de apresentação<br/>(o pedido de acesso, DEC-150)"]
    ADM["Área do administrador<br/>(só o Jean)"]
    OFF["Open Food Facts"]
    EM["E-mail"]
    WP["Web Push<br/>(Apple, Google)"]
    CL["Clima"]
    ST["Polar (entrega 3), DEC-084<br/>(a Zepp saiu, DEC-203)"]

    A -- "baixa o app" --> GP
    A -- "chamadas com o token" --> API --> N
    N -- "usuário toada_n8n, rede interna<br/>(DEC-110)" --> DB
    N --> N8DB
    N --> IA
    N --> OFF
    N --> EM
    N --> WP --> A
    N --> CL
    ST -- "webhook assinado (Polar)" --> N
    N -- "busca os dados<br/>com o token cifrado" --> ST
    SITE -- "pedido de acesso" --> API
    ADM -- "sessão do Jean" --> API
    CP -- "lê os workflows pela API<br/>e grava em n8n/" --> N
    PB -- "no Merge: publica workflows<br/>e manda os sql/ ao 00" --> N
    KB -.-> PB
    PB -- "no Merge: manda conhecimento/<br/>ao 04" --> N
    KB -.-> RC
    RC -- "antes do Merge: cenários<br/>pelo 78 (DEC-067)" --> N
```

- **Infraestrutura (DEC-003, DEC-110):** o n8n e o banco ficam no projeto do Toada no Dokploy da VPS do Jean na
  Hostinger, em São Paulo, e o Traefik do Dokploy cuida do HTTPS. O banco do app é o banco `toada` do Postgres do modelo
  "n8n with Postgres" (ADR 0012 do `saas-standards`), separado do banco do próprio n8n, **sem porta pública e sem
  Adminer**. **O app só fala com o n8n:** as tabelas ficam no esquema `toada`, e o n8n conecta pela rede interna com o
  usuário `toada_n8n`, dono do banco e do esquema, sem acesso às tabelas do n8n; o workflow 00 aplica os `sql/` com ele.
  A entrada é a própria, pelo n8n. A cópia é o backup da VPS inteira, com a restauração testada. O Supabase
  (DEC-093, 30/11/2026) saiu em 01/12/2026.
- O app é estático (HTML, JS, CSS e o service worker), servido pelo GitHub Pages (DEC-015) em
  `https://blushingmoonlight.github.io/toada/`, sem domínio próprio, de vez (DEC-103, DEC-203), com caminhos relativos
  (o escopo do app é o `/toada/`). A API fica no endereço automático do Dokploy (um nome em `sslip.io`), na frente do
  n8n. Como a sessão vai por token no cabeçalho, os dois endereços diferentes não mudam nada (ver
  [tecnico.md](../pesquisa/tecnico.md), seção 1).
- **Ligação com o GitHub (DEC-005), igual à RXSync:** a Action "Cópia diária do n8n" grava os workflows em `n8n/`; a
  Action "Publicar no banco e no n8n", no Merge, publica os workflows alterados e manda os `sql/` novos ao workflow 00,
  que os aplica. Segredos no GitHub: `N8N_URL`, `N8N_API_KEY` e `DEPLOY_TOKEN`. No ar desde 01/12/2026 (DEC-106):
  primeiro o 00 e o 01, depois os SQL, depois o resto; a regra de cada workflow do sistema fica numa função do esquema
  `toada`, e o conferidor `scripts/conferir_n8n.mjs` roda em todo PR que mexe em `n8n/` ou `sql/`.
- Entrada por código de 6 dígitos no e-mail; sessão por token guardado no app, só com o hash no banco.
- **Todo webhook começa pelo mesmo subworkflow porteiro (workflow 03)**, que valida a sessão. Nenhum workflow confia em dado do
  pedido para saber quem é a pessoa.
- **A foto do prato não é guardada** (DEC-029): o app reduz a foto, o n8n manda para a IA, grava os itens e descarta a
  imagem. O mesmo vale para o laudo de exame e a foto do relatório de bioimpedância: apagados depois que a pessoa
  confirma os números (DEC-065, DEC-066).
- **A base técnica** fica em `conhecimento/` e chega ao banco pelo workflow 04; a Dani busca nela pelo workflow 24
  (seção "A base técnica", abaixo).
- Chaves (IA e e-mail) só nas credenciais do n8n. A chave VAPID do Web Push é a exceção: é sorteada dentro do banco
  (`toada.vapid`, sql/043) e nunca sai dele, a não ser para o workflow 51 assinar (DEC-212). Nada no repositório `toada`.
- **Relógios (DEC-084 a DEC-087, DEC-203):** a Polar se conecta por OAuth 2.0 (workflow 43); a Zepp saiu (DEC-203), e
  o que segue sobre ela fica só como registro do desenho. O `client_secret` de cada
  uma fica nas credenciais do n8n; o token de cada pessoa fica **cifrado** no banco, com a chave nas credenciais do
  n8n. A Polar avisa por webhook assinado (45). Os dados passam pela regra que junta e pelos padrões
  de risco (47) e viram a análise da sessão (48); o 49 confere tudo uma vez por dia.

## A base técnica (DEC-051, DEC-053)

Os protocolos de nutrição e de treino e o catálogo de exercícios ficam em arquivos na pasta `conhecimento/` deste
repositório, cada um com o cabeçalho de `id`, versão, para quem vale, regras, fontes, `estado` (rascunho, em revisão,
aprovado), `aprovado_por` e `aprovado_em` (DEC-051).

```mermaid
flowchart LR
    PR["PR que muda conhecimento/<br/>(o CRN ou o CREF assina o cabeçalho)"]
    RC["Action: Rodar os cenários<br/>workflow 78"]
    M["Merge do orquestrador<br/>(CI verde, DEC-094)"]
    PB["Action: Publicar no banco e no n8n"]
    W04["04 - Publicar conhecimento"]
    T[("protocolos<br/>trechos_protocolo<br/>exercicios")]
    MO["Motor<br/>(34, 40, 44, 61)"]
    W24["24 - Base<br/>(busca da Dani)"]
    AD["Área do administrador<br/>(Protocolos, 78)"]

    PR --> RC --> M --> PB --> W04 --> T
    T -- "só estado: aprovado" --> MO
    T -- "só estado: aprovado" --> W24
    T -- "tudo, com o estado" --> AD
```

- **Onde fica:** os arquivos de `conhecimento/` são a fonte; o banco guarda a cópia publicada. Nada se edita no banco
  nem na área do administrador. Aprovar é um PR que muda o `estado` e assina o cabeçalho.
- **Antes do Merge (DEC-067):** toda mudança de protocolo roda os cenários de `cenarios.md`. A Action "Rodar os
  cenários" roda o motor do app sobre os cenários com a versão nova e diz se cada cenário passou. Cenário que não
  passa segura o Merge (menos o teste pendente de uma questão do Jean, DEC-158). No Merge, as amostras vão ao workflow
  78, que as grava.
- **No Merge:** a Action "Publicar no banco e no n8n" manda os arquivos de `conhecimento/` ao workflow 04 (o que não
  mudou o banco reconhece pelo resumo e não regrava) e, no fim, a lista do que está na pasta: o que saiu fica retirado
  e deixa de valer. Vai com o mesmo token do workflow 00 e a prova do GitHub (OIDC) feita para o 04 (DEC-124). O 04 grava `protocolos`, `trechos_protocolo` (os
  pedaços para a busca) e `exercicios` (o catálogo, com `padrao_movimento` e `regiao_carga`, DEC-059).
- **Só `estado: aprovado` vale.** O motor e a busca da Dani leem só a versão aprovada mais nova. O rascunho e o "em
  revisão" ficam guardados para o administrador ver. Sem protocolo aprovado para um assunto, o motor usa as fórmulas
  de [motor.md](motor.md) (o protocolo "rascunho", como hoje) e a Dani usa as regras fixas e indica o profissional
  (DEC-053).
- **O registro do número:** cada meta, plano, proposta e `historico_metas` grava `protocolo_usado` (id e versão), para
  "Por que este número" e para auditar.
- **A busca da Dani (workflow 24):** a busca de texto do Postgres (em português) nos `trechos_protocolo` aprovados,
  filtrada pela faixa da pessoa (adulto ou 14 a 17) e pelo estado do Modo profissional. Vetores (pgvector) são
  opcionais: entram só se a busca de texto não achar bem os trechos, sem mudar o resto. A busca não manda nada à IA;
  quem chama (20, 22, 23, 50) põe os trechos no contexto.
- **O Modo profissional (DEC-052):** a chave fica em `admin_chaves` (`modo_profissional`). O motor e o 24 leem a chave
  e o estado do protocolo de cada item: o item só existe com a chave ligada **e** o protocolo aprovado.
- **Os limites fixos ficam por cima** (DEC-051): a conferência de segurança (workflow 21) roda depois do protocolo e
  corta o que passar dos limites e das regras de 14 a 17.

## Faixas de número dos workflows (DEC-030)

Nome `NN - Área - Nome`, arquivo com o mesmo nome (ver o `CLAUDE.md`).

| Faixa | Área |
| --- | --- |
| 00–09 | Sistema (aplicar SQL, erros, limpeza, porteiro, publicar o conhecimento) |
| 10–19 | Conta (entrada, sessão, consentimento, exclusão) |
| 20–29 | Personal (conversa, contexto, memória, propostas, segurança, base) |
| 30–39 | Comida (refeição, foto, código, água, metas, ideias, nutrientes) |
| 40–49 | Treino (planos, sessões, atividades, integrações, ciclo) |
| 50–59 | Avisos (agenda, envio, resumo da semana) |
| 60–69 | Evolução (peso, tendência, ajuste da semana, medidas, exames, retorno do mês) |
| 70–79 | Administrador (a assinatura saiu, DEC-150) |

## Workflows (rascunho)

| Nº | Nome | Disparo | O que faz |
| --- | --- | --- | --- |
| 00 | `00 - Sistema - Aplicar SQL (GitHub)` | Webhook `POST /aplicar-sql`, chamado só pela Action "Publicar no banco e no n8n" | Confere o token de publicação (a credencial "Token do deploy (GitHub)" no próprio Webhook) e a prova do GitHub (OIDC) de que vem da Action na `main`; aplica o SQL numa transação pela `toada.aplicar_sql` e anota em `sql_aplicados`; antes do `001_sistema.sql`, o 00 cria só o aplicador (o mesmo texto do 001) e manda o 001 por ele; o SQL nunca vai por expressão; a assinatura da prova pelo `crypto` do Node (DEC-005, DEC-106 a DEC-108) |
| 01 | `01 - Sistema - Falhas` | Erro em qualquer workflow (o workflow de erro de todos) | Registra o workflow, o nó e o tipo do erro (a classe e o código, nunca a mensagem) na tabela `falhas` pela `toada.registrar_falha`; o aviso aparece **só** na área do administrador (DEC-018, DEC-106). O erro do banco que um workflow trata e responde à pessoa ("tente de novo") não para o workflow: cada um grava pela mesma função, no "Registrar falha do banco", com o nó e o código do Postgres (DEC-189) |
| 02 | `02 - Sistema - Limpeza` | Todo dia, às 3h30 | Chama a `toada.limpeza_diaria()`: apaga os códigos de entrada depois de 1 dia, as sessões encerradas ou vencidas depois de 30 dias, os dados das contas excluídas depois dos 7 dias para desfazer e o responsável sem vínculo vivo (DEC-030, DEC-125); os pedidos de acesso pelos prazos de [acesso.md](acesso.md) (DEC-150). Cada grupo de tabelas acrescenta a sua regra à função (DEC-106) |
| 03 | `03 - Sistema - Porteiro` | Chamado por todos os webhooks do app | Chama a `toada.porteiro(token)`, que confere o SHA-256 do token na tabela `sessoes` (90 dias sem uso, 365 no máximo): devolve quem é (a pessoa ou o responsável, com a faixa e o estado da conta) ou a recusa (DEC-106, DEC-125) |
| 04 | `04 - Sistema - Publicar conhecimento` | Webhook, chamado só pela Action "Publicar no banco e no n8n" | Confere o token e a prova do GitHub, como o 00; chama a `toada.publicar_conhecimento`, que grava `protocolos`, `trechos_protocolo` e `exercicios`; só `estado: aprovado` passa a valer para o motor e para o 24 (vistas `protocolos_vigentes` e `exercicios_vigentes`); o rascunho fica guardado para o administrador ver; versão aprovada não muda (DEC-051, DEC-124) |
| 10 | `10 - Conta - Entrar` | Webhook (`/entrar/codigo`, `/entrar/confirmar`, `/sair`) | Manda o código pelo Resend (só no e-mail, até 5 por hora por e-mail e até 20 em 10 minutos e 200 em 24 horas por rede, DEC-129); confere o código (5 erros bloqueiam 15 minutos); cria a conta no fim do começo e a sessão; o código de conta nova só vai a um e-mail com o pedido de acesso aceito (`motivo: 'sem_acesso'`, DEC-150); encerra a sessão ou todas (`sql/005_entrar.sql` e `sql/006_limite_ip.sql`, DEC-126) |
| 11 | `11 - Conta - Começo` | Webhook (`/comeco`, `/perfil`, `/perfil/apagar`, `/perfil/medidas`, `/perfil/lesao`, `/perfil/historico-peso`, `/perfil/alerta`) | Recebe as respostas do começo ([entrada.md](entrada.md)), grava perfil, corpo, objetivo, triagem e consentimento de uma vez só, mostra o que está gravado e apaga a parte que a pessoa pedir; o modo de 14 a 17 anos fica no banco (`sql/007_corpo_saude_objetivos.sql`, DEC-130). **Muda (DEC-061):** a experiência por modalidade com o `maior_treino_recente`, o `local_treino`, a triagem própria com os dois itens a mais e o passo "Antes do déficit" (`condicoes_saude`, `medicamentos_relevantes`, `historico_ta`) |
| 12 | `12 - Conta - Consentimentos` | Webhook | Mostra os consentimentos que valem; dá ou retira um, com a versão do texto (todos se retiram, inclusive o dos dados de saúde, e sem ele nada usa dado de saúde: `toada.saude_consentida`; de 14 a 17, o que o responsável retirou só ele dá de novo; DEC-135) |
| 13 | `13 - Conta - Meus dados` | Webhook | Monta o arquivo com todos os dados da pessoa (direito de acesso e portabilidade), sem nada que sirva para entrar; cada grupo acrescenta as suas tabelas (DEC-135) |
| 14 | `14 - Conta - Excluir` | Webhook | Bloqueia a conta, agenda a exclusão, manda o e-mail com o "Desfazer" (um código de uso único, guardado só como SHA-256) e encerra as sessões; se o e-mail não sai, desfaz o pedido e a conta continua (se nem o desfazer dá certo, a falha vai ao administrador). O "Desfazer" do e-mail devolve a conta ao estado de antes, dentro dos 7 dias (DEC-135) |
| 15 | `15 - Conta - Responsável` | Webhook | De 14 a 17 anos (DEC-012, DEC-035): manda o convite ao responsável, confirma o vínculo e a conferência da idade, guarda os consentimentos e as configurações que ele controla, e abre a conta do adolescente; avisa os dois aos 18 anos |
| 16 | `16 - Conta - Pedir acesso` | Webhook (`/acesso/pedir`, `/acesso/confirmar`), chamado pelo site | O pedido de acesso (DEC-150, [acesso.md](acesso.md)): grava o pedido com o e-mail, manda o e-mail de confirmação (ou o que cabe a cada caso, sempre com a mesma resposta na tela), confirma o pedido pelo código do link; os limites da DEC-129; não guarda execução |
| 20 | `20 - Personal - Conversa` | Webhook | Monta o contexto ([ia.md](ia.md)), com a "Base" do 24 (os trechos do assunto e o estado do Modo profissional, DEC-053), na ordem que o cache aproveita (o fixo primeiro, a conversa em janela com resumo e a resposta com teto, DEC-178), chama a IA por um HTTP Request à Messages API da Anthropic, com o `cache_control` (DEC-186), passa a resposta pela segurança, grava a mensagem e a proposta. Saiu no PR 19b (`sql/031`, DEC-188) e ligou no PR da credencial "Anthropic (Toada)" (DEC-193), com a Dani `em_preparo` até o Jean publicar as instruções: o corpo pronto vem da `toada.pedido_dani` (o portão `toada.exigir_ia` dentro), a resposta é conferida pela `toada.conferir_resposta` e gravada pela `toada.gravar_conversa`; a falha da IA dá o texto fixo "a Dani volta logo" e o aviso ao 01, e a recusa do modelo, um texto fixo sem aviso (`toada.registrar_falha_ia`); o resumo, pelo modelo das tarefas curtas, roda depois de responder. O "Tentar de novo" manda o mesmo `id_local` (`sql/041`, DEC-210): a `toada.reenvio_dani`, logo depois do porteiro, devolve a resposta já gravada sem a IA, e a `toada.pedido_dani` aproveita a mensagem gravada sem gravar outra. A `memoria` ainda não: entra com V7, num PR próprio (DEC-198) |
| 21 | `21 - Personal - Segurança` | Chamado pelo 20, 22, 30, 34, 41, 47, 61 e 65 | A conferência de segurança de [motor.md](motor.md): limites, alertas, palavras de risco. Roda **depois** do protocolo. **Muda:** energia disponível baixa (DEC-055), suplemento acima do teto (DEC-056), valor crítico de exame (DEC-065), IMC por idade de 14 a 17 (DEC-066) e exame fora da faixa não crítico (DEC-065). Saiu no PR 19a (`sql/024`, DEC-180): as palavras de risco, o sinal da Dani, o alerta, os textos fixos da faixa e os limites da proposta de meta; o aviso ao responsável é um e-mail fixo pelo Resend, sem conteúdo de saúde (DEC-198, DEC-200) |
| 22 | `22 - Personal - Aplicar proposta` | Webhook | Aplica ou recusa uma proposta; grava `historico_metas` com o `protocolo_usado`. Saiu no PR 19b (`sql/031`, DEC-188), sem IA: confere a proposta (`toada.proposta_para_conferir`), passa pelo 21 e aplica pela `toada.aplicar_proposta` (um passo fixo, J3, DEC-187; se a meta mudou, cai) |
| 23 | `23 - Personal - Hoje` | Webhook | Devolve o Início: plano do dia, metas, consumo, a mensagem do dia, o que espera a pessoa. De 14 a 17, sem calorias (DEC-063); na gestação fora do Modo profissional, sem meta de calorias (DEC-054). Saiu no PR 19c (`sql/025`, DEC-181), sem IA e sem esperar por ela: o estado, o que espera a pessoa (os alertas de segurança com o texto fixo da faixa, depois a conta pausada ou aguardando o responsável), as metas do 34 sem os limites e sem as chaves de gasto e de calorias de 14 a 17, na gestação e com transtorno alimentar, e se a Dani está aberta (`pode_ir_a_ia`); a proposta (PR 19b), a mensagem do dia (a IA uma vez por dia, DEC-198), a pergunta do dia (um servidor próprio, sem IA, DEC-198), o treino (entrega 2) vêm vazios até lá. Desde o `sql/045` (DEC-216), manda também o primeiro nome, o que a pessoa comeu e a água de hoje (o Hoje não chama mais o 30), e o "Entendi" da energia baixa (`POST /hoje/entendi`) tira o aviso do Hoje sem encerrar o alerta |
| 24 | `24 - Personal - Base` | Chamado pelo 20, 22 e 50 (o 23, quando a mensagem do dia entrar, DEC-198) | Busca nos `trechos_protocolo` dos protocolos aprovados (busca de texto do Postgres; pgvector opcional), pela faixa da pessoa e pelo Modo profissional, e devolve os trechos com o id e a versão do protocolo (DEC-053). Saiu no PR 19a (`sql/024`, DEC-180), com a busca de texto, sem pgvector |
| 30 | `30 - Comida - Registrar` | Webhook | Grava uma refeição (busca, repetir, texto) e recalcula o dia. Saiu no PR 21a (`sql/026` e `sql/027`, DEC-182): a Comida do dia (C), a busca na base (TACO com as medidas do IBGE; os frequentes primeiro), os recentes para repetir, registrar, ver, mudar e apagar (com desfazer), e as preferências de V4 (restrições, escolhas, o que não gosta e o recipiente da água); o texto livre fica para a Dani (20), a foto para o 31 e o código para o 32. Sem consentimento de saúde, ou à espera do responsável, nada se lê nem se grava; de 14 a 17, na gestação e com transtorno alimentar, nenhuma caloria, carboidrato nem gordura sai; não guarda execução |
| 31 | `31 - Comida - Foto` | Webhook | A foto da refeição (C2), pela visão do Claude (o Sonnet 5.5, DEC-186). Saiu no PR da foto (`sql/032`, DEC-190): confere o pedido (o tamanho, o tipo da imagem) e a sessão, pergunta à `toada.pode_foto` (a chave `foto_prato`, a credencial, as instruções publicadas, a porta da IA e o consentimento das fotos; de 14 a 17, também o do responsável), monta o pedido no banco (`toada.pedido_foto`, com a lista fechada da TACO), põe a imagem só no corpo do HTTP, manda à Messages API e devolve a resposta à `toada.conferir_foto`, que converte os itens pela base; devolve o que foi entendido para C3, sem gravar a refeição. A foto nunca entra no banco e nenhuma execução é guardada (DEC-029). Desligado até o ensaio das 50 fotos e o SQL da `foto_credencial` (DEC-193); até lá, `foto_ligada()` é falsa e C2 abre na busca (DEC-182) |
| 32 | `32 - Comida - Código de barras` | Webhook | Procura o produto na base própria e, quando precisa, no Open Food Facts (só o código sai do Toada). Saiu no PR 21b (`sql/028`, DEC-184): o código conferido pelo dígito verificador, o produto do Open Food Facts válido por 90 dias, o código sem produto por 7, no máximo 60 perguntas por minuto, a porção sugerida (a última da pessoa ou a do rótulo) e o crédito da ODbL; o registro é o do 30 (origem `codigo`). Sem consentimento de saúde, ou à espera do responsável, nada; de 14 a 17, na gestação e com transtorno alimentar, só a proteína; não guarda execução. A busca por nome nunca vai ao Open Food Facts (DEC-198) |
| 33 | `33 - Comida - Água` | Webhook | Grava um registro de água. Saiu no PR 21a (`sql/026`, DEC-182): a água do dia com a meta (sem meta com doença renal, DEC-056), "+ água" com o recipiente da pessoa, mudar e apagar; não guarda execução |
| 34 | `34 - Comida - Metas` | Chamado e webhook | Calcula gasto e metas do dia; recebe mudança de meta. **Muda:** pelos protocolos aprovados (as fórmulas de [motor.md](motor.md) sem protocolo), grava o `protocolo_usado`; gestação e lactação sem meta de calorias fora do Modo profissional (DEC-054); doença renal sem meta de proteína (DEC-056); devolve "Por que este número" (a conta, os dados, o protocolo e a última mudança, DEC-063). Saiu no PR 17 (`sql/021`, DEC-174): a conta do Começo, "Mudar meta" dentro dos limites fixos e o `historico_metas`; não guarda execução |
| 35 | `35 - Comida - Ideias` | Chamado e webhook | Monta as ideias de refeição do dia por grupos e por horário, com trocas da mesma família, respeitando `restricoes`, `escolhas_alimentares` e `nao_gosta`; no Modo profissional, o plano de refeições com substituições e a proteína por refeição (DEC-052, DEC-063) |
| 36 | `36 - Comida - Nutrientes` | Chamado e webhook | Os grupos da semana (`grupos_semana`) e o sódio pela lupa (saíram, `sql/029`, `POST /comida/nutrientes`, DEC-185); no Modo profissional, os miligramas com faixa (`nutrientes_semana`); com exame, o lado a lado (DEC-064, DEC-065) |
| 40 | `40 - Treino - Plano` | Chamado e webhook | Monta ou ajusta os planos (IA dentro de regras). **Muda:** pelos protocolos aprovados e o catálogo; usa `local_treino` e `maior_treino_recente`; corrida até 21 km, maratona e ultra só no Modo profissional; de 14 a 17, o longão sobe no máximo 5% (DEC-059, DEC-061) Na entrega 2 (sql/037), por regra fixa e sem IA (DEC-231); a IA dentro de regras fica para depois |
| 41 | `41 - Treino - Sessão` | Webhook | Grava séries e sessões; devolve a carga sugerida; o "Senti dor" com texto fixo (DEC-234). Saiu na entrega 2 (sql/037) |
| 42 | `42 - Treino - Atividade` | Webhook | Grava corrida, caminhada e bike; calcula o gasto. Saiu no PR E3-2 (`sql/039`, DEC-250, DEC-251): registrar, mudar, apagar e listar (`POST /atividade`, `/atividade/mudar`, `/atividade/apagar`, `/atividades`), o MET do Compendium 2024 e o gasto do Toada (só 18 ou mais), a carga da sessão; e o plano de corrida, caminhada e bike (`planos_cardio`, a `toada.cardio_semana`, que o 40 lê) com a corrida de hoje e o preparo do dia (`POST /cardio/hoje`, T5) |
| 43 | `43 - Treino - Conectar relógio` | Webhook | **Saiu no PR da conexão da Polar (`sql/047`, DEC-300):** o estado, conectar, a volta, desconectar e o client id da Action; o token cifrado em `tokens_relogio`; o pedido de exclusão da conta e o retirar do consentimento mandam o token a uma fila que o 49 revoga, e o 14 não chama o 43; a volta do OAuth cai na tela Apps conectados do app, que a manda ao 43 com a sessão. Conectar (DEC-086): grava o consentimento, monta o endereço de autorização da Polar (com um `state` de uso único contra falsificação), recebe a volta, troca o código pelo token (o da Polar vale 10 minutos), **cifra** o token e, na Polar, registra a pessoa (`POST /v3/users`). Desconectar: revoga (Polar: `DELETE /v3/users/{id}`), apaga o token na hora e mantém ou apaga os dados importados, como a pessoa escolheu. |
| 45 | `45 - Treino - Polar` | Webhook da Polar (não é chamado pelo app) | **Saiu no PR do treino importado (`sql/048`, DEC-301).** Confere a assinatura HMAC SHA-256 (`Polar-Webhook-Signature`) e responde 200 na hora; depois busca o dado do evento (treino com amostras, zonas e rota; atividade do dia; sono; Nightly Recharge; FC contínua; dados físicos; SleepWise) com o token da pessoa e grava cru. Cada aviso é tratado uma vez só (`relogio_eventos_vistos`, com o momento do aviso); um 401 vence a conexão. O treino gravado passa pela regra que junta, pelo gatilho do banco (DEC-302); as voltas e o FIT entram num PR seguinte (DEC-301). Sem dado de saúde no log |
| ~~46~~ | ~~`46 - Treino - Zepp`~~ | Saiu (DEC-203): não é construído | Era o mesmo do 45 para a Zepp: os treinos em FIT, os passos, o sono, a FC de repouso, a VFC, a "bateria do corpo", o estresse e o SpO2, pelo que a parceria liberar (campos não confirmados) |
| 47 | `47 - Treino - Juntar e calcular` | Chamado pelo 42, 45 e 46; webhooks do app | **A regra que junta e os dois números das calorias saíram no banco (`sql/049`, DEC-302):** os gatilhos de `treinos_importados` e de `atividades` juntam sozinhos, e `toada.gasto_atividade` dá o combinado. **Saiu no PR dos avisos (`sql/050`, DEC-303):** o padrão de risco da FC de repouso (peça 17), num gatilho dos dados do dia, e o workflow 47 com `/relogio/avisos` (o padrão sem resposta e a pergunta da Dani na dúvida) e `/relogio/avisos/responder`; a SpO2 e o ritmo irregular esperam o dado. O resto desta linha continua desenhado: A regra que junta os treinos repetidos (peça 15 de [motor.md](motor.md), DEC-087); o gasto com os dois números (peça 16, DEC-081); a carga da sessão; a passada calculada; as linhas de base da VFC e da FC de repouso; os padrões de risco (peça 17), pela conferência do 21. Depois, chama o 48 e o 44 (sinais do deload) |
| 48 | `48 - Treino - Análise da sessão` | Chamado pelo 47 e webhook | **Saiu no PR da análise da sessão (`sql/052`, DEC-305), pelo webhook, quando a pessoa abre T11:** a regra fixa, o portão `toada.exigir_ia`, o Claude e a conferência; o clima e o aviso "chegou da Polar" ficam para depois. A peça 18: escolhe as sessões parecidas, mede as diferenças contra a menor mudança que importa, junta o contexto (sono, VFC, FC de repouso, carga, clima) e chama a IA só com isso (sem a rota, sem o traçado do ECG); grava `analise_sessao` com o `protocolo_usado` e pede ao 50 o aviso "chegou da Polar" (DEC-088) |
| 49 | `49 - Treino - Conferência dos relógios` | Todo dia, às 4h40 | **Saiu no PR do treino importado (`sql/048`, DEC-301), desligado até a credencial da Polar:** cria, recria e religa o webhook da Polar (com a chave cifrada), busca os treinos que o webhook perdeu e revoga a fila de tokens (DEC-300); o webhook desligado por 7 dias de falha é religado, com a falha registrada (DEC-018), e um 401 vence a conexão. **Fica para um PR seguinte:** os dados sem webhook (temperatura, contato com a pele, ECG e SpO2, pelos últimos 28 dias) e o aviso "A conexão com a Polar venceu" na hora certa |
| 44 | `44 - Treino - Ciclo` | Chamado (pelo 40, 41, 42 e 61) e webhook | A fase do ciclo (`fase_treino`), a próxima semana leve (deload por calendário e por sinais), a carga da sessão (esforço × minutos) e a da semana, as séries por músculo contra a faixa (DEC-059, DEC-063). Saiu na entrega 2 (sql/038) como webhook, com o teste de campo (DEC-235 a DEC-237); a carga da semana entra com a Evolução |
| 50 | `50 - Avisos - Agenda` | A cada 15 minutos | Vê quem tem gatilho agora pela `toada.avisos_agenda` ([ia.md](ia.md), seção 3), respeita limites e silêncio (21h às 8h até os horários serem confirmados, DEC-062) e manda para o 51. Na entrega 1, só a água, com o texto fixo do [voz.md](voz.md) (6.9), sem IA (DEC-212) |
| 51 | `51 - Avisos - Enviar` | Chamado | Manda por Web Push, assinado (VAPID, ES256) e com o conteúdo cifrado (aes128gcm), pelo `crypto` do Node no Code node (DEC-108), e anota em `avisos_enviados`; 404 ou 410 apaga a inscrição. A chave VAPID vem do banco (DEC-212). O e-mail como canal espera (DEC-212) |
| 52 | `52 - Avisos - Inscrição` | Webhook | V8: o estado dos avisos, o "Salvar", e grava ou apaga a inscrição de Web Push do aparelho; ao ligar, dá o consentimento `avisos` e manda pelo 51 o "Avisos ligados" |
| 60 | `60 - Evolução - Peso` | Webhook | Grava pesagens e a cintura; recalcula a tendência, a cintura pela altura e a gordura estimada (as outras medidas ficam no 64) |
| 61 | `61 - Evolução - Semana` | Domingo à tarde | Ajuste da semana ([motor.md](motor.md), seção 7): gasto real, aderência, resumo e propostas. **Muda:** os dias incompletos ficam fora do gasto real (DEC-062); calcula a energia disponível e chama o 21 (DEC-055) |
| 62 | `62 - Evolução - Dados` | Webhook | Devolve os números da seção Evolução |
| 63 | `63 - Evolução - Clima` | Todo dia às 5h e webhook | Busca o clima das cidades das pessoas. Saiu no PR E3-3 (`sql/040`, DEC-252): a cidade da pessoa pelo passo de T5 (`POST /cidade`, `/cidade/salvar`, o nome buscado no Open-Meteo, só no Brasil), e às 5h a previsão do dia de cada cidade de quem tem corrida, caminhada ou bike (`cidades_pessoa`, `clima_dia`, sem `pessoa_id`); a `toada.cardio_de_hoje` põe o clima no "Antes de sair" de T5 |
| 64 | `64 - Evolução - Medidas` | Webhook | Grava as medidas do corpo e os testes (`teste_fisico`); lê a foto do relatório de bioimpedância pela IA, devolve os números para a pessoa conferir, grava o confirmado e apaga a foto; de 14 a 17, só a altura e o IMC por idade interno (DEC-063, DEC-066) |
| 65 | `65 - Evolução - Exames` | Webhook | Lê o laudo (do PDF, o texto sem IA de visão, e só as linhas de resultado vão à IA; da foto, só a tabela), devolve para a pessoa conferir, grava o confirmado, apaga o arquivo e chama o 21 para os valores críticos; de 14 a 17, só o responsável envia (DEC-065) |
| 66 | `66 - Evolução - Retorno do mês` | Todo mês e webhook | O retorno do mês (começo e fim do mês, o que foi difícil, o que muda), a proposta do mês e o relatório para o profissional, que a pessoa escolhe e baixa (DEC-063) |
| 75 | `75 - Admin - Entrada` | Webhook | Senha, código no e-mail, lembrança do aparelho, sessão e bloqueio do administrador, o primeiro acesso e "Esqueci a senha" ([administrador.md](administrador.md), DEC-146, DEC-147) |
| 76 | `76 - Admin - Telas e ações` | Webhook | Lê as telas do administrador e faz as ações, com o nível de confirmação e o registro; nunca devolve conteúdo de saúde. **Muda:** a chave Modo profissional, de nível 3, com a conta dos itens com e sem protocolo aprovado (DEC-052); os pedidos de acesso (a contagem no Hoje, a lista AQ, "Aceitar" e "Recusar" com o e-mail, DEC-150). Saiu no PR 14 (os pedidos) e no PR 15 (o resto, DEC-157): `POST /admin/tela` (hoje, pedidos, pessoas, pessoa, custo, custo_pessoas, falhas, falha, seguranca, textos, texto, sistema) e `POST /admin/acao` (aceitar e recusar o pedido, pausar, reativar, mandar os dados, excluir a pedido, resolver e reabrir a falha, o preço e o dólar, o texto novo e publicar, esquecer o aparelho, as chaves), com a sessão conferida pela `admin_porteiro` na mesma chamada ao banco; os Protocolos são do 78 |
| 77 | `77 - Admin - Custo de IA` | Todo dia, às 4h10 (DEC-157) | Soma os tokens de cada chamada à IA (`uso_ia`, gravada pelo 20, 31, 48, 50, 61, 64, 65 e 66) vezes o preço do modelo (`precos_ia`) |
| 78 | `78 - Admin - Protocolos` | Webhook: `/amostras` (chamado pela Action "Publicar no banco e no n8n" no Merge) e `/admin/protocolos` (as telas do administrador) | Grava as amostras dos cenários de `cenarios.md` que a Action calcula com o motor do app (`amostras_plano`, os últimos 30 Merges), nunca de pessoas; mostra o estado, as versões, quem aprovou, o histórico e as Amostras de cada protocolo (DEC-067, DEC-158). Os cenários de conversa da Dani ficam no 79 (DEC-188) |
| 79 | `79 - Admin - Ensaio da Dani` | Webhook `/ensaio-dani` (chamado pela Action "Publicar no banco e no n8n" pelo "Run workflow", com "Ensaio da Dani") | O ensaio da Dani (J10, DEC-187, DEC-188) e, com "Ensaio da foto", o da foto (DEC-190: as fotos de `cenarios/fotos/` com os gramas pesados, na tabela `ensaio_fotos`, nos dois modelos, com os itens certos, o erro das calorias e o custo). Do ensaio da Dani: grava os cenários inventados de `cenarios/dani.json` (`ensaio_cenarios`), pede ao Claude com as instruções em rascunho, cada cenário nos dois modelos e, com histórico, também sem o corte da janela e do teto (DEC-178), em duas mensagens, e devolve as respostas e a conferência de cada uma à Action, que as escreve no resumo da rodada. Nunca com pessoa (o portão do ensaio só deixa passar um cenário gravado). Desligado até a credencial existir |

## Tabelas (rascunho)

Agrupadas como em [dados.md](dados.md). Toda tabela com dado de pessoa tem `pessoa_id` e apaga em cascata quando a
conta é excluída. Os dados sensíveis ficam em tabelas separadas do perfil comum, para facilitar a exclusão e o acesso
restrito.

| Grupo | Tabelas |
| --- | --- |
| Conta (`sql/004_conta.sql`, DEC-125) | `pessoas` (perfil comum; a `faixa_etaria` calculada da data de nascimento, no fuso de Brasília), `responsaveis` (a conta do responsável), `vinculos` (adolescente, responsável, estado e configurações; os consentimentos dados pelo responsável ficam em `consentimentos`), `afericoes_idade`, `sessoes`, `codigos_entrada`, `consentimentos`, `exclusoes`; o limite por rede (`sql/006_limite_ip.sql`, DEC-129): `tentativas_ip` (só o resumo da rede, por 24 horas) e `segredo_ip` |
| Corpo e saúde | `corpo` (altura, `sexo_calculo`), `pesagens`, `medidas` (as medidas da fita, com o lado, DEC-066), `bioimpedancias` (só os números confirmados; a foto não fica), `testes_fisicos` (DEC-063), `saude` (triagem, gestação, condições, remédios, `historico_ta`, suplementos com dose), `historico_peso`, `lesoes`, `alertas_seguranca`. O `007_corpo_saude_objetivos` (DEC-130) cria a `corpo`, a `pesagens` e a `saude` com o que o começo pergunta; o `022_seguranca` (DEC-175) cria a `medidas` (com o `lado_medida` na `corpo`), a `lesoes`, a `historico_peso` (tabela própria, só 18 ou mais) e a `alertas_seguranca`; a `bioimpedancias` e a `testes_fisicos` entram com as entregas delas (4 e 2) |
| Exames | `exames` (data da coleta, laboratório, quem enviou; o arquivo não fica), `resultados_exame` (marcador, valor, unidade, faixa do laudo, confirmado, crítico) (DEC-065) |
| Objetivos e metas | `objetivos`, `experiencias` (por modalidade, DEC-061), `metas_dia`, `historico_metas` (as duas com o `protocolo_usado`). O `007_corpo_saude_objetivos` (DEC-130) cria a `objetivos`, a `experiencias` e a `historico_perfil` (o histórico do que muda no perfil); o `021_metas` (DEC-174) cria a `metas_dia`, a `metas_escolhidas` e a `historico_metas` |
| Comida (`sql/026_comida_agua.sql` e `sql/027_alimentos.sql`, DEC-182) | `refeicoes` (com o `id_local` da fila sem internet), `itens_refeicao` (os números copiados na hora do registro, com a faixa de confiança), `alimentos` (TACO, Open Food Facts, próprios; o 027 traz os 597 da TACO), `medidas_caseiras` (as do IBGE), `codigos_sem_produto` (7 dias, para o 32), `preferencias_comida`; a `metas_dia` ganha o carboidrato e a gordura. O `sql/028` (DEC-184) põe a `consultas_off` (a hora de cada pergunta ao Open Food Facts, sem pessoa, por 1 hora); o `sql/029` (DEC-185), só a função `grupos_semana`, sem tabela nova |
| Água e sal | `registros_agua` (`sql/026`, DEC-182); `cidades_pessoa` (a cidade, uma por pessoa) e `clima_dia` (por cidade, sem `pessoa_id`), no `sql/040` (DEC-252) |
| Treino | `planos` (com a `fase_treino` e o `protocolo_usado`), `planos_itens`, `sessoes_treino` (com a carga da sessão), `series`; `atividades` e `planos_cardio` (`sql/039`, DEC-250) |
| Sono | `registros_dia` (sono, disposição, dor) |
| Relógios (DEC-082, DEC-086) | `conexoes_relogio` (fabricante, estado, datas, versão do consentimento, id da pessoa no fabricante), `tokens_relogio` (separada, cifrada, só os workflows 43, 45, 46 e 49 leem), `treinos_importados`, `amostras_treino`, `rotas_treino` (nunca vão à IA), `noites_relogio`, `recuperacao_relogio` (VFC, FC da noite, respiração, Nightly Recharge, "bateria do corpo"), `atividade_dia_relogio`, `saude_relogio` (SpO2, ECG com o traçado, temperatura, FC de 24 h, SleepWise, estresse), `padroes_risco_relogio`, `analises_sessao`, `relogio_eventos_vistos`. Tudo com `pessoa_id` e a `fonte`; apaga em cascata na exclusão da conta |
| Personal | `mensagens` (a conversa, até a exclusão, J11; o `id_local` da mensagem da pessoa no `sql/041`, DEC-210), `propostas` (uma esperando por pessoa, J3) e `resumo_conversa` (uma linha por pessoa, DEC-178), no `sql/031` (DEC-188); `memoria` (com V7, DEC-198) |
| Avisos | `inscricoes_push`, `avisos_enviados`, `preferencias_avisos`, `vapid` (sql/043, DEC-212) |
| Acesso (DEC-150) | `pedidos_acesso` (o e-mail, o estado, as datas, o resumo do código do link; [acesso.md](acesso.md)) |
| Administrador | `admin_acesso`, `admin_codigos`, `admin_tentativas`, `admin_sessoes`, `admin_lembrancas`, `admin_registro` (as seis no `013_admin_entrada`, DEC-147), `admin_chaves` (`modo_profissional` e `foto_prato`: ligada ou não e quando; quem mudou fica no registro), `uso_ia`, `precos_ia` e `dolar` (as quatro no `016_admin_telas`, DEC-157; as falhas ficam no grupo Sistema) |
| Base técnica (`sql/003_base_tecnica.sql`, DEC-124) | `protocolos` (id, versão, área, para quem vale, regras, fontes, estado, `aprovado_por`, `aprovado_em`), `trechos_protocolo` (os pedaços para a busca, com o índice de texto), `exercicios` (o catálogo, com `padrao_movimento` e `regiao_carga`), gravados pelo 04; as vistas `protocolos_vigentes` e `exercicios_vigentes` (só o aprovado); `amostras_plano` (os planos dos cenários, nunca de pessoas) entra com o 78 (DEC-051, DEC-067) |
| Sistema (`sql/001_sistema.sql`, DEC-106) | `estado_workflows` (o que cada workflow lembra; a última rodada de cada rotina), `falhas` (DEC-018), `textos_fixos` (as mensagens de segurança e as palavras de risco, com versão), `sql_aplicados` (o que o workflow 00 já aplicou, com o resumo de cada arquivo); no `sql/031` (DEC-188), `ia_config` (os modelos e os números da conversa, DEC-178), `ia_estado` (a última falha e o último sucesso da IA, para o "a Dani volta logo") e `ensaio_cenarios` (os cenários inventados do ensaio da Dani); no `sql/032` (DEC-190), `ensaio_fotos` (as fotos do ensaio da foto, só os alimentos e os gramas pesados; a imagem nunca) e os números da foto na `ia_config` |

O SQL vai em arquivos numerados (`sql/001_...`), um por grupo, na Fase 3. O primeiro, `001_sistema.sql`, entrou em
01/12/2026 (DEC-106), o `003_base_tecnica.sql` e o `004_conta.sql` em 05/12/2026 (DEC-124, DEC-125); a ordem e o passo zero (o usuário `toada_n8n` e o esquema) estão em `sql/LEIA-ME.md`.

## Webhooks que o app chama (rascunho)

No n8n, todo webhook fica em `/webhook/...` (por exemplo, `https://<endereço da API>/webhook/hoje`), e um parâmetro no
caminho se escreve `:nome`. Abaixo, o caminho depois de `/webhook`.

| Caminho | Workflow | Quando |
| --- | --- | --- |
| `POST /entrar/codigo`, `POST /entrar/confirmar` e `POST /sair` | 10 | Entrada; "Sair" e "Sair de todos os aparelhos" |
| `POST /comeco` | 11 | Fim do começo |
| `POST /hoje` | 23 | Ao abrir o Início (o token no cabeçalho, como os outros caminhos do app, DEC-174, DEC-181) |
| `POST /hoje/entendi` | 23 | "Entendi" no alerta de energia baixa do Hoje (ia.md, 9.6; DEC-216) |
| `POST /conversa` e `POST /conversa/historico` | 20 | Cada mensagem; as últimas mensagens ao abrir a conversa com a Dani |
| `POST /proposta` | 22 | "Aplicar" ou "Agora não" |
| `POST /comida`, `POST /comida/buscar`, `POST /comida/recentes` | 30 | A Comida do dia (C), a busca e os recentes (C2) (DEC-182) |
| `POST /refeicao`, `POST /refeicao/ver`, `POST /refeicao/mudar`, `POST /refeicao/apagar` | 30 | Registrar (C2), ver, mudar e apagar uma refeição (C6) |
| `POST /comida/preferencias`, `POST /comida/preferencias/salvar` | 30 | As preferências da comida em V4 (restrições, escolhas, o que não gosta, o recipiente da água) |
| `POST /produto` | 32 | O produto do código de barras (C4): da base própria ou do Open Food Facts, com a porção sugerida (DEC-184) |
| `POST /refeicao/foto` | 31 | A foto da refeição (C2): os itens para conferir em C3, "não é comida", "não reconheci" ou a falha (DEC-190) |
| `POST /agua`, `POST /agua/dia`, `POST /agua/mudar`, `POST /agua/apagar` | 33 | "+ água" e a água do dia (C7): mudar e apagar um registro (DEC-182) |
| `POST /metas` | 34 | As metas de hoje e os limites de cada uma (C8 e o Hoje) |
| `POST /metas/mudar` | 34 | Mudar uma meta ou voltar ao cálculo (DEC-174) |
| `POST /metas/por-que` | 34 | "Por que este número" (PQ) de uma meta ou do gasto; os outros números entram com os workflows deles |
| `GET /comida/ideias` | 35 | Ideias de refeição do dia (C9); "Registrar o almoço" e "Registrar esta" vão pelo `POST /refeicao` |
| `POST /comida/nutrientes` { fim } | 36 | Nutrientes da semana (C10, DEC-185) |
| `POST /relogios`, `POST /relogio/polar/conectar` { versao }, `POST /relogio/polar/concluir` { code, state }, `POST /relogio/polar/desconectar` { apagar } | 43 | Apps conectados (V9, V9a, V9b); o endereço de retorno do OAuth é a própria tela V9, que manda o código ao `/concluir` com a sessão (DEC-300). O `POST /relogio/polar/cliente` é só da Action (o client id) |
| `POST /treino/semana`, `/treino/plano`, `/treino/plano/mudar-dia` | 40 | A semana e o plano (T, T9) |
| `POST /treino/hoje`, `/treino/trocas`, `/treino/comecar`, `/treino/serie`, `/treino/dor`, `/treino/fim`, `/treino/desfazer-fim`, `/treino/historico`, `/treino/sessao`, `/treino/exercicio` | 41 | O treino (T2, T3, T4, T7, T8) |
| `POST /treino/ciclo`, `/treino/ciclo/semana-leve`, `/treino/teste-campo`, `/treino/teste-campo/responder`, `/treino/teste-campo/resultado` | 44 | O ciclo do treino (T10), a semana leve e o teste de campo |
| `POST /atividade`, `/atividade/mudar`, `/atividade/apagar`, `/atividades`, `/cardio/hoje` | 42 | Corrida, caminhada, bike (e o esforço de um treino importado); o Histórico; T5 (DEC-250) |
| `POST /cidade`, `/cidade/salvar` | 63 | A cidade do clima, no passo de T5 (DEC-252) |
| `POST /polar` | 45 | Webhook da Polar (não é chamado pelo app) |
| `POST /relogio/avisos`, `POST /relogio/avisos/responder` { tipo, id, resposta } | 47 | Hoje (o padrão de risco do relógio e a pergunta da Dani na dúvida; DEC-303) |
| ~~`POST /zepp`~~ | ~~46~~ | Saiu com a Zepp (DEC-203) |
| `POST /treino/analise` { atividade_id } | 48 | A análise da sessão (T11); a resposta a "É o mesmo?" é o `POST /relogio/avisos/responder` do 47 (DEC-303) |
| `POST /peso`, `GET /evolucao` | 60, 62 | Evolução |
| `POST /medidas`, `POST /medidas/bioimpedancia`, `POST /medidas/bioimpedancia/confirmar`, `POST /teste` | 64 | Medidas do corpo (E6, E6a) e testes (E9) |
| `POST /exame`, `POST /exame/confirmar`, `GET /exames` | 65 | Exames (E7, E7a, E7b); o responsável usa os mesmos, de 14 a 17 |
| `GET /retorno-mes`, `GET /relatorio-profissional` | 66 | Retorno do mês (E8); "Aplicar" vai pelo `POST /proposta` |
| `POST /avisos/inscricao` | 52 | Ligar os avisos |
| `POST /perfil` | 11 | Você (as páginas de ajuste) |
| `POST /perfil/medidas`, `/perfil/lesao`, `/perfil/historico-peso` e `/perfil/alerta` | 11 | A cintura (V2 e o "Aos poucos"), as lesões, o histórico de peso e o "Já fui atendido" (V6, DEC-175) |
| `POST /consentimento`, `GET /meus-dados`, `POST /excluir` | 12, 13, 14 | Privacidade |
| `POST /responsavel/convite`, `POST /responsavel/estado` (o adolescente); `POST /responsavel/codigo`, `POST /responsavel/entrar` (o responsável, pelo e-mail); `POST /responsavel/area`, `POST /responsavel/confirmar` (o responsável, com a sessão dele); `POST /responsavel/config` (no próximo par, DEC-137) | 15 | Vínculo com o responsável (14 a 17 anos) |
| `POST /acesso/pedir`, `POST /acesso/confirmar` | 16 | O pedido de acesso, pelo site (não é chamado pelo app) |
| `POST /admin/entrar`, `/admin/codigo`, `/admin/reenviar`, `/admin/senha-pedir`, `/admin/senha` e `/admin/sair` (75); `POST /admin/tela` e `/admin/acao` (76, 78; a sessão no cabeçalho Authorization) | 75, 76, 78 | Área do administrador (Protocolos pelo 78) |
| `POST /conhecimento` | 04 | Publicação de `conhecimento/` (só a Action, não é chamado pelo app) |
| `POST /cenarios` | 78 | Os cenários antes do Merge (só a Action, não é chamado pelo app) |

## Avisos

- **Canal principal:** Web Push no app instalado na Tela de Início (iOS e iPadOS 16.4 ou mais novo). **Reserva:**
  e-mail, se a pessoa permitiu. Sem WhatsApp nem Telegram (DEC-028).
- **Avisos de falha:** só na área do administrador, sem e-mail nem Telegram (DEC-018).
- **De 14 a 17 anos:** o workflow 50 aplica os limites mais protetivos de [ia.md](ia.md) (1 por dia, silêncio maior,
  nada sobre peso ou corpo) e os que o responsável escolher; de 14 a 17, nenhum aviso antes do vínculo confirmado (DEC-035).
- **Silêncio até conhecer a pessoa (DEC-062):** das 21h às 8h, até os horários de acordar e dormir serem inferidos e
  confirmados.
- **Quem decide:** o workflow 50, pelas regras de [ia.md](ia.md) (gatilhos, limite por dia, silêncio à noite,
  prioridade). O texto é gerado pela IA, menos os de segurança, que são fixos.
- **Na entrega 1 (DEC-212):** só o aviso da água (das 14h às 15h59, com menos de 35% da meta do dia) e o "Avisos
  ligados" ao ligar, com o texto fixo do [voz.md](voz.md), sem IA. O lembrete de treino espera o horário do treino
  (V5); o resumo, a pergunta do dia, o bom dia e o e-mail como reserva entram depois.
- **Conteúdo do aviso:** sem número de peso, de caloria nem de saúde no texto que aparece na tela bloqueada. Exemplo:
  "Seu resumo da semana está pronto", não "Você engordou 1 kg".

## Segurança e LGPD (o que o rascunho já prevê)

- O n8n e o banco na VPS da Hostinger (DEC-003, DEC-110). A VPS é a mesma do RXSync, em São Paulo (Q-061, respondida
  em 01/12/2026): os dados de saúde ficam no Brasil. As cópias de segurança: o backup da VPS inteira, com a
  restauração testada antes do primeiro usuário (DEC-110). A IA é só o Claude, da Anthropic, fora do Brasil
  (DEC-186): é transferência internacional, que vale só pelo consentimento do art. 33, VIII (o passo 3b do
  [começo](entrada.md), DEC-167, DEC-172). Nada vai à Anthropic sem ele: o workflow passa antes pela
  `toada.exigir_ia` (`sql/019`), e o `conferir_n8n.mjs` recusa o nó da Anthropic sem esse portão, qualquer sinal de
  outro provedor e os recursos que a Anthropic guarda até alguém apagar (`scripts/trava_ia.mjs`). A credencial é a
  "Anthropic (Toada)" (`anthropicApi`, só para `api.anthropic.com`), e o pedido é um HTTP Request à Messages API, com o
  `cache_control` no `system` (DEC-186; o desenho em [ia-servidor.md](../pesquisa/ia-servidor.md), seção 7).
- **Quando a IA falha** (sem crédito, 429, 529, 5xx, 401, 403 ou tempo esgotado): a pessoa vê o texto fixo de que a
  Dani volta logo, o app segue sem a IA (como o Hoje sem IA, DEC-181), e a falha vai ao 01 e à área do administrador
  (DEC-186). Nada de outro provedor no lugar. A recusa do modelo (`stop_reason` "refusal") não é falha: vai o texto
  fixo de segurança da faixa, se a mensagem tem sinal de risco (`toada.conferir_seguranca`), ou o texto fixo curto de
  que a Dani não pode ajudar com isso ali; conta como evento, sem o texto, e não vai ao 01.
- **De 14 a 17, a Dani fechada até a segurança infantil** (DEC-198): a `toada.pode_ir_a_ia` devolve
  `aguardando_seguranca_infantil` enquanto a chave `ia_14_a_17` (`sql/030`) estiver desligada; ela liga por um SQL
  novo, no PR que puser o system prompt de segurança infantil da Anthropic nas instruções de 14 a 17.
- **Sem pagamento:** o Toada é gratuito e só por convite (DEC-150); não há cartão, CPF nem cobrança. O pedido de acesso
  guarda só o e-mail, pelos prazos de [acesso.md](acesso.md).
- **Administrador:** a área nunca devolve conteúdo de saúde; os alertas de segurança só em número
  ([administrador.md](administrador.md)).
- **Sem Adminer e sem porta pública** (DEC-110). O banco só é alcançado de dentro do Docker: pelo n8n, com o usuário
  `toada_n8n`, e pelo terminal do contêiner, no painel do Dokploy (a conta do Dokploy com a autenticação em dois fatores).
- Os workflows copiados para o `toada-sistema` não levam credenciais (o n8n guarda só a referência delas), e nenhum
  dado de usuário vai para o GitHub.
- Criptografia no caminho (HTTPS) e no disco. As execuções do n8n não guardam o conteúdo das chamadas com sucesso.
- Registro de acesso aos dados sensíveis.
- **Exames e bioimpedância (DEC-065, DEC-066):** o arquivo do laudo e a foto do relatório são apagados logo depois da
  confirmação; do PDF, só as linhas de resultado vão à IA; da foto, só a tabela. A Anthropic apaga o que recebe em até 30 dias, a não ser o conteúdo sinalizado pela
  política de uso dela ou o que a lei pedir (DEC-186). A
  transferência internacional vale pelo consentimento do art. 33, VIII, numa tela própria (DEC-167, DEC-172).
- **Foto do corpo** nunca vai à IA (DEC-066).
- **Relógios (DEC-082, DEC-085, DEC-086):** os tokens ficam cifrados numa tabela separada, nunca em log, tela ou IA;
  o webhook da Polar só vale com a assinatura certa; a rota e o traçado do ECG nunca vão à IA; todo dado guarda a
  `fonte`, e todo dado da Polar aparece com "Polar" (acordo da API, 3.1.5). A pessoa autoriza a ida à Anthropic no
  consentimento da conexão (Q-170, tarefa jurídica). Desconectar ou excluir a conta revoga a autorização no fabricante
  e apaga o token na hora (acordo da Polar, 3.3).
- **Base técnica:** os arquivos de `conhecimento/` não têm dado de pessoa; as amostras saem só dos cenários (DEC-067).
- Exclusão: o 14 bloqueia na hora, manda o e-mail com o "Desfazer" e encerra as sessões; o 02 apaga depois dos 7 dias para desfazer (DEC-030); fica só o registro do pedido, sem dado de saúde.

## Ordem de implementação (DEC-010)

Tudo acima está desenhado. Os workflows entram na mesma ordem das entregas de [arvore.md](arvore.md) (DEC-027):

| Entrega | Workflows |
| --- | --- |
| 1. Base | 00 a 04 (sistema, ligação com o GitHub e a publicação do conhecimento); 10 a 16 (conta, responsável e o pedido de acesso, com o começo novo); 20 a 24 (personal, com a busca da Dani); 30 a 36 (comida e água, com as ideias por grupos e os grupos da semana); 50 a 52 (avisos); 75 a 79 (administrador, com a chave Modo profissional, os Protocolos e o ensaio da Dani) |
| 2. Musculação | 40, 41 e 44 (ciclo e deload) |
| 3. Corrida, caminhada e bike | 42 e 63 (clima); no 40, as zonas e os planos até 21 km. **A Polar (DEC-084):** 43, 45, 47, 48 e 49 |
| 4. Evolução | 60, 61 e 62; 64 (medidas e testes), 65 (exames) e 66 (retorno do mês); os itens do Modo profissional no 35, 36 e 40 |
| 5. Voz | A voz no 30 e entrar com Apple ou Google no 10 |
| ~~6. Zepp~~ | Saiu (DEC-203): o 46 e a parte da Zepp no 43 e no 49 não são construídos |

## Questões abertas para o Jean

Todas respondidas:

1. ~~Onde hospedar~~ → o n8n no Dokploy da VPS da Hostinger (DEC-003) e o banco no Postgres do mesmo projeto (DEC-110). A VPS
   fica em São Paulo, a mesma do RXSync (Q-061, respondida em 01/12/2026).
2. ~~Qual IA~~ → só o Claude, da Anthropic (DEC-186, que substituiu a DEC-016): o Sonnet 5.5 na conversa, nas
   propostas e na foto; o Haiku 5.5 no simples; a foto pela visão do Claude (o 31, DEC-190), ligada depois do teste
   das 50 fotos ([tecnico.md](../pesquisa/tecnico.md)).
3. ~~Domínio~~ → sem domínio, de vez: o GitHub Pages (DEC-203, que respondeu a Q-183).
4. ~~Onde servir o app~~ → GitHub Pages (DEC-015).
5. ~~Faixas dos workflows~~ → valem, com a 70–79 (DEC-030).
6. ~~Avisos de falha~~ → só na área do administrador (DEC-018).
7. ~~Onde fica a base técnica~~ → em `conhecimento/`, publicada pelo 04; só o aprovado vale (DEC-051, DEC-053).
8. ~~Relógios~~ → os workflows 43, 45 e 47 a 49; a Polar na entrega 3 (DEC-084 a DEC-088); a Zepp saiu (DEC-203).

Da comida e da água, da conversa e da foto (DEC-182, DEC-184, DEC-188 e DEC-190), respondidas pelo Jean em 09/12/2026
como sugeridas (DEC-198):

9. ~~A foto fora do PR 21a~~ → o 31 saiu num PR próprio (DEC-190); liga depois do ensaio das 50 fotos, e
   "Tirar foto" volta a ser a ação principal de C2.
10. ~~O que a base não marca~~ → alergênicos vazios; origem animal só onde é clara; suco e temperos fora das frutas e
    verduras; a lupa também nas preparações da TACO. O CRN escreve a regra dos alergênicos antes do 35.
11. ~~As faixas do número aproximado~~ → base 20%, código 10% e foto 40%, até o teste das 50 fotos e a revisão do CRN.
12. ~~A fila sem internet~~ → só o que já estava na tela, com o `id_local`.
13. ~~A conta à espera do responsável~~ → a comida e a água não gravam nada, como o resto da saúde.
14. ~~A busca no Open Food Facts~~ → nunca na hora; o Open Food Facts só no 32, com o código.
15. ~~As medidas caseiras do IBGE~~ → ficam, com a citação em cada linha.
16. ~~Os meus dados sem calorias~~ → de 14 a 17, na gestação e com transtorno alimentar, os itens saem sem as
    calorias, o carboidrato e a gordura, e o sódio em mg não sai para ninguém fora do Modo profissional; o dado continua
    no banco e sai se a pessoa deixar de estar na regra.
17. ~~Os alergênicos do Open Food Facts~~ → ficam vazios, como na TACO, até a regra do CRN.
18. ~~Os prazos e o teto do código~~ → o produto vale 90 dias, o código sem produto 7, e no máximo 60 perguntas por
    minuto.
19. ~~O crédito da ODbL~~ → a menção em C4 e na busca basta, com a base sem publicar.
20. ~~O `anthropic-version` da credencial~~ → o "Ensaio da Dani" confere; se a da credencial ganhar, um PR pequeno
    acerta o pedido.
21. ~~Os números da conversa~~ → só por SQL novo, sem tela, até a calibração.
22. ~~O resumo contado como conversa~~ → um SQL novo acrescenta `resumo` à `uso_ia` quando o Custo de IA precisar
    separar.
23. ~~O ensaio no 79~~ → fica o 79 (a DEC-187 passa a citar o 79).
24. ~~O teto de 50 fotos por dia~~ → fica, como proteção contra um laço.
25. ~~O esforço e o teto da foto~~ → o esforço `medium` e os 4000 tokens, até o ensaio das 50 fotos.
26. ~~O tempo de uma rodada do ensaio da foto~~ → 10 fotos por pedido; se a Action passar do tempo do webhook, 5.
