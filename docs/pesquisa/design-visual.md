# Linguagem visual dos apps de treino, nutrição e coach com IA (2025–2026)

Consultado em 19/11/2026

## Resumo

- Os apps de referência usam **uma fonte sem serifa limpa**, números grandes e poucos pesos. Quase nenhum publica a fonte; o WHOOP é exceção (Proxima Nova, comercial).
- A cor de estado (verde, amarelo, vermelho) é comum (WHOOP, Oura), mas cria **culpa** e falha para quem é **daltônico** (cerca de 8% dos homens).
- A tendência de peso boa é a do **MacroFactor**: linha clara para a balança, linha forte para a tendência. É o que a DEC-006 pede.
- Os apps "gentis" (**Gentler Streak**) escondem o indicador quando a pessoa está doente ou de férias. Sem sequência quebrada, sem culpa.
- O modo escuro bom usa **cinza muito escuro**, não preto puro, e cores menos saturadas (Material Design).
- Para um site, os ícones abertos seguros são **Lucide (ISC)**, **Phosphor (MIT)** e **Material Symbols (Apache 2.0)**. **SF Symbols não** (licença só para apps Apple, segundo o fórum da Apple).
- O movimento deve respeitar o "Reduzir movimento" do aparelho (`prefers-reduced-motion`).
- Para 14 a 17 anos: nada de ranking, nada de corpo como defeito, nada de "pressão" visual.
- Recomendo (opinião) a direção **A, "Painel calmo"**: neutra, um azul de destaque que não é cor de estado, Plus Jakarta Sans + Inter.

> Observação de método: as buscas foram feitas por WebSearch. Não abri as páginas por WebFetch; os dados vêm dos resumos de busca. Onde a fonte é de terceiros (sites de "design system" não oficiais), está marcado.

---

## 1. Tipografia

**Fato**

