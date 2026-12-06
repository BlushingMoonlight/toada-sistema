# O site público de apresentação do Toada

Pesquisa para o Jean e para quem for escrever o site do Toada no `toada` (público). Feita em 06/12/2026, depois da
decisão de 05/12/2026: **o Toada é gratuito e só por convite**. No site, a pessoa toca em "Pedir para entrar", o pedido
vai ao administrador, que aceita ou recusa; aceito, a pessoa recebe um e-mail e entra pelo caminho de entrada que já
existe (e-mail e código). O site não fala de preço.

Segue o ADR 0004 do `saas-standards` (pesquisa com fontes e datas antes do visual). Cada fonte tem o link e a data de
consulta. "Fato" é o que a fonte diz; "Opinião" é a leitura desta pesquisa. Não repete o que já está em
[concorrentes.md](concorrentes.md) (os apps em si), [design.md](design.md) (o desenho do app), [marca.md](marca.md)
(domínio e marca) e [regulacao.md](regulacao.md) (os limites): cita. As notas técnicas de como copiar o site do RXSync
(robots, dados estruturados, sitemap, guias e conferências) estão no anexo, no fim deste documento.

> Aviso: a parte de regras é pesquisa, não parecer jurídico. Confirmar é tarefa jurídica do Jean (DEC-036).

## Resumo

- **Ordem que funciona:** promessa em uma frase, o que o app faz mostrado com telas reais, como entra (o convite),
  os limites ditos com clareza, privacidade, perguntas e uma chamada final. Uma ação só na página: "Pedir para entrar".
- **O formulário:** só o e-mail e a confirmação de idade (14 anos ou mais) com o aviso de 14 a 17. Confirmação por
  e-mail antes de o pedido chegar ao administrador. Depois do pedido, dizer o que acontece e sem prazo inventado.
- **SEO e GEO:** não existe truque. O Google diz que o que vale para a IA dele é SEO bem feito, sem `llms.txt` nem
  marcação especial. O resultado rico de FAQ saiu do Google em 2026 (a marcação ainda ajuda a entender a página).
  `SoftwareApplication` com `price: 0` é aceito, mas o resultado rico pede avaliação, que o Toada não tem.
- **Bloqueio técnico:** no GitHub Pages em `/toada/`, o `robots.txt` não vale (só o da raiz do host). Até ter domínio,
  o app e o protótipo ficam fora do índice pelo `noindex` de cada página, que já existe.
- **Texto:** nunca "personal", "personal trainer", "treinador", "dieta", "garantido", "antes e depois", número de
  quilos ou de dias. "Gratuito" sim; "grátis para sempre" não (é promessa).
- **Duas decisões antigas mudam:** a DEC-023 ("Sem página de venda") e o trecho da DEC-132 que põe o app na raiz.

## 1. Como os apps de treino e saúde apresentam o produto

### Fato (páginas iniciais lidas em 06/12/2026)

| App | Ordem da página | Como mostra o app | O que diz dos limites | Chamada |
| --- | --- | --- | --- | --- |
| Strong | promessa curta ("Think less. Lift more."), o caderno de treino reinventado, o plano pago, "em qualquer aparelho", "para todos", lista de funções, números e depoimentos | telas no celular e em vários aparelhos | nenhum aviso de saúde; "Strong Accounts are Free Forever" | "Get Started", repetida, e as lojas |
| Ladder | o que é, como funciona em 4 passos, o que tem no app, onde roda, programas, teste e planos | só texto (planos semanais feitos por treinadores, voz no ouvido) | nenhum | o questionário de 2 minutos e a loja |
| Future | promessa, imprensa, como funciona em 3 passos, a equipe com rosto e formação, exames de base, comparação de valor, planos, depoimentos, perguntas, chamada final | uma tela no celular | rodapé: coaching de saúde e de condicionamento, "not medical care", "results vary"; pergunta "isso substitui o médico?" | "Get Started" |
| Cronometer | promessa ("science-backed"), blocos de benefício, "4 jeitos de registrar" (foto, voz, busca, código de barras), vídeo curto, notas das lojas, depoimentos, segurança dos dados, chamada final | cartões com telas e vídeo | segurança: dados criptografados e acesso controlado; nenhum aviso médico | "Sign Up For Free" e as lojas |
| MyFitnessPal | "#1", funções (coach de IA, foto, voz, código de barras), faixa de telas, números, depoimentos, 5 perguntas, chamada | uma tela por função | nas perguntas: a fórmula de Mifflin-St Jeor "estimada dentro de 10%" das necessidades reais | "Start for free" |
| Yazio (pt) | promessa de hábito, 3 etapas, metas, funções, "100 milhões", histórias, chamada final | telas logo na promessa | nenhum aviso de saúde | "Experimente agora" e as lojas |
| Noom | banner de remédio, programas, remédios, funções do app, depoimentos com quilos perdidos, imprensa, perguntas, chamada | telas ao lado das funções | rodapé: "Individual results vary", remédio só "clinically indicated"; o estudo diz que a associação "does not imply causation" | "Get started" |
| Oura | promoção, promessa, categorias, um número com nota de rodapé (pesquisa com membros), depoimentos, imprensa, pagamento, e-mail, rodapé com "Accessibility" | foto do produto | nota: "general wellness purposes only", não diagnostica nem trata, "consult a doctor", emergência é emergência | "Shop" |
| MFIT Personal (BR) | promessa para o profissional, funções, 3 depoimentos, planos | lista de funções | nenhum aviso de CREF nem de LGPD | cadastro e lojas |
| Queima Diária (BR) | promessa, números de alcance, como funciona, a IA (Qia) e os especialistas, "Pessoas reais", perguntas, chamada | apresenta a IA e os programas | consultar um médico antes de começar; "resultados variam e não são garantidos" | "Quero começar agora" |

