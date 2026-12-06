# Design de apps de treino, nutrição e coach com IA (2025–2026)

Consultado em 19/11/2026; a seção 9 (a trilha de design, DEC-109) em 01/12/2026.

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
- **Seção 9 (01/12/2026):** o que os apps e as plataformas mostram em 2026 e o que muda em cada seção do protótipo,
  que é o ponto de partida das pranchetas (DEC-115): hierarquia no Hoje, barra das seções sólida (sem imitar o Liquid
  Glass), texto que acompanha o tamanho do sistema no iPhone e o modo de 14 a 17 no nível mais protetivo por padrão.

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

## 9. A trilha de design: o que os apps e as plataformas mostram em 2026 (DEC-109)

Consultado em 01/12/2026, para a trilha do ADR 0004 do `saas-standards` (fluxo, pesquisa, protótipo em HTML e só então código). As
seções 1 a 8 continuam valendo; esta seção acrescenta o que mudou de 19/11/2026 para cá e diz o que muda nas telas do
protótipo. O protótipo da Fase 2 é o ponto de partida das pranchetas, não o fim (DEC-115). Cada fonte, com a data, está em
"Fontes da seção 9", no fim.

### 9.1 Apps de treino

**Fato.**
- As comparações de 2026 dividem os apps de musculação em três jeitos: o **Strong**, o mais rápido para registrar
  séries, com gráficos de recorde limpos e o treino guiado exercício por exercício; o **Hevy**, elogiado pelo visual e
  pela comunidade (feed, seguidores, ranking) e pelo volume por músculo num mapa do corpo; e o **Fitbod**, que sugere a
  carga de cada série e cuida da progressão sozinho, por assinatura (sensai.fit, Fitbod, Boostcamp, 2026).
- Quase todas essas comparações são de empresas que vendem um dos apps; servem de direção, não de ranking.

**Opinião.** O Toada fica entre o Strong e o Fitbod: a Dani sugere a carga (DEC-028) e a tela de uso (T3) precisa ser
tão rápida quanto a do Strong. O lado social do Hevy (ranking, seguidores) não entra: o Toada não compara pessoas, e de
14 a 17 isso seria um risco a mais.

### 9.2 Apps de nutrição

**Fato.**
- Em 2026, a foto virou o mínimo esperado no registro de comida, mas a maior parte dos apps ainda cobra por ela. O
  mercado se dividiu em quatro jeitos: foto com IA (o **Cal AI**, o fluxo de foto mais liso), busca e registro à mão,
  coaching que se ajusta (o **MacroFactor**) e o clínico (o **Cronometer**, com mais de 80 nutrientes) (MacroFactor,
  caloriappdirectory, nutrient-metrics, 2026).
- A crítica que se repete: montar um prato misturado ingrediente por ingrediente é lento (o Cronometer); e a foto erra
  a porção.
- O **MacroFactor** mudou o painel: gráficos que a pessoa ajusta (gasto, tendência do peso, progresso da meta), um
  "balanço de energia" que põe o que comeu ao lado do gasto, o **Expenditure V3** (mais rápido para mudança de verdade,
  mais estável com oscilação de peso) e o **Weight Trend V2**, ainda experimental, que pode revisar a tendência dos
  dias passados quando chegam pesagens novas (relatório anual de 2025 e boletim de julho de 2026).

**Opinião.** Confirma as seções 2 e 3: foto ou texto como entrada, correção por item como parte do desenho (C3), e a
tendência do peso na frente do peso do dia. O ponto novo é a **tendência que se revisa**: se o Toada fizer o mesmo, o
"Por que este número" (PQ) da tendência precisa dizer quando e por que os dias passados mudaram.

### 9.3 Apps de saúde e coach com IA

**Fato.**
- O **Oura** refez o app em 2025: o "Hoje" gira em torno de **uma** métrica ou um recado em destaque, para cortar o
  excesso; os sinais vitais vêm comparados com a linha de base da própria pessoa, com cor para o estado; o "Minha
  saúde" mostra as tendências longas; e o Advisor (a IA) passou a ler mais dados, inclusive as refeições (Oura, 2025).
- O **WHOOP** refez a tela inicial em 2025: três mostradores no topo (sono, recuperação e esforço), cada um com a sua
  página; o Coach ficou sempre visível, porque o botão de ação e o do Coach passavam despercebidos; o Coach lembra das
  conversas, e a pessoa pode mudar ou desligar essa memória nos ajustes (WHOOP e the5krunner, 2025).

