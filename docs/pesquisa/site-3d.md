# O site em 3D: o que os premiados de 2026 têm em comum (o Pulso)

Pesquisa de 09/12/2026, rápida, para a página inicial em 3D do site de apresentação (DEC-151; o conceito e as
decisões nas DEC-290 a DEC-293). Complementa a [site.md](site.md), que continua valendo para o texto, a ordem das
partes, o pedido e o SEO. Fato separado de opinião; o que não deu para confirmar está marcado.

## 1. O que os vencedores fazem

**Fatos (com a fonte e a data da consulta, 09/12/2026):**

- Os sites em 3D dominam os prêmios de 2026: segundo uma análise de terceiros, 61% dos "Site of the Day" do Awwwards
  no 1º trimestre de 2026 eram experiências 3D imersivas, e 29 dos 47 vencedores do trimestre usavam o Three.js como
  motor ([Digital Strategy Force](https://digitalstrategyforce.com/journal/why-are-immersive-experiences-dominating-the-2026-awwwards/)).
  **Não confirmado** direto no Awwwards: é fonte secundária.
- As listas de 2026 do Awwwards marcam a maioria dos 3D com "Three.js" e "WebGL" (por exemplo as páginas de
  inspiração [scroll animation](https://www.awwwards.com/inspiration/scroll-animation-noomo-agency) e
  [immersive 3D world](https://www.awwwards.com/inspiration/scroll-through-immersive-3d-world-noomo-valentime)).
- Os casos contados pelos próprios autores, no Codrops, juntam o Three.js, o GSAP com a rolagem, o Lenis (rolagem
  suave) e o Web Audio, e contam uma história pela rolagem: o
  [Trionn](https://tympanus.net/codrops/2026/07/15/the-architecture-behind-trionn-coordinating-gsap-three-js-lenis-and-web-audio/)
  (julho de 2026, reconhecido no FWA, CSS Design Awards e outros) e o
  [The Spark](https://tympanus.net/codrops/2026/01/09/the-spark-engineering-an-immersive-story-first-web-experience/)
  (janeiro de 2026, "story first").
- A lista "8 Best Three.js Websites of 2026" ([Utsubo](https://www.utsubo.com/blog/best-threejs-websites-2026)) separa
  os vencedores por técnica; os de narrativa pela rolagem são os que mais aparecem.
- Não achei a lista oficial do "Site of the Year 2026" do Awwwards nem o arquivo do FWA filtrado por 3D (**não
  verificado**); a leitura abaixo vem dos casos acima.

**O que eles têm em comum (opinião, a leitura de quem pesquisou):**

1. **Um conceito só, forte**, contado do começo ao fim, em vez de vários efeitos soltos. O objeto 3D é o mesmo e muda
   de forma com a história.
2. **A rolagem conta a história** (scrollytelling): cada parte do texto é uma cena; a pessoa controla o ritmo.
3. **Ferramentas estáveis**: Three.js (WebGL), glTF quando há modelo, GSAP ou a rolagem nativa; nada experimental
   (o WebGPU ainda fica como extra).
4. **Som opcional**, desligado até a pessoa ligar.
5. **Microinterações**: o objeto responde ao ponteiro, ao toque e, no celular, à inclinação.
6. **Uma chamada só**, que aparece no começo e no fim.

## 2. Celular primeiro: o que pesa no iPhone

**Fatos:**

- O mais repetido para o 3D rodar liso no celular é **limitar a densidade de pixels** do canvas (2 no máximo, muitas
  vezes menos), porque a tela do iPhone tem 3× e o custo cresce com a área desenhada
  ([fórum do Three.js](https://discourse.threejs.org/t/low-fps-on-ios-mobile-with-pixel-ration-set-as-window-devicepixelratio/4963);
  [o mesmo, limitar o pixel ratio](https://salivity.github.io/three.js/article/three-js-mobile-performance-limit-device-pixel-ratio)).
- Partículas com shader próprio, sem luz e sem sombra, rodam a 60 quadros no iPhone 11 com milhares de pontos
  ([relato](https://auton2.pages.dev/blog/three-js-particles/), 2 mil pontos; **não verificado** em aparelho nosso).
- Subir e descer a resolução pelos quadros por segundo pode entrar num vai e vem (cai, sobe, cai de novo); o conselho
  é só descer, nunca voltar a subir
  ([fórum do Three.js](https://discourse.threejs.org/t/changing-pixelratio-based-on-fps-good-or-bad-idea/34563)).
- No Safari do iPhone, a inclinação (`DeviceOrientationEvent`) só chega depois de a pessoa tocar num botão e aceitar
  a licença (`requestPermission`, desde o iOS 13;
  [MDN](https://developer.mozilla.org/en-US/docs/Web/API/DeviceOrientationEvent)). O som (`AudioContext`) só toca
  depois de um toque ([MDN, `AudioContext.resume`](https://developer.mozilla.org/en-US/docs/Web/API/AudioContext/resume)).
- O "Reduzir movimento" do aparelho chega ao site pelo `prefers-reduced-motion`
  ([MDN](https://developer.mozilla.org/en-US/docs/Web/CSS/@media/prefers-reduced-motion)); o "Economia de dados",
  pelo `navigator.connection.saveData` (não existe no Safari).
- No modo de Pouca Energia, o iPhone limita a animação a 30 quadros por segundo (**não verificado** em fonte oficial;
  relato comum de quem faz WebGL). Por isso o Pulso só vai à versão leve abaixo de 25.
- O Three.js 0.187.0 (a versão do npm em 09/12/2026) tem 2,1 MB; montado só com as peças que o site usa, cai para 535 KB
  (133 KB comprimido). O GSAP 3.15.1 (a versão do npm na mesma data) é gratuito pela "Standard no-charge license", que não é MIT
  ([licença](https://gsap.com/standard-license)).

**Opinião:**

- Para o efeito do Pulso, a rolagem só precisa de um número (onde a pessoa está); a conta cabe em poucas linhas, sem o
  GSAP nem o Lenis. Menos peso e nenhuma licença a mais. Sem o Lenis, a rolagem do iPhone continua a nativa, que é a
  que a pessoa conhece.
- Partículas calculadas no shader (a posição sai de uma semente e do tempo), sem modelo glTF, sem luz, sem
  pós-processamento: o custo é baixo e o desenho não depende de arquivo pesado.

## 3. O conceito escolhido: o Pulso

"Toada" é ritmo e cadência. A página inteira é **uma batida** que vai do repouso ao esforço e volta, como um treino:
60 por minuto no começo, acelera com a rolagem até ~158 na parte da Dani, **pausa** na parte "O que o Toada não é" (a
Dani pausa as metas nos sinais de atenção) e recupera até o repouso na chamada final. O objeto é um só, o "o" do
logotipo feito de partículas, que vira onda, túnel e esfera conforme a parte. O toque na tela marca o ritmo (três
toques e o anel bate no ritmo da pessoa), o dedo abre uma onda, a inclinação do celular move a cena e o som (a batida
e um fundo que abre com o esforço) nasce desligado. O detalhe está no [site.md](../fluxo/site.md), seção "O Pulso".

Por que este e não outro (opinião): é o nome do app virando imagem, cabe em um objeto só, conversa com o que o app faz
(treino, esforço, descanso) sem prometer resultado e sem mostrar corpo, e o número na tela é **o ritmo da página**,
nunca um dado da pessoa (o rodapé diz isso).

## Questões abertas para o Jean

- Q-295 (a chamada única): ver [questoes-abertas.md](../questoes-abertas.md).
