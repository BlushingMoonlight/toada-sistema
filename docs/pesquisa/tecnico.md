# Toada — Pesquisa técnica

Consultado em 19/11/2026.

## Resumo

- O desenho funciona: site estático, n8n como API (webhooks), Postgres como banco. Ponha a API num subdomínio do mesmo domínio do app (ex.: `api.seudominio`).
- **Decidido depois desta pesquisa:** o n8n fica na VPS do Jean na Hostinger, com o **Dokploy** (DEC-003), e o banco é o Postgres do mesmo projeto no Dokploy (DEC-110, ADR 0012 do `saas-standards`; o Supabase, de 30/11/2026, saiu em 01/12/2026); o app fica no **GitHub Pages** (DEC-015), com o risco da regra de uso comercial registrado na seção 1; a IA é a **OpenAI** (DEC-016), com a escolha de modelo e o custo refeitos nas seções 6 e 8 em 19/11/2026.
- A regra do GitHub Pages pode ser um problema para um produto pago. Os limites (1 GB, 100 GB/mês) são confirmados. A proibição de "SaaS comercial" não foi confirmada hoje. (Depois: o Toada é gratuito e só para os amigos do Jean, sem venda, DEC-150 e DEC-203.)
- O n8n pode ser o "motor" por trás do app, segundo o FAQ da licença. O usuário nunca pode ver o n8n. Use a hospedagem própria com fila (queue mode) quando crescer.
- Entrada: **código de 6 dígitos por e-mail** digitado no app. O link mágico abre no Safari, fora do app instalado. Passkey fica para depois.
- Sessão: token opaco no armazenamento do app instalado, enviado no cabeçalho `Authorization`. Cookie entre domínios no Safari é frágil.
- Notificação: Web Push no iPhone/iPad só funciona com o app na Tela de Início (iOS 16.4+). Como reserva: e-mail e Telegram (grátis). WhatsApp oficial custa por mensagem fora da janela.
- Código de barras: o Safari não tem `BarcodeDetector` ativado. Recomendo o polyfill **`barcode-detector`** (ZXing em WebAssembly, MIT, atualizado em 15/11/2026).
- Foto do prato: erro típico de **30–50%** nas calorias, só com a foto. Melhora muito quando o peso ou a porção é confirmado.
- **Depois: a DEC-186 trocou pela Anthropic (09/12/2026).** IA pela OpenAI (DEC-016; os modelos de agora estão na DEC-165, que substitui os desta linha): texto com o **`gpt-5.6-luna`** (o que a RXSync usa) e foto com o modelo que vencer o teste de 50 fotos (`gpt-5.4-mini` contra o `gpt-5.6-luna`). Custo por foto: de **US$ 0,001 a US$ 0,005**. Por usuário/mês: de **US$ 0,35 a US$ 1,74**, conforme o preço do Luna, que diverge entre as fontes. Isso dá de 10% a 48% da mensalidade de R$ 19,90, mais a tarifa do Asaas por cobrança (seção 8). A IA do Toada passou a ser só o Claude.
- Relógios: só a Polar (DEC-075; a Zepp saiu, DEC-203); a Strava, o Atalho do iPhone e o Apple Saúde saíram (DEC-076, DEC-077). Ver [integracoes-relogios.md](integracoes-relogios.md).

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

### Decidido (DEC-003, DEC-093)

- **Servidor:** a VPS do Jean na Hostinger, com o Dokploy. Um projeto do Toada com o n8n. O proxy com HTTPS é o
  **Traefik** do Dokploy (não Caddy nem Nginx).
- **Banco (DEC-110, 01/12/2026):** o banco `toada` do Postgres do modelo "n8n with Postgres", no projeto do Toada no
  Dokploy (ADR 0012 do `saas-standards`), separado do banco do próprio n8n, sem porta pública e sem Adminer; a entrada
  própria e o app só pelo n8n; a cópia é o backup da VPS. O Supabase (DEC-093, de 30/11/2026) saiu. É o desenho acima,
  com o Postgres na VPS.
