# Arquitetura (rascunho)

Escrito em 19/11/2026. **Só o rascunho, nada implementado.** Serve para ver se o esqueleto cabe na infraestrutura
decidida (DEC-003: Dokploy na VPS da Hostinger, com n8n, Postgres e Adminer) e na ligação com o GitHub (DEC-005) e para a Fase 3 começar com um mapa. As escolhas técnicas vêm de
[tecnico.md](../pesquisa/tecnico.md); os nomes dos dados, de [dados.md](dados.md).

## O desenho

```mermaid
flowchart LR
    A["App no iPhone ou iPad<br/>(site na Tela de Início)"]
    GP["GitHub Pages<br/>repositório boora (DEC-015)"]

    subgraph VPS["VPS Hostinger com Dokploy"]
        API["Traefik do Dokploy<br/>api. do domínio, HTTPS"]
        N["n8n"]
        DB[("Postgres")]
        AD["Adminer<br/>(desligado fora de uso)"]
    end

    subgraph GH["GitHub: boora-sistema"]
        CP["Action: Cópia diária do n8n"]
        PB["Action: Publicar no banco e no n8n"]
    end

    IA["OpenAI<br/>(texto e visão, DEC-016)"]
    AS["Asaas<br/>(cobrança, DEC-014)"]
    ADM["Área do administrador<br/>(só o Jean)"]
    OFF["Open Food Facts"]
    EM["E-mail"]
    WP["Web Push<br/>(Apple, Google)"]
    CL["Clima"]
    ST["Strava e Atalhos<br/>(entrega 5)"]

    A -- "baixa o app" --> GP
    A -- "chamadas com o token" --> API --> N
    N --> DB
    AD -.-> DB
    N --> IA
    N --> OFF
    N --> EM
    N --> WP --> A
    N --> CL
    ST --> N
    N --> AS
    AS -- "avisos de pagamento" --> N
    ADM -- "sessão do Jean" --> API
    CP -- "lê os workflows pela API<br/>e grava em n8n/" --> N
    PB -- "no Merge: publica workflows<br/>e manda os sql/ ao 00" --> N
```

- **Infraestrutura (DEC-003):** um projeto do Boora no Dokploy da VPS do Jean na Hostinger, com o n8n, o Postgres e o
  Adminer. O Traefik do Dokploy cuida do HTTPS. O Adminer fica desligado quando não está em uso.
- O app é estático (HTML, JS, CSS e o service worker), em `app.` de um domínio próprio, servido pelo GitHub Pages ou,
  como a pesquisa recomenda, pelo próprio Dokploy a partir do repositório `boora` (Q-053, decisão do Jean). A API fica
  em `api.` do mesmo domínio, na frente do n8n (ver [tecnico.md](../pesquisa/tecnico.md), seção 1).
- **Ligação com o GitHub (DEC-005), igual à RXSync:** a Action "Cópia diária do n8n" grava os workflows em `n8n/`; a
  Action "Publicar no banco e no n8n", no Merge, publica os workflows alterados e manda os `sql/` novos ao workflow 00,
  que os aplica. Segredos no GitHub: `N8N_URL`, `N8N_API_KEY` e `DEPLOY_TOKEN`.
- Entrada por código de 6 dígitos no e-mail; sessão por token guardado no app, só com o hash no banco.
- **Todo webhook começa pelo mesmo subworkflow porteiro (workflow 03)**, que valida a sessão. Nenhum workflow confia em dado do
  pedido para saber quem é a pessoa.
- **A foto do prato não é guardada** (proposta; questão aberta em [dados.md](dados.md)): o app reduz a foto, o n8n
  manda para a IA, grava os itens e descarta a imagem.
- Chaves (IA, e-mail, push) só nas credenciais do n8n. Nada no repositório `boora`.

## Faixas de número dos workflows (DEC-030)

Nome `NN - Área - Nome`, arquivo com o mesmo nome (ver o `CLAUDE.md`).