**Opinião.** O Hoje do Toada já segue a ordem certa (uma coisa por vez no topo, DEC-007). O que falta é **hierarquia**:
no protótipo, o treino, a comida e a água têm o mesmo peso visual. O Oura e o WHOOP mostram um destaque claro e o
resto mais calmo. E a conversa com a Dani precisa estar sempre a um toque, visível (o que o WHOOP corrigiu).

### 9.4 iPhone e iPad (iOS 26) e Android (Material 3 Expressive)

**Fato.**
- **iOS 26, Liquid Glass:** a barra de abas flutua embaixo, translúcida, e só a aba atual fica opaca; ela pode
  encolher na rolagem; no iPad, as abas podem ir para o topo ou virar barra lateral. A barra de abas é para **ir entre
  áreas**; as ações ficam numa barra de ferramentas. As barras do sistema adotam o material sozinhas; em controle
  próprio, a Apple pede para usar o efeito **com moderação** (Apple, diretrizes e WWDC25).
- **Site instalado na Tela de Início (iOS 26):** todo site adicionado à Tela de Início **abre como app por padrão**,
  com uma chave "Abrir como app da web" que a pessoa pode desligar. O push continua só para o site instalado (iOS
  16.4 ou mais novo). Não existe convite automático para instalar; um relato de desenvolvedor diz que o caminho ficou
  com uns cinco toques. Desde o iOS 18.4 (março de 2025), o site instalado tem o push declarativo e o **Wake Lock**
  (manter a tela acesa) (firt.dev, MagicBell, fórum da Apple, 2025 e 2026).
- **Material 3 Expressive (Android, 2025):** a barra de navegação antiga deu lugar à "barra flexível", mais baixa; o
  menu lateral (drawer) saiu em favor do trilho de navegação; entraram os grupos de botões, que crescem e encolhem com
  o toque, a mudança de forma (shape morphing) e o movimento de mola, em três níveis de expressão (9to5Google e
  Android Developers, 2025).

**Opinião.** O Toada é um site instalado, não um app nativo: ele não ganha o Liquid Glass do sistema e **não deve
imitá-lo** (desfoque e translucidez feitos à mão pesam no aparelho e baixam o contraste do texto). A barra das seções
fica sólida, baixa (o rumo do Android) e com o estado da seção atual dito por ícone cheio, nome em destaque e um fundo
em pílula. Do Android vale a parte calma: altura menor e estado claro; a mola e a mudança de forma não entram (o Toada
é "Painel calmo", DEC-040). O "abre como app por padrão" do iOS 26 facilita o convite para instalar (H, estado
"instalar").

### 9.5 Acessibilidade

**Fato.**
- **WCAG 2.2:** alvo de toque de pelo menos 24 × 24 px (2.5.8, nível AA); o foco não pode ficar escondido atrás de barra fixa (2.4.11, AA); a aparência do foco
  (2.4.13) é AAA. As leis ainda citam versões anteriores (o EN 301 549 da Europa está na 2.1) (W3C e Deque).
- **Apple:** alvo de 44 × 44 pt em todo controle (o ícone pode ser menor, se a área de toque tiver 44); o Dynamic
  Type (tamanho do texto do sistema) e o "Reduzir movimento" devem ser testados fazendo cada tarefa com eles ligados
  (Apple, diretrizes de acessibilidade e de tipografia).
- **Texto do sistema num site:** no Safari do iPhone, o `rem` não acompanha o tamanho de texto escolhido nos Ajustes;
  para acompanhar, o site precisa usar a fonte do sistema `-apple-system-body` na raiz e trocar só a família (Adrian
  Roselli, fevereiro de 2026).

**Opinião.** O Toada já passa do mínimo (44 px de alvo, 52 na ação principal, texto em `rem`, nunca abaixo de 12 px).
Duas coisas mudam: (1) a raiz das telas reais usa `font: -apple-system-body` (com a família trocada para a Inter),
senão o `rem` não cresce no iPhone; (2) a barra das seções e a ação fixa não podem cobrir o campo em foco (2.4.11): a
tela rola o que está em foco para cima delas.

### 9.6 Movimento

**Fato.** O "Reduzir movimento" do aparelho chega ao site pelo `prefers-reduced-motion` (MDN). Os guias divergem entre
desligar e só desacelerar: o do Colorado desliga o que não é essencial e desacelera o essencial (micro-interação a
partir de 100 ms, animação complexa até uns 800 ms); outros dizem que só desacelerar não basta. O Primer (GitHub) pede
que nenhuma informação essencial venha só pelo movimento e que o que dura mais de 5 segundos possa parar (web.dev,
Colorado, Primer).