| App | Fonte | Fonte da informação |
|---|---|---|
| WHOOP | Proxima Nova; títulos em negrito, caixa alta, 10% de espaçamento | [Guia de marca oficial (PDF)](https://developer.whoop.com/assets/files/WHOOP%20-%20Brand%20&%20Design%20Guidelines-bdea3554e94b4ea09e68695b1e8dc8e7.pdf) |
| Oura | não confirmado. A agência Instrument fala em "tipografia refinada" e grade nova, sem dar o nome | [Instrument](https://instrument.com/work/oura-app) |
| Apple Fitness | SF Pro; existe o SF Pro Rounded "para combinar com elementos arredondados". Uso nos anéis: só fonte de terceiros | [HIG Tipografia](https://developer.apple.com/design/human-interface-guidelines/typography), [Blake Crosley](https://blakecrosley.com/blog/sf-pro-typography-system) |
| Strava | não confirmado ("Boathouse" só em site de terceiros) | [logotyp.us](https://logotyp.us/logo/strava/) |
| Runna | não confirmado ("sans geométrica amigável", leitura de terceiros) | [Made Good Designs](https://madegooddesigns.com/?p=112967) |
| MacroFactor, Hevy, Ladder, Gentler Streak | não confirmado | — |

- SF Pro e SF Symbols só valem para apps de plataformas Apple. Para site, a Apple sugere usar a fonte do sistema (`system-ui`), não baixar o arquivo ([Fórum Apple](https://developer.apple.com/forums/thread/733267), [Fórum Apple](https://developer.apple.com/forums/thread/703014)).
- **Números tabulares:** em CSS, `font-variant-numeric: tabular-nums` deixa todos os dígitos com a mesma largura (recurso OpenType `tnum`). Funciona em todos os navegadores desde 2022, mas só se a fonte tiver o recurso ([web-features](https://web-platform-dx.github.io/web-features-explorer/features/font-variant-numeric), [DEV](https://dev.to/alanwest/tabular-numbers-in-css-font-variant-numeric-vs-monospace-hacks-25cn)).

**Fontes abertas confirmadas (licença SIL OFL 1.1, uso livre em site, não pode vender a fonte sozinha):**

| Fonte | Licença | Observação | Fonte |
|---|---|---|---|
| Inter | OFL | "Inter" é marca; versão modificada precisa de outro nome | [Font Squirrel](https://www.fontsquirrel.com/license/inter), [GitHub](https://github.com/rsms/inter) |
| Plus Jakarta Sans | OFL 1.1 | | [Fontsource](https://fontsource.org/fonts/plus-jakarta-sans/about), [GitHub](https://www.github.com/tokotype/PlusJakartaSans) |
| Manrope | OFL | | [Font Squirrel](https://www.fontsquirrel.com/fonts/manrope) |
| Space Grotesk | OFL 1.1 | | [Font Squirrel](https://www.fontsquirrel.com/fonts/spacegrotesk) |
| Geist (Vercel) | OFL 1.1 | | [Vercel](https://vercel.com/font) |
| Figtree | OFL 1.1 | | [Fontsource](https://fontsource.org/fonts/figtree/about) |

- Se cada uma dessas tem `tnum`: **não confirmado nesta pesquisa**. Conferir no espécime antes de escolher.

**Opinião**

- Duas famílias no máximo. Pesos 400, 600 e 700 bastam.
- Número grande do "Hoje" (ex.: água, passos) em 32–40 px, peso 600, com `tabular-nums` para não "pular" quando muda.
- Texto corrido a partir de 16 px. O Jean e o público leem no celular.
- Caixa alta com espaçamento (estilo WHOOP) soa agressivo. Não combina com o "Treinador silencioso".

---

## 2. Cor

**Fato**

- **WHOOP:** fundo em degradê escuro de `#283339` a `#101518`; Esforço (Strain) `#0093E7`; Sono `#7BA1BB` ([guia oficial](https://developer.whoop.com/assets/files/WHOOP%20-%20Brand%20&%20Design%20Guidelines-bdea3554e94b4ea09e68695b1e8dc8e7.pdf)). Recuperação em verde/amarelo/vermelho; os hex `#16EC06`, `#FFDE00`, `#FF0026` vêm de site de terceiros ([webdesignhot](https://www.webdesignhot.com/design.md/whoop/diff/openai/)), não confirmado.
- **Oura:** faixas de Prontidão "Ótimo / Bom / Razoável / Atenção"; "Atenção" usa barra vermelha; nota 85+ ganha uma coroa ([suporte Oura](https://support.ouraring.com/hc/en-us/articles/360057791533), [blog Oura](https://ouraring.com/blog/readiness-score/)). O redesenho de out/2025 muda partes do app de cor conforme os dados do dia ([9to5Google](https://9to5google.com/2025/10/20/oura-app-redesign/), [Wareable](https://www.wareable.com/wearable-tech/oura-cumulative-stress-cycle-insights-advisor-update-rollout-app-redesign)).
- **Apple Fitness:** anel Mover vermelho, Exercício verde, Ficar em pé azul. A Apple manda nunca mudar essas cores e não copiar os anéis para outro fim ([HIG Activity rings](https://developer.apple.com/design/human-interface-guidelines/activity-rings)).
- **Strava:** laranja `#FC5200` nas diretrizes de API (rev. 29/09/2025); sites de terceiros dão `#FC4C02` ([Strava](https://developers.strava.com/guidelines/), [designpieces](https://www.designpieces.com/palette/strava-color-palette-hex-and-rgb/)).
- **Hevy:** azul como cor de ação (botão Concluir, calendário), sem hex publicado ([App Store](https://apple.co/2VvCsFt)).
- **Ladder:** fundo preto e destaque verde-limão ([Screens Design](https://screensdesign.com/showcase/ladder-strength-training-plans)).
- **MacroFactor:** tendência de peso em roxo forte, balança em linha clara ([ajuda MacroFactor](https://help.macrofactorapp.com/dashboard/weight_trend/)).
- **Daltonismo:** cerca de 8% dos homens e 0,5% das mulheres têm algum tipo vermelho-verde ([Colour Blind Awareness](https://www.colourblindawareness.org/?p=409), [News-Medical](https://www.news-medical.net/health/Color-Blindness-Prevalence.aspx)). Fontes de divulgação, não estudo primário.
- **WCAG 2.2:** 1.4.1 (nível A) proíbe passar informação só por cor; texto normal precisa de contraste 4,5:1 e texto grande 3:1; ícones e partes de gráfico, 3:1 ([WebAIM](https://webaim.org/articles/contrast/), [W3C 1.4.11](https://w3.org/WAI/WCAG22/Understanding/non-text-contrast)).

**Opinião**

- Verde/âmbar/vermelho vira semáforo de **nota**. Vermelho num dado do corpo lê como "você falhou". Isso vai contra a DEC-006 ("nenhuma culpa").
- Proposta: **a cor de destaque nunca é cor de estado**. Estado usa cor + palavra + forma (ícone ou posição). Nada de vermelho para comida, peso ou treino perdido.
- Vermelho fica só para erro técnico e sinal de risco de saúde (pausa, como manda a `regulacao.md`).
- Não imitar os anéis da Apple (a própria Apple proíbe).

---

## 3. Densidade e espaço; cartões ou listas

**Fato**

- WHOOP (out/2025) trocou abas laterais por um Início **rolável e mais denso**, com três mostradores no topo (Sono, Recuperação, Esforço) e um botão de ação ([WHOOP](https://www.whoop.com/thelocker/the-all-new-whoop-home-screen), [the5krunner](https://the5krunner.com/2025/10/15/whoop-homescreen-gets-a-revamp/)).
- Oura manteve três áreas (Hoje, Sinais vitais, Minha saúde) e simplificou componentes ([9to5Google](https://9to5google.com/2025/10/20/oura-app-redesign/), [Instrument](https://instrument.com/work/oura-app)).
- Hevy: tela de treino "cheia de informação", boa para quem já treina e intimidante para iniciante (análise de terceiros, [Screens Design](https://screensdesign.com/showcase/hevy-workout-tracker-gym-log)).
- Ladder: UI simplificada "reduz a carga para iniciantes" (análise de terceiros, [Marlvel](https://marlvel.ai/apps/ladder-strength-training-plans)).
- MacroFactor recriou o registro de comida junto com um sistema de design novo e diz ser o mais rápido (afirmação da própria empresa) ([MacroFactor](https://macrofactorapp.com/new-look/)).

**Opinião**

- O "Hoje" pede **blocos** (um por assunto do dia), com muito respiro. Histórico, exercícios e alimentos pedem **listas** densas.
- Duas densidades: "Hoje" arejado; "durante o treino" mais compacto, alvo de toque grande (mãos suadas).
- Espaçamento em grade de 4 px (8, 12, 16, 24, 32). Margem lateral de 16 px no celular.

---

## 4. Números e gráficos

**Fato**

- **MacroFactor:** duas linhas, balança (clara) e tendência (escura). Gasto e meta de calorias seguem a **tendência**, não a balança. O subtítulo do gráfico mostra a média dos dias na tela. Uma versão 2 da tendência está em beta (jul/2026) ([ajuda](https://help.macrofactorapp.com/dashboard/weight_trend/), [MacroFactor jul/2026](https://macrofactor.com/mm-july-2026/)).
- **Gentler Streak:** o "Activity Path" mostra se a pessoa está dentro, acima ou abaixo da faixa ideal. Doente, machucado ou de férias: o caminho some, "sem pressão nem culpa". Prêmio Apple Design Award 2024 (Impacto Social) ([TechRadar](https://techradar.com/computing/websites-apps/this-fitness-app-shows-apple-a-better-way-to-track-my-workouts), [App Store](https://apps.apple.com/us/app/gentler-streak-fitness-tracker/id1576857102)).
- **WHOOP** usa mostradores circulares; **Apple** usa anéis que "fecham".
- Pesquisa com 100 apps de alimentação e fitness levanta risco para quem tem tendência a comer de forma restritiva; gamificação e sequências são citadas como problema ([JMIR mHealth, 2019](https://mhealth.jmir.org/2019/6/e14239/), [Alliance for Eating Disorders](https://www.allianceforeatingdisorders.com/health-tracking-apps-and-disordered-eating/)).

**Opinião**

- Peso: **só a linha de tendência em destaque**; pontos da balança discretos ou escondidos por padrão. Variação em faixa ("estável", "descendo devagar"), sem seta vermelha.
- Eixo do peso que não começa em zero aumenta oscilação: usar escala com folga.
- Anel que "fecha" cria meta diária de tudo ou nada. Para água e passos, preferir **barra que enche** sem "fracasso" se não completar.
- Calorias: número com contexto ("perto do plano"), nunca "estourou".

---

## 5. Modo escuro

**Fato**

- Material Design recomenda superfície `#121212`, não preto puro, e cores menos saturadas, porque as saturadas não passam 4,5:1 ([Material 2](https://m2.material.io/design/color/dark-theme)).
- Fontes secundárias citam o "halo" de texto branco em preto puro (pior para quem tem astigmatismo) e sombra invisível no preto ([UX Planet](https://uxplanet.org/8-tips-for-dark-theme-design-8dfc2f8f7ab6?gi=055ee1a2f4b2), [Atmos](https://atmos.style/blog/dark-mode-ui-best-practices)).
- Apple manda os anéis aparecerem sempre em fundo preto ([HIG](https://developer.apple.com/design/human-interface-guidelines/activity-rings)). WHOOP e Ladder são escuros por padrão.

**Opinião**

- Fundo `#111318` a `#1A1714` (cinza quase preto), superfícies um pouco mais claras para dar camada.
- Texto em quase-branco, não `#FFFFFF` puro.
- Destaque mais claro e menos saturado no escuro (o mesmo azul fica `#8AA8FF`).
- Seguir o tema do aparelho por padrão.

---

## 6. Ícones

**Fato**

| Biblioteca | Licença | Site? | Fonte |
|---|---|---|---|
| Lucide | ISC (parte herdada do Feather é MIT) | Sim | [GitHub](https://github.com/lucide-icons/lucide), [discussão #4236](https://github.com/lucide-icons/lucide/discussions/4236) |
| Phosphor | MIT | Sim | [Iconify](https://icon-sets.iconify.design/carbon/page-15.html) |
| Material Symbols | Apache 2.0 (um site diz MIT; o Iconify diz Apache) | Sim | [Iconify](https://icon-sets.iconify.design/carbon/page-15.html) |
| SF Symbols | Licença Apple | **Não** em site geral (consenso do fórum; texto da licença não lido) | [Fórum Apple](https://developer.apple.com/forums/thread/757407), [Fórum Apple](https://developer.apple.com/forums/thread/739742) |

**Opinião**

- **Phosphor** tem seis pesos (incl. "duotone") e combina com tom amigável. **Lucide** é traço fino e neutro, muito usado na web.
- Escolher um só e um só peso de traço. Ícone sempre junto de palavra nas ações principais.

---

## 7. Movimento

**Fato**

- A HIG da Apple diz que, com "Reduzir movimento" ligado, as animações devem ser reduzidas ou retiradas; exemplo: abertura vira dissolver ([HIG Motion](https://developer.apple.com/design/human-interface-guidelines/motion), [App Store Connect](https://developer.apple.com/help/app-store-connect/manage-app-accessibility/reduced-motion-evaluation-criteria)).
- Na web, o equivalente é a consulta `prefers-reduced-motion` ([Smashing](https://www.smashingmagazine.com/2020/09/design-reduced-motion-sensitivities), [WebKit](https://webkit.org/?p=7551)).
- Gentler Streak adotou o "Liquid Glass" da Apple no redesenho ([BGR](https://bgr.com/lifestyle/gentler-streak-gets-two-long-awaited-features-ahead-of-watchos-26)).

**Opinião**

- Microanimações curtas (150–250 ms) só para confirmar: proposta aceita, série marcada, água somada.
- Nada de confete nem comemoração de sequência.
- Com "Reduzir movimento": troca por dissolver ou nada.
- Efeito de vidro e desfoque pesa no navegador do celular. Evitar no começo.

---

## 8. Adolescentes (14 anos ou mais)

**Fato**

- O Código de Design Adequado à Idade do Reino Unido (ICO) vale para menores de 18 e proíbe "nudges" que levem a dar mais dados ou desligar proteções; o rascunho de 2019 também mirava recursos de engajamento com recompensa ([ICO, PDF](https://ico.org.uk/media/for-organisations/uk-gdpr-guidance-and-resources/childrens-information/childrens-code-guidance-and-resources/age-appropriate-design-a-code-of-practice-for-online-services-2-1.pdf), [TechCrunch](https://techcrunch.com/2020/01/22/uk-watchdog-sets-out-age-appropriate-design-code-for-online-services-to-keep-kids-privacy-safe)).
- Médicos citados desaconselham contagem de calorias por crianças; não há norma de design formal para apps de adolescentes ([Michigan Medicine](https://www.michiganmedicine.org/health-lab/should-tweens-use-health-apps), [Banner Health](https://bannerhealth.com/healthcareblog/teach-me/are-weight-loss-apps-for-kids-safe)).
- Smart Fit tem aba Social com desafios entre alunos ([CNN Brasil](https://www.cnnbrasil.com.br/branded-content/lifestyle/aplicativo-aposta-em-interacao-para-estimular-rotina-de-treinos/)).
- A regra local do Boora (DEC-012, ECA Digital) já está no `CLAUDE.md` do projeto.

**Opinião**

- Mesmo visual para todos (não "infantilizar"), mas no modo adolescente: sem gráfico de peso no Início, sem número de calorias em destaque, sem foto do corpo.
- Nenhum ranking, placar ou comparação com outros. Progresso é contra si mesmo e em força, técnica, constância flexível.
- Nenhuma ilustração de corpo "antes/depois". Ilustrações, se houver, de movimento e não de forma do corpo.

---

## 9. O que combina com a DEC-006 e o que não combina

**Opinião** (baseada nos fatos acima)

| Combina | Não combina |
|---|---|
| Início "Hoje" rolável com poucos blocos (como WHOOP 2025 e Oura) | Abas laterais e muitos mostradores |
| Tendência de peso estilo MacroFactor | Balança diária em destaque, setas vermelhas |
| Ocultar indicador em pausa (Gentler Streak) | Sequência de dias, chamas, contador |
| Destaque único, neutro, fora do semáforo | Verde/amarelo/vermelho como nota do dia |
| Proposta da IA como bloco confirmável, discreto | Bolha de chat flutuante cobrindo a tela (reclamação comum, [Capterra](https://www.capterra.com/p/155784/truecoach/reviews/?page=3)) |
| Movimento curto, que respeita "Reduzir movimento" | Confete, vibração de comemoração |
| Social opcional e sem placar | Ranking (Strava, desafios da Smart Fit) |

---

## 10. Três direções visuais

Contraste calculado com a fórmula da WCAG por mim (script local). Todos os textos e o destaque passam 4,5:1 no fundo.

### A. "Painel calmo" (recomendada)

Ideia: um painel neutro e claro, onde só o que pede ação tem cor.

- Títulos: **Plus Jakarta Sans** (OFL). Texto e números: **Inter** (OFL), com `tabular-nums`.
- Raio: 12 px nos blocos, 999 px nos botões pequenos. Densidade: média (arejada no Hoje, compacta nas listas).
- Referências: Oura 2025, WHOOP Início 2025, MacroFactor.

| Papel | Claro | Escuro |
|---|---|---|
| Fundo | `#F6F7F9` | `#111318` |
| Superfície | `#FFFFFF` | `#1A1D24` |
| Texto | `#14181F` | `#ECEEF2` |
| Texto 2 | `#5B6472` | `#9AA3B2` |
| Destaque (azul) | `#2F5BD3` | `#8AA8FF` |
| Bom / no plano | `#1E7F5C` | `#5CC9A0` |
| Atenção (âmbar) | `#A15C00` | `#E8B04A` |

### B. "Noite de treino"

Ideia: escuro por padrão, energia de academia, um verde-limão de destaque.

- Títulos: **Space Grotesk** (OFL). Texto: **Inter** (OFL).
- Raio: 8 px. Densidade: alta (como Hevy).
- Referências: Ladder, WHOOP, Hevy.

| Papel | Claro | Escuro |
|---|---|---|
| Fundo | `#F4F5F2` | `#0B0C0B` |
| Superfície | `#FFFFFF` | `#17191A` |
| Texto | `#101210` | `#F2F4F1` |
| Texto 2 | `#5A6058` | `#9CA39A` |
| Destaque (limão) | `#4A7A00` | `#C8F03C` |
| Bom | `#2F7D4F` | `#6FD39A` |
| Atenção | `#9A5B00` | `#F0B44C` |

Risco (opinião): destaque verde se confunde com "bom"; o tom é mais "competição" que "silencioso".

### C. "Papel quente"

Ideia: tons de areia e terracota, acolhedor, quase um caderno.

- Títulos: **Manrope** (OFL). Texto: **Figtree** (OFL).
- Raio: 16 px. Densidade: baixa.
- Referências: Gentler Streak, Oura (site e tons quentes), Runna (leitura de terceiros).

| Papel | Claro | Escuro |
|---|---|---|
| Fundo | `#F7F3EC` | `#1A1714` |
| Superfície | `#FFFDF9` | `#24201C` |
| Texto | `#1F1C18` | `#F2ECE3` |
| Texto 2 | `#6B645A` | `#ABA294` |
| Destaque (terracota) | `#A84B29` | `#F0936B` |
| Bom | `#3F7A5A` | `#86C9A3` |
| Atenção | `#82600F` | `#E3BE6A` |

Risco (opinião): terracota fica perto do vermelho; pode soar como alerta. Densidade baixa cansa nas listas longas.

### Recomendação (opinião)

**A, "Painel calmo".** O azul não é cor de estado, então nunca vira "nota". É a mais neutra para 14 a 70 anos. Funciona igual em claro e escuro. Inter tem muitos pesos e é muito testada em telas. Dá para pegar de C um pouco do calor (fundo levemente quente) se o Jean achar A fria demais.

---

## Fontes

- WHOOP, guia de marca: https://developer.whoop.com/assets/files/WHOOP%20-%20Brand%20&%20Design%20Guidelines-bdea3554e94b4ea09e68695b1e8dc8e7.pdf
- WHOOP, novo Início: https://www.whoop.com/thelocker/the-all-new-whoop-home-screen
- the5krunner, WHOOP: https://the5krunner.com/2025/10/15/whoop-homescreen-gets-a-revamp/
- webdesignhot (terceiros): https://www.webdesignhot.com/design.md/whoop/diff/openai/
- Instrument, Oura: https://instrument.com/work/oura-app
- 9to5Google, Oura: https://9to5google.com/2025/10/20/oura-app-redesign/
- Wareable, Oura: https://www.wareable.com/wearable-tech/oura-cumulative-stress-cycle-insights-advisor-update-rollout-app-redesign
- Oura, suporte: https://support.ouraring.com/hc/en-us/articles/360057791533
- Oura, blog: https://ouraring.com/blog/readiness-score/
- MacroFactor, tendência: https://help.macrofactorapp.com/dashboard/weight_trend/
- MacroFactor, jul/2026: https://macrofactor.com/mm-july-2026/
- MacroFactor, novo visual: https://macrofactorapp.com/new-look/
- TechRadar, Gentler Streak: https://techradar.com/computing/websites-apps/this-fitness-app-shows-apple-a-better-way-to-track-my-workouts
- App Store, Gentler Streak: https://apps.apple.com/us/app/gentler-streak-fitness-tracker/id1576857102
- BGR, Gentler Streak: https://bgr.com/lifestyle/gentler-streak-gets-two-long-awaited-features-ahead-of-watchos-26
- Apple HIG, anéis: https://developer.apple.com/design/human-interface-guidelines/activity-rings
- Apple HIG, tipografia: https://developer.apple.com/design/human-interface-guidelines/typography
- Apple HIG, movimento: https://developer.apple.com/design/human-interface-guidelines/motion
- App Store Connect, Reduzir movimento: https://developer.apple.com/help/app-store-connect/manage-app-accessibility/reduced-motion-evaluation-criteria
- Blake Crosley, SF Pro: https://blakecrosley.com/blog/sf-pro-typography-system
- Fórum Apple (SF Symbols/SF Pro): https://developer.apple.com/forums/thread/757407 · https://developer.apple.com/forums/thread/739742 · https://developer.apple.com/forums/thread/733267 · https://developer.apple.com/forums/thread/703014
- Strava, diretrizes: https://developers.strava.com/guidelines/
- designpieces, Strava: https://www.designpieces.com/palette/strava-color-palette-hex-and-rgb/
- logotyp.us, Strava: https://logotyp.us/logo/strava/
- Made Good Designs, Runna: https://madegooddesigns.com/?p=112967
- Hevy, App Store: https://apple.co/2VvCsFt
- Screens Design, Hevy: https://screensdesign.com/showcase/hevy-workout-tracker-gym-log
- Screens Design, Ladder: https://screensdesign.com/showcase/ladder-strength-training-plans
- Marlvel, Ladder: https://marlvel.ai/apps/ladder-strength-training-plans
- Capterra, TrueCoach: https://www.capterra.com/p/155784/truecoach/reviews/?page=3
- CNN Brasil, Smart Fit: https://www.cnnbrasil.com.br/branded-content/lifestyle/aplicativo-aposta-em-interacao-para-estimular-rotina-de-treinos/
- Meio & Mensagem, Smart Fit: https://www.meioemensagem.com.br/marketing/hub-de-servicos-fitness-o-proximo-capitulo-da-smart-fit
- Canaltech, Tecnonutri: https://canaltech.com.br/apps/como-usar-o-app-tecnonutri-para-auxiliar-em-sua-dieta/
- App Store, Tecnofit: https://apps.apple.com/BR/app/id1109478634
- App Store, MFit Personal: https://apps.apple.com/br/app/mfit-personal/id1283273690
- Material Design, tema escuro: https://m2.material.io/design/color/dark-theme
- UX Planet: https://uxplanet.org/8-tips-for-dark-theme-design-8dfc2f8f7ab6?gi=055ee1a2f4b2
- Atmos: https://atmos.style/blog/dark-mode-ui-best-practices
- WebAIM, contraste: https://webaim.org/articles/contrast/
- W3C 1.4.11: https://w3.org/WAI/WCAG22/Understanding/non-text-contrast
- Colour Blind Awareness: https://www.colourblindawareness.org/?p=409
- News-Medical: https://www.news-medical.net/health/Color-Blindness-Prevalence.aspx
- web-features, font-variant-numeric: https://web-platform-dx.github.io/web-features-explorer/features/font-variant-numeric
- DEV, tabular-nums: https://dev.to/alanwest/tabular-numbers-in-css-font-variant-numeric-vs-monospace-hacks-25cn
- Inter: https://www.fontsquirrel.com/license/inter · https://github.com/rsms/inter
- Plus Jakarta Sans: https://fontsource.org/fonts/plus-jakarta-sans/about
- Manrope: https://www.fontsquirrel.com/fonts/manrope
- Space Grotesk: https://www.fontsquirrel.com/fonts/spacegrotesk
- Geist: https://vercel.com/font
- Figtree: https://fontsource.org/fonts/figtree/about
- Lucide: https://github.com/lucide-icons/lucide · https://github.com/lucide-icons/lucide/discussions/4236
- Iconify (Phosphor, Material Symbols): https://icon-sets.iconify.design/carbon/page-15.html
- Smashing, movimento reduzido: https://www.smashingmagazine.com/2020/09/design-reduced-motion-sensitivities
- WebKit, movimento: https://webkit.org/?p=7551
- JMIR mHealth 2019: https://mhealth.jmir.org/2019/6/e14239/
- Alliance for Eating Disorders: https://www.allianceforeatingdisorders.com/health-tracking-apps-and-disordered-eating/
- Michigan Medicine: https://www.michiganmedicine.org/health-lab/should-tweens-use-health-apps
- Banner Health: https://bannerhealth.com/healthcareblog/teach-me/are-weight-loss-apps-for-kids-safe
- ICO, Código infantil (PDF): https://ico.org.uk/media/for-organisations/uk-gdpr-guidance-and-resources/childrens-information/childrens-code-guidance-and-resources/age-appropriate-design-a-code-of-practice-for-online-services-2-1.pdf
- TechCrunch, ICO: https://techcrunch.com/2020/01/22/uk-watchdog-sets-out-age-appropriate-design-code-for-online-services-to-keep-kids-privacy-safe

**Não confirmado / não encontrado:** fonte usada por Oura, MacroFactor, Hevy, Ladder, Gentler Streak, Runna e Future; hex oficiais do semáforo do WHOOP; design do app Future e do Tecnonutri (nenhuma fonte sobre o visual); se cada fonte aberta tem `tnum`; texto da licença do SF Symbols.

## Questões abertas para o Jean

> **Fechamento da Fase 2 (21/11/2026):** todas as questões abaixo já foram respondidas (a decisão de cada uma está na
> tabela "Respondidas" de [questoes-abertas.md](../questoes-abertas.md)) ou viraram tarefas do Jean. Ficam aqui como
> registro da pesquisa.

1. Qual das três direções: A, B ou C? Ou uma mistura (A com o calor de C)? As três estão aplicadas ao Hoje da Ana em
   `boora/prototipo/direcoes/` e nas capturas de `docs/design/capturas/direcoes/` (Q-072).
2. O Boora abre no tema do aparelho (claro ou escuro), ou tem um tema padrão? (Q-076)
3. Você aceita **não usar vermelho** para comida, peso e treino, deixando-o só para erro e sinal de risco? (Q-077)
4. ~~No modo adolescente, o gráfico de peso some do "Hoje"?~~ Já respondida pelo fluxo: o Hoje não mostra o peso
   (`docs/fluxo/arvore.md`); de 14 a 17, o peso fica só em "Peso e medidas" e nunca no resumo da semana (DEC-012).
5. Ícones: Phosphor (mais amigável, vários pesos) ou Lucide (mais neutro)? (Q-078)
6. Existe alguma cor ou fonte da marca Boora já escolhida (logo, nome) que essas direções precisam respeitar? (Q-079)