| Faixa | Área |
| --- | --- |
| 00–09 | Sistema (aplicar SQL, erros, limpeza, porteiro) |
| 10–19 | Conta (entrada, sessão, consentimento, exclusão) |
| 20–29 | Personal (conversa, contexto, memória, propostas, segurança) |
| 30–39 | Comida (refeição, foto, código, água, metas) |
| 40–49 | Treino (planos, sessões, atividades, integrações) |
| 50–59 | Avisos (agenda, envio, resumo da semana) |
| 60–69 | Evolução (peso, tendência, ajuste da semana) |
| 70–79 | Assinatura e administrador |

## Workflows (rascunho)

| Nº | Nome | Disparo | O que faz |
| --- | --- | --- | --- |
| 00 | `00 - Sistema - Aplicar SQL (GitHub)` | Webhook, chamado só pela Action "Publicar no banco e no n8n" | Confere o token de publicação e a prova do GitHub (OIDC) de que vem da Action na `main`; aplica o SQL numa transação e anota o que já rodou (DEC-005; igual ao 00 da RXSync) |
| 01 | `01 - Sistema - Falhas` | Erro em qualquer workflow | Registra o tipo do erro (sem dados de saúde) na tabela `falhas`; o aviso aparece **só** na área do administrador (DEC-018) |
| 02 | `02 - Sistema - Limpeza` | Todo dia, de madrugada | Apaga sessões vencidas, códigos usados e os dados das contas excluídas depois dos 7 dias para desfazer (DEC-030) |
| 03 | `03 - Sistema - Porteiro` | Chamado por todos os webhooks do app | Valida o token, devolve a pessoa ou recusa |
| 10 | `10 - Conta - Entrar` | Webhook | Manda o código por e-mail; confere o código; cria a sessão |
| 11 | `11 - Conta - Começo` | Webhook | Recebe as respostas do começo ([entrada.md](entrada.md)), grava perfil, corpo, objetivo, triagem e consentimento |
| 12 | `12 - Conta - Consentimentos` | Webhook | Dá ou retira um consentimento, com a versão do texto |
| 13 | `13 - Conta - Meus dados` | Webhook | Monta o arquivo com todos os dados da pessoa (direito de acesso e portabilidade) |
| 14 | `14 - Conta - Excluir` | Webhook | Bloqueia a conta, agenda a exclusão, manda o e-mail |
| 15 | `15 - Conta - Responsável` | Webhook | De 14 a 17 anos (DEC-012, DEC-035): manda o convite ao responsável, confirma o vínculo e a conferência da idade, guarda os consentimentos e as configurações que ele controla, e abre a conta do adolescente; avisa os dois aos 18 anos |
| 20 | `20 - Personal - Conversa` | Webhook | Monta o contexto ([ia.md](ia.md)), chama a IA, passa a resposta pela segurança, grava a mensagem, a memória e a proposta |
| 21 | `21 - Personal - Segurança` | Chamado pelo 20, 22, 30 e 41 | A conferência de segurança de [motor.md](motor.md): limites, alertas, palavras de risco |
| 22 | `22 - Personal - Aplicar proposta` | Webhook | Aplica ou recusa uma proposta; grava `historico_metas` |
| 23 | `23 - Personal - Hoje` | Webhook | Devolve o Início: plano do dia, metas, consumo, a mensagem do dia, o que espera a pessoa |
| 30 | `30 - Comida - Registrar` | Webhook | Grava uma refeição (busca, repetir, texto) e recalcula o dia |
| 31 | `31 - Comida - Foto` | Webhook | Manda a foto à IA de visão, converte os itens pela base, devolve o que foi entendido |
| 32 | `32 - Comida - Código de barras` | Webhook | Procura o produto na base própria e no Open Food Facts |
| 33 | `33 - Comida - Água` | Webhook | Grava um registro de água |
| 34 | `34 - Comida - Metas` | Chamado e webhook | Calcula gasto e metas do dia (fórmulas de [motor.md](motor.md)); recebe mudança de meta |
| 40 | `40 - Treino - Plano` | Chamado e webhook | Monta ou ajusta os planos (IA dentro de regras) |
| 41 | `41 - Treino - Sessão` | Webhook | Grava séries e sessões; devolve a carga sugerida |
| 42 | `42 - Treino - Atividade` | Webhook | Grava corrida, caminhada e bike; calcula o gasto |
| 43 | `43 - Treino - Integrações` | Webhook (Strava, Atalhos) | Recebe atividades, passos e peso de fora (Strava, Atalhos do iPhone) |
| 50 | `50 - Avisos - Agenda` | A cada 15 minutos | Vê quem tem gatilho agora ([ia.md](ia.md), seção 3), respeita limites e silêncio, gera o texto e manda para o 51 |
| 51 | `51 - Avisos - Enviar` | Chamado | Manda pelo canal da pessoa (Web Push ou e-mail) e grava o `aviso_enviado`. Web Push exige assinar com chaves VAPID e cifrar o conteúdo; a RXSync já faz isso no n8n (`central_push`, `painel_push` e `scripts/vapid_teste.mjs` no `rxsync-sistema`) |
| 52 | `52 - Avisos - Inscrição` | Webhook | Grava ou apaga a inscrição de Web Push do aparelho |
| 60 | `60 - Evolução - Peso` | Webhook | Grava pesagens e medidas; recalcula a tendência e a gordura estimada |
| 61 | `61 - Evolução - Semana` | Domingo à tarde | Ajuste da semana ([motor.md](motor.md), seção 7): gasto real, aderência, resumo e propostas |
| 62 | `62 - Evolução - Dados` | Webhook | Devolve os números da seção Evolução |
| 63 | `63 - Evolução - Clima` | Todo dia, de manhã | Busca o clima das cidades das pessoas |
| 70 | `70 - Assinatura - Cobrança` | Webhook (app e Asaas) | Cria o cliente e a assinatura no Asaas (o CPF passa direto, sem ficar no banco), devolve o link de pagamento, troca de plano e de forma, cancela; recebe os avisos do Asaas (`/asaas`, com o token do webhook conferido e cada evento tratado uma vez só) e muda o estado da assinatura ([assinatura.md](assinatura.md)) |
| 71 | `71 - Assinatura - Rotina diária` | Todo dia, de manhã | Fim do teste (avisos dos dias 5 e 7, pausa no dia 8), atraso (aviso e pausa no dia 8), aviso ao responsável de 14 a 17, e-mails 30 e 7 dias antes de apagar uma conta pausada, e a exclusão depois de 90 dias pausada |
| 75 | `75 - Admin - Entrada` | Webhook | Senha, código no e-mail, lembrança do aparelho, sessão e bloqueio do administrador ([administrador.md](administrador.md)) |
| 76 | `76 - Admin - Telas e ações` | Webhook | Lê as telas do administrador e faz as ações, com o nível de confirmação e o registro; nunca devolve conteúdo de saúde |
| 77 | `77 - Admin - Custo de IA` | Todo dia, de madrugada | Soma os tokens de cada chamada à IA (`uso_ia`, gravada pelo 20, 31, 50 e 61) vezes o preço do modelo (`precos_ia`) |