**Opinião.** Os tempos do `tokens.css` (120, 200 e 280 ms, e zero com "Reduzir movimento") continuam. Um ajuste: o
brilho do esqueleto de carregamento para depois de 5 segundos, mesmo sem "Reduzir movimento".

### 9.7 O modo de 14 a 17

**Fato.**
- O **ECA Digital** (Lei 15.211/2025) vale desde 17/03/2026, regulamentado pelo Decreto 12.880/2026, com a ANPD
  fiscalizando. O **Guia Orientativo da ANPD** (versão 1.0, 28/10/2026) diz que as configurações padrão no nível
  **mais protetivo** cumprem os deveres de proteção e de segurança, e que reduzir a proteção deve ser escolha informada
  do responsável, nunca o estado inicial. Ele presume o "acesso provável" de adolescentes mesmo em apps que não são
  feitos para eles (Machado Meyer, gov.br, ANPD, Data Privacy Brasil, Olhar Digital, 2026).
- Um estudo de 2019 (JMIR mHealth) achou que o registro e as metas comuns nesses apps podem gerar experiências ruins
  (sensação de controle, isolamento) em jovens, e que a restrição de calorias em jovens está ligada a ganho de peso e a
  transtornos alimentares com o tempo.
- Um estudo de 2025 (JMIR Mental Health; 2.232 adolescentes tchecos de 11 a 16 anos, três ondas, seis meses entre
  elas) não achou que usar apps de esporte, peso e nutrição aumentasse a insatisfação com o corpo; nas meninas, usar
  mais previu um pouco mais de autoestima física seis meses depois. O próprio estudo pede cautela (questionário, efeito
  que não se repetiu na onda seguinte).

**Opinião.** O desenho de 14 a 17 (sem calorias no Hoje, sem fotos do corpo, sem perda de peso, DEC-012 e DEC-063) está
do lado certo. O que a pesquisa acrescenta ao visual: **o que aparece em destaque é o que se faz** (treino, proteína,
refeições, água, constância), nunca um número do corpo; nenhuma comparação entre pessoas; e, nos ajustes do adolescente,
nada começa no modo menos protetivo, e a tela diz que o responsável só pode deixar mais restrito, nunca mais aberto
(DEC-012, `entrada.md`).

### 9.8 O que muda nas telas do protótipo

O fluxo não muda (a ordem, as ações e os toques são os de `docs/fluxo/`, DEC-039): muda como cada tela mostra. O que
pedir mudança de fluxo vira questão para o Jean (abaixo). A prancheta de cada seção traz o redesenho e o ponto de partida
([`docs/design/pranchetas.md`](../design/pranchetas.md)).

| Seção | O que muda | Por quê (seção) |
| --- | --- | --- |
| Todas | Barra das seções sólida e mais baixa, com ícone cheio, nome em destaque e fundo em pílula na seção atual; sem vidro nem desfoque | 9.4 |
| Todas | A raiz com `font: -apple-system-body` (a família continua a Inter), para o texto acompanhar o tamanho do sistema no iPhone | 9.5 |
| Todas | A ação fixa e a barra não cobrem o campo em foco; o esqueleto para de brilhar depois de 5 s | 9.5, 9.6 |
| 1. Começo | O número do passo escrito, não só a barra de progresso | 9.5 |
| 2. Hoje (H) | O item 1 (o que espera a pessoa: alerta, proposta, pergunta) continua no topo. Hierarquia: a mensagem da Dani como título do dia, o treino de hoje como o bloco principal; comida e água num grupo só, uma linha por meta, com número e meta na mesma linha (no protótipo, "1.070 de 1.517 kcal" quebra em duas linhas a 390 px); as ações rápidas logo abaixo da mensagem (no protótipo, ficam atrás da ação fixa), e "Falar com a Dani" só no botão do topo (DEC-113); o convite para instalar (H, estado "instalar") mais curto, porque no iOS 26 o site da Tela de Início já abre como app | 9.3, 9.4 |
| 2. Conversa (P) | O campo e o "Enviar" inteiros, com 48 px de altura; o "por quê" da proposta coerente com o que ela propõe (no protótipo, a proposta de proteína vem com um motivo de hidratação) | 9.3, 9.5 |
| 2. Por que este número (PQ) | O número uma vez só (no protótipo, o título e o número repetem "1.517 kcal"); as quatro partes num grupo só, separadas por linhas finas, em vez de quatro cartões | 9.3 |
| 3. Comida | A foto como a entrada mais à mão no C2; no C3, a correção por item com a porção em passos grandes e "Desfazer" | 9.2 |
| 4. Treino | Na tela de uso (T3): a série anterior ao lado da atual ("na última: 40 kg × 10"), os botões de mais e menos grandes, ao alcance do polegar. Manter a tela acesa durante o treino (Wake Lock, só no site instalado) não entra (DEC-114) | 9.1, 9.4 |
| 5. Evolução | A tendência em destaque, com os pesos do dia apagados atrás; quando a tendência revisar dias passados, o PQ diz quando e por quê; cada gráfico com a tabela por trás para o leitor de tela | 9.2, 9.5 |
| 6. Você e o responsável | De 14 a 17, nenhum ajuste começa no modo menos protetivo, e a tela diz que o responsável só pode deixar mais restrito (DEC-012) | 9.7 |
| 7. Administrador | Sem mudança de padrão: denso, para o iPad; só a barra e a raiz de texto de "Todas" | — |

