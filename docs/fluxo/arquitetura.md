# Arquitetura (rascunho)

Escrito em 19/11/2026. **Só o rascunho, nada implementado.** Serve para ver se o esqueleto cabe no GitHub Pages + n8n
+ Postgres (DEC-003) e para a Fase 3 começar com um mapa. As escolhas técnicas vêm de
[tecnico.md](../pesquisa/tecnico.md); os nomes dos dados, de [dados.md](dados.md).

## O desenho

```mermaid
flowchart LR
    A["App no iPhone ou iPad<br/>(site na Tela de Início)"]
    GP["GitHub Pages<br/>repositório boora"]
    API["api. do domínio<br/>proxy com HTTPS"]
    N["n8n<br/>(hospedagem própria)"]
    DB[("Postgres")]
    IA["IA (texto e visão)"]
    OFF["Open Food Facts"]
    EM["E-mail"]
    WP["Web Push<br/>(Apple, Google)"]
    CL["Clima"]
    ST["Strava e Atalhos<br/>(depois)"]

    A -- "baixa o app" --> GP
    A -- "chamadas com o token" --> API --> N
    N --> DB
    N --> IA
    N --> OFF
    N --> EM
    N --> WP --> A
    N --> CL
    ST --> N
```

- O app é estático (HTML, JS, CSS e o service worker) no GitHub Pages, em `app.` de um domínio próprio. A API fica em
  `api.` do mesmo domínio, na frente do n8n (ver [tecnico.md](../pesquisa/tecnico.md), seção 1).
- Entrada por código de 6 dígitos no e-mail; sessão por token guardado no app, só com o hash no banco.
- **Todo webhook começa pelo mesmo subworkflow porteiro**, que valida a sessão. Nenhum workflow confia em dado do
  pedido para saber quem é a pessoa.
- **A foto do prato não é guardada** (proposta; questão aberta em [dados.md](dados.md)): o app reduz a foto, o n8n
  manda para a IA, grava os itens e descarta a imagem.
- Chaves (IA, e-mail, push) só nas credenciais do n8n. Nada no repositório `boora`.

## Faixas de número dos workflows (proposta)

Nome `NN - Área - Nome`, arquivo com o mesmo nome (ver o `CLAUDE.md`).

| Faixa | Área |
| --- | --- |
| 00–09 | Sistema (porteiro, erros, limpeza, cópias) |
| 10–19 | Conta (entrada, sessão, consentimento, exclusão) |
| 20–29 | Personal (conversa, contexto, memória, propostas, segurança) |
| 30–39 | Comida (refeição, foto, código, água, metas) |
| 40–49 | Treino (planos, sessões, atividades, integrações) |
| 50–59 | Avisos (agenda, envio, resumo da semana) |
| 60–69 | Evolução (peso, tendência, ajuste da semana) |

## Workflows (rascunho)

| Nº | Nome | Disparo | O que faz |
| --- | --- | --- | --- |
| 00 | `00 - Sistema - Porteiro` | Chamado por todos os webhooks | Valida o token, devolve a pessoa ou recusa |
| 01 | `01 - Sistema - Falhas` | Erro em qualquer workflow | Registra o tipo do erro (sem dados de saúde) e avisa o Jean |
| 02 | `02 - Sistema - Limpeza` | Todo dia, de madrugada | Apaga sessões vencidas, códigos usados e dados de contas excluídas no prazo |
| 10 | `10 - Conta - Entrar` | Webhook | Manda o código por e-mail; confere o código; cria a sessão |
| 11 | `11 - Conta - Começo` | Webhook | Recebe as respostas do começo ([entrada.md](entrada.md)), grava perfil, corpo, objetivo, triagem e consentimento |
| 12 | `12 - Conta - Consentimentos` | Webhook | Dá ou retira um consentimento, com a versão do texto |
| 13 | `13 - Conta - Meus dados` | Webhook | Monta o arquivo com todos os dados da pessoa (direito de acesso e portabilidade) |
| 14 | `14 - Conta - Excluir` | Webhook | Bloqueia a conta, agenda a exclusão, manda o e-mail |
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
| 43 | `43 - Treino - Integrações` | Webhook (Strava, Atalhos) | Recebe atividades e passos de fora (depois) |
| 50 | `50 - Avisos - Agenda` | A cada 15 minutos | Vê quem tem gatilho agora ([ia.md](ia.md), seção 3), respeita limites e silêncio, gera o texto e manda para o 51 |
| 51 | `51 - Avisos - Enviar` | Chamado | Manda pelo canal da pessoa (Web Push ou e-mail) e grava o `aviso_enviado` |
| 52 | `52 - Avisos - Inscrição` | Webhook | Grava ou apaga a inscrição de Web Push do aparelho |
| 60 | `60 - Evolução - Peso` | Webhook | Grava pesagens e medidas; recalcula a tendência e a gordura estimada |
| 61 | `61 - Evolução - Semana` | Domingo à tarde | Ajuste da semana ([motor.md](motor.md), seção 7): gasto real, aderência, resumo e propostas |
| 62 | `62 - Evolução - Dados` | Webhook | Devolve os números da seção Evolução |
| 63 | `63 - Evolução - Clima` | Todo dia, de manhã | Busca o clima das cidades das pessoas |