## Tabelas (rascunho)

Agrupadas como em [dados.md](dados.md). Toda tabela com dado de pessoa tem `pessoa_id` e apaga em cascata quando a
conta é excluída. Os dados sensíveis ficam em tabelas separadas do perfil comum, para facilitar a exclusão e o acesso
restrito.

| Grupo | Tabelas |
| --- | --- |
| Conta | `pessoas` (perfil comum, com a `faixa_etaria`), `responsaveis` (a conta do responsável), `vinculos` (adolescente, responsável, estado, consentimentos e configurações), `afericoes_idade`, `sessoes`, `codigos_entrada`, `consentimentos`, `exclusoes` |
| Corpo e saúde | `corpo` (altura, `sexo_calculo`), `pesagens`, `medidas`, `saude` (triagem, gestação, condições, remédios), `lesoes`, `alertas_seguranca` |
| Objetivos e metas | `objetivos`, `metas_dia`, `historico_metas` |
| Comida | `refeicoes`, `itens_refeicao`, `alimentos` (TACO, Open Food Facts, próprios), `preferencias_comida` |
| Água e sal | `registros_agua`, `clima_dia` |
| Treino | `exercicios` (catálogo), `planos`, `planos_itens`, `sessoes_treino`, `series`, `atividades` |
| Sono | `registros_dia` (sono, disposição, dor) |
| Personal | `mensagens`, `memoria`, `propostas` |
| Avisos | `inscricoes_push`, `avisos_enviados`, `preferencias_avisos` |
| Assinatura | `assinaturas` (plano, estado, datas, forma, quem paga, códigos do Asaas), `pagamentos`, `asaas_eventos_vistos` (cada aviso do Asaas tratado uma vez só) |
| Administrador | `admin_acesso`, `admin_sessoes`, `admin_lembrancas`, `admin_registro`, `admin_chaves`, `falhas`, `uso_ia`, `precos_ia` |
| Sistema | `estado_workflows`, `textos_fixos` (as mensagens de segurança, com versão), `sql_aplicados` (o que o workflow 00 já aplicou, com o resumo de cada arquivo) |