A seção 2 (Hoje e a conversa) foi a primeira prancheta (aprovada em 03/12/2026, DEC-116; a seguinte é a da seção 1), porque fixa os padrões que as outras usam: a barra das seções, a
ação fixa, a linha de meta e a ação rápida.

### Fontes da seção 9

Todas consultadas em 01/12/2026. Entre parênteses, a data da publicação, quando a página diz.

- Treino: https://www.sensai.fit/blog/hevy-vs-strong-vs-fitbod-vs-jefit (2026); https://fitbod.me/blog/best-workout-tracker-apps-for-2026/ (2026, do próprio Fitbod); https://www.boostcamp.app/best/workout-apps (2026); https://strive-workout.com/2026/05/19/best-gym-tracking-app/ (19/05/2026)
- Nutrição: https://macrofactor.com/macrofactor-vs-cal-ai/ (2026, do próprio MacroFactor); https://caloriappdirectory.com/compare/cronometer-vs-cal-ai/ (2026); https://nutrient-metrics.com/en/guides/diet-tracker-app-landscape-2026/ (2026); https://macrofactor.com/annual-report-2025/ (2025); https://macrofactor.com/dashboard-revamp/ (sem data clara); https://macrofactor.com/mm-july-2026/ (julho de 2026)
- Saúde e coach: https://ouraring.com/blog/new-app-design/ (2025); https://www.whoop.com/thelocker/the-all-new-whoop-home-screen/ (2025); https://www.whoop.com/thelocker/everything-whoop-launched-in-2025/ (2025); https://the5krunner.com/2025/10/15/whoop-homescreen-gets-a-revamp/ (15/10/2025)
- iOS: https://developer.apple.com/design/human-interface-guidelines/tab-bars (consulta); https://developer.apple.com/videos/play/wwdc2025/284 (06/2025); https://developer.apple.com/documentation/technologyoverviews/adopting-liquid-glass (consulta); https://firt.dev/notes/pwa-ios/ (consulta); https://www.magicbell.com/blog/pwa-ios-limitations-safari-support-complete-guide (consulta); https://developer.apple.com/forums/thread/801602 (2025)
- Android: https://9to5google.com/2025/05/14/material-3-expressive-navigation/ (14/05/2025); https://9to5google.com/2025/11/22/material-3-expressive-menus/ (22/11/2025); https://developer.android.com/design/ui/wear/guides/get-started/levels-expression (2025)
- Acessibilidade: https://www.w3.org/WAI/standards-guidelines/wcag/new-in-22/ (consulta); https://www.deque.com/blog/what-wcag-2-2-means-for-native-mobile-accessibility/ (consulta); https://developer.apple.com/design/human-interface-guidelines/accessibility (consulta); https://developer.apple.com/design/human-interface-guidelines/typography (consulta); https://adrianroselli.com/2026/02/honoring-mobile-os-text-size.html (02/2026)
- Movimento: https://developer.mozilla.org/docs/Web/CSS/Reference/At-rules/@media/prefers-reduced-motion (consulta); https://web.dev/learn/accessibility/motion (consulta); https://dcs.colorado.gov/ids/digital-guidelines/design-tokens/motion-interaction (consulta); https://primer.style/accessibility/design-guidance/motion-and-animation (consulta)
- 14 a 17: https://www.machadomeyer.com.br/pt/inteligencia-juridica/publicacoes-ij/direito-digital/estatuto-digital-da-crianca-e-do-adolescente-lei-n-15-211-2025-entra-em-vigor-em-17-de-marco-de-2026 (2026); https://www.gov.br/gestao/pt-br/assuntos/noticias/2026/marco/governo-do-brasil-regulamenta-eca-digital-e-estabelece-novo-marco-de-protecao-a-infancia-no-ambiente-online (03/2026); https://www.dataprivacybr.org/a-quem-se-aplica-o-eca-digital-os-avancos-do-novo-guia-orientativo-da-anpd/ (2026); https://olhardigital.com.br/2026/10/28/internet-e-redes-sociais/nem-apps-para-adultos-escapam-anpd-explica-quem-deve-cumprir-o-eca-digital (28/10/2026); https://mhealth.jmir.org/2019/6/e14239 (06/2019); https://mental.jmir.org/2025/1/e60844 (2025)