- **Ligação com o GitHub (DEC-005):** a cópia diária dos workflows para `n8n/` e a publicação no Merge, igual à RXSync.
- A VPS é a mesma do RXSync, na Hostinger, em São Paulo (Q-061, respondida em 01/12/2026).
- **Endereços (DEC-103, DEC-203):** sem domínio próprio, de vez. O app em
  `https://blushingmoonlight.github.io/toada/` e a API no endereço automático do Dokploy (`sslip.io`). Os `app.` e
  `api.` desta seção ficam só como registro da pesquisa: o Toada é só para os amigos do Jean, sem domínio (DEC-203).

### Onde servir o app: decidido pelo GitHub Pages (DEC-015)

O Jean decidiu manter o app no **GitHub Pages**. As três opções que estavam na mesa:

| Opção | Como | A favor | Contra |
| --- | --- | --- | --- |
| **A. GitHub Pages (escolhida)** | Como hoje | Grátis, nada para manter | A regra de uso comercial (abaixo); `app.` e `api.` em servidores diferentes |
| B. Outro serviço estático | Cloudflare Pages, Netlify ou outro | — | Mais um serviço para cuidar |
| C. Dokploy | O Dokploy publica o site a partir do repositório `toada`, num container estático na mesma VPS | Sem a regra de uso comercial; `app.` e `api.` no mesmo servidor | A VPS vira ponto único de falha |

**O risco registrado (DEC-015).** Pelo texto que se conhece da documentação do GitHub (conhecimento prévio, não
reconferido: a página não abriu nesta sessão), o Pages não serve como hospedagem grátis para um negócio on-line ou um
SaaS comercial. Quando esta pesquisa foi feita, o Toada seria pago (DEC-013); hoje ele é gratuito (DEC-150), sem venda
e só para os amigos do Jean (DEC-203), o que deixa o risco menor. O que pode acontecer: o GitHub pedir para tirar o
site ou desligar o Pages do repositório. **A saída está pronta:** a opção C, o Dokploy, publica o mesmo repositório
`toada` na VPS, sem mudar o código do app. Sem domínio próprio (DEC-103), mudar de endereço muda a origem do app: a
pessoa entra de novo e reinstala na Tela de Início, e a fila do que foi registrado sem internet precisa ser enviada
antes. Só se o GitHub avisar; o endereço do Pages é o de vez (DEC-203).

**A sessão com o app no Pages:** como a recomendação da seção 2 é o token no armazenamento do app (no cabeçalho
`Authorization`), e não um cookie, a diferença de IP entre `app.` e `api.` não afeta a sessão.

### Fatos