O SQL vai em arquivos numerados (`sql/001_...`), um por grupo, na Fase 3.

## Webhooks que o app chama (rascunho)

No n8n, todo webhook fica em `/webhook/...` (por exemplo, `https://api.dominio/webhook/hoje`), e um parâmetro no
caminho se escreve `:nome`. Abaixo, o caminho depois de `/webhook`.

| Caminho | Workflow | Quando |
| --- | --- | --- |
| `POST /entrar/codigo` e `POST /entrar/confirmar` | 10 | Entrada |
| `POST /comeco` | 11 | Fim do começo |
| `GET /hoje` | 23 | Ao abrir o Início |
| `POST /conversa` | 20 | Cada mensagem |
| `POST /proposta` | 22 | "Aplicar" ou "Agora não" |
| `POST /refeicao`, `POST /refeicao/foto`, `GET /produto/:codigo` | 30, 31, 32 | Registrar comida |
| `POST /agua` | 33 | "+ água" |
| `POST /meta` | 34 | Mudar uma meta |
| `GET /treino/hoje`, `POST /treino/serie`, `POST /treino/fim` | 40, 41 | Treino |
| `POST /atividade` | 42 | Corrida, caminhada, bike |
| `POST /peso`, `GET /evolucao` | 60, 62 | Evolução |
| `POST /avisos/inscricao` | 52 | Ligar os avisos |
| `POST /perfil` | 11 | Você (as páginas de ajuste) |
| `POST /consentimento`, `GET /meus-dados`, `POST /excluir` | 12, 13, 14 | Privacidade |
| `POST /responsavel/convite`, `POST /responsavel/confirmar`, `POST /responsavel/config` | 15 | Vínculo com o responsável (14 a 17 anos) |
| `POST /assinatura/assinar`, `POST /assinatura/trocar`, `POST /assinatura/cancelar`, `GET /assinatura` | 70 | Assinatura (a pessoa ou o responsável) |
| `POST /asaas` | 70 | Avisos do Asaas (não é chamado pelo app) |
| `POST /admin/entrar`, `POST /admin/codigo`, `POST /admin/acao`, `GET /admin/tela` | 75, 76 | Área do administrador |

## Avisos

- **Canal principal:** Web Push no app instalado na Tela de Início (iOS e iPadOS 16.4 ou mais novo). **Reserva:**
  e-mail, se a pessoa permitiu. Sem WhatsApp nem Telegram (DEC-028).
