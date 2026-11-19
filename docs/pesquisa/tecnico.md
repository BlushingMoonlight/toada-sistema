# Boora — Pesquisa técnica

Consultado em 19/11/2026.

## Resumo

- O desenho funciona: site estático, n8n como API (webhooks), Postgres como banco. Ponha a API num subdomínio do mesmo domínio do app (ex.: `api.seudominio`).
- **Decidido depois desta pesquisa (DEC-003):** o n8n, o Postgres e o Adminer ficam na VPS do Jean na Hostinger, com o **Dokploy**; o proxy com HTTPS é o Traefik do Dokploy. Onde servir o app (GitHub Pages ou Dokploy) fica para o Jean decidir (Q-053); a recomendação está na seção 1.
- A regra do GitHub Pages pode ser um problema para um produto pago. Os limites (1 GB, 100 GB/mês) são confirmados. A proibição de "SaaS comercial" não foi confirmada hoje.
- O n8n pode ser o "motor" por trás do app, segundo o FAQ da licença. O usuário nunca pode ver o n8n. Use a hospedagem própria com fila (queue mode) quando crescer.
- Entrada: **código de 6 dígitos por e-mail** digitado no app. O link mágico abre no Safari, fora do app instalado. Passkey fica para depois.
- Sessão: token opaco no armazenamento do app instalado, enviado no cabeçalho `Authorization`. Cookie entre domínios no Safari é frágil.
- Notificação: Web Push no iPhone/iPad só funciona com o app na Tela de Início (iOS 16.4+). Como reserva: e-mail e Telegram (grátis). WhatsApp oficial custa por mensagem fora da janela.
- Código de barras: o Safari não tem `BarcodeDetector` ativado. Recomendo o polyfill **`barcode-detector`** (ZXing em WebAssembly, MIT, atualizado em 15/11/2026).
- Foto do prato: erro típico de **30–50%** nas calorias, só com a foto. Melhora muito quando o peso ou a porção é confirmado.
- Custo de IA por foto: cerca de **US$ 0,0005 (Claude Haiku 5.5)** a **US$ 0,01 (Claude Sonnet 5.5)**. Por usuário/mês: cerca de **US$ 0,16 a US$ 3**, conforme o modelo e o cache.
- Apple Saúde e Health Connect não têm API web. A Strava tem API, mas proíbe treinar IA com os dados e só deixa mostrar os dados ao próprio atleta.

> **Limite desta pesquisa.** Nesta sessão, o acesso direto a vários sites oficiais ficou bloqueado pela rede (webkit.org, docs.github.com, docs.n8n.io, strava.com, ai.google.dev, developers.openai.com, openfoodfacts.org). Usei buscas na web, que leem trechos dessas páginas. A cota de buscas acabou antes do fim. Onde não confirmei, escrevi **"não confirmado"**. Onde uso conhecimento anterior sem conferir hoje, escrevi **"conhecimento prévio, não reconferido"**.

---

## 1. Arquitetura: GitHub Pages + n8n + Postgres

### Desenho proposto

```
iPhone/iPad (app na Tela de Início)
   │  HTTPS, fetch() com Authorization: Bearer <token>
   ▼
app.seudominio  ── GitHub Pages ou Dokploy (HTML/JS/CSS, service worker)
api.seudominio  ── Traefik do Dokploy (HTTPS) → n8n (webhooks)
                                         │
                                         ├── Postgres (dados)
                                         ├── IA (Claude / outros)
                                         └── Open Food Facts, e-mail, push
```

### Decidido (DEC-003)

- **Servidor:** a VPS do Jean na Hostinger, com o Dokploy. Um projeto do Boora com o n8n, o Postgres e o Adminer. O
  proxy com HTTPS é o **Traefik** do Dokploy (não Caddy nem Nginx). O **Adminer fica desligado** quando não está em uso:
  ele dá acesso direto ao banco com dados de saúde.
- **Ligação com o GitHub (DEC-005):** a cópia diária dos workflows para `n8n/` e a publicação no Merge, igual à RXSync.
- Falta conferir em que país fica a VPS (LGPD; Q-061).

### Onde servir o app: três opções (recomendação; o Jean decide, Q-053)

| Opção | Como | A favor | Contra |
| --- | --- | --- | --- |
| A. GitHub Pages | Como hoje | Grátis, nada para manter | A regra de uso comercial (abaixo); `app.` e `api.` em servidores diferentes |
| B. Sair do Pages na Fase 3 | Cloudflare Pages, Netlify ou outro | Adia a decisão | Mais um serviço para cuidar |
| **C. Dokploy (recomendada)** | O Dokploy publica o site a partir do próprio repositório `boora`, num container estático na mesma VPS, a cada push na `main` | Resolve a regra de uso comercial; `app.` e `api.` no mesmo servidor e no mesmo IP (ver a sessão, seção 2); um lugar só para cuidar | A VPS vira ponto único de falha: se ela cair, o app e a API caem juntos (o que já acontece com a API) |

Na opção C, o repositório `boora` continua público e no GitHub; só muda quem publica.

**Por que o mesmo IP importa (conhecimento prévio, não reconferido):** desde o Safari 16.4, um cookie gravado por um
servidor com IP diferente do site principal pode ter a validade cortada para 7 dias (proteção contra "IP cloaking" do
ITP). Com `app.` e `api.` no mesmo servidor, o cookie de sessão HttpOnly volta a ser uma opção estável.

### Fatos