Observação: as páginas foram lidas pelos resultados de busca; o texto inteiro do Guia da ANPD e o do Decreto 12.880 não
foram lidos (a lista exata do que começa ligado em cada faixa de idade está lá). As comparações de apps são, na maior
parte, de empresas que vendem um deles.

## 10. A entrada do administrador (PR 13, antes das telas reais; ADR 0004)

Pesquisa feita em 05/12/2026 para as três telas da entrada (AE: entrar, o código e criar a senha; DEC-146, DEC-147).

### Fato

- **A senha (NIST SP 800-63B-4, julho de 2025):** a senha que é só uma parte da entrada com dois fatores pode ter no
  mínimo 8 caracteres; sozinha, 15. O guia pede aceitar pelo menos 64 caracteres, contar cada caractere Unicode como
  um e não impor regra de composição (letra maiúscula, número, símbolo). A senha do administrador, com o código no
  e-mail, fica com 12 a 200 caracteres e sem regra de composição: dentro do guia.
- **A mesma resposta para tudo (OWASP, a folha de autenticação e o guia de testes):** a entrada, o "esqueci a senha"
  e a recuperação respondem igual quando o e-mail não existe, a senha está errada ou a conta está bloqueada; e
  igual também no tempo e no tamanho da resposta, não só no texto. O preço é a pessoa certa não saber o que errou.
- **O formulário (web.dev, "Sign-in form best practices"):** o e-mail com `autocomplete="username"` e a senha com
  `current-password` (na senha nova, `new-password`), no mesmo formulário, para o gerenciador de senhas do iPad
  preencher; um "Mostrar senha"; cuidado com o teclado do celular cobrindo o botão. O código de 6 números com
  `autocomplete="one-time-code"` (o Safari sugere o código; o do e-mail aparece no iOS recente) e `inputmode="numeric"`.

### Opinião (o que entra nas telas)

- Três telas, como no protótipo (AE), com a "Criar a senha" nova (DEC-146): e-mail e senha num formulário só;
  "Continuar"; o código com "Lembrar este aparelho" e "Reenviar código"; "Primeiro acesso ou esqueci a senha"
  embaixo da entrada.
- O erro da entrada é um só ("E-mail ou senha não conferem"), com quantas tentativas faltam; o "Mandar o código" da
  senha nova diz sempre "Se este for o e-mail do administrador, o código chegou", sem confirmar o e-mail.
- "Mostrar" na senha, como no web.dev; a senha nova diz "No mínimo 12 caracteres" e não pede composição.
- O aparelho lembrado já sabe o e-mail e pede só a senha, com "Esquecer este aparelho".
- O código entra sozinho quando completa os 6 números, como na entrada do app e na do responsável.

### Fontes da seção 10

Consultadas em 05/12/2026, pelos resultados de busca.

- https://pages.nist.gov/800-63-4/sp800-63b/passwords e https://nvlpubs.nist.gov/nistpubs/SpecialPublications/NIST.SP.800-63B-4.pdf (07/2025)
- https://cheatsheetseries.owasp.org/cheatsheets/Authentication_Cheat_Sheet.html (consulta); https://owasp.org/www-project-web-security-testing-guide/stable/4-Web_Application_Security_Testing/03-Identity_Management_Testing/04-Testing_for_Account_Enumeration_and_Guessable_User_Account.html (consulta)
- https://web.dev/articles/sign-in-form-best-practices (consulta); https://web.dev/learn/forms/autofill (consulta)

Observação: o texto inteiro do NIST não foi lido; o mínimo de 8 caracteres com dois fatores vem de uma citação do texto final.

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

As de 19/11/2026, todas respondidas. As da seção 9 (01/12/2026) também:

10. ~~Q-186~~ Respondida (DEC-112, substituída pela DEC-115: o design é feito no próprio HTML).
11. ~~No Hoje, "Falar com a Dani" só no botão do topo e duas ações rápidas?~~ Respondida: sim (DEC-113).
12. ~~A tela acesa sozinha no treino em andamento (T3)?~~ Respondida: não; nada entra no fluxo (DEC-114).