- **Avisos de falha:** só na área do administrador, sem e-mail nem Telegram (DEC-018).
- **De 14 a 17 anos:** o workflow 50 aplica os limites mais protetivos de [ia.md](ia.md) (1 por dia, silêncio maior,
  nada sobre peso ou corpo) e os que o responsável escolher; de 14 a 17, nenhum aviso antes do vínculo confirmado (DEC-035).
- **Quem decide:** o workflow 50, pelas regras de [ia.md](ia.md) (gatilhos, limite por dia, silêncio à noite,
  prioridade). O texto é gerado pela IA, menos os de segurança, que são fixos.
- **Conteúdo do aviso:** sem número de peso, de caloria nem de saúde no texto que aparece na tela bloqueada. Exemplo:
  "Seu resumo da semana está pronto", não "Você engordou 1 kg".

## Segurança e LGPD (o que o rascunho já prevê)

- Banco, n8n e cópias de segurança na VPS da Hostinger (DEC-003). **Falta conferir o país da VPS** (Q-061): fora do
  Brasil, o banco com dados de saúde é transferência internacional. A IA é a OpenAI, fora do Brasil (DEC-016): também é
  transferência internacional e pede as cláusulas-padrão (tarefa do advogado, DEC-031; ver
  [tecnico.md](../pesquisa/tecnico.md), seção 10).
- **Pagamento:** o número do cartão e o CPF nunca passam pelo banco do Boora; vão direto ao Asaas
  ([assinatura.md](assinatura.md)).
- **Administrador:** a área nunca devolve conteúdo de saúde; os alertas de segurança só em número
  ([administrador.md](administrador.md)).
- O **Adminer** fica desligado no Dokploy quando não está em uso, porque dá acesso direto ao banco com dados de saúde.
- Os workflows copiados para o `boora-sistema` não levam credenciais (o n8n guarda só a referência delas), e nenhum
  dado de usuário vai para o GitHub.
- Criptografia no caminho (HTTPS) e no disco. As execuções do n8n não guardam o conteúdo das chamadas com sucesso.
- Registro de acesso aos dados sensíveis.
- Exclusão: o 14 bloqueia na hora e cancela a assinatura no Asaas; o 02 apaga depois dos 7 dias para desfazer (DEC-030); fica só o registro do pedido, sem dado de saúde.

## Ordem de implementação (DEC-010)

Tudo acima está desenhado. Os workflows entram na mesma ordem das entregas de [arvore.md](arvore.md) (DEC-027):

| Entrega | Workflows |
| --- | --- |
| 1. Base | 00, 01, 02, 03 (sistema e ligação com o GitHub); 10 a 15 (conta e responsável); 20 a 23 (personal); 30 a 34 (comida e água); 50 a 52 (avisos); 70 e 71 (assinatura); 75 a 77 (administrador) |
| 2. Musculação | 40 e 41 |
| 3. Corrida, caminhada e bike | 42 e 63 (clima) |
| 4. Evolução | 60, 61 e 62 |
| 5. Voz e integrações | 43, a voz no 30 e entrar com Apple ou Google no 10 |

## Questões abertas para o Jean

Todas respondidas:

1. ~~Onde hospedar~~ → Dokploy na VPS da Hostinger (DEC-003). O país da VPS é tarefa do Jean (Q-061, DEC-031).
2. ~~Qual IA~~ → a OpenAI (DEC-016); o modelo das fotos sai do teste das 50 fotos ([tecnico.md](../pesquisa/tecnico.md)).
3. **Domínio** → tarefa do Jean (Q-009, DEC-031).
4. ~~Onde servir o app~~ → GitHub Pages (DEC-015).
5. ~~Faixas dos workflows~~ → valem, com a 70–79 (DEC-030).
6. ~~Avisos de falha~~ → só na área do administrador (DEC-018).