## Tabelas (rascunho)

Agrupadas como em [dados.md](dados.md). Toda tabela com dado de pessoa tem `pessoa_id` e apaga em cascata quando a
conta é excluída. Os dados sensíveis ficam em tabelas separadas do perfil comum, para facilitar a exclusão e o acesso
restrito.

| Grupo | Tabelas |
| --- | --- |
| Conta | `pessoas` (perfil comum), `sessoes`, `codigos_entrada`, `consentimentos`, `exclusoes` |
| Corpo e saúde | `corpo` (altura, `sexo_calculo`), `pesagens`, `medidas`, `saude` (triagem, gestação, condições, remédios), `lesoes`, `alertas_seguranca` |
| Objetivos e metas | `objetivos`, `metas_dia`, `historico_metas` |
| Comida | `refeicoes`, `itens_refeicao`, `alimentos` (TACO, Open Food Facts, próprios), `preferencias_comida` |
| Água e sal | `registros_agua`, `clima_dia` |
| Treino | `exercicios` (catálogo), `planos`, `planos_itens`, `sessoes_treino`, `series`, `atividades` |
| Sono | `registros_dia` (sono, disposição, dor) |
| Personal | `mensagens`, `memoria`, `propostas` |
| Avisos | `inscricoes_push`, `avisos_enviados`, `preferencias_avisos` |
| Sistema | `estado_workflows`, `textos_fixos` (as mensagens de segurança, com versão) |

O SQL vai em arquivos numerados (`sql/001_...`), um por grupo, na Fase 3.

## Webhooks que o app chama (rascunho)

| Caminho | Workflow | Quando |
| --- | --- | --- |
| `POST /entrar/codigo` e `POST /entrar/confirmar` | 10 | Entrada |
| `POST /comeco` | 11 | Fim do começo |
| `GET /hoje` | 23 | Ao abrir o Início |
| `POST /conversa` | 20 | Cada mensagem |
| `POST /proposta` | 22 | "Aplicar" ou "Agora não" |
| `POST /refeicao`, `POST /refeicao/foto`, `GET /produto/{codigo}` | 30, 31, 32 | Registrar comida |
| `POST /agua` | 33 | "+ água" |
| `POST /meta` | 34 | Mudar uma meta |
| `GET /treino/hoje`, `POST /treino/serie`, `POST /treino/fim` | 40, 41 | Treino |
| `POST /atividade` | 42 | Corrida, caminhada, bike |
| `POST /peso`, `GET /evolucao` | 60, 62 | Evolução |
| `POST /avisos/inscricao` | 52 | Ligar os avisos |
| `POST /perfil` | 11 | Você (as páginas de ajuste) |
| `POST /consentimento`, `GET /meus-dados`, `POST /excluir` | 12, 13, 14 | Privacidade |

## Avisos

- **Canal principal:** Web Push no app instalado na Tela de Início (iOS e iPadOS 16.4 ou mais novo). **Reserva:**
  e-mail, se a pessoa escolher. WhatsApp e Telegram ficam para depois (ver [tecnico.md](../pesquisa/tecnico.md),
  seção 3, e as questões).
- **Quem decide:** o workflow 50, pelas regras de [ia.md](ia.md) (gatilhos, limite por dia, silêncio à noite,
  prioridade). O texto é gerado pela IA, menos os de segurança, que são fixos.
- **Conteúdo do aviso:** sem número de peso, de caloria nem de saúde no texto que aparece na tela bloqueada. Exemplo:
  "Seu resumo da semana está pronto", não "Você engordou 1 kg".

## Segurança e LGPD (o que o rascunho já prevê)

- Banco, n8n e cópias de segurança **no Brasil**, se possível (questão aberta). A IA provavelmente fica fora: é
  transferência internacional e pede as cláusulas-padrão (ver [regulacao.md](../pesquisa/regulacao.md)).
- Criptografia no caminho (HTTPS) e no disco. As execuções do n8n não guardam o conteúdo das chamadas com sucesso.
- Registro de acesso aos dados sensíveis.
- Exclusão: o 14 bloqueia na hora; o 02 apaga no prazo; fica só o registro do pedido, sem dado de saúde.

## Questões abertas para o Jean

1. **Onde hospedar o n8n e o Postgres:** um servidor no Brasil (qual provedor?) ou fora?
2. **Qual IA:** a pesquisa sugere Claude Haiku 5.5 para a foto e para a conversa, testando contra o Claude Sonnet 5.5
   em 50 fotos de comida brasileira antes de decidir. Ver o custo em [tecnico.md](../pesquisa/tecnico.md).
3. **Domínio:** qual? (Ver [marca.md](../pesquisa/marca.md).) O desenho precisa de `app.` e `api.` do mesmo domínio.
4. **Uso comercial do GitHub Pages:** se o Boora for pago, pode ser preciso sair do Pages (ver
   [tecnico.md](../pesquisa/tecnico.md)). Decidir agora ou na Fase 3?
5. **Faixas dos workflows:** as faixas de 00 a 69 estão boas?
6. **Avisos de falha para você:** por e-mail, Telegram ou outro canal?