- **GitHub Pages — limites oficiais:** site publicado de até 1 GB. Repositório recomendado de até 1 GB. Deploy com tempo máximo de 10 min. Banda com "limite flexível" de 100 GB/mês. ([GitHub Docs — limites](https://docs.github.com/en/pages/getting-started-with-github-pages/github-pages-limits))
- **Uso comercial no GitHub Pages:** não confirmado hoje. Pelo que conheço da documentação (conhecimento prévio, não reconferido), o GitHub diz que o Pages não serve como hospedagem grátis para "negócio on-line, e-commerce ou SaaS comercial". Veja o texto em [Sobre o GitHub Pages](https://docs.github.com/en/pages/getting-started-with-github-pages/about-github-pages). (O Toada não tem versão paga, DEC-150 e DEC-203.)
- **Domínio próprio e HTTPS:** o Pages aceita domínio próprio com HTTPS automático (conhecimento prévio, não reconferido).
- **Webhook do n8n — autenticação:** o nó Webhook oferece Basic auth, Header auth, JWT auth ou nenhuma. ([n8n — nó Webhook](https://docs.n8n.io/integrations/builtin/core-nodes/n8n-nodes-base.webhook))
- **Webhook do n8n — CORS:** a opção "Allowed Origins" recebe uma lista de URLs separadas por vírgula. O padrão é `*` (todas as origens). ([n8n — nó Webhook](https://docs.n8n.io/integrations/builtin/core-nodes/n8n-nodes-base.webhook))
- **Licença do n8n ("Sustainable Use"):** o FAQ oficial permite usar o n8n como motor de backend do seu produto. A condição: só o seu backend fala com o n8n, e o usuário final não acessa a interface nem monta fluxos. Revender o n8n ou colocá-lo com outra marca exige licença paga (Embed/Enterprise). ([n8n — FAQ da licença](https://docs.n8n.io/n8n-community-license/community-license/license-faq))
- **Zona cinzenta da licença:** guardar credenciais OAuth de terceiros *do usuário* (por exemplo, a conta Polar dele, DEC-075) pode exigir licença Embed. As respostas no fórum se contradizem. ([fórum n8n](https://community.n8n.io/t/n8n-as-a-saas-backend-how-much-does-the-license-allow/238586)) — **não confirmado**. O contato oficial é license@n8n.io.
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
  `scripts/vapid_teste.mjs` no `rxsync-sistema`); serve de referência para o workflow de envio do Toada.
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

### Custo por foto: OpenAI (DEC-016, refeito em 19/11/2026)

Depois: a DEC-186 trocou pela Anthropic; a foto vai à visão do Claude Sonnet 5.5, e os preços estão na DEC-186.

Os preços e os modelos foram conferidos de novo em 06/12/2026, com o `gpt-6-luna` e os modelos que vão desligar, em
[ia-servidor.md](ia-servidor.md), seção 1. Os modelos escolhidos estão na DEC-165.

**A referência firme:** a RXSync, que também usa a OpenAI, usa o **`gpt-5.6-luna`** nas conversas e o **`gpt-4o-mini`**
para ler fotos e PDFs (`rxsync-sistema`, workflow 10 e `docs/mapa/atendimento.md`, consultados em 19/11/2026).

| Modelo | Entrada / em cache / saída (US$ por milhão de tokens) | Fonte |
| --- | --- | --- |
| `gpt-5.6-luna` | **0,20 / 0,02 / 1,20** ou **1,00 / 0,10 / 6,00**: as fontes divergem; uma fala num corte de preço em 30/07/2026 | [CloudZero](https://www.cloudzero.com/blog/openai-pricing/), [getapipulse](https://www.getapipulse.com/blog-chatgpt-api-cost.html), [benchlm](https://benchlm.ai/openai/api-pricing); **não confirmado** na página oficial |
| `gpt-5.4-mini` | 0,75 / 0,075 / 4,50 | [OpenAI, anúncio](https://openai.com/index/introducing-gpt-5-4-mini-and-nano/) e [therundown](https://www.therundown.ai/tools/gpt-5-4-mini-nano) [secundário] |
| `gpt-5.4-nano` | 0,20 / 0,02 / 1,25 (visão não confirmada) | idem |
| `gpt-4o-mini` | 0,15 / — / 0,60 | conhecimento prévio, não reconferido |

- **A página oficial de preços da OpenAI (`developers.openai.com`) não abriu nesta sessão.** Os preços acima são de
  fontes secundárias. O custo real vai ser medido na prática pela área do administrador (DEC-037).
- **Tokens de imagem:** os modelos da família GPT-5 contam a imagem em pedaços de 32 × 32 px. Uma foto de 1000 × 1000 px
  dá cerca de 1.024 pedaços; relatos da comunidade citam um multiplicador de 1,2 no `gpt-5-mini`, o que daria cerca de
  1.229 tokens (**não confirmado**; [fórum da OpenAI](https://community.openai.com/t/responses-api-gpt-5-nano-ignores-the-detail-parameter-on-image-inputs/1371216)).
  No `gpt-4o-mini`, a imagem custa muito mais tokens: cerca de 25.500 para 1000 × 1000 px em detalhe alto
  (conhecimento prévio, não reconferido).
- Se o `gpt-5.6-luna` aceita imagem: **não confirmado**. A RXSync usa outro modelo para as fotos.

### A conta (por foto)

Suposições: foto reduzida no celular para 1000 × 1000 px; instruções do sistema, 1.500 tokens; texto do usuário,
100 tokens; resposta em JSON com os itens e as porções, 400 tokens. Entrada = 1.500 + 1.229 + 100 = **2.829 tokens**
(no `gpt-4o-mini`, 27.101). Saída = **400 tokens**.

| Modelo | Conta | US$ por foto | US$ por 1.000 fotos |
| --- | --- | --- | --- |
| `gpt-5.6-luna` (preço baixo) | 2.829 × 0,20 + 400 × 1,20 | 0,0011 | 1,05 |
| `gpt-5.6-luna` (preço alto) | 2.829 × 1,00 + 400 × 6,00 | 0,0052 | 5,23 |
| `gpt-5.4-mini` | 2.829 × 0,75 + 400 × 4,50 | 0,0039 | 3,92 |
| `gpt-4o-mini` | 27.101 × 0,15 + 400 × 0,60 | 0,0043 | 4,31 |

Valores em dólar (as contas estão por milhão de tokens). Converta pela cotação do dia.

### O teste das 50 fotos (DEC-016)

Depois: a DEC-186 trocou pela Anthropic; o teste das 50 fotos roda com o Claude Sonnet 5.5.

Antes de escolher o modelo das fotos, um teste com **50 fotos de comida brasileira** entre dois modelos da OpenAI:

- **os dois modelos:** o `gpt-5.4-mini` contra o `gpt-5.6-luna`. Se o Luna não aceitar imagem, entra no lugar dele o
  `gpt-4o-mini`, que a RXSync já usa para fotos;
- **as fotos:** pratos comuns (arroz e feijão, PF, marmita, lanche, salada, fruta, prato com fritura e com molho),
  com o peso real de cada item medido numa balança de cozinha;
- **o que medir:** se a IA acertou os itens; o erro da porção em medida caseira; o erro das calorias depois da
  conversão pela TACO (`motor.md`: a IA só reconhece, a base calcula, DEC-029); quantas vezes a pergunta do óleo
  apareceu quando devia; tempo de resposta; custo real (a resposta da API traz os tokens);
- **como decidir:** o mais barato que não for pior em itens certos e em erro de calorias por mais de 5 pontos
  percentuais.

### Como melhorar (opinião)

1. **Dois passos:** a IA lista o que viu ("arroz, feijão, frango grelhado, salada"). O usuário confirma ou corrige com um toque.
2. **Porções em medida caseira:** "2 colheres de servir de arroz", "1 concha de feijão", "1 filé médio". A IA escolhe a medida, e a TACO converte para gramas.
3. **Referência de tamanho:** pedir o garfo ou a mão na foto ajuda a estimar volume (não confirmado em estudo).
4. **Código de barras primeiro** para industrializados. Não gaste visão com o que tem tabela.
5. **Número com "~" e a faixa ao tocar** ("~550 kcal"; ao tocar, "entre 450 e 650"), como decidido na DEC-019.
6. **Aprender com o usuário:** "seu prato de sempre" vira um atalho.
7. Fazer o teste das 50 fotos (acima) antes de escolher o modelo das fotos.

---

## 7. Relógios: Polar e Zepp (DEC-075 a DEC-078)

As integrações do Toada eram **só duas**: a Polar (AccessLink) e a Zepp (a parceria de dados da Zepp, das Amazfit). O
levantamento completo, campo por campo, com os termos e o uso de cada dado, está em
[integracoes-relogios.md](integracoes-relogios.md).

- **A Zepp saiu (DEC-203):** a parceria de dados da Zepp só aceita empresa, com o CNPJ, e o Toada é só para os amigos
  do Jean, sem CNPJ. Quem usa Amazfit registra à mão, como quem não tem relógio (DEC-077). Fica a **Polar**: a
  AccessLink é aberta a qualquer pessoa com conta Polar Flow, de graça e sem CNPJ.
- **Saíram (DEC-076 e DEC-077):** a Strava, o Atalho do iPhone e o Apple Saúde; não há plano B.
- **Continuam fora, pelo mesmo motivo de antes:** o Apple Saúde (HealthKit) e o Health Connect só abrem para app nativo,
  sem API web; o Google Fit não aceita novos cadastros desde 01/05/2024
  ([Android — FAQ de migração do Fit](https://developer.android.com/health-and-fitness/health-connect/migration/fit/faq)).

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

### A conta com a OpenAI (DEC-016, refeita em 19/11/2026)

Depois: a DEC-186 trocou pela Anthropic; o custo real sai da tela Custo de IA (`sql/030`).

O mesmo cenário de 30 dias acima. Texto (conversa, resumo, avisos) com o `gpt-5.6-luna`; fotos com o `gpt-5.6-luna`
ou com o `gpt-5.4-mini`. O cache da OpenAI é automático para a parte repetida do começo do pedido; a conta usa 80% da
entrada da conversa e 3.000 tokens das proativas lidos do cache, com o preço de entrada em cache da tabela da seção 6.

**Luna no preço baixo (US$ 0,20 / 0,02 / 1,20):**
- Conversa: 300 × [(1.410 × 0,20 + 5.640 × 0,02 + 250 × 1,20) / 1M] = 300 × US$ 0,000695 = **US$ 0,21**
- Resumo da semana: 4,3 × [(20.000 × 0,20 + 1.500 × 1,20) / 1M] = **US$ 0,025**
- Avisos: 45 × [(1.000 × 0,20 + 3.000 × 0,02 + 150 × 1,20) / 1M] = **US$ 0,020**
- Fotos com o Luna: 90 × 0,0011 = **US$ 0,094**; com o `gpt-5.4-mini`: 90 × 0,0039 = **US$ 0,35**

**Luna no preço alto (US$ 1,00 / 0,10 / 6,00):** conversa US$ 1,04; resumo US$ 0,12; avisos US$ 0,10; fotos com o
Luna US$ 0,47 ou com o `gpt-5.4-mini` US$ 0,35.

### Faixas

| Cenário | Texto | Fotos | US$ por pessoa por mês |
| --- | --- | --- | --- |
| Mais barato | Luna, preço baixo | Luna | **0,35** |
| Provável | Luna, preço baixo | `gpt-5.4-mini` | **0,61** |
| Caro | Luna, preço alto | `gpt-5.4-mini` | **1,62** |
| Mais caro | Luna, preço alto | Luna | **1,74** |

**Comparado com a mensalidade (opinião, com uma cotação ilustrativa de R$ 5,50 por dólar, não conferida):** o cenário
provável dá cerca de R$ 3,35 por pessoa por mês, **17% dos R$ 19,90**. No plano anual (R$ 149,90, cerca de R$ 12,50 por
mês), 27%. No cenário mais caro, cerca de R$ 9,55: **48% da mensalidade** e 77% do anual por mês. **A essa porcentagem soma-se a tarifa do Asaas** em cada cobrança (Pix ou cartão; conferir no painel do Asaas, porque
as tarifas de 2026 não foram confirmadas nesta sessão). Ela pesa mais no plano mensal, que tem 12 cobranças por ano,
do que no anual, que tem uma. Por isso:

- o custo real é medido na prática, pela área do administrador, com os tokens de cada chamada (DEC-037);
- o administrador mostra o custo real de IA por pessoa e no total (DEC-025), para ver cedo se o cenário é o barato ou
  o caro;
- quem usa muito mais que o cenário (dezenas de fotos por dia) pesa mais; vale um limite diário de fotos e de
  mensagens, com um aviso claro, se o custo real pedir.

Os preços da Anthropic que estavam aqui (Claude Haiku 5.5 e Sonnet 5.5) saíram da conta pela DEC-016.

### Efeito do cache (OpenAI)

Depois: a DEC-186 trocou pela Anthropic; o cache é pedido com o `cache_control` ([ia-servidor.md](ia-servidor.md), seção 7).

- Na OpenAI, o cache é **automático**: a parte repetida do começo do pedido (as regras, o perfil) sai mais barata na
  segunda vez, sem precisar marcar nada. A conta acima já usa o preço de entrada em cache da tabela da seção 6 (10% do
  preço de entrada, nas fontes secundárias; **não confirmado** na página oficial, que não abriu nesta sessão).
- Para o cache funcionar, as regras e o perfil ficam sempre no começo do pedido, sempre iguais; o que muda (a mensagem
  do dia, a foto) vai no fim.
- O processamento em lote da OpenAI (Batch) costuma ter desconto e serve para o resumo da semana, que não precisa de
  resposta na hora (conhecimento prévio, não reconferido; conferir o desconto no painel).

### Opinião

- Com a OpenAI, o custo de IA **pode pesar** na mensalidade, conforme o preço do Luna (ver "Faixas"). Use o modelo mais
  caro só onde o teste das 50 fotos provar que vale.
- Prenda o "perfil + regras do treinador" no começo do prompt, sempre igual, para o cache funcionar.
- Resuma o histórico da conversa a cada ~20 mensagens para não crescer sem limite.

---

## 9. Recomendação técnica para a Fase 2/3 (opinião)

**Fase 2 (primeira versão com usuários de teste):**

1. Sem domínio próprio no teste (DEC-103): a API no endereço automático do Dokploy (n8n, Traefik com HTTPS; DEC-003), o
   banco no Postgres do Dokploy (DEC-110) e o app no GitHub Pages, em `/toada/` (DEC-015). Sem domínio, de vez (DEC-203).
2. Entrada por código de 6 dígitos por e-mail. Token opaco no app, hash no banco.
3. Um fluxo "porteiro" no n8n valida o token em toda chamada. CORS restrito à origem do app
   (`https://blushingmoonlight.github.io`). Essa origem é a mesma de outros sites da conta sem domínio próprio, e o CORS
   não separa o `/toada/`: quem protege é o token (DEC-103).
4. Código de barras: `barcode-detector` + Open Food Facts + campo para digitar o número.
5. Foto do prato: o modelo da OpenAI que vencer o teste das 50 fotos (seção 6; depois, a DEC-186 trocou pela Anthropic: o Claude Sonnet 5.5), em dois passos (a IA sugere, o usuário confirma), com porções em medida caseira e a TACO para os gramas. Não guardar a foto (DEC-029).
6. Notificação: Web Push no app instalado (VAPID e cifragem, como na RXSync), com e-mail de reserva.
7. Medir: latência do n8n, taxa de confirmação das fotos e custo real por usuário (a resposta da API traz os tokens usados).
8. Ligação do n8n com o GitHub (DEC-005) antes do primeiro workflow.

**Fase 3 (abrir para os amigos do Jean, por convite, DEC-203):**

1. Se o GitHub avisar sobre a regra de uso comercial: mudar o app para o Dokploy (opção C da seção 1).
2. n8n em queue mode. Avaliar mover a rota mais usada (registro rápido) para um serviço pequeno fora do n8n, se a latência incomodar.
3. A Polar (OAuth 2.0 e webhook), pelo encaixe de `integracoes-relogios.md` (DEC-075); a Zepp saiu (DEC-203).
4. Passkey como opção extra.
5. Sem WhatsApp (DEC-028): avisos pelo aparelho e e-mail para quem some.
6. Termos de uso e política de privacidade com base na LGPD (dado de saúde).

---

## 10. A OpenAI e a LGPD (DEC-016)

Depois: a DEC-186 trocou pela Anthropic; a transferência continua pelo consentimento do art. 33, VIII, e a retenção
da Anthropic está na DEC-186 e na [Política](../juridico/politica.md).

### Fatos

- Os servidores da OpenAI ficam fora do Brasil: mandar a conversa e as fotos para ela é **transferência internacional**
  de dados pessoais sensíveis (LGPD, arts. 33 a 36). Ver `regulacao.md`, seção 1.
- A Resolução CD/ANPD nº 19/2024 trouxe as cláusulas-padrão brasileiras; o prazo para incorporá-las aos contratos
  terminou em 23/08/2025 ([Confidata](https://confidata.com.br/blog/clausulas-contratuais-padrao-sccs-transferencia)).
  Alguns provedores publicam as cláusulas da ANPD nos termos deles (o Google publica, por exemplo:
  [Google](https://business.safety.google/lgpd/terms/sccs/p2c)).
- (Depois: o DPA não traz as cláusulas, DEC-167; sem pedido à OpenAI, DEC-172.) **Não achei** se a OpenAI oferece as cláusulas-padrão da ANPD no acordo de tratamento de dados (DPA) dela. A RXSync
  registra a OpenAI como transferência internacional (`rxsync-sistema`, `docs/lgpd/controladora.md`).
- Pela API, a OpenAI não usa os dados para treinar os modelos por padrão (conhecimento prévio, não reconferido).

### Opinião

- **Tarefa jurídica do Jean (DEC-031, DEC-036):** pedir à OpenAI o DPA vigente e conferir se há as cláusulas-padrão da ANPD ou outro
  instrumento aceito. Sem isso, a transferência fica sem base. (Depois: o DPA não traz as cláusulas, e a base é o
  consentimento do art. 33, VIII, sem pedido à OpenAI, DEC-167 e DEC-172.)
- Mandar à OpenAI só o que a tarefa precisa: para a foto, a foto reduzida e as restrições; para a conversa, o contexto
  de `docs/fluxo/ia.md`, sem nome completo, e-mail nem telefone.

---

## Questões abertas para o Jean

1. ~~Onde servir o app~~ → GitHub Pages, com o risco registrado na seção 1 (DEC-015).
2. ~~Domínio próprio~~ → sem domínio, de vez: o GitHub Pages (DEC-203, que respondeu a Q-183).
3. ~~Onde roda o n8n~~ → Dokploy na VPS da Hostinger (DEC-003). A VPS fica em São Paulo (Q-061, respondida em
   01/12/2026).
4. ~~Guardar as fotos~~ → apagadas depois da estimativa (DEC-029).
5. ~~Faixa ou número~~ → número com "~" e a faixa ao tocar (DEC-019).
6. ~~Confirmar os itens da foto~~ → "conferir e Salvar" (DEC-027).
7. ~~WhatsApp~~ → não (DEC-028).
8. ~~Strava~~ → entrega 5 (DEC-030), depois retirada do Toada (DEC-076).
9. ~~TBCA ou TACO~~ → TACO e Open Food Facts, com a base própria (DEC-030).
10. **Testar em iPhone e iPad** → tarefa do Jean (DEC-031, Q-060).

Nenhuma decisão de produto em aberto. O custo real da IA é medido na prática pela área do administrador (DEC-037).

---

## Fontes

- Anthropic — Preços: https://platform.claude.com/docs/en/about-claude/pricing (19/11/2026)
- Anthropic — Vision (tokens de imagem): https://platform.claude.com/docs/en/build-with-claude/vision (19/11/2026)
- OpenAI — GPT-5.4 mini e nano: https://openai.com/index/introducing-gpt-5-4-mini-and-nano/
- Preços da OpenAI em 2026 (secundárias, 19/11/2026): https://www.cloudzero.com/blog/openai-pricing/ ·
  https://www.getapipulse.com/blog-chatgpt-api-cost.html · https://benchlm.ai/openai/api-pricing ·
  https://www.therundown.ai/tools/gpt-5-4-mini-nano
- Fórum da OpenAI, tokens de imagem no GPT-5: https://community.openai.com/t/responses-api-gpt-5-nano-ignores-the-detail-parameter-on-image-inputs/1371216
- Cláusulas-padrão da ANPD (19/11/2026): https://confidata.com.br/blog/clausulas-contratuais-padrao-sccs-transferencia ·
  https://business.safety.google/lgpd/terms/sccs/p2c
- RXSync (referência de modelos da OpenAI): `rxsync-sistema`, workflow 10 e `docs/mapa/atendimento.md` (19/11/2026)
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
- (Histórico: a Strava saiu do Toada, DEC-076.) Strava — Rate Limits: https://developers.strava.com/docs/rate-limits/
- Strava — Getting Started: https://developers.strava.com/docs/getting-started/
- DC Rainmaker — mudanças na API da Strava (2024): https://dcrainmaker.com/2024/11/stravas-changes-to-kill-off-apps.html
- road.cc — Strava: https://road.cc/content/news/strava-users-cant-publicly-share-data-third-party-apps-311329
- TechRepublic — Strava 2026: https://techrepublic.com/article/news-strava-api-scraping-crackdown
- Android — FAQ de migração do Google Fit: https://developer.android.com/health-and-fitness/health-connect/migration/fit/faq
- Android — Health Connect, guia de comparação: https://developer.android.com/health-and-fitness/health-connect/comparison-guide
- WhatsApp no Brasil (terceiros): https://vectalk.com.br/blog/en/whatsapp-api-pricing-brazil/ e https://blueticks.co/blog/whatsapp-business-api-pricing-2026