- **GitHub Pages — limites oficiais:** site publicado de até 1 GB. Repositório recomendado de até 1 GB. Deploy com tempo máximo de 10 min. Banda com "limite flexível" de 100 GB/mês. ([GitHub Docs — limites](https://docs.github.com/en/pages/getting-started-with-github-pages/github-pages-limits))
- **Uso comercial no GitHub Pages:** não confirmado hoje. Pelo que conheço da documentação (conhecimento prévio, não reconferido), o GitHub diz que o Pages não serve como hospedagem grátis para "negócio on-line, e-commerce ou SaaS comercial". Veja o texto em [Sobre o GitHub Pages](https://docs.github.com/en/pages/getting-started-with-github-pages/about-github-pages) antes de lançar uma versão paga.
- **Domínio próprio e HTTPS:** o Pages aceita domínio próprio com HTTPS automático (conhecimento prévio, não reconferido).
- **Webhook do n8n — autenticação:** o nó Webhook oferece Basic auth, Header auth, JWT auth ou nenhuma. ([n8n — nó Webhook](https://docs.n8n.io/integrations/builtin/core-nodes/n8n-nodes-base.webhook))
- **Webhook do n8n — CORS:** a opção "Allowed Origins" recebe uma lista de URLs separadas por vírgula. O padrão é `*` (todas as origens). ([n8n — nó Webhook](https://docs.n8n.io/integrations/builtin/core-nodes/n8n-nodes-base.webhook))
- **Licença do n8n ("Sustainable Use"):** o FAQ oficial permite usar o n8n como motor de backend do seu produto. A condição: só o seu backend fala com o n8n, e o usuário final não acessa a interface nem monta fluxos. Revender o n8n ou colocá-lo com outra marca exige licença paga (Embed/Enterprise). ([n8n — FAQ da licença](https://docs.n8n.io/n8n-community-license/community-license/license-faq))
- **Zona cinzenta da licença:** guardar credenciais OAuth de terceiros *do usuário* (por exemplo, a conta Strava dele) pode exigir licença Embed. As respostas no fórum se contradizem. ([fórum n8n](https://community.n8n.io/t/n8n-as-a-saas-backend-how-much-does-the-license-allow/238586)) — **não confirmado**. O contato oficial é license@n8n.io.
- **Preço do n8n Cloud:** fontes de terceiros citam o Starter com 2.500 execuções/mês por cerca de US$ 24 no plano mensal, e o Pro com 10.000 execuções por cerca de US$ 60. ([jetadmin, set/2026](https://www.jetadmin.io/blog/n8n-pricing/)) — **não confirmado na página oficial**.
- **LGPD:** dado de saúde é "dado pessoal sensível" (Lei 13.709/2018, art. 5º, II). Fotos de refeições e peso entram nisso (conhecimento prévio, não reconferido).

### Riscos do n8n como API (opinião)

- **Cada chamada é uma execução.** No n8n Cloud, 10 usuários × 30 chamadas/dia = 9.000 execuções/mês. Isso já estoura o Starter. **Para um app, hospedagem própria é quase obrigatória.**
- **Latência:** cada webhook roda um fluxo inteiro. Não achei números oficiais (**não confirmado**). Meça no seu servidor. Deixe a IA fora do caminho rápido quando der.
- **Picos:** use o "queue mode" (Redis + workers) quando houver muitos usuários (conhecimento prévio, não reconferido).
- **Banco do próprio n8n:** o histórico de execuções cresce rápido. Ative a limpeza automática e não salve execuções com sucesso.
- **Segurança:** o webhook fica público. Valide o token do usuário no **primeiro nó** de todo fluxo. Use `Allowed Origins` com o seu domínio, mas não confie só nisso. Faça um fluxo "porteiro" reaproveitável (subworkflow) para validar a sessão.
- **Versões:** prenda a versão do n8n e teste antes de atualizar.

### Onde guardar as fotos (opinião)

- **Melhor: não guardar.** Reduza a foto no celular (ex.: lado maior ≤ 1.000 px). Envie à IA. Grave só o resultado (itens, gramas, calorias) e a confirmação do usuário.
- Benefícios: menos risco na LGPD, sem custo de armazenamento e sem vazamento de fotos.
- Se um dia precisar guardar (ex.: histórico visual), use armazenamento de objetos (S3, R2 ou similar). Use URL assinada e apague em 30–90 dias. Nunca grave a foto no Postgres. Os preços desses serviços não foram confirmados hoje.

---

## 2. Entrada e sessão

### Fatos

- **App instalado ≠ Safari.** O app na Tela de Início tem armazenamento e contagem de uso próprios, separados do Safari. O WebKit diz que não é intenção do ITP apagar dados primários de web apps. ([WebKit — bloqueio total de cookies de terceiros, 2020](https://webkit.org/blog/10218/full-third-party-cookie-blocking-and-more/))
- **Regra dos 7 dias:** o ITP apaga todo o armazenamento gravável por script (localStorage, IndexedDB, registro de service worker) após 7 dias de uso do Safari sem interação com o site. O domínio do web app da Tela de Início é isento. ([WebKit — CNAME cloaking](https://webkit.org/blog/11338/cname-cloaking-and-web-privacy/))
- **2025–2026:** não achei mudança nova nessas regras. As fontes são de 2020–2022. Há relato de cookies apagados após 7 dias em app da Tela de Início ([WebKit bug 237350](https://bugs.webkit.org/show_bug.cgi?id=237350)). Situação atual: **não confirmado**.
- **iOS/iPadOS 26:** todo site adicionado à Tela de Início abre como web app por padrão, mesmo sem manifest. ([firt.dev — PWA no iOS](https://firt.dev/notes/pwa-ios/))
- **Cookies de terceiros:** o Safari bloqueia cookies entre sites por padrão. `SameSite=None` não abre exceção. ([WebKit bug 217670](https://auto-bugs.webkit.org/show_bug.cgi?id=217670))
- **Cookie em subdomínio "disfarçado":** o WebKit limita a 7 dias cookies de subdomínios que apontam para terceiros (CNAME cloaking). ([WebKit — CNAME cloaking](https://webkit.org/blog/11338/cname-cloaking-and-web-privacy/)) Há também uma regra por endereço IP (conhecimento prévio, não reconferido). Ela pode atingir `api.seudominio` quando ele está num IP muito diferente do site principal.
- **Passkeys:** o Safari tem passkeys desde o iOS 16. ([passkeys.dev — iOS](https://passkeys.dev/docs/reference/ios)) Há relatos de falhas ao abrir o login por atalho da Tela de Início no iOS 18.6.2. ([Apple Developer Forums](https://developer.apple.com/forums/thread/815784)) Não achei texto da Apple que confirme o funcionamento no modo instalado: **não confirmado**.

### Opções de entrada

| Opção | Funciona no app instalado? | Custo | Observação |
|---|---|---|---|
| Link mágico por e-mail | Ruim | Baixo | O link abre no Safari, não no app. A sessão fica no lugar errado. |
| Código por e-mail (6 dígitos) | Sim | Baixo | O usuário digita o código no próprio app. |
| Código por WhatsApp | Sim | Pago (autenticação) | Cerca de US$ 0,0068 por mensagem no Brasil (ver seção 3). |
| Passkey (Face ID) | Provável, testar | Zero | Validar no n8n exige código extra (biblioteca WebAuthn). |

### Cookie HttpOnly × token no armazenamento

| | Cookie HttpOnly | Token no localStorage/IndexedDB |
|---|---|---|
| Domínio diferente (github.io × servidor) | Bloqueado pelo Safari | Funciona |
| Mesmo site (app. e api.) | Funciona, mas pode cair para 7 dias (regra de IP/CNAME) | Funciona |
| Roubo por XSS | Protegido | Exposto (exige CSP rígida) |
| Simplicidade no n8n | Média (CORS com credenciais) | Alta (ler o cabeçalho) |

### Recomendação (opinião)

1. Use domínio próprio. App em `app.seudominio` (Pages) e API em `api.seudominio`. Não use `*.github.io`.
2. Entrada por **código de 6 dígitos por e-mail**, digitado no app. Ofereça WhatsApp depois, se compensar o custo.
3. Sessão por **token opaco aleatório** (32 bytes) no IndexedDB/localStorage do app instalado. Guarde só o hash no Postgres. Validade deslizante de 60–90 dias. Permita "sair de todos os aparelhos".
4. Política CSP rígida e nenhum script de terceiros (sem analytics de terceiros no app).
5. Passkey como opção extra na Fase 3, depois de testar em iPhone e iPad reais.
6. Explique na tela: "Se instalou o app, entre de novo por ele". O login no Safari não passa para o app.

---

## 3. Notificações no iPhone/iPad

### Fatos

- **Web Push no iOS/iPadOS 16.4+:** só para web apps adicionados à Tela de Início. O pedido de permissão precisa partir de um gesto do usuário (toque). O app pode pôr número no ícone (Badging API, `navigator.setAppBadge`). ([WebKit — Web Push no iOS](https://webkit.org/blog/13878/web-push-for-web-apps-on-ios-and-ipados/)) — conhecimento prévio, não reconferido; a página não abriu hoje.
- **Sem push silencioso:** todo push precisa mostrar uma notificação visível (conhecimento prévio, não reconferido).
- **Declarative Web Push:** chegou ao iOS/iPadOS 18.4 (31/03/2025), para web apps da Tela de Início. Dispensa o service worker para mostrar a notificação. No Mac, chegou no Safari 18.5. ([WebKit — Safari 18.4](https://webkit.org/blog/16574/webkit-features-in-safari-18-4/), [WebKit — Meet Declarative Web Push](https://webkit.org/blog/16535/meet-declarative-web-push/))
- **WhatsApp (API oficial) no Brasil, em USD por mensagem:** marketing US$ 0,0625. Utilidade, autenticação e serviço US$ 0,0068. Fontes de terceiros citam a tabela "List rates in USD" da Meta. ([Vectalk, 29/10/2026](https://vectalk.com.br/blog/en/whatsapp-api-pricing-brazil/), [Blueticks](https://blueticks.co/blog/whatsapp-business-api-pricing-2026)) — **não confirmado na Meta**.
- **WhatsApp — regras:** fora da janela de 24 h desde a última mensagem do usuário, a empresa só pode mandar modelo aprovado (conhecimento prévio, não reconferido). Uma fonte diz que, desde 01/10/2026, respostas livres dentro da janela são cobradas como "serviço", com 1.000 grátis por número por mês ([Vectalk](https://vectalk.com.br/blog/en/whatsapp-api-pricing-brazil/)) — **não confirmado**.
- **WhatsApp — política para IA:** pelo que conheço (não reconferido), a Meta restringiu em 2026 assistentes de IA de uso geral na API Business. Um treinador de IA focado num tema talvez seja aceito. **Não confirmado.**
- **Web Push a partir do n8n:** mandar um push exige assinar o pedido com chaves **VAPID** e cifrar o conteúdo
  (RFC 8291). A RXSync já faz isso a partir do n8n (tabelas `central_push` e `painel_push`, e
  `scripts/vapid_teste.mjs` no `rxsync-sistema`); serve de referência para o workflow de envio do Boora.
- **Telegram:** a Bot API é grátis. O bot só pode escrever depois que o usuário inicia a conversa (conhecimento prévio, não reconferido).

### Comparação

| Canal | Custo | Confiabilidade | Atrito para o usuário |
|---|---|---|---|
| Web Push (Tela de Início) | Zero | Média: depende de instalar e permitir | Alto: instalar + permitir |
| E-mail | Muito baixo | Alta entrega, pouca leitura | Baixo |
| WhatsApp oficial | US$ 0,0625 (marketing) ou US$ 0,0068 (utilidade) por mensagem | Alta leitura | Baixo, mas exige modelo e consentimento |
| Telegram (bot) | Zero | Alta | Médio: poucos brasileiros usam |

### Recomendação (opinião)

- Fase 2: Web Push como canal principal, com tela que ensina a instalar. Pedir permissão só depois de uma ação útil (ex.: "Me lembre do treino" → toque → pedido).
- "Sumiu há 3 dias": e-mail como reserva. WhatsApp de utilidade (US$ 0,0068) só se a leitura justificar.
- Badge: mostrar no ícone o número de pendências do dia (água, treino).
- Respeitar horário de silêncio e no máximo 1–2 mensagens proativas por dia.

---

## 4. Câmera e código de barras no Safari

### Fatos

- **`BarcodeDetector` no Safari:** fica atrás de uma opção desligada por padrão. O caniuse indica "desativado por padrão" nas versões 17 a 27.2. ([caniuse](https://caniuse.com/mdn-api_barcodedetector)) Há um bug aberto: "Shape Detection API doesn't work on iOS". ([WebKit bug 281848](https://bugs.webkit.org/show_bug.cgi?id=281848)) Na prática: **não dá para usar no Safari em 2026.**
- **`getUserMedia`** (vídeo ao vivo) e **`<input type="file" accept="image/*" capture="environment">`** (abre a câmera e devolve uma foto) funcionam no Safari do iOS (conhecimento prévio, não reconferido).
- **Situação das bibliotecas no npm (consultado em 19/11/2026):**

| Biblioteca | Última versão | Licença | Situação |
|---|---|---|---|
| `barcode-detector` (polyfill) | 3.2.4 — 15/11/2026 | MIT | Ativa; usa `zxing-wasm` 3.1.7 |
| `zxing-wasm` | 3.1.7 — 15/11/2026 | MIT | Ativa (ZXing-C++ em WebAssembly) |
| `@zxing/browser` | 0.2.1 — 06/07/2026 | MIT | Ativa, ritmo lento (JS puro) |
| `html5-qrcode` | 2.3.8 — 15/04/2023 | Apache-2.0 | Sem versão nova desde 2023 |
| `@ericblade/quagga2` | 1.13.0 — 21/10/2026 | MIT | Ativa; só códigos 1D |
| `quagga` (original) | 0.12.1 — 2017 | MIT | Abandonada |
| STRICH (`@pixelverse/strichjs-sdk`) | 1.18.1 — 18/11/2026 | Comercial | Paga; preço não confirmado |
| Scandit (`@scandit/web-datacapture-barcode`) | 8.7.1 — 12/11/2026 | Comercial | Paga; preço não confirmado |
| Dynamsoft (`dynamsoft-barcode-reader-bundle`) | 11.6.5000 — 02/11/2026 | Comercial | Paga; preço não confirmado |

Fonte: [registro npm](https://www.npmjs.com/) (metadados de cada pacote).

- Um guia técnico conclui que WebAssembly é o melhor caminho no iOS enquanto o Safari não tiver a API. ([DEV — barcode no iOS](https://dev.to/ilhannegis/barcode-scanning-on-ios-the-missing-web-api-and-a-webassembly-solution-2in2))

### Recomendação (opinião): `barcode-detector`

- **Prós:** usa a mesma interface do padrão `BarcodeDetector`. Se um dia o Safari ativar a API nativa, quase nada muda. Lê EAN-13, EAN-8 e UPC. Grátis (MIT). Mantido em 2026.
- **Contras:** baixa um `.wasm` de cerca de 1 MB (estimativa, não confirmado). Faça cache no service worker. A interface de câmera (mira, lanterna, foco) você mesmo constrói.
- **Plano B:** sempre ter "digitar o número" e "tirar foto do código" (`<input capture>`). A foto parada é lida pelo mesmo polyfill.
- **Pagas (STRICH, Scandit, Dynamsoft):** só se a leitura em embalagem amassada ou com pouca luz falhar muito nos testes.

---

## 5. Bases de alimentos

### Fatos

- **Open Food Facts (OFF):**
  - Dados sob licença ODbL. Pede a menção "(c) Open Food Facts contributors" nas telas que usam os dados. ([wiki OFF — ODbL](https://wiki.openfoodfacts.org/ODBL_License))
  - Compartilhamento pela mesma licença: se você publicar uma versão adaptada da base, ela também precisa sair sob ODbL. As fotos dos produtos são CC BY-SA. ([wiki OFF — ODbL](https://wiki.openfoodfacts.org/ODBL_License))
  - API de leitura sem login. Exige um User-Agent próprio (`NomeApp/Versão (email)`). Limite de 100 leituras de produto por minuto. A busca tem limite menor (número divergente entre fontes). Ao estourar, a resposta é HTTP 503. ([OFF — documentação da API](https://openfoodfacts.github.io/openfoodfacts-server/api/))
  - **Quantidade de produtos brasileiros: não confirmado.** Na base mundial são cerca de 3–4 milhões de produtos. ([Digital Public Goods](https://www.digitalpublicgoods.net/r/open-food-facts)) Confira em `br.openfoodfacts.org`.
- **TACO (NEPA/Unicamp):** a 4ª edição é de 2011. Um artigo acadêmico cita 597 alimentos (não confirmado na fonte primária). A obra permite reprodução total ou parcial com citação da fonte. ([CFN — TACO 4ª ed.](https://www.cfn.org.br/index.php/biblioteca/tabela-brasileira-de-composicao-de-alimentos-4a-edicao/)) Contato: taco@unicamp.br.
- **TBCA (USP/FoRC):**
  - Versões 7.x. A versão 7 (2019) tinha cerca de 3.500 alimentos. Uma reportagem de 2023 cita 5.700 alimentos, sendo 4 mil preparações. ([Agência FAPESP](https://agencia.fapesp.br/59305))
  - Tabelas complementares saem sob CC BY-NC-ND 4.0 (não comercial e sem derivados). ([TBCA — tabela complementar](https://tbca.net.br/arquivosestaticos/Tabelas_Complementares-Resposta-Glicemica_JAN2025.pdf))
  - API pública: não achei. Uso comercial: **não confirmado**. Contato: tbca.contato@usp.br.
- **USDA FoodData Central:** API com chave grátis e limite de 1.000 requisições por hora por IP. ([FDC — guia da API](https://fdc.nal.usda.gov/api-guide)) Domínio público/CC0: citado por terceiros, **não confirmado** no texto oficial.

### Como combinar (opinião)

1. **Industrializado:** código de barras → OFF. Se faltar, peça a foto da tabela nutricional e leia com IA.
2. **Comida caseira (arroz, feijão, frango):** TACO como base própria, por ser brasileira e permitir uso com citação. Importe a tabela no Postgres.
3. **TBCA:** só depois de autorização escrita da USP, por causa da licença NC-ND.
4. **USDA:** reserva para itens importados ou que faltem na TACO.
5. **Guarde a origem de cada número** (`fonte = OFF | TACO | USDA | IA`). Mostre a menção ao OFF. Cuidado: se você publicar uma base derivada do OFF, ela herda a ODbL.

---

## 6. Foto do prato com IA de visão

### Precisão — fatos

| Estudo | Modelos | Erro nas calorias |
|---|---|---|
| [Fridolfsson et al., 2025 (PMC)](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC12513282/) — 52 fotos padronizadas | GPT-4o, Claude 3.5 Sonnet, Gemini 1.5 Pro | GPT-4o e Claude: cerca de 36% (MAPE); Gemini 1.5 Pro: 64–110% nos nutrientes |
| [Tese Virginia Tech, set/2025](https://vtechworks.lib.vt.edu/items/b67c2a61-f283-41ba-9602-9798306b9529) — 8 modelos | Melhor: GPT-4o | cerca de 51% só com a foto → 29% com a massa total informada |
| [ODU, ACM BCB 2025](https://digitalcommons.odu.edu/computerscience_fac_pubs/417) | Gemini 2.5 Flash, GPT-4.1 | Carboidrato: 56,6% → 39,5% com peso estimado → 20,2% com peso real |
| [Nutrients 2026](https://mdpi-res.com/d_attachment/nutrients/nutrients-18-02017/article_deploy/nutrients-18-02017.pdf) | Claude Haiku 4.5, Sonnet, Opus | Sonnet e Opus diferem só 1–3 pontos; números absolutos não confirmados |
| [arXiv 2507.07048](https://arxiv.org/html/2507.07048v1) | GPT-4o, GPT-4.1, Claude, Gemini 2.5 Pro | Contexto extra no prompt reduz o erro |

- Precisão de apps como o Cal AI: **não confirmado** (não achei estudo independente).
- Resumo honesto: **só com a foto, o erro fica em 30–50%.** Saber o peso ou a porção corta o erro pela metade.

### Custo por foto — fatos de preço

| Modelo | Entrada / Saída (US$ por milhão de tokens) | Fonte e data |
|---|---|---|
| Claude Haiku 5.5 (prompt ≤ 100 mil tokens) | 0,10 / 0,50 | [Anthropic — preços](https://platform.claude.com/docs/en/about-claude/pricing), 19/11/2026 |
| Claude Haiku 4.5 | 1,00 / 5,00 | idem |
| Claude Sonnet 5.5 | 2,00 / 10,00 | idem |
| GPT-5.4 nano | 0,20 / 1,25 | [OpenAI — anúncio](https://openai.com/index/introducing-gpt-5-4-mini-and-nano/); página de preços não aberta |
| GPT-5.4 mini | 0,75 / 4,50 | idem |
| Gemini 3.1 Flash-Lite | 0,25 / 1,50 | [Google — guia Gemini 3](https://ai.google.dev/gemini-api/docs/gemini-3); **não confirmado** na página de preços |

- **Tokens de imagem no Claude:** `⌈largura/28⌉ × ⌈altura/28⌉`. Uma foto de 1000×1000 px = 1.296 tokens. Nos modelos 4.7+ o lado maior vai até 2.576 px (até 4.784 tokens). Fotos maiores são reduzidas. ([Anthropic — Vision](https://platform.claude.com/docs/en/build-with-claude/vision))
- **Gemini:** 258 tokens por imagem (documentação do Google, citada na busca). Para fotos grandes e para o Gemini 3, a contagem pode ser outra: **não confirmado**.
- **OpenAI:** contagem de tokens de imagem **não confirmada**. Na conta abaixo uso 1.296, igual ao Claude, só como suposição.

### A conta (por foto)

Suposições: foto reduzida no celular para 1000×1000 px (1.296 tokens). Instruções do sistema: 1.500 tokens. Texto do usuário: 100 tokens. Resposta em JSON com itens e porções: 400 tokens (incluindo algum raciocínio interno; pode ser mais).

- Entrada = 1.500 + 1.296 + 100 = 2.896 tokens. Saída = 400 tokens.
- **Haiku 5.5:** 2.896 × 0,10/1M + 400 × 0,50/1M = 0,00029 + 0,00020 = **US$ 0,00049** (US$ 0,49 por mil fotos).

| Modelo | US$ por foto | US$ por 1.000 fotos |
|---|---|---|
| Claude Haiku 5.5 | 0,00049 | 0,49 |
| Gemini 3.1 Flash-Lite (258 tokens/imagem) | 0,00106 | 1,06 |
| GPT-5.4 nano | 0,00108 | 1,08 |
| GPT-5.4 mini | 0,00397 | 3,97 |
| Claude Haiku 4.5 | 0,00490 | 4,90 |
| Claude Sonnet 5.5 | 0,00979 | 9,79 |

Valores em dólar. Converta pela cotação do dia.

### Como melhorar (opinião)

1. **Dois passos:** a IA lista o que viu ("arroz, feijão, frango grelhado, salada"). O usuário confirma ou corrige com um toque.
2. **Porções em medida caseira:** "2 colheres de servir de arroz", "1 concha de feijão", "1 filé médio". A IA escolhe a medida, e a TACO converte para gramas.
3. **Referência de tamanho:** pedir o garfo ou a mão na foto ajuda a estimar volume (não confirmado em estudo).
4. **Código de barras primeiro** para industrializados. Não gaste visão com o que tem tabela.
5. **Mostrar uma faixa** ("~550 kcal, entre 450 e 650") em vez de um número falso exato.
6. **Aprender com o usuário:** "seu prato de sempre" vira um atalho.
7. Testar o Haiku 5.5 contra o Sonnet 5.5 em 50 fotos reais de comida brasileira antes de decidir.

---

## 7. Strava, Apple Saúde, Health Connect e Google Fit

### Fatos

- **Strava — limites:** por aplicativo, 200 requisições a cada 15 min e 2.000 por dia. Para endpoints que não são de upload: 100 a cada 15 min e 1.000 por dia. Zera aos 0/15/30/45 min e à meia-noite UTC. ([Strava — Rate Limits](https://developers.strava.com/docs/rate-limits/))
- **Strava — modo inicial:** todo app novo começa em "single-player mode". Para crescer, é preciso pedir revisão. A página fala em 10 atletas conectados. É obrigatório implementar webhooks para saber quando o atleta desconecta o app. ([Strava — Getting Started](https://developers.strava.com/docs/getting-started/))
- **Strava — OAuth:** a conexão é por OAuth 2.0 (conhecimento prévio, não reconferido).
- **Strava — IA e exibição (acordo de nov/2024):**
  - Proíbe usar os dados "direta ou indiretamente" para treinar modelos de IA ou de aprendizado de máquina.
  - Só deixa mostrar os dados de um atleta a ele mesmo.
  - ([DC Rainmaker](https://dcrainmaker.com/2024/11/stravas-changes-to-kill-off-apps.html), [road.cc](https://road.cc/content/news/strava-users-cant-publicly-share-data-third-party-apps-311329))
- **Strava — atualização de jun/2026:** uma reportagem cita exigência de assinatura para desenvolvedores Standard. Usar os dados só para uma resposta de IA, sem treinar e sem guardar, segue "menos definido". ([TechRepublic](https://techrepublic.com/article/news-strava-api-scraping-crackdown)) — **não confirmado no texto oficial**; o site da Strava não abriu hoje.
- **Google Fit:** não aceita novos cadastros desde 01/05/2024. Será descontinuado em 2026. A data exata é **não confirmada**. A API REST do Fit não tem substituto direto; o Google indica as APIs de saúde do Android. ([Android — FAQ de migração do Fit](https://developer.android.com/health-and-fitness/health-connect/migration/fit/faq))
- **Health Connect:** fica no próprio aparelho Android e só é acessado por app nativo ([Android — guia de comparação](https://developer.android.com/health-and-fitness/health-connect/comparison-guide)). Não há API web.
- **Apple Saúde (HealthKit):** só app nativo para iOS/iPadOS acessa. Não existe API web (conhecimento prévio, não reconferido). ([Apple — HealthKit](https://developer.apple.com/documentation/healthkit))
- **Alternativas sem app nativo** (conhecimento prévio, não reconferido):
  - **Atalhos (Shortcuts):** as ações "Buscar Amostras de Saúde" e "Obter Conteúdo de URL" mandam dados para um webhook. Dá para agendar uma automação diária.
  - **Exportação:** o app Saúde exporta um `.zip` com XML. Serve para importar o histórico uma vez.

### O que dá e o que não dá pela web (opinião)

| Fonte | Pela web? | Caminho no Boora |
|---|---|---|
| Strava | Sim (OAuth + webhooks) | Importar corridas e pedais. Usar só para o próprio atleta. Nunca treinar IA. |
| Apple Saúde | Não | Atalho do iPhone que envia passos, peso e treinos ao n8n (Fase 3). |
| Health Connect | Não | Só com app Android nativo. Fora do escopo. |
| Google Fit | Encerrando | Não usar. |

- A IA conversar com o usuário sobre a *própria* corrida dele parece permitido. Mas o acordo é amplo. **Leia o texto atual e, se puder, peça confirmação por escrito à Strava antes de lançar.**

---

## 8. Custo de IA por usuário por mês

### Cenário (30 dias)

| Uso | Quantidade/mês | Entrada (tokens) | Saída (tokens) |
|---|---|---|---|
| Fotos de prato | 3/dia = 90 | 2.896 cada | 400 cada |
| Mensagens de conversa | 10/dia = 300 | 7.050 cada (perfil 3.000 + histórico 4.000 + texto 50) | 250 cada |
| Resumo semanal | 4,3 | 20.000 cada | 1.500 cada |
| Mensagens proativas | 1,5/dia = 45 | 4.000 cada | 150 cada |

Com cache: 80% da entrada da conversa e 3.000 tokens das proativas lidos do cache. Fotos sem cache (são espaçadas no dia). A conta não inclui a escrita no cache (1,25× o preço de entrada, só na primeira vez) nem o raciocínio interno extra.

### Exemplo de conta (Haiku 5.5, com cache)

- Fotos: 90 × US$ 0,00049 = **US$ 0,044**
- Conversa: 300 × [(1.410 × 0,10 + 5.640 × 0,01 + 250 × 0,50) / 1M] = 300 × US$ 0,000322 = **US$ 0,097**
- Resumo: 4,3 × [(20.000 × 0,10 + 1.500 × 0,50) / 1M] = **US$ 0,012**
- Proativas: 45 × [(1.000 × 0,10 + 3.000 × 0,01 + 150 × 0,50) / 1M] = **US$ 0,009**
- **Total ≈ US$ 0,16 por usuário/mês**

### Faixas

| Faixa | Modelos | US$/usuário/mês |
|---|---|---|
| Barato | Haiku 5.5 em tudo, com cache | **0,16** |
| Barato sem cache | Haiku 5.5 em tudo | 0,33 |
| Médio | Sonnet 5.5 nas fotos + Haiku 5.5 no resto, com cache | **1,00** |
| Médio (outro fornecedor) | GPT-5.4 mini em tudo, com cache | 1,31 |
| Médio (geração anterior) | Haiku 4.5 em tudo, com cache | 1,62 |
| Caro | Sonnet 5.5 em tudo, com cache | **3,05** |
| Caro sem cache | Sonnet 5.5 em tudo | 6,53 |

Preços da Anthropic consultados em 19/11/2026 ([preços](https://platform.claude.com/docs/en/about-claude/pricing)) e
conferidos pelo Claude Code na tabela de referência de preços da Anthropic que ele usa, atualizada em 03/11/2026
(Haiku 5.5: US$ 0,10 / 0,50 até 100 mil tokens, US$ 0,50 / 2,50 acima; Sonnet 5.5: US$ 2 / 10; Haiku 4.5: US$ 1 / 5).
Não deu para tirar um print da página: o acesso direto a ela estava bloqueado pela rede desta sessão. Preços da OpenAI segundo o [anúncio do GPT-5.4 mini/nano](https://openai.com/index/introducing-gpt-5-4-mini-and-nano/).

### Efeito do cache de prompt — fatos

- Gravar no cache custa 1,25× a entrada (vale 5 min) ou 2× (vale 1 h). Ler do cache custa 0,1× na maioria dos modelos. No Sonnet 5.5, custa 0,05× (US$ 0,10/milhão). ([Anthropic — preços](https://platform.claude.com/docs/en/about-claude/pricing))
- O cache de 5 min se paga já na primeira leitura. O de 1 h, a partir da segunda.
- O processamento em lote (Batch API) dá 50% de desconto e serve para o resumo semanal. ([Anthropic — preços](https://platform.claude.com/docs/en/about-claude/pricing))
- No cenário, o cache **corta pela metade** o custo do Haiku 5.5 (0,33 → 0,16). No Sonnet 5.5, o corte é maior (6,53 → 3,05), porque a conversa pesa mais.

### Opinião

- O custo de IA **não é o gargalo** com Haiku 5.5. Use Sonnet 5.5 só onde a qualidade provar que vale (talvez as fotos).
- Prenda o "perfil + regras do treinador" no começo do prompt, sempre igual, para o cache funcionar.
- Resuma o histórico da conversa a cada ~20 mensagens para não crescer sem limite.

---

## 9. Recomendação técnica para a Fase 2/3 (opinião)

**Fase 2 (primeira versão com usuários de teste):**

1. Domínio próprio: `api.` no Dokploy da VPS (n8n + Postgres, Traefik com HTTPS; DEC-003) e `app.` no GitHub Pages ou, como recomendado, no próprio Dokploy (Q-053).
2. Entrada por código de 6 dígitos por e-mail. Token opaco no app, hash no banco.
3. Um fluxo "porteiro" no n8n valida o token em toda chamada. CORS restrito ao domínio do app.
4. Código de barras: `barcode-detector` + Open Food Facts + campo para digitar o número.
5. Foto do prato: Claude Haiku 5.5, em dois passos (a IA sugere, o usuário confirma), com porções em medida caseira e TACO para os gramas. Não guardar a foto.
6. Notificação: Web Push no app instalado (VAPID e cifragem, como na RXSync), com e-mail de reserva.
7. Medir: latência do n8n, taxa de confirmação das fotos e custo real por usuário (a resposta da API traz os tokens usados).
8. Ligação do n8n com o GitHub (DEC-005) antes do primeiro workflow.

**Fase 3 (abrir para mais gente):**

1. Se o app ainda estiver no GitHub Pages e for pago: mudar para o Dokploy (opção C da seção 1).
2. n8n em queue mode. Avaliar mover a rota mais usada (registro rápido) para um serviço pequeno fora do n8n, se a latência incomodar.
3. Strava (OAuth + webhooks) depois de ler o acordo atual. Atalho do iPhone para o Apple Saúde.
4. Passkey como opção extra.
5. WhatsApp de utilidade, se o e-mail e o push não segurarem os usuários.
6. Termos de uso e política de privacidade com base na LGPD (dado de saúde).

---

## Questões abertas para o Jean

1. Onde servir o app: GitHub Pages ou Dokploy (recomendado)? (Q-053)
2. Já tem domínio próprio? (Ele é necessário para a sessão funcionar bem.)
3. ~~O n8n vai rodar num servidor seu ou no n8n Cloud?~~ Respondida: Dokploy na VPS da Hostinger (DEC-003). Falta saber
   em que país fica a VPS (Q-061).
4. Aceita não guardar as fotos dos pratos?
5. Qual a tolerância a erro nas calorias? Prefere mostrar faixa ("450–650 kcal") ou número?
6. O usuário vai aceitar confirmar os itens da foto (um toque a mais)?
7. Vale pagar o WhatsApp (cerca de US$ 0,0068 por mensagem de utilidade) para as mensagens de "sumiu"?
8. A integração com Strava é prioridade? Ela traz risco nos termos sobre IA.
9. Quer pedir autorização à USP (TBCA) ou começar só com TACO + Open Food Facts?
10. Pode testar em iPhone e iPad reais (instalação, push, câmera, passkey) antes de cada fase?

---

## Fontes

- Anthropic — Preços: https://platform.claude.com/docs/en/about-claude/pricing (19/11/2026)
- Anthropic — Vision (tokens de imagem): https://platform.claude.com/docs/en/build-with-claude/vision (19/11/2026)
- OpenAI — GPT-5.4 mini e nano: https://openai.com/index/introducing-gpt-5-4-mini-and-nano/
- Google — Guia Gemini 3: https://ai.google.dev/gemini-api/docs/gemini-3
- Google — Preços Gemini: https://ai.google.dev/gemini-api/docs/pricing (não aberta hoje)
- GitHub Docs — Limites do Pages: https://docs.github.com/en/pages/getting-started-with-github-pages/github-pages-limits
- GitHub Docs — Sobre o Pages: https://docs.github.com/en/pages/getting-started-with-github-pages/about-github-pages (não aberta hoje)
- n8n — Nó Webhook: https://docs.n8n.io/integrations/builtin/core-nodes/n8n-nodes-base.webhook
- n8n — FAQ da licença: https://docs.n8n.io/n8n-community-license/community-license/license-faq
- Fórum n8n — n8n como backend de SaaS: https://community.n8n.io/t/n8n-as-a-saas-backend-how-much-does-the-license-allow/238586
- Preço do n8n (terceiro): https://www.jetadmin.io/blog/n8n-pricing/
- WebKit — Web Push no iOS: https://webkit.org/blog/13878/web-push-for-web-apps-on-ios-and-ipados/
- WebKit — Safari 18.4: https://webkit.org/blog/16574/webkit-features-in-safari-18-4/
- WebKit — Meet Declarative Web Push: https://webkit.org/blog/16535/meet-declarative-web-push/
- WebKit — Bloqueio total de cookies de terceiros: https://webkit.org/blog/10218/full-third-party-cookie-blocking-and-more/
- WebKit — CNAME cloaking: https://webkit.org/blog/11338/cname-cloaking-and-web-privacy/
- WebKit — bug 237350: https://bugs.webkit.org/show_bug.cgi?id=237350
- WebKit — bug 217670: https://auto-bugs.webkit.org/show_bug.cgi?id=217670
- WebKit — bug 281848: https://bugs.webkit.org/show_bug.cgi?id=281848
- firt.dev — PWA no iOS: https://firt.dev/notes/pwa-ios/
- passkeys.dev — iOS: https://passkeys.dev/docs/reference/ios
- Apple Developer Forums — passkey pela Tela de Início: https://developer.apple.com/forums/thread/815784
- Apple — HealthKit: https://developer.apple.com/documentation/healthkit
- caniuse — BarcodeDetector: https://caniuse.com/mdn-api_barcodedetector
- DEV — código de barras no iOS: https://dev.to/ilhannegis/barcode-scanning-on-ios-the-missing-web-api-and-a-webassembly-solution-2in2
- Registro npm (metadados consultados em 19/11/2026): https://www.npmjs.com/package/barcode-detector, https://www.npmjs.com/package/zxing-wasm, https://www.npmjs.com/package/@zxing/browser, https://www.npmjs.com/package/html5-qrcode, https://www.npmjs.com/package/@ericblade/quagga2, https://www.npmjs.com/package/@pixelverse/strichjs-sdk, https://www.npmjs.com/package/@scandit/web-datacapture-barcode, https://www.npmjs.com/package/dynamsoft-barcode-reader-bundle
- Open Food Facts — API: https://openfoodfacts.github.io/openfoodfacts-server/api/
- Open Food Facts — ODbL: https://wiki.openfoodfacts.org/ODBL_License
- Digital Public Goods — Open Food Facts: https://www.digitalpublicgoods.net/r/open-food-facts
- CFN — TACO 4ª edição: https://www.cfn.org.br/index.php/biblioteca/tabela-brasileira-de-composicao-de-alimentos-4a-edicao/
- Agência FAPESP — TBCA: https://agencia.fapesp.br/59305
- TBCA — tabela complementar (licença): https://tbca.net.br/arquivosestaticos/Tabelas_Complementares-Resposta-Glicemica_JAN2025.pdf
- USDA FoodData Central — API: https://fdc.nal.usda.gov/api-guide
- Fridolfsson et al. 2025: https://www.ncbi.nlm.nih.gov/pmc/articles/PMC12513282/
- Virginia Tech, 2025: https://vtechworks.lib.vt.edu/items/b67c2a61-f283-41ba-9602-9798306b9529
- ODU / ACM BCB 2025: https://digitalcommons.odu.edu/computerscience_fac_pubs/417
- Nutrients 2026: https://mdpi-res.com/d_attachment/nutrients/nutrients-18-02017/article_deploy/nutrients-18-02017.pdf
- arXiv 2507.07048: https://arxiv.org/html/2507.07048v1
- Strava — Rate Limits: https://developers.strava.com/docs/rate-limits/
- Strava — Getting Started: https://developers.strava.com/docs/getting-started/
- DC Rainmaker — mudanças na API da Strava (2024): https://dcrainmaker.com/2024/11/stravas-changes-to-kill-off-apps.html
- road.cc — Strava: https://road.cc/content/news/strava-users-cant-publicly-share-data-third-party-apps-311329
- TechRepublic — Strava 2026: https://techrepublic.com/article/news-strava-api-scraping-crackdown
- Android — FAQ de migração do Google Fit: https://developer.android.com/health-and-fitness/health-connect/migration/fit/faq
- Android — Health Connect, guia de comparação: https://developer.android.com/health-and-fitness/health-connect/comparison-guide
- WhatsApp no Brasil (terceiros): https://vectalk.com.br/blog/en/whatsapp-api-pricing-brazil/ e https://blueticks.co/blog/whatsapp-business-api-pricing-2026
