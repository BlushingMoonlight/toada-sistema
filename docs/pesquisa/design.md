# Design de apps de treino, nutrição e coach com IA (2025–2026)

Consultado em 19/11/2026

## Resumo

- Os melhores apps entregam valor antes de pedir muito: Fitbod mostra o primeiro treino pronto; Strava leva direto ao "Gravar".
- Questionários longos (Noom, Cal AI) existem para vender assinatura. O Toada não precisa disso.
- Registro de comida rápido = foto ou texto + correção fácil por ingrediente. A IA erra porções; a correção é parte do design.
- Peso diário assusta. O padrão bom é mostrar a **tendência** (média suavizada) em destaque e o peso do dia em segundo plano.
- Coach com IA funciona melhor como chat + cartões com ação confirmável e um "por quê" visível (MacroFactor, WHOOP, Oura).
- Notificação: pouca, útil, com tom gentil, e o app deve parar sozinho quando a pessoa não responde.
- No iPhone/iPad, o site instalado na Tela de Início tem push (iOS 16.4+), mas sem leitor de código de barras nativo e com teclado
  instável em barras fixas.
- Três direções no fim: **Conversa primeiro**, **Painel do dia** e **Treinador silencioso**.

---

## 1. Começo do app (onboarding)

### Fato

- Fitbod pergunta experiência, objetivo e equipamento, e já monta o primeiro treino
  ([Fitbod Help](https://help.fitbod.me/hc/en-us/articles/30721771750039-Getting-Started-with-Fitbod-A-New-User-s-Guide)).
- Uma análise de telas diz que no Fitbod a pessoa vê o primeiro treino completo antes do paywall, e que dicas aparecem
  durante o primeiro treino, no momento em que fazem sentido
  ([ScreensDesign](https://screensdesign.com/showcase/fitbod-gym-fitness-planner)).
- O funil web do Noom tem até 113 telas e leva 10–15 minutos; o objetivo descrito é criar compromisso antes do paywall
  ([RevenueCat](https://www.revenuecat.com/blog/growth/web-to-app-onboarding-funnel)).
- Numa amostra de 809 apps, só 13,3% mostram questionário de personalização no início
  ([Lazyweb](https://experiments.lazyweb.com/research/what-percent-of-apps-show-an-onboarding-quiz.md)).
- O Cal AI usa questionário longo, tela de "plano pronto" e paywall; teve 61 testes só no paywall, segundo um
  fornecedor de paywall (fonte promocional) ([web2wave](https://resources.web2wave.com/calai/),
  [Superwall](https://superwall.com/case-studies/cal-ai)).
- Ladder usa um quiz de cerca de 2 minutos para encaixar a pessoa num "time" com um treinador
  ([Ladder](https://www.joinladder.com/llms.txt)).
- Strava leva a pessoa rápido à primeira atividade gravada e esconde recursos secundários no começo
  ([UXCam](https://uxcam.com/blog/10-apps-with-great-user-onboarding/)); o botão "Gravar" fica grande e central
  ([Pratt IxD](https://ixd.prattsi.org/2025/02/design-critique-strava-ios-app/)).
- O coach do Fitbit (Gemini) começa com uma conversa de 5–10 minutos sobre metas, preferências e equipamento
  ([9to5Google](https://9to5google.com/2025/10/27/fitbit-coach-preview/),
  [Google](https://blog.google/products-and-platforms/devices/fitbit/personal-health-coach-public-preview/)).
- MacroFactor estima o gasto inicial por fórmula e depois refina com os registros; pode importar peso do Apple Health
  para ter estimativa desde o dia 1 ([Stronger By Science](https://www.strongerbyscience.com/welcome-to-macrofactor/)).
- Oura avisa que precisa de até duas semanas para aprender a "linha de base" da pessoa
  ([Oura Support](https://support.ouraring.com/hc/en-us/articles/360057791533)).
- Future coloca um treinador humano que conversa por mensagens, de forma assíncrona
  ([Garage Gym Reviews](https://www.garagegymreviews.com/future-app-review),
  [Athletech News](https://athletechnews.com/future-personal-training-coaching-app-review/)).
- Não achei número confiável e público sobre "quantas perguntas" é o ideal para apps de treino.

### Opinião

- Para o Toada: 4–6 perguntas no máximo antes do primeiro valor (objetivo, nível, onde treina, dias livres, peso).
- Entregar algo concreto na primeira sessão: "seu treino de hoje" e "sua meta de água hoje".
- O resto se pergunta depois, na conversa, quando for útil ("quer que eu considere sua corrida de sábado?").
- Dizer claramente que o personal "ainda está aprendendo" nas primeiras 2 semanas, como Oura e MacroFactor fazem.

---

## 2. Registro de refeição

### Fato

- MacroFactor: foto, com texto opcional; a IA busca no banco de alimentos e monta o "Prato", onde cada item é editável
  antes de salvar ([MacroFactor 5.0](https://macrofactor.com/version-5-0-0/),
  [MacroFactor AI](https://macrofactor.com/ai-food-logging/)).
- MacroFactor diz que não depende só do modelo de linguagem; monta o resultado com itens do próprio banco
  ([MacroFactor AI](https://macrofactor.com/ai-food-logging/)).
- O "Fastest Food Logger Index" conta toques por tarefa. Em 2025, na busca: MacroFactor 10, MyNetDiary 11, LoseIt 13.
  É medição da própria MacroFactor ([MacroFactor](https://macrofactor.com/fastest-food-logger-2025/)).
- Cal AI usa câmera e sensor de profundidade; diz ter 90% de acerto em alimentos visíveis (alegação da empresa)
  ([Raftlabs](https://www.raftlabs.com/blog/cal-ai-product-teardown)).
- Estudo do NIH (2026) com 102 refeições: quatro apps de foto (incluindo Cal AI) subestimaram calorias e gordura em
  cerca de um terço ([Newswise](https://www.newswise.com/articles/photo-based-calorie-tracking-apps-may-underestimate-energy-in-meals)).
- Outros apps deixam corrigir em linguagem natural ("comi só metade") ou trocar/remover itens
  ([Nutrola](https://nutrola.app/en/help/wrong-calorie-estimate),
  [RP Strength](https://rpstrength.com/blogs/articles/diet-coach-app-update-our-ai-food-scanner-is-finally-here)).
- Não achei documentação pública de como o Cal AI deixa editar porção depois da foto.

### Opinião

- Quatro entradas, nesta ordem: **Foto**, **Repetir recente**, **Código de barras**, **Buscar/escrever**.
- "Repetir" é o mais rápido de todos: quem treina come quase sempre as mesmas coisas.
- Depois da foto, mostrar a lista de itens com porção em gramas e botões "−/+" ou "½, 1, 2". Um toque para confirmar.
- Mostrar a confiança da IA ("tenho dúvida no arroz") e deixar corrigir por texto ou voz.
- Água: um toque, sem abrir tela (ex.: "+250 ml" na tela inicial).
- Como as fotos tendem a subestimar, o personal pode avisar isso de forma honesta, sem drama.

---

## 3. Gráficos de evolução

### Fato

- MacroFactor usa "peso de tendência": uma média que pesa mais os dias recentes e tira oscilações de água e intestino
  ([MacroFactor Help](https://help.macrofactorapp.com/en/articles/278-weight-trend),
  [Algoritmos](https://macrofactor.com/macrofactors-algorithms-and-core-philosophy/)).
- A recomendação de calorias usa a tendência, para não reagir a picos da balança
  ([MacroFactor Help](https://help.macrofactorapp.com/en/articles/278-weight-trend)).
- O Happy Scale usa média móvel e previsão de quando chega à próxima meta; usuários dizem que reduz ansiedade
  (relato, não estudo) ([App Store](https://apps.apple.com/us/app/id532430574)).
- Hevy mostra séries por grupo muscular por semana/mês/ano, mapa do corpo e recordes por exercício (maior carga,
  1RM estimado, melhor série e volume) ([Hevy](https://www.hevyapp.com/features/gym-progress/),
  [Hevy Help](https://help.hevyapp.com/hc/en-us/articles/35702030346903-Hevy-Statistics-Explained-Track-Your-Training-Progress-and-Muscle-Growth)).
- Gentler Streak mostra uma faixa verde ("Activity Path") e o objetivo é ficar dentro dela; descanso não quebra a
  sequência; dá para marcar "doente" ou "lesionado" e o gráfico some
  ([TechRadar](https://techradar.com/computing/websites-apps/this-fitness-app-shows-apple-a-better-way-to-track-my-workouts)).
- Estudo (Silverman e Barasch, 2023): quebrar uma sequência reduz um pouco a motivação; a autora sugere não destacar
  "você quebrou a sequência" ([Psychology Today](https://www.psychologytoday.com/us/blog/ulterior-motives/202306/how-broken-streaks-sap-motivation)).
- Não achei estudo independente provando que a média móvel reduz ansiedade com o peso.

### Opinião

- Peso: linha da tendência grossa e em destaque; pontos do dia pequenos e claros. Texto: "tendência −0,4 kg/semana".
- Opção de esconder o número do dia, e de pesar sem ver.
- Treino: volume semanal por grupo muscular, recordes como "medalhas" discretas, e um gráfico por exercício.
- Corrida/bike: distância e tempo por semana, ritmo médio.
- Constância: "treinou 3 de 4 semanas" é melhor que uma sequência diária que quebra fácil.

---

## 4. Conversa com a IA

### Fato

- MacroFactor faz um check-in semanal com "módulos" que explicam, orientam ou fazem mudanças **com aprovação** da pessoa;
  há um "check-in rápido" que pula as explicações
  ([MacroFactor Help](https://help.macrofactorapp.com/en/articles/247-introduction-to-check-ins-and-coaching-modules),
  [MacroFactor 3.0](https://macrofactor.com/version-3-0-0/)).
- WHOOP lançou "My Memory" (maio/2026): um lugar para ver e editar o que a IA sabe; e "check-ins proativos"
  ([Business Wire](https://www.businesswire.com/news/home/20260508464188/en)).
- Um usuário da WHOOP reclamou que o resumo diário é rígido e não dá para mudar o formato
  ([Comunidade WHOOP](https://www.community.whoop.com/t/ai-coach-lacks-customizability-after-coming-out-of-beta/15909)).
- Oura Advisor deixa escolher o tom (apoio ou direto) e a frequência dos check-ins
  ([Tom's Guide](https://www.tomsguide.com/wellness/fitness/ouras-ai-powered-advisor-is-rolling-out-heres-what-it-means-for-you),
  [IDTechWire](https://idtechwire.com/oura-ring-launches-ai-health-assistant-to-deliver-personalized-insights/)).
- Oura avalia o tom das respostas (empatia, respeito) e quando sugerir procurar um profissional
  ([Oura](https://ouraring.com/blog/how-oura-evaluates-generative-ai-to-earn-trust/)).
- Estudo com 297 tópicos do Reddit sobre a IA do Strava: usuários rejeitam veredito fixo sobre o próprio treino;
  recomenda tratar a IA como convite à reflexão e evitar elogio raso
  ([Shalawadi et al.](https://arxiv.deeppaper.ai/papers/2604.23830v1)).
- Google PAIR: a meta é calibrar a confiança, não maximizar; mostrar quando a IA pode errar
  ([PAIR](https://pair.withgoogle.com/chapter/explainability-trust/)).
- NN/g: controles ao lado do campo de texto e sugestões de pergunta ajudam quem não sabe o que perguntar; cartões
  funcionam bem quando a ferramenta tem poucos usos ([NN/g](https://www.nngroup.com/articles/prompt-controls-genai/),
  [NN/g](https://www.nngroup.com/articles/designing-use-case-prompt-suggestions/)).
- Apple Workout Buddy (watchOS 26) fala com a pessoa durante o treino, com base no histórico
  ([9to5Mac](https://9to5mac.com/2025/06/09/watchos-26/)).

### Opinião

- Chat sempre disponível, mas a tela inicial mostra **cartões** com a próxima ação ("Hoje: perna, 45 min").
- Toda mudança feita pela IA vira um cartão "Aplicar / Ajustar / Agora não". Nada muda sem toque.
- Cada sugestão tem "por quê?" com 1–2 frases e os dados usados ("dormiu 5h, ontem foi perna").
- Respostas curtas: 1–3 frases e um botão. Detalhe só se a pessoa pedir.
- Uma tela "O que o personal sabe de mim", editável, como a memória da WHOOP.

---

## 5. Avisos e notificações

### Fato

- Apple: notificações concisas e úteis; não mandar várias sobre a mesma coisa, mesmo sem resposta
  ([Apple HIG](https://developer.apple.com/design/human-interface-guidelines/notifications)).
- Apple: "Time Sensitive" só para o que importa naquele momento
  ([Apple HIG](https://developer.apple.com/design/human-interface-guidelines/managing-notifications)).
- Guia de apps de saúde da Apple (CareKit): usar notificações com moderação
  ([Apple CareKit](https://developer-rno.apple.com/design/human-interface-guidelines/technologies/carekit/user-experience)).
- Pesquisa Localytics (2017, EUA): 10% desligariam com 1 aviso/semana; 37% com 2–5/semana
  ([MarketingProfs](https://www.marketingprofs.com/charts/2018/33486/how-many-mobile-push-notifications-are-too-many)).
- Experimento com 17.500 usuários de varejo: mais notificações genéricas = mais desinstalações
  ([SciencEgate](https://www.sciencegate.app/document/10.21511/im.17(2).2021.10)).
- Duolingo varia o texto dos lembretes por algoritmo para evitar repetição
  ([Duolingo Research](https://research.duolingo.com/papers/yancey.kdd20.pdf)); depois de uma semana sem uso, avisa
  que vai parar de mandar lembretes ([Gigazine](https://gigazine.net/gsc_news/en/20240618-duolingo-app-streaks)).
- Noom se vende "sem pressão ou culpa" ([App Store](https://apps.apple.com/app/id634598719)); não achei avaliação
  independente do tom das notificações dele.

### Opinião

- Padrão: no máximo 1 aviso por dia, em horário que a pessoa escolheu. Silêncio noturno fixo.
- Tom de personal amigo: convite, não cobrança. "Bora uma caminhada de 20 min?" e não "Você não treinou".
- Quando some: 1 mensagem no dia 2, outra no dia 5, depois para e diz "fico quieto até você voltar".
- Botão "Pausar por 1 semana" e modo "doente/viajando", como o Gentler Streak.
- Pedir permissão de notificação só depois de mostrar valor e com explicação.

---

## 6. Site em HTML instalado na Tela de Início (iPhone e iPad)

### Fato

- Push para web apps chegou no iOS/iPadOS 16.4 e só funciona com o app instalado na Tela de Início
  ([WebKit](https://webkit.org/blog/13878/web-push-for-web-apps-on-ios-and-ipados/)).
- O pedido de permissão precisa vir de um toque da pessoa
  ([Apple Developer](https://developer.apple.com/documentation/usernotifications/sending-web-push-notifications-in-web-apps-and-browsers)).
- Badge no ícone existe para web apps instalados, se a notificação foi permitida
  ([WebKit](https://webkit.org/blog/14112/badging-for-home-screen-web-apps/)).
- No iOS 26, todo site adicionado à Tela de Início abre como web app por padrão
  ([MacRumors](https://www.macrumors.com/2025/06/18/safari-changes-on-ios-26/)).
- A Apple voltou atrás e manteve web apps na Tela de Início na União Europeia (iOS 17.4)
  ([Engadget](https://www.engadget.com/apple-backtracks-on-plans-to-get-rid-of-web-apps-on-iphones-in-the-eu-195232177.html)).
- O iOS não mostra convite automático para instalar; a pessoa usa "Compartilhar → Adicionar à Tela de Início"
  ([MagicBell](https://www.magicbell.com/blog/pwa-ios-limitations-safari-support-complete-guide)).
- Área segura: usar `viewport-fit=cover` e `env(safe-area-inset-*)` para não ficar sob o notch e a barra de gestos
  ([web.dev](https://web.dev/learn/pwa/enhancements)).
- A API nativa de código de barras (BarcodeDetector) está desativada por padrão no Safari do iOS; a saída comum é
  uma biblioteca em WebAssembly ([Can I use](https://caniuse.com/mdn-api_barcodedetector)).
- Teclado: em modo standalone, `interactive-widget` é ignorado e barras fixas no rodapé podem ficar fora do lugar;
  a correção comum usa `visualViewport` ([DEV](https://dev.to/cederhook/fixing-the-ios-standalone-pwa-keyboard-bug-that-shrinks-your-viewport-for-good-63d),
  [Apple Forums](https://developer.apple.com/forums/thread/800125)).
- Armazenamento: em 2020 a WebKit disse que web apps da Tela de Início têm contagem própria e não perdem dados com o
  uso ([Michael Tsai](https://mjtsai.com/blog/2020/03/26/safari-13-1-third-party-cookie-blocking-and-7-day-script-writeable-storage/));
  há relato de dados apagados mesmo assim ([WebKit Bug 237350](https://bugs.webkit.org/show_bug.cgi?id=237350)).
- O armazenamento do app instalado é separado do Safari
  ([Pushpad](https://pushpad.xyz/blog/ios-special-requirements-for-web-push-notifications)).

### Opinião

- Não confiar só no armazenamento do aparelho: guardar dados também num servidor, com exportação.
- Câmera: usar `<input type="file" accept="image/*" capture>` para foto do prato; é o caminho mais estável.
- Barra de abas embaixo com respeito à área segura; esconder a barra quando o teclado abrir.
- No iPad: layout em duas colunas (conversa à esquerda, painel à direita). No iPhone: uma coluna.
- Gestos: não brigar com o "voltar" da borda do iOS; ter sempre um botão de voltar visível.
- Ensinar a instalar com uma tela simples, só no Safari e só quando não estiver instalado.

---

## 7. Acessibilidade

### Fato

- WCAG 2.2 virou recomendação W3C em 5/10/2023 e trouxe o critério 2.5.8: alvo de toque mínimo de 24×24 px CSS
  (ou espaço equivalente) ([W3C](https://www.w3.org/WAI/standards-guidelines/wcag/new-in-22/),
  [W3C Understanding](https://www.w3.org/WAI/WCAG22/Understanding/target-size-minimum.html)).
- A Apple pede 44×44 pt para controles de toque no iOS/iPadOS
  ([Apple HIG](https://developer.apple.com/design/human-interface-guidelines/accessibility)).
- Contraste de texto: 4,5:1 (texto normal) e 3:1 (texto grande)
  ([W3C](https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum.html)).
- Elementos gráficos e bordas de controles: 3:1 ([W3C](https://www.w3.org/WAI/WCAG21/Understanding/non-text-contrast)).
- Cor não pode ser o único meio de informar (critério 1.4.1)
  ([W3C](https://www.w3.org/WAI/WCAG22/Understanding/use-of-color.html)).
- Tamanho de texto do iOS na web: `font: -apple-system-body` segue o ajuste do sistema; `rem` sozinho não segue
  ([Adrian Roselli](https://adrianroselli.com/2026/02/honoring-mobile-os-text-size.html),
  [WebKit Bug 260880](https://bugs.webkit.org/show_bug.cgi?id=260880)).
- `prefers-reduced-motion` detecta o "Reduzir movimento" do sistema
  ([MDN](https://developer.mozilla.org/docs/Web/CSS/Reference/At-rules/@media/prefers-reduced-motion)).
- Gráficos: texto curto + descrição ou tabela de dados logo abaixo
  ([Governo do Reino Unido](https://analysisfunction.civilservice.gov.uk/policy-store/charts-a-checklist),
  [W3C Tutorial](https://www.w3.org/WAI/tutorials/images/complex/)).

### Opinião

- Botões de 44×44 pt no mínimo (mais que o exigido pela WCAG).
- Cada gráfico com uma frase-resumo legível pelo VoiceOver ("Tendência caiu 1,2 kg em 30 dias") e tabela opcional.
- Recorde, meta batida ou alerta: sempre ícone + texto, nunca só cor.
- Testar modo escuro e "Aumentar contraste".
- Sem animação obrigatória; confete e transições somem com "Reduzir movimento".

---

## 8. Três direções de design

### A) Conversa primeiro

- **Ideia:** a tela principal é o chat com o personal. Treino, refeição e gráficos aparecem como cartões dentro da
  conversa, com botões "Aplicar / Ajustar". Menu secundário para ver e editar tudo.
- **Referências:** coach do Fitbit (Gemini), Oura Advisor, WHOOP Coach, Future (mensagens).
- **Prós:** reforça a ideia de "personal o tempo todo"; uma tela só; ótimo para quem gosta de falar/escrever.
- **Contras:** achar um dado antigo é mais lento; a qualidade depende muito da IA; pode cansar quem quer só registrar.
- **Melhor para:** iniciantes e quem quer ser guiado sem pensar.

### B) Painel do dia

- **Ideia:** a tela inicial é "Hoje": treino do dia, água, refeições, tendência do peso. O personal aparece como
  cartões de sugestão no topo e um botão fixo de conversa.
- **Referências:** MacroFactor (painel + check-in semanal), Hevy (gráficos), Apple Fitness.
- **Prós:** tudo visível e editável; rápido para registrar; bom no iPad em duas colunas.
- **Contras:** pode parecer "mais um app de planilha"; o personal fica menos presente.
- **Melhor para:** quem já treina e gosta de números.

### C) Treinador silencioso

- **Ideia:** o app fala pouco. Um cartão por momento ("Agora: beba 500 ml"; "Hoje: corrida leve"), tela calma, sem
  sequências que quebram, com faixa de carga ideal. Detalhes ficam a um toque.
- **Referências:** Gentler Streak (faixa verde, modo doente), Oura (linha de base), Apple Workout Buddy.
- **Prós:** baixa ansiedade; poucas notificações; muito simples.
- **Contras:** quem quer controle fino pode sentir falta; difícil mostrar "tudo" sem esconder demais.
- **Melhor para:** quem já desistiu de apps por culpa ou excesso de avisos.

### Opinião (recomendação)

Eu recomendaria **B com o tom de C**: painel "Hoje" como base, o personal em cartões confirmáveis no topo, chat a um
toque, e regras de notificação e de peso do Treinador silencioso. Motivo: atende ao "completo e simples", funciona bem
no iPad, e não depende 100% da qualidade da IA em cada resposta. A decisão é do Jean.

---

## O que este documento não cobre

A **linguagem visual** (tipografia, cor, densidade, modo escuro e referências de tela dos apps de 2026) fica para um
`design-visual.md`, no começo da Fase 2, quando o Jean escolher a direção (Q-033). Este documento cobre os padrões de
uso e de interação. A pergunta "dados só no aparelho ou num servidor" saiu das questões: a arquitetura já decidiu
por um servidor com entrada (DEC-003).

## Fontes

Todas consultadas em 19/11/2026.

- https://help.fitbod.me/hc/en-us/articles/30721771750039-Getting-Started-with-Fitbod-A-New-User-s-Guide
- https://screensdesign.com/showcase/fitbod-gym-fitness-planner
- https://www.revenuecat.com/blog/growth/web-to-app-onboarding-funnel
- https://experiments.lazyweb.com/research/what-percent-of-apps-show-an-onboarding-quiz.md
- https://resources.web2wave.com/calai/
- https://superwall.com/case-studies/cal-ai
- https://www.joinladder.com/llms.txt
- https://uxcam.com/blog/10-apps-with-great-user-onboarding/
- https://ixd.prattsi.org/2025/02/design-critique-strava-ios-app/
- https://9to5google.com/2025/10/27/fitbit-coach-preview/
- https://blog.google/products-and-platforms/devices/fitbit/personal-health-coach-public-preview/
- https://www.strongerbyscience.com/welcome-to-macrofactor/
- https://support.ouraring.com/hc/en-us/articles/360057791533
- https://www.garagegymreviews.com/future-app-review
- https://athletechnews.com/future-personal-training-coaching-app-review/
- https://macrofactor.com/version-5-0-0/
- https://macrofactor.com/ai-food-logging/
- https://macrofactor.com/fastest-food-logger-2025/
- https://www.raftlabs.com/blog/cal-ai-product-teardown
- https://www.newswise.com/articles/photo-based-calorie-tracking-apps-may-underestimate-energy-in-meals
- https://nutrola.app/en/help/wrong-calorie-estimate
- https://rpstrength.com/blogs/articles/diet-coach-app-update-our-ai-food-scanner-is-finally-here
- https://help.macrofactorapp.com/en/articles/278-weight-trend
- https://macrofactor.com/macrofactors-algorithms-and-core-philosophy/
- https://apps.apple.com/us/app/id532430574
- https://www.hevyapp.com/features/gym-progress/
- https://help.hevyapp.com/hc/en-us/articles/35702030346903-Hevy-Statistics-Explained-Track-Your-Training-Progress-and-Muscle-Growth
- https://techradar.com/computing/websites-apps/this-fitness-app-shows-apple-a-better-way-to-track-my-workouts
- https://www.psychologytoday.com/us/blog/ulterior-motives/202306/how-broken-streaks-sap-motivation
- https://help.macrofactorapp.com/en/articles/247-introduction-to-check-ins-and-coaching-modules
- https://macrofactor.com/version-3-0-0/
- https://www.businesswire.com/news/home/20260508464188/en
- https://www.community.whoop.com/t/ai-coach-lacks-customizability-after-coming-out-of-beta/15909
- https://www.tomsguide.com/wellness/fitness/ouras-ai-powered-advisor-is-rolling-out-heres-what-it-means-for-you
- https://idtechwire.com/oura-ring-launches-ai-health-assistant-to-deliver-personalized-insights/
- https://ouraring.com/blog/how-oura-evaluates-generative-ai-to-earn-trust/
- https://arxiv.deeppaper.ai/papers/2604.23830v1
- https://pair.withgoogle.com/chapter/explainability-trust/
- https://www.nngroup.com/articles/prompt-controls-genai/
- https://www.nngroup.com/articles/designing-use-case-prompt-suggestions/
- https://9to5mac.com/2025/06/09/watchos-26/
- https://developer.apple.com/design/human-interface-guidelines/notifications
- https://developer.apple.com/design/human-interface-guidelines/managing-notifications
- https://developer-rno.apple.com/design/human-interface-guidelines/technologies/carekit/user-experience
- https://www.marketingprofs.com/charts/2018/33486/how-many-mobile-push-notifications-are-too-many
- https://www.sciencegate.app/document/10.21511/im.17(2).2021.10
- https://research.duolingo.com/papers/yancey.kdd20.pdf
- https://gigazine.net/gsc_news/en/20240618-duolingo-app-streaks
- https://apps.apple.com/app/id634598719
- https://webkit.org/blog/13878/web-push-for-web-apps-on-ios-and-ipados/
- https://developer.apple.com/documentation/usernotifications/sending-web-push-notifications-in-web-apps-and-browsers
- https://webkit.org/blog/14112/badging-for-home-screen-web-apps/
- https://www.macrumors.com/2025/06/18/safari-changes-on-ios-26/
- https://www.engadget.com/apple-backtracks-on-plans-to-get-rid-of-web-apps-on-iphones-in-the-eu-195232177.html
- https://www.magicbell.com/blog/pwa-ios-limitations-safari-support-complete-guide
- https://web.dev/learn/pwa/enhancements
- https://caniuse.com/mdn-api_barcodedetector
- https://dev.to/cederhook/fixing-the-ios-standalone-pwa-keyboard-bug-that-shrinks-your-viewport-for-good-63d
- https://developer.apple.com/forums/thread/800125
- https://mjtsai.com/blog/2020/03/26/safari-13-1-third-party-cookie-blocking-and-7-day-script-writeable-storage/
- https://bugs.webkit.org/show_bug.cgi?id=237350
- https://pushpad.xyz/blog/ios-special-requirements-for-web-push-notifications
- https://www.w3.org/WAI/standards-guidelines/wcag/new-in-22/
- https://www.w3.org/WAI/WCAG22/Understanding/target-size-minimum.html
- https://developer.apple.com/design/human-interface-guidelines/accessibility
- https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum.html
- https://www.w3.org/WAI/WCAG21/Understanding/non-text-contrast
- https://www.w3.org/WAI/WCAG22/Understanding/use-of-color.html
- https://adrianroselli.com/2026/02/honoring-mobile-os-text-size.html
- https://bugs.webkit.org/show_bug.cgi?id=260880
- https://developer.mozilla.org/docs/Web/CSS/Reference/At-rules/@media/prefers-reduced-motion
- https://analysisfunction.civilservice.gov.uk/policy-store/charts-a-checklist
- https://www.w3.org/WAI/tutorials/images/complex/

Observação: a maior parte das fontes foi lida por resultados de busca. Algumas páginas (webkit.org e central de ajuda
do MacroFactor) não abriram direto nesta sessão. Números de empresas (Cal AI 90%, índice de toques do MacroFactor) são
alegações delas, sem verificação independente.

## Questões abertas para o Jean

1. ~~Qual das três direções?~~ Respondida: Painel do dia, com o tom do Treinador silencioso (DEC-006).
2. ~~A tela inicial abre no chat ou no "Hoje"?~~ Respondida: no Hoje (DEC-007).
3. ~~A IA muda treino e metas sozinha?~~ Respondida: só os ajustes pequenos do dia; o resto com "Aplicar" (DEC-028).
4. ~~Quantos avisos por dia?~~ Respondida: até 2 para adultos e 1 de 14 a 17, com silêncio à noite (DEC-028).
5. ~~Quando a pessoa some?~~ Respondida: 2 e 5 dias, silêncio depois de 7 (DEC-028).
6. ~~Peso do dia ou tendência?~~ Respondida: a tendência, com o peso do dia em segundo plano (DEC-027).
7. ~~Tom?~~ Respondida: parceiro, ajustável, e a IA se adapta com o tempo (DEC-020).
8. ~~Código de barras no começo?~~ Respondida: tudo está desenhado, com a ordem das entregas (DEC-010).
9. ~~Sequências?~~ Respondida: só constância semanal (DEC-027).

Todas respondidas. A pesquisa visual da Fase 2 é uma tarefa (DEC-031).