Fontes: [Strong](https://www.strong.app/), [Ladder](https://www.joinladder.com/), [Future](https://www.future.co/),
[Cronometer](https://www.cronometer.com/), [MyFitnessPal](https://www.myfitnesspal.com/),
[Yazio](https://www.yazio.com/pt), [Noom](https://www.noom.com/), [Oura](https://ouraring.com/),
[MFIT Personal](https://www.mfitpersonal.com.br/), [Queima Diária](https://www.queimadiaria.com/), todos consultados em
06/12/2026. Hevy, Fitbod, Whoop e Lose It! bloquearam a leitura automática nesta sessão (não lidos).

**Convite e lista de espera.** Os serviços de entrada que oferecem lista de espera (Clerk e WorkOS) mandam um e-mail
quando a pessoa entra na lista, deixam o administrador aprovar, recusar ou convidar de novo, e mandam o convite com
instruções só na aprovação; na recusa, o WorkOS não manda nada e o pedido recusado pode ser aprovado depois
([Clerk, waitlist](https://clerk.com/docs/nextjs/guides/secure/waitlist); [WorkOS, AuthKit waitlist](https://workos.com/docs/authkit/waitlist),
consultados em 06/12/2026). Um catálogo de padrões recomenda que a página diga qual promessa a pessoa está aceitando
e não trate "entrar na lista" como "ter acesso" ([SaaSFrame, waitlist](https://www.saasframe.io/patterns/waitlist),
consultado em 06/12/2026).

**Acessibilidade.** A Lei 13.146/2015 (LBI), art. 63, torna obrigatória a acessibilidade nos sites de empresas com
sede ou representação no Brasil, segundo as práticas internacionais; o MPF cobra a regulamentação
([MPF](https://www.mpf.mp.br/o-mpf/unidades/pr-sp/noticias/mpf-exige-que-a-uniao-defina-regras-para-garantir-acessibilidade-em-sites-publicos-e-privados);
[Cartilha W3C Brasil/CGI.br](https://www.cgi.br/media/docs/publicacoes/13/cartilha-w3cbr-acessibilidade-web-fasciculo-III.pdf),
consultados em 06/12/2026). O que o app já segue está em [design.md](design.md), seção 7, e o `verificar_design.mjs`
já cobra contraste, alvo de 44 px, texto de 12 px e nada de rolar para o lado.

### Opinião: o que copiar e o que evitar

Copiar:

- Promessa em uma frase que diz o que o app faz, não o que a pessoa vai virar (Strong, Cronometer).
- "Como funciona" em 3 ou 4 passos (Future, Ladder), com a Dani no centro.
- Uma tela real do app por função, com legenda que diz o que se vê (Cronometer, MyFitnessPal); telas com dados
  inventados, como no protótipo.
- A pergunta "Isso substitui um profissional?" nas perguntas, com resposta direta (Future).
- O aviso de bem-estar do Oura como modelo de forma: o que não faz, quando procurar alguém, emergência é emergência.
- O número com a origem ao lado (Oura, MyFitnessPal com a fórmula "estimada").
- Uma chamada só, repetida no topo e no fim (Strong, Cronometer).
- "Já tenho convite: entrar" discreto, para quem já foi aceito.

Evitar:

- Depoimento com quilos e foto de corpo (Noom): vai contra o CFN, o CONAR e a [regulacao.md](regulacao.md), seção 4.
- "#1", "100 milhões", "a mais bem avaliada": o Toada não tem número para mostrar, e número sem prova é enganoso
  (CDC, art. 38).
- Faixa de imprensa e de "visto em": não existe.
- "Free Forever" (Strong): é promessa que o Toada não sabe se cumpre; "gratuito" basta.
- Aviso de saúde só no rodapé, em letra miúda (Noom, Future): no Toada, os limites são uma seção da página.
- Questionário longo antes de entrar (Ladder): o começo do app já é curto (DEC-009); o site não repete.
- Vender escassez ("vagas limitadas", contador): no Toada o convite existe por cuidado, não por marketing.
- Promoção, banner e oferta (Oura): não há o que vender.

## 2. O pedido para entrar (convite)

### Fato

- **Confirmação dupla (double opt-in):** a pessoa só entra na lista depois de tocar no link do e-mail. Parte das
  pessoas não confirma, mas as que ficam são reais e alcançáveis; um e-mail de confirmação rápido e uma tela de
  obrigado clara reduzem a perda ([LaunchList, double opt-in](https://getlaunchlist.com/glossary/double-opt-in);
  [Moosend, waitlist landing page](https://moosend.com/blog/waitlist-landing-page/), consultados em 06/12/2026).
- **Depois do pedido:** a tela de confirmação deve dizer o que acontece a seguir, com opção de reenviar; as pessoas
  querem saber como a decisão é tomada, com que frequência recebem notícias e um prazo realista; a mesma frase na
  página, no botão, no e-mail e no convite ([Unicorn Platform, 2026](https://unicornplatform.com/blog/waitlist-landing-page/),
  consultado em 06/12/2026; fonte de fornecedor, tomar como prática comum, não como estudo).
- **Padrões enganosos:** o relatório da FTC (set/2022) lista, entre os padrões enganosos, os que induzem a crença falsa
  e os que escondem ou distorcem a escolha de privacidade
  ([FTC, Bringing Dark Patterns to Light](https://www.ftc.gov/system/files/ftc_gov/pdf/P214800%20Dark%20Patterns%20Report%209.14.2022%20-%20FINAL.pdf),
  consultado em 06/12/2026). No Brasil, o CDC (art. 37) proíbe a publicidade enganosa, inclusive por omissão
  ([regulacao.md](regulacao.md), seção 4).
- **LGPD:** dado necessário para a finalidade (art. 6º, III); o pedido de quem quer usar o serviço cabe em
  "procedimentos preliminares relacionados a contrato, a pedido do titular" (art. 7º, V)
  ([Lei 13.709/2018, Planalto](https://www.planalto.gov.br/ccivil_03/_ato2015-2018/2018/lei/l13709.htm), consultado em
  06/12/2026). Adolescente: melhor interesse (art. 14) e Enunciado CD/ANPD nº 1/2023 ([regulacao.md](regulacao.md),
  seção 5). ECA Digital: produto de "acesso provável" por adolescentes; a mera autodeclaração não basta onde a
  verificação de idade é exigida (mesma seção).

### Opinião: o formulário

- **Campos:** só o e-mail. Mais uma marcação obrigatória: "Tenho 14 anos ou mais." Ao lado, uma frase: "De 14 a 17,
  o Toada tem um modo próprio e pede um responsável." Nome, telefone, objetivo, peso e cidade **não** entram: o app
  pergunta o que precisa no começo, já desenhado (nascimento, `menos-de-14`, responsável no passo 17).
- **A idade de verdade continua no app:** a marcação no site não é verificação (o ECA Digital não aceita mera
  autodeclaração onde se exige verificar); a data de nascimento e o vínculo com o responsável seguem no começo do app,
  como hoje. O site só evita o pedido de quem já se sabe com menos de 14.
- **Confirmação:** o e-mail de confirmação manda um **código** ou leva a uma página com um botão "Confirmar o pedido".
  Um link que confirma sozinho pode ser "tocado" pelo antivírus do e-mail; o botão (ou o código, igual ao da entrada)
  evita. Sem confirmar, o pedido não aparece para o administrador e some em poucos dias.
- **Base legal e aviso:** uma linha abaixo do botão: para que serve o e-mail (responder ao pedido e mandar o convite),
  quanto tempo fica (o pedido recusado ou não confirmado é apagado) e o link da Política. Nada de marcação pré-marcada
  para "receber novidades".
- **Depois do pedido** (tela e e-mail com o mesmo texto): "Pedido recebido. Confirme no seu e-mail." Depois de
  confirmado: "Seu pedido está na fila. Quando ele for aceito, você recebe um e-mail com o caminho para entrar." Prazo:
  só se for real ("respondemos em até X dias" só com X que o Jean cumpra); senão, "não temos prazo fixo".
- **Já pediu:** o mesmo e-mail de novo não cria outro pedido; a tela diz o mesmo de antes (sem revelar se o e-mail já
  tem conta: "Se este e-mail puder entrar, você recebe as instruções").
- **Limites:** o mesmo limite da rede que a entrada já tem (DEC-129), para ninguém encher a fila nem mandar e-mail sem
  parar para um terceiro.
- **Sem padrões enganosos:** sem contador de "pessoas na fila", sem "vagas acabando", sem "indique 3 amigos para
  subir na fila", sem botão de recusar escondido.
- **No painel do administrador:** uma lista "Pedidos para entrar" com o e-mail, a data e a origem (`data-origem`:
  página inicial ou o guia), com "Aceitar" e "Recusar". Isso entra primeiro em `docs/fluxo/` (administrador e entrada),
  com DEC, antes de qualquer tela.

## 3. SEO e GEO (2025 e 2026)

### Fato

- **IA do Google:** "You don't need to create new machine readable files, AI text files, markup, or Markdown to appear
  in Google Search"; o Google Search não usa `llms.txt`; a página precisa estar indexada e poder mostrar trecho; dados
  estruturados não são exigidos para a IA, mas seguem úteis para resultado rico; conteúdo original, útil e atualizado
  ([Google, AI features and your website](https://developers.google.com/search/docs/appearance/ai-features),
  consultado em 06/12/2026).
- **`llms.txt`:** nenhum grande robô se comprometeu a usar; 97% dos arquivos não tiveram nenhuma leitura em maio de
  2026, num estudo com cerca de 38 mil domínios ([Ahrefs](https://ahrefs.com/blog/llmstxt-study/), consultado em
  06/12/2026). O RXSync decidiu não usar (DEC-210 do `rxsync-sistema`: "nenhum desses assistentes o usa hoje").
- **FAQ:** o Google deixou de mostrar o resultado rico de FAQ em 07/05/2026 e tirou a documentação em 15/06/2026; a
  marcação `FAQPage` continua válida e lida para entender a página
  ([Google, FAQPage](https://developers.google.com/search/docs/appearance/structured-data/faqpage);
  [Search Engine Land](https://searchengineland.com/google-to-no-longer-support-faq-rich-results-476957), consultados em
  06/12/2026).
- **`SoftwareApplication`:** para o resultado rico, o Google pede `name`, `offers.price` e **um entre**
  `aggregateRating` e `review`; "If the app is available without payment, set `offers.price` to `0`"; recomenda
  `applicationCategory` e `operatingSystem`
  ([Google, Software app](https://developers.google.com/search/docs/appearance/structured-data/software-app),
  consultado em 06/12/2026).
- **Robôs:** a OpenAI separa `OAI-SearchBot` (aparecer na busca do ChatGPT), `GPTBot` (treino) e `ChatGPT-User` (ação
  pedida pela pessoa, em que "robots.txt rules may not apply")
  ([OpenAI, bots](https://developers.openai.com/api/docs/bots)); a Anthropic separa `ClaudeBot` (treino),
  `Claude-User` (pedido da pessoa) e `Claude-SearchBot` (busca), todos respeitam o `robots.txt`
  ([Anthropic, ClaudeBot](https://support.claude.com/en/articles/8896518-what-is-claude-bot)); o `Google-Extended` é só
  um sinal de controle, sem robô próprio, e o Google pretende aceitar no começo de 2027 um sinal comum de treino
  (`user-agent: __usage_ai-training`) ([Google, common crawlers](https://developers.google.com/search/docs/crawling-indexing/google-common-crawlers)).
  Todos consultados em 06/12/2026.
- **`robots.txt` em subpasta não vale:** "Crawlers don't check for robots.txt files in subdirectories"
  ([Google, robots.txt](https://developers.google.com/search/docs/crawling-indexing/robots/robots_txt), consultado em
  06/12/2026). Um site de projeto no GitHub Pages (`usuario.github.io/toada/`) usa no Search Console uma propriedade
  de prefixo com o caminho ([Search Console, URL-prefix](https://support.google.com/webmasters/answer/10432366),
  consultado em 06/12/2026).

### Opinião

- **Copiar o RXSync no que é SEO bem feito** (detalhe no anexo): título e descrição que respondem "o
  que é", canônico, `og:*`, sitemap com `lastmod` conferido, `Organization` + `WebSite` + `SoftwareApplication` +
  `FAQPage`, as perguntas visíveis iguais ao `FAQPage`, guias que respondem perguntas reais, sem `llms.txt`, sem texto
  escondido.
- **`SoftwareApplication`:** com `applicationCategory: HealthApplication`, `operatingSystem: Web` e uma `Offer` com
  `price: "0"` e `priceCurrency: "BRL"`. Sem `aggregateRating`: o Toada não tem avaliações e não vai inventar. Resultado:
  a marcação descreve o app (útil para buscadores e assistentes), mas não dá o resultado rico com estrelas. Está certo
  assim.
- **Saúde é assunto de "sua vida, seu dinheiro"** nas diretrizes do Google: as páginas e os guias precisam mostrar quem
  escreve, de onde vem cada número e quando foi revisado
  ([Google, conteúdo útil e confiável](https://developers.google.com/search/docs/fundamentals/creating-helpful-content),
  consultado em 06/12/2026). O Google pede "quem, como e por quê": autoria clara e dizer se houve automação ou IA na
  escrita. Os guias levam autoria, `revisado-em`, fontes e, se a IA ajudou a escrever, uma linha dizendo isso.
- **Robôs:** liberar os de busca e os de pedido da pessoa (sem eles, o Toada não aparece nas respostas). Os de treino
  são escolha do Jean (questão 2). Nada disso tem efeito antes do domínio próprio (o `robots.txt` em `/toada/` é
  ignorado); até lá, o `noindex` em `app/` e `prototipo/` é o que conta.
- **Medir:** Search Console (propriedade de prefixo) e, com o domínio, o Bing Webmaster Tools, como o `docs/geo.md` do
  RXSync.

## 4. Regras de publicidade em saúde e bem-estar que valem para o texto do site

Base: [regulacao.md](regulacao.md), seções 2 (CONFEF/CREF), 3 (CFN/CRN), 4 (publicidade) e 8 (palavras). O que se
acrescenta aqui:

### Fato

- **CDC:** art. 37 (enganosa e abusiva, inclusive por omissão) e art. 38 (quem anuncia prova) — já em
  [regulacao.md](regulacao.md), seção 4. Vale para serviço gratuito também: o site é oferta ao público.
- **CONAR:** o Código tem anexos por setor; o Anexo H (alimentos) exige que propriedade funcional anunciada se apoie
  em dados fáticos; o G trata de serviços de saúde e tratamentos
  ([MPRS, texto do Código](https://www.mprs.mp.br/legislacao/normas/2156/), consultado em 06/12/2026). Não achei anexo
  próprio de app de treino ou de emagrecimento.
- **Anvisa:** trata "queima de gordura" e "emagrecimento" como termos que podem induzir a erro em suplemento sem
  comprovação ([Anvisa, propaganda enganosa](https://www.gov.br/anvisa/pt-br/assuntos/alimentos/suplementos-alimentares/cuidado-com-a-propaganda-enganosa),
  consultado em 06/12/2026). A RDC 657/2022 (software como dispositivo médico) deixa de fora o software de bem-estar
  que não tem finalidade de prevenir, diagnosticar ou tratar; a Anvisa revê a norma para IA
  ([Mattos Filho](https://www.mattosfilho.com.br/unico/anvisa-softwares-dispositivos/), consultado em 06/12/2026).
- **CFN e CONFEF:** já em [regulacao.md](regulacao.md): "prescrição dietética" é privativa do nutricionista; o CFN
  proíbe "antes e depois" e simulação de resultado por IA (Res. 856/2026); o risco de o CREF entender que o app "presta
  serviço de personal" cresce se ele se chama de personal.

### Opinião: o que o site pode e não pode dizer

| Não pode | Pode |
| --- | --- |
| "Seu personal trainer com IA", "personal 24h", "treinador" | "A Dani, a IA do Toada, acompanha seu treino, sua comida, sua água e seu descanso" |
| "Dieta", "plano alimentar", "cardápio", "nutricionista virtual" | "Registre a refeição por foto; a Dani estima calorias e o que tem no prato" |
| "Prescreve seu treino" | "Sugere o treino do dia e ajusta pela sua evolução" |
| "Perca X kg em Y dias", "resultado garantido", "comprovado" | "Acompanhe sua evolução"; "estimativas, com a origem de cada número" |
| "Antes e depois", foto de corpo, depoimento com quilos | Telas do app com dados inventados |
| "Queima gordura", "seca", "corpo dos sonhos" | "Ganhar massa, perder gordura ou só ser mais saudável" (os objetivos, sem promessa) |
| "Grátis para sempre" | "Gratuito" |
| "Substitui o nutricionista/profissional" (nem por insinuação) | "Não substitui médico, nutricionista nem profissional de educação física" (a frase fixa da regulação) |
| "Seguro para todos", "para qualquer idade" | "A partir de 14 anos; de 14 a 17, com um modo próprio e um responsável" |
| "Detecta doença", "diagnóstico" | "Quando aparece um sinal de atenção, a Dani pausa as metas e indica um profissional" |
| "Profissionais por trás de tudo" sem que existam | Citar profissionais só quando houver nome e registro (DEC-011) |

O `verificar_design.mjs` já recusa a maior parte da coluna da esquerda; as páginas do site entram na lista dele.

## 5. Esboço do conteúdo (sem visual)

### 5.1 A página inicial, em ordem

Uma ação principal: **"Pedir para entrar"** (no topo e no fim, levando ao mesmo formulário). Ação secundária discreta:
"Já tenho convite: entrar" (abre `app/`).

1. **O que é (promessa).** Uma frase: o Toada é um app de treino, comida, água e descanso, com a Dani, uma IA que
   conhece você e traz o que importa hoje. Uma linha embaixo: gratuito, só por convite, a partir de 14 anos.
   "Pedir para entrar".
2. **Para quem é.** Quem quer evoluir na academia: começar, voltar, ganhar massa, perder gordura ou só ser mais
   saudável. Musculação, corrida ou caminhada, bike, ou tudo junto. Sem planilha e sem pesar cada grão de arroz.
3. **Como funciona (3 ou 4 passos).** (1) Um começo de uns 2 minutos; o resto a Dani pergunta aos poucos. (2) Todo
   dia, o Hoje diz o que fazer: o treino, a água, a comida. (3) Registro sem trabalho: foto do prato, código de barras,
   água em um toque, o treino em poucos toques. (4) A evolução aparece: peso, medidas, cargas, distâncias, constância.
4. **A Dani.** O que ela faz (sugere, estima, ajusta o dia, puxa conversa quando a pessoa some, sem cobrança) e como
   fala (sem culpa). Cada número diz de onde veio e pode ser corrigido.
5. **O que o Toada não é (os limites).** Não é nutricionista nem profissional de educação física e não se apresenta
   assim; não promete resultado; estima e sugere. Sinais de atenção (dor no peito, lesão, gravidez, sinais de
   transtorno alimentar, déficit extremo): a Dani pausa as metas e indica um profissional. Emergência: procure
   atendimento. A frase fixa da regulação.
6. **De 14 a 17 anos.** Modo adolescente: sem meta de perda de peso nem déficit, sem fotos do corpo, configuração mais
   protetiva, um responsável que confirma o vínculo e vê só o que é dele (configurações e permissões, não as conversas
   nem os registros, salvo o que o adolescente compartilhar).
7. **Seus dados.** Dados de saúde são sensíveis (LGPD, art. 11): o Toada pede só o que usa e diz para quê; você vê,
   corrige, baixa e apaga; a foto do prato e a conversa vão à IA para a estimativa (dizer qual, como a Política diz);
   nada de venda de dado nem publicidade. Link para a Política.
8. **Por que só por convite.** Uma frase honesta: o Toada está começando e cresce aos poucos, para acompanhar bem cada
   pessoa. Gratuito; sem assinatura.
9. **Perguntas frequentes** (as mesmas no `FAQPage`, cada resposta já na primeira frase):
   - O que é o Toada?
   - Quanto custa? (Nada. É gratuito e só por convite.)
   - Como faço para entrar?
   - Quanto tempo leva para o pedido ser respondido? (só com prazo real; senão, "não há prazo fixo")
   - A Dani substitui um nutricionista ou um profissional de educação física? (Não.)
   - Tenho 14, 15, 16 ou 17 anos. Posso usar?
   - Preciso instalar? (Abre no navegador e vai para a Tela de Início do iPhone ou do Android.)
   - O Toada funciona sem internet? (o que registra sem internet e envia depois)
   - O que acontece com os meus dados? Como apago?
   - Tenho uma condição de saúde (gravidez, doença renal, uso de insulina). Posso usar? (sim, com funções limitadas,
     DEC-022, e com acompanhamento de um profissional)
10. **Chamada final.** "Pedir para entrar", com o formulário (e-mail e a marcação dos 14 anos), a linha da Política
    e o que acontece depois.
11. **Rodapé.** Política de Privacidade, Termos, Guias, contato para privacidade, e a frase de que o Toada não
    substitui profissionais.

### 5.2 Guias possíveis

Todos dentro do que o Toada faz e dos limites: informação geral com fonte, sem número individual, com a peça "limite"
(quando procurar um profissional) e a chamada "Pedir para entrar".

| # | Título (a pergunta) | O que responde |
| --- | --- | --- |
| 1 | Quanto a foto do prato acerta nas calorias? | Como funciona a estimativa por foto, o erro esperado (a seção "Precisão da foto do prato" de [concorrentes.md](concorrentes.md)) e como corrigir |
| 2 | Como um app estima quanto você gasta por dia? | O gasto do dia por altura, peso, idade e atividade; por que é estimativa (a margem da fórmula); onde corrigir |
| 3 | Como voltar a treinar depois de um tempo parado? | Recomeçar com carga e volume menores, constância antes de intensidade, sinais para parar |
| 4 | O que é progressão de carga e como saber a hora de subir? | O princípio geral, o registro das séries, por que a Dani sugere e você decide |
| 5 | Adolescente pode fazer musculação? | O que as fontes gerais dizem, a supervisão, e o que o Toada faz de 14 a 17 (sem déficit, sem foto de corpo, responsável) |
| 6 | Quando parar o treino e procurar um profissional? | Os sinais de alerta da [regulacao.md](regulacao.md), seção 6 (dor no peito, falta de ar, desmaio, lesão), e o que a Dani faz |
| 7 | Quanta água beber em dia de treino ou de corrida? | Referências gerais públicas, calor e duração, por que o Toada aumenta a meta em dia de corrida; sem número individual |
| 8 | Começar a correr do zero: como alternar caminhada e corrida? | O método geral de alternar, como registrar, quando procurar alguém |
| 9 | Uma IA pode montar sua dieta ou seu treino? | O que é privativo do nutricionista e do profissional de educação física, o que um app pode fazer (registrar, estimar, sugerir) e o que o Toada faz |
| 10 | Seus dados de saúde num app de treino: o que perguntar antes de usar | Dado sensível, para que serve cada dado, ver, baixar e apagar; como o Toada faz |

Os guias 5, 6 e 9 tocam em regra e saúde: passam pela leitura jurídica do Jean antes de publicar (DEC-036).

## 6. O que mudou nos documentos

- A **DEC-151** substitui a DEC-023 ("Sem página de venda") e, em parte, a DEC-132: a raiz é o site de apresentação;
  o app fica em `app/`.
- A **DEC-150** (gratuito e só por convite): a assinatura saiu de [funcionalidades.md](../fluxo/funcionalidades.md)
  (seção 12, agora "Acesso por convite"), o administrador ganhou "Pedidos de acesso" (13.10) e o fluxo do pedido está
  em [acesso.md](../fluxo/acesso.md), com a confirmação por uma página com botão (seção 2 acima).
- A Política de Privacidade ganha o pedido de acesso (o e-mail, para quê, por quanto tempo, a base legal) antes do
  site ir ao ar (tarefa jurídica do Jean, DEC-036).
- O `README.md` e o `CLAUDE.md` do `toada` deixam de dizer "o site é o próprio app" no PR do site.

## Questões abertas para o Jean

As do formulário já estão em [acesso.md](../fluxo/acesso.md): o que o pedido pede além do e-mail (Q-209), a
confirmação do e-mail (Q-207, por uma página com botão, seção 2) e a recusa (Q-208).

- **Q-210** Domínio próprio antes do site? Sem domínio, o `robots.txt` não vale e o endereço `github.io/toada/` muda
  um dia (e a troca muda a origem do app, DEC-103). **Sugestão:** registrar o `toada.app` (livre em 01/12/2026,
  [marca.md](marca.md)) e publicar o site já nele, antes de ter usuário de verdade.
- **Q-211** Os robôs de treino de IA (GPTBot, ClaudeBot, Google-Extended, CCBot e outros): liberar ou barrar? Os de
  busca e os de pedido da pessoa ficam liberados de qualquer jeito. **Sugestão:** liberar, como o RXSync (DEC-210 de
  lá); barrar só o Bytespider.
- **Q-212** Prazo de resposta no site? **Sugestão:** não escrever prazo até saber quanto tempo leva de verdade; "não
  há prazo fixo".
- **Q-213** Medição de visitas? **Sugestão:** nenhuma na primeira versão (sem aviso de cookies e sem dado a mais); só
  o Search Console.
- **Q-214** Quem assina os guias de saúde? O Google pede autoria e revisão em assunto de saúde. **Sugestão:** "Equipe
  Toada", com fontes e a data de revisão; os guias 5, 6 e 9 só depois da leitura jurídica do Jean; e, quando houver um
  profissional com registro (DEC-011), a revisão com o nome dele.

## Fontes

Todas consultadas em 06/12/2026.

- Strong: https://www.strong.app/
- Ladder: https://www.joinladder.com/
- Future: https://www.future.co/
- Cronometer: https://www.cronometer.com/
- MyFitnessPal: https://www.myfitnesspal.com/
- Yazio (pt): https://www.yazio.com/pt
- Noom: https://www.noom.com/
- Oura: https://ouraring.com/
- MFIT Personal: https://www.mfitpersonal.com.br/
- Queima Diária: https://www.queimadiaria.com/
- Clerk, waitlist: https://clerk.com/docs/nextjs/guides/secure/waitlist
- WorkOS, AuthKit waitlist: https://workos.com/docs/authkit/waitlist
- SaaSFrame, padrões de waitlist: https://www.saasframe.io/patterns/waitlist
- LaunchList, double opt-in: https://getlaunchlist.com/glossary/double-opt-in
- Moosend, waitlist landing page: https://moosend.com/blog/waitlist-landing-page/
- Unicorn Platform, waitlist 2026: https://unicornplatform.com/blog/waitlist-landing-page/
- FTC, Bringing Dark Patterns to Light (2022): https://www.ftc.gov/system/files/ftc_gov/pdf/P214800%20Dark%20Patterns%20Report%209.14.2022%20-%20FINAL.pdf
- LGPD, Lei 13.709/2018: https://www.planalto.gov.br/ccivil_03/_ato2015-2018/2018/lei/l13709.htm
- MPF, acessibilidade na internet (LBI, art. 63): https://www.mpf.mp.br/o-mpf/unidades/pr-sp/noticias/mpf-exige-que-a-uniao-defina-regras-para-garantir-acessibilidade-em-sites-publicos-e-privados
- Cartilha W3C Brasil/CGI.br: https://www.cgi.br/media/docs/publicacoes/13/cartilha-w3cbr-acessibilidade-web-fasciculo-III.pdf
- Google, AI features and your website: https://developers.google.com/search/docs/appearance/ai-features
- Google, FAQPage: https://developers.google.com/search/docs/appearance/structured-data/faqpage
- Search Engine Land, fim do resultado rico de FAQ: https://searchengineland.com/google-to-no-longer-support-faq-rich-results-476957
- Google, Software app (structured data): https://developers.google.com/search/docs/appearance/structured-data/software-app
- Google, robots.txt: https://developers.google.com/search/docs/crawling-indexing/robots/robots_txt
- Google, common crawlers (Google-Extended): https://developers.google.com/search/docs/crawling-indexing/google-common-crawlers
- Google, conteúdo útil e confiável: https://developers.google.com/search/docs/fundamentals/creating-helpful-content
- Search Console, propriedade de prefixo: https://support.google.com/webmasters/answer/10432366
- OpenAI, robôs: https://developers.openai.com/api/docs/bots
- Anthropic, ClaudeBot: https://support.claude.com/en/articles/8896518-what-is-claude-bot
- Ahrefs, estudo do llms.txt: https://ahrefs.com/blog/llmstxt-study/
- MPRS, Código do CONAR: https://www.mprs.mp.br/legislacao/normas/2156/
- Anvisa, propaganda enganosa de suplementos: https://www.gov.br/anvisa/pt-br/assuntos/alimentos/suplementos-alimentares/cuidado-com-a-propaganda-enganosa
- Mattos Filho, RDC 657/2022: https://www.mattosfilho.com.br/unico/anvisa-softwares-dispositivos/

## Anexo: o site do RXSync como modelo

Notas técnicas para quem for montar o site público de apresentação do Toada no repositório `toada`. Lidas em
06/12/2026 no `rxsync` (público) e no `rxsync-sistema` (DEC-210, `docs/geo.md`). Acompanha a pesquisa
`docs/pesquisa/site.md`. Sem visual: aqui é estrutura, arquivos e conferências.

### 1. Como o RXSync faz hoje

#### 1.1 `robots.txt` (DEC-210 do `rxsync-sistema`)

- Um grupo só, com cada robô escrito pelo nome, todos liberados com `Allow: /`: os buscadores (`Googlebot`,
  `Bingbot`, `Applebot`), as buscas dos assistentes (`OAI-SearchBot`, `ChatGPT-User`, `PerplexityBot`,
  `Perplexity-User`, `Claude-SearchBot`, `Claude-User`) e os robôs de treino (`GPTBot`, `ClaudeBot`,
  `Google-Extended`, `Applebot-Extended`, `CCBot`, `Meta-ExternalAgent`), mais o `User-agent: *`.
- No mesmo grupo, `Disallow:` das páginas de uso (painel, Central, contratação, conexão, exclusão da conta, teste).
  Toda página barrada também tem `<meta name="robots" content="noindex, nofollow">`, porque quem chega por um link de
  fora não passa pelo `robots.txt`.
- Um grupo à parte barra o `Bytespider` (`Disallow: /`).
- Última linha: `Sitemap: https://<domínio>/sitemap.xml`.
- **Sem `llms.txt`**, por decisão: "nenhum desses assistentes o usa hoje" (DEC-210, "Descartado"). O
  `verificar_site.mjs` recusa o arquivo se ele aparecer.

#### 1.2 Dados estruturados da página inicial

Um `<script type="application/ld+json">` só, com um `@graph` de quatro nós ligados por `@id`:

- `Organization` (`#organizacao`): nome, nome alternativo, endereço do site, logo, e-mail, CNPJ, endereço, área atendida.
- `WebSite` (`#site`): endereço, nome, `inLanguage: pt-BR`, `publisher` apontando para a organização.
- `SoftwareApplication` (`#app`): nome, `applicationCategory` (`BusinessApplication`), `applicationSubCategory` (a frase
  do que é), `operatingSystem: Web`, `inLanguage`, `publisher`, `description` e **sete `Offer`**, uma por preço,
  conferidas pelo `verificar_site.mjs` contra o `precos_oficiais.json`.
- `FAQPage` com as 19 perguntas das Dúvidas. O `verificar_site.mjs` trava se a pergunta ou a resposta da página
  diferir da do `FAQPage` (mesma ordem, mesmo texto), porque o dado estruturado precisa ser o que está visível.

Mais: `<link rel="canonical">`, `og:*` (título, descrição, imagem 1200 × 630 com `og:image:alt`, `og:locale pt_BR`) e
`meta description`.

#### 1.3 `sitemap.xml`

- Só as páginas que pedem para ser indexadas, cada uma com `lastmod`, `changefreq` e `priority`.
- O `verificar_site.mjs` trava: página do sitemap que mudou (último commit, ou mudança não gravada) depois do
  `lastmod`; `lastmod` no futuro; página com `index` fora do sitemap; página barrada no `robots.txt` dentro do sitemap.
- Os guias entram pelo `revisado-em` do próprio guia, gravado pelo script dos guias.

#### 1.4 Guias

- **Fonte em Markdown** em `guias/_fonte/<endereço>.md`. A pasta começa com `_`, e o Jekyll do GitHub Pages não publica
  pasta assim: a fonte não vira página.
- **Cabeçalho** entre `---`: `titulo` (a pergunta que a pessoa digita), `descricao`, `endereco` (nunca muda depois de
  publicado), `tema`, `pesquisa-alvo`, `publicado-em`, `revisado-em`, `rascunho: sim|não`, `relacionados`,
  `perguntas` (pergunta e resposta, que aparecem na página e no `FAQPage`) e a chamada opcional.
- **Texto** com `##`/`###`, listas, negrito e links (só do próprio site, `https://` ou `mailto:`); todo número com a
  fonte no mesmo trecho; `## Fontes` no fim.
- **10 peças** em blocos `:::nome … :::` (resposta curta, "na RXSync", passos, tabela, aviso, modelo de mensagem,
  imagem, perguntas, chamada, cartão de outro guia). O HTML de cada peça, o topo e o rodapé ficam no
  `guias/_fonte/molde.html`; o estilo, num CSS só dos guias.
- **`scripts/guias_montar.mjs`** gera `guias/<endereço>/index.html` e a página `guias/index.html` (por tema), atualiza
  o `sitemap.xml` (só os publicados, com o `revisado-em`) e o link "Guias" no menu e no rodapé da página inicial.
  Cada guia leva `Article` (com `datePublished` e `dateModified`), `BreadcrumbList` e, se tiver perguntas, `FAQPage`.
- **Rascunho** (`rascunho: sim`): página gerada com `noindex, nofollow`, fora do sitemap, da página Guias e dos
  relacionados.
- **Nenhum JavaScript** nos guias: o índice no celular e o menu usam `<details>`; a CSP do guia não deixa script
  (só o `ld+json`, que não roda).
- **O `verificar_site.mjs` confere:** a página é exatamente o que o script monta (ninguém edita à mão); nenhuma página
  de guia sem fonte; as palavras proibidas; todo número com fonte; `revisado-em` com mais de 6 meses vira aviso;
  rascunho com `noindex` e publicado sem; nenhum `<script>` fora do `ld+json`; a chamada com o `data-origem` do guia;
  o `FAQPage` igual às perguntas; e que nenhum endereço publicado na `main` sumiu.
- **Um PR por guia** (DEC-210 e o `CLAUDE.md` do `rxsync`).

#### 1.5 O que o Jean faz fora do código (`docs/geo.md` do `rxsync-sistema`)

O Bing Webmaster Tools importado do Search Console (o ChatGPT e o Copilot buscam também pelo Bing), 8 perguntas
testadas todo mês nos assistentes e um canal "IA" no Analytics.

### 2. Como o `toada` está hoje (06/12/2026)

- Na raiz: `CLAUDE.md`, `README.md`, `app/`, `assets/`, `package.json`, `prototipo/`, `scripts/`. **Não há
  `index.html`, `robots.txt`, `sitemap.xml` nem `CNAME`.** A raiz `https://blushingmoonlight.github.io/toada/` hoje não
  tem página.
- `app/` (o app real, DEC-132): todas as telas com `noindex, nofollow`; manifesto com `start_url` e `scope` em `./`
  (o escopo é `/toada/app/`); service worker em `app/sw.js`, registrado pelo caminho do `app.js`.
- `prototipo/`: todas as páginas com `noindex, nofollow` (conferido página por página).
- Publicação pela Action "Publicar o site" (Jekyll do Pages), que grava o endereço da API em `assets/config.js` a partir
  do segredo `N8N_URL` (DEC-128). Como é Jekyll, a regra da pasta `_fonte` do RXSync vale igual.
- `scripts/verificar_design.mjs`: tokens como única fonte, contraste, alvo de 44 px, texto de 12 px, sem rolagem para o
  lado, um botão principal por tela, palavras proibidas (inclui "personal", "personal trainer", "treinador",
  "dieta", "garantido", "antes e depois"), emoji, `data-hoje`, e nenhum endereço de servidor no repositório. As telas
  conferidas são `prototipo/**/*.html` e `app/**/*.html` (a constante `TELAS`).
- Nenhuma página tem CSP (`Content-Security-Policy`).

#### Dois pontos que mudam o plano

1. **O `robots.txt` não funciona em `/toada/`.** O Google só lê o `robots.txt` da raiz do host; "crawlers don't check
   for robots.txt files in subdirectories" ([Google Search Central, robots.txt](https://developers.google.com/search/docs/crawling-indexing/robots/robots_txt),
   consultado em 06/12/2026). O da raiz de `blushingmoonlight.github.io` é o do repositório `BlushingMoonlight.github.io`,
   se existir. Enquanto o Toada estiver no GitHub Pages sem domínio (DEC-103), a lista de robôs do RXSync **não tem
   efeito**: o que protege o app e o protótipo é o `noindex` de cada página (já existe), e o sitemap entra pelo Search
   Console numa propriedade de prefixo `https://blushingmoonlight.github.io/toada/`
   ([Search Console, URL-prefix](https://support.google.com/webmasters/answer/10432366), consultado em 06/12/2026).
   Com domínio próprio (o `toada.app` estava livre em 01/12/2026, `pesquisa/marca.md`), o `robots.txt` passa a valer.
2. **A DEC-023 ("Sem página de venda") e a DEC-132 ("quando o Hoje entrar, a raiz do site passa a abrir o app direto
   no começo")** contrariam o site de apresentação na raiz. O PR do site precisa de uma DEC nova que substitua as duas
   nesse ponto: a raiz é o site, o app fica em `app/`.

### 3. O que copiar e o que adaptar

| Peça do RXSync | No Toada | Por quê |
| --- | --- | --- |
| `robots.txt` com cada robô pelo nome, Bytespider barrado, `Disallow` das páginas de uso | **Copiar o arquivo já agora** (`Disallow: /app/` e `Disallow: /prototipo/`, sitemap no fim), sabendo que só vale com domínio próprio | Fica pronto para o dia do domínio; o `verificar_design.mjs` já confere o formato |
| `noindex` em toda página de uso | **Já existe** em `app/` e `prototipo/`; virar regra conferida: toda página fora do site (`app/`, `prototipo/`) com `noindex`; toda página do site sem | Sem `robots.txt` efetivo, é a única barreira |
| Sem `llms.txt` (DEC-210) | **Copiar** | O Google diz que não usa e que não ajuda nem atrapalha ([AI features](https://developers.google.com/search/docs/appearance/ai-features), 06/12/2026) |
| `Organization` + `WebSite` + `SoftwareApplication` + `FAQPage` num `@graph` | **Copiar a forma**; `Organization` sem CNPJ e sem endereço enquanto não houver (o repositório é público e nada interno entra); `SoftwareApplication` com `applicationCategory: HealthApplication`, `operatingSystem: Web`, e **uma `Offer` com `price: "0"` e `priceCurrency: "BRL"`** (o Google pede `offers.price` e diz para usar `0` em app sem pagamento) | Ver a pesquisa, seção 3 |
| As 7 ofertas conferidas com a tabela de preços | **Não copiar** | O Toada não tem preço (decisão de 05/12/2026) |
| `aggregateRating`/`review` | **Não usar** | Exigido pelo Google para o resultado rico do app, mas o Toada não tem avaliações; inventar é proibido e enganoso |
| Conferência Dúvidas = `FAQPage` | **Copiar** | Mesmo motivo; o resultado rico de FAQ saiu do Google em 2026, mas a marcação continua lida |
| `sitemap.xml` com `lastmod` travado | **Copiar** (com o endereço `https://blushingmoonlight.github.io/toada/` até o domínio) | |
| Guias: fonte em `guias/_fonte/`, `molde.html`, `guias_montar.mjs`, rascunho com `noindex` e fora do sitemap, sem JavaScript, um PR por guia, endereço que nunca muda, `revisado-em` de 6 meses | **Copiar inteiro** | O Pages do Toada também é Jekyll |
| `guias.css` próprio com o visual Âncora | **Adaptar:** o estilo dos guias usa só `var(--...)` do `assets/design/tokens.css` e os componentes de `assets/design/componentes.css`; nada de cor ou tamanho novo | `CLAUDE.md` do `toada` |
| As 10 peças | **Adaptar:** "na RXSync" vira "no Toada"; "modelo de mensagem" sai; entra uma peça **"limite"** (o que o Toada não faz e quando procurar um profissional), obrigatória nos guias de treino, comida e saúde | `regulacao.md`, seções 2, 3 e 6 |
| Chamada "Testar 7 dias grátis" | **Adaptar:** "Pedir para entrar", um link para o formulário da página inicial (`/toada/#pedir`), com `data-origem="guia-<endereço>"` | Os guias seguem sem JavaScript; o formulário fica só na página inicial |
| Palavras proibidas do `verificar_site.mjs` (CFM) | **Trocar** pela lista do `verificar_design.mjs` (regulação seção 8 e `voz.md`) e acrescentar as do site: "grátis para sempre", "IA nutricionista", "seu personal", "resultado em X dias" | O site não pode prometer o que o app não promete |
| Todo número com fonte | **Copiar** | CDC art. 38: quem anuncia prova |
| `csp.mjs` com o endereço do n8n escrito no arquivo | **Adaptar:** o endereço não pode ficar no repositório (DEC-128). A página inicial leva a CSP com `connect-src` montada pela Action "Publicar o site", junto com o `config.js`; os guias, CSP sem `connect-src` e sem script | |
| Google Analytics depois do aceite | **Decisão do Jean** (ver as questões da pesquisa). Sugestão: sem Analytics na primeira versão | Menos dado, sem aviso de cookies |
| `docs/geo.md` (Bing, 8 perguntas por mês) | **Copiar** para o `toada-sistema` depois do domínio | |

### 4. O que mudar no `toada` para o site e o app conviverem

1. **Raiz = site.** `index.html` (página inicial), `guias/`, `privacidade/` e `termos/` (ou o endereço que o app já
   usa para eles), `robots.txt`, `sitemap.xml`, imagem de prévia. Tudo com `index, follow`, canônico e `og:*`.
2. **`app/` e `prototipo/` fora do índice:** `noindex, nofollow` em toda página (já está), `Disallow` no `robots.txt`
   (vale com o domínio), fora do sitemap, e **nenhum link do site para o protótipo**. O site liga para o app só pelo
   "Já tenho convite: entrar" (para `app/`).
3. **O app não depende do site:** o manifesto e o service worker continuam com escopo `app/`; o service worker não
   guarda páginas do site (o site muda sem o app ficar com a versão velha), e o site não registra service worker.
4. **`verificar_design.mjs`:** `TELAS` passa a incluir `index.html` e `guias/**/*.html` (tokens, contraste, alvo,
   12 px, rolagem, um botão principal, palavras proibidas, emoji). O `data-hoje` não se aplica às páginas do site
   (não há registro com data): a regra 10 ganha a exceção. Novas regras copiadas do `verificar_site.mjs`: `noindex`
   em `app/` e `prototipo/` e ausente no site; sitemap e `lastmod`; `robots.txt`; sem `llms.txt`; `FAQPage` igual às
   perguntas; guias iguais ao que o script monta.
5. **A regra 11 (nenhum endereço de servidor)** continua: o formulário lê o endereço do `assets/config.js`.
6. **`README.md` e `CLAUDE.md` do `toada`:** "No começo, o site é o próprio app" deixa de ser verdade; o PR do site
   atualiza os dois (sem nada interno, porque são públicos).
7. **A Action "Verificar design":** com `paths`, o teste das páginas roda também quando o PR mexe em `index.html`,
   `guias/` ou `assets/` (ADR 0016).
8. **Domínio (quando vier):** `CNAME` na raiz; o app muda de origem (DEC-103: quem já entrou entra de novo e
   reinstala), então a troca vem antes de ter usuário de verdade.
