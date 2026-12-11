# O site de apresentação: a árvore e os toques

Escrito em 06/12/2026 (DEC-151). Sem visual (ver [LEIA-ME.md](LEIA-ME.md)). O site público do Toada, na raiz do
repositório `toada`: diz o que o Toada é, para quem, como funciona e por quê, com os limites ditos, e leva a uma ação
só, **"Pedir para entrar"** (o pedido de acesso de [acesso.md](acesso.md), DEC-150). Sem preço. A pesquisa (com as
fontes e as datas) está em [site.md](../pesquisa/site.md); o conteúdo de cada parte da página inicial segue a seção 5
dela, e o que o texto pode e não pode dizer, a seção 4.

O site e o app convivem no mesmo repositório sem se misturar: o site fica na raiz (`index.html`, `pedir/`, `guias/`,
`privacidade/`), o app em `app/` e o protótipo em `prototipo/`, os dois com `noindex` (o app até o PR 20, DEC-132).

## Quem usa e o que precisa resolver

| Quem | O que precisa | Onde é o lugar natural |
| --- | --- | --- |
| Quem ouviu falar do Toada (14 anos ou mais) | Entender em poucos segundos o que o Toada é, se serve para ela e o que acontece com os dados; pedir para entrar sem criar conta | A página inicial e o pedido |
| Quem chegou por uma busca ou um assistente de IA | A resposta da pergunta que fez (um guia) e, se quiser, pedir para entrar | Um guia, com "Pedir para entrar" no fim |
| Quem tem de 14 a 17 anos (ou o responsável) | Saber o que muda para essa idade antes de pedir | A parte "De 14 a 17 anos" da página inicial e a pergunta frequente |
| Quem já foi aceito ou já tem conta | Abrir o app | "Entrar no app", discreto, no topo |
| Os buscadores e os assistentes de IA | Ler o que o Toada é, as perguntas e os guias | O texto da página, os dados estruturados, o `sitemap.xml` e o `robots.txt` |

## A árvore do site

```mermaid
flowchart TD
    SI1["Início<br/>'Pedir para entrar'"] --> SI2["Pedir para entrar<br/>(o e-mail e 'Tenho 14 anos ou mais')"]
    SI2 --> SI3["Pedido enviado<br/>'Mandamos um e-mail para confirmar o pedido'"]
    SI3 -.->|"o e-mail, fora do site"| SI4["Confirmar o pedido<br/>(a página do link do e-mail)"]
    SI4 --> SI5["Pedido confirmado"]
    SI1 --> SI6["Guias"] --> SI7["Um guia<br/>'Pedir para entrar' no fim"]
    SI7 --> SI2
    SI1 --> SI8["Política de Privacidade"]
    SI1 -.->|"'Entrar no app'"| APP["App (app/)"]
```

| Código | Página | Endereço | Ação principal |
| --- | --- | --- | --- |
| SI1 | Início | `/` | "Pedir para entrar" |
| SI2 | Pedir para entrar | `/pedir/` | "Pedir para entrar" |
| SI3 | Pedido enviado | `/pedir/` (a mesma página, depois de mandar) | nenhuma ("Não chegou? Mandar de novo" e "Trocar o e-mail" são secundárias) |
| SI4 | Confirmar o pedido | `/pedir/confirmar/` (o link do e-mail traz o código depois do `#`) | "Confirmar o pedido" |
| SI5 | Pedido confirmado | `/pedir/confirmar/` (a mesma página, depois de confirmar) | nenhuma |
| SI6 | Guias | `/guias/` | nenhuma (a lista dos guias) |
| SI7 | Um guia | `/guias/<assunto>/` | "Pedir para entrar" (no fim) |
| SI8 | Política de Privacidade | `/privacidade/` | nenhuma |

**Por que o pedido é uma página própria (SI2) e não um formulário no meio da página inicial:** uma ação principal por
tela; o pedido tem o aviso do que acontece com o e-mail, que precisa de espaço; e todos os botões "Pedir para entrar"
(no topo, no fim da página inicial e no fim de cada guia) levam ao mesmo lugar.

**O código do link fica depois do `#`** (`/pedir/confirmar/#codigo`): a parte depois do `#` não vai ao servidor do
GitHub Pages nem fica nos registros dele; só a página lê e manda ao workflow 16 quando a pessoa toca em "Confirmar o
pedido".

## A página inicial (SI1), em ordem

A ordem é a da pesquisa ([site.md](../pesquisa/site.md), seção 5.1): o que é, para quem, como funciona, a Dani, o que
o Toada não é, de 14 a 17 anos, os dados, por que só por convite, as perguntas frequentes e a chamada final.

| # | Parte | O que diz | Ação |
| --- | --- | --- | --- |
| 1 | Topo | O nome e "Entrar no app" | "Entrar no app" (secundária) |
| 2 | O que é | Uma frase: o app de treino, comida, água e descanso, com a Dani, uma IA que conhece você e traz o que importa hoje. Embaixo: gratuito, só por convite, a partir de 14 anos | **"Pedir para entrar"** |
| 3 | Para quem é | Quem quer evoluir na academia: começar, voltar, ganhar massa, perder gordura ou ser mais saudável; musculação, corrida, caminhada, bike ou tudo junto | — |
| 4 | Como funciona | Quatro passos: o começo de uns 2 minutos; o Hoje diz o que fazer; registrar sem trabalho (foto do prato, código de barras, água em um toque, o treino em poucos toques); a evolução aparece | — |
| 5 | A Dani | O que ela faz (sugere, estima, ajusta o dia, puxa conversa quando a pessoa some, sem cobrança) e como fala (sem culpa); cada número diz de onde veio e pode ser corrigido | — |
| 5a | Por dentro (DEC-296) | Como o Toada funciona por dentro, para quem não é técnico: o motor calcula as metas por fórmulas estudadas, a mesma conta no app e no servidor; a Dani conversa, mas o número da proposta sai da conta do servidor, um passo por vez e dentro dos limites, e a pessoa aceita ou recusa; a segurança roda sem IA e, diante de um sinal de risco, troca a resposta da IA por um texto escrito antes e para o que o sinal pede (o treino, o déficit ou as propostas); o servidor e o banco ficam no Brasil, e a IA de fora só com a autorização da pessoa | — |
| 5b | A pesquisa (DEC-295, DEC-296) | Quantas fontes o Toada usou (o número do [fontes.md](../pesquisa/fontes.md)), por área, e as mais fortes, com o nome, o ano e o link; que os protocolos ainda esperam a assinatura do CRN e do CREF (Q-155) | Abrir uma fonte (o link sai do site) |
| 6 | O que o Toada não é | Não é nutricionista nem profissional de educação física; não promete resultado; estima e sugere; nos sinais de atenção, a Dani pausa as metas e indica um profissional; a frase fixa de [regulacao.md](../pesquisa/regulacao.md) | — |
| 7 | De 14 a 17 anos | O modo próprio: sem meta de perder peso nem déficit, sem fotos do corpo, mais protegido, com um responsável que vê só o que é dele | — |
| 8 | Seus dados | Dado de saúde é sensível; o Toada pede só o que usa e diz para quê; você vê, corrige, baixa e apaga; o que vai à IA; sem venda de dado nem publicidade | "Política de Privacidade" (link) |
| 9 | Por que só por convite | O Toada é para um grupo pequeno, por convite, para acompanhar bem cada pessoa (DEC-205). Gratuito | — |
| 10 | Perguntas frequentes | As 10 da pesquisa, cada resposta já na primeira frase; abrir uma não leva a outra página | Abrir a pergunta (1 toque cada) |
| 11 | Chamada final | "Pedir para entrar" e o que acontece depois do pedido | **"Pedir para entrar"** (a mesma ação do topo) |
| 12 | Rodapé | Guias, Política de Privacidade, o contato de privacidade (`privacidade@duartecavalheiro.com`, DEC-159) e a frase de que o Toada não substitui profissionais | — |

As telas do app mostradas no site usam os dados inventados de sempre (a Ana), sem foto de corpo, sem "antes e depois" e
sem número de quilos (DEC-011, [regulacao.md](../pesquisa/regulacao.md)).

## Os toques

| Caminho | Toques | Como |
| --- | --- | --- |
| Do Início ao pedido enviado | 4 | "Pedir para entrar"; o e-mail; "Tenho 14 anos ou mais"; "Pedir para entrar" |
| Do Início ao pedido confirmado | 6 | os 4 acima; o link no e-mail; "Confirmar o pedido" na página (jornada 11 de [jornadas.md](jornadas.md)) |
| De um guia ao pedido enviado | 4 | "Pedir para entrar" no fim do guia e os 3 do pedido |
| Do Início a um guia | 2 | "Guias" no rodapé; o guia |
| Do Início a uma resposta frequente | 1 | abrir a pergunta |
| Do Início a uma fonte da pesquisa | 1 | o link da fonte, na parte "A pesquisa" (abre o artigo, fora do site) |
| Do Início ao app (quem já tem conta) | 1 | "Entrar no app" |

## O Pulso: a página inicial como uma batida (DEC-290)

A página inicial conta as mesmas partes, na mesma ordem e com o mesmo texto da tabela acima (o topo e o rodapé
ficam como são; as do meio viram cenas, numeradas em ordem; "A pesquisa" ocupa duas); o Pulso só muda **como** elas aparecem (DEC-039: o design decide o como, nunca o quê). "Toada" é ritmo: cada parte é uma cena com uma
**fase** (o ritmo da página) e uma **forma** do mesmo objeto, o "o" do logotipo feito de partículas.

| # | Parte | Fase (por minuto) | Forma | Por quê |
| --- | --- | --- | --- | --- |
| 2 | O que é | Repouso (60) | o anel | o começo, calmo; o "o" do Toada |
| 3 | Para quem é | Aquecimento (~86) | a onda | o corpo começa a se mexer |
| 4 | Como funciona | Ritmo (120) | a onda | os quatro passos, no compasso |
| 5 | A Dani | Esforço (~158) | o túnel | o ponto mais forte da página |
| 5a | Por dentro | Esforço | o túnel | dentro do túnel: a parte de dentro do app, logo depois da Dani |
| 5b | A pesquisa: o número e as áreas | Ritmo (120) | a esfera com uma partícula acesa por fonte (DEC-296) | as fontes juntas, uma a uma |
| 5b | A pesquisa: as principais fontes | Ritmo | a mesma esfera | a lista, com o link de cada uma |
| 6 | O que o Toada não é | Pausa (~64) | o anel | nos sinais de atenção, a Dani pausa as metas: a página pausa junto |
| 7 | De 14 a 17 anos | Recuperação (~73) | a esfera | mais protegido |
| 8 | Seus dados | Recuperação | a esfera | fechado, guardado |
| 9 | Por que só por convite | Recuperação | o anel com poucas partículas acesas | o grupo pequeno |
| 10 | Perguntas frequentes | Repouso | a onda calma | — |
| 11 | Chamada final | Repouso | o anel | volta ao começo, com a mesma ação |

**O que a pessoa pode fazer, além de ler** (nada disso é obrigatório e nada leva a outra página):

| Gesto | O que acontece | Toques |
| --- | --- | --- |
| Rolar | O ritmo e a forma mudam com a parte que está no meio da tela | — |
| Tocar na tela, fora de um botão ou link | Uma onda sai do ponto tocado; três toques seguidos ou mais e o anel passa a bater no ritmo da pessoa por 8 segundos ("no seu ritmo") | 1 por toque |
| "Som desligado" / "Som ligado" (embaixo) | Liga a batida (dois toques graves) e um fundo que abre com o esforço; nasce desligado | 1 |
| "Inclinar" (só no celular) | A cena acompanha a inclinação do aparelho; o iPhone pede licença uma vez | 1 (mais o "Permitir" do iPhone) |
| Mover o mouse (computador) | As partículas se afastam do ponteiro | — |

- **A leitura do ritmo** fica embaixo, o tempo todo: o número, "batidas da página" e o nome da fase. É **o ritmo da
  página**, nunca um dado da pessoa: o leitor de tela ouve "O ritmo da página, não uma medição sua", e o rodapé diz
  "O ritmo da página é só o desenho do site: não mede nada de você."
- **Os toques não mudam:** "Pedir para entrar" continua a 1 toque do início, no começo (a parte 2) e no fim (a
  chamada única, DEC-293 e DEC-294), e "Entrar no app" continua discreto no topo.
- **Dois modos** (DEC-291): o **leve** é o padrão (sem JavaScript também): o anel desenhado, respirando devagar, e as
  partes com a altura do texto. O **3D** entra por cima só no aparelho que aguenta; fica no leve com "Reduzir
  movimento" (aí o anel também fica parado), "Economia de dados", aparelho com menos de 4 núcleos ou de 4 GB, sem
  WebGL, ou quando o 3D não passa de 25 quadros por segundo (antes disso, ele desenha menos partículas e com menos
  resolução). O som e a inclinação só existem no 3D. O ritmo marcado pelo toque nunca passa de 160 por minuto. Para
  as capturas e os testes, `?leve` e `?3d` no endereço forçam um modo (o `?3d` passa por cima das conferências).
- **Sempre no escuro** (DEC-292): a página inicial fica no tema escuro dos tokens, em qualquer aparelho; as outras
  páginas do site seguem o aparelho.

## Os estados

| Página | Normal | Vazio | Erro | 14 a 17 |
| --- | --- | --- | --- | --- |
| SI2 Pedir para entrar | O e-mail, a caixa, o aviso do e-mail e "Pedir para entrar" | "Pedir para entrar" desligado até o e-mail e a caixa | E-mail inválido; sem a caixa: "O Toada é a partir de 14 anos." (nada é mandado); limite da rede (DEC-129) (a resposta sai antes do e-mail: se ele não sai, a falha vai ao administrador e a pessoa usa "Mandar de novo" em SI3) | O mesmo pedido; a frase do modo de 14 a 17 junto da caixa |
| SI3 Pedido enviado | "Mandamos um e-mail para confirmar o pedido.", com o e-mail escrito | — | "Mandar de novo" no limite (até 5 por hora) | — |
| SI4 Confirmar o pedido | "Falta só um toque: confirme o seu pedido" (DEC-171), o e-mail escrito (o servidor devolve só o e-mail escondido), o porquê em uma frase e "Confirmar o pedido" | Sem código no endereço: "Este link não está completo. Peça para entrar de novo." | Link vencido (24 horas): "Este link venceu. Peça para entrar de novo." | — |
| SI5 Pedido confirmado | "Pedido confirmado. Você recebe um e-mail quando ele for aceito." Sem prazo (DEC-155) | — | — | — |
| SI6 Guias | A lista dos guias publicados | "Os guias chegam em breve." (sem guia publicado) | — | — |

O servidor fora do ar (o workflow 16 não responde) mostra "Não deu para mandar agora. Tente de novo em alguns
minutos." em SI2 e SI4, e o pedido fica como estava.

## Sem JavaScript onde não precisa

- A página inicial, os guias e a Política funcionam sem JavaScript (as perguntas abrem com o recurso do próprio
  navegador). Na página inicial, o JavaScript só acrescenta o Pulso (o 3D, o número do ritmo, o som e a inclinação,
  DEC-290); sem ele, fica a versão leve, com todo o texto.
- Só o pedido (SI2 a SI5) usa JavaScript, para mandar ao workflow 16 e mostrar a resposta na mesma página. O endereço
  do servidor não fica escrito no repositório (DEC-128): a Action "Publicar o site" grava, como no app.
- Sem medição de visitas (DEC-155) e sem nada guardado no navegador.

## O que os buscadores leem

- **Sem domínio próprio, de vez (DEC-154, DEC-203):** o site fica em `blushingmoonlight.github.io/toada/`, onde o
  `robots.txt` do repositório não vale (os robôs só leem o da raiz do endereço). Valem a meta `robots` de cada página
  e o `sitemap.xml` entregue pelo Search Console (propriedade de prefixo de endereço). O `robots.txt`, com os robôs de
  IA liberados e só o Bytespider barrado (DEC-155), fica só como registro: não há dia do domínio (DEC-203). O site
  continua aberto aos buscadores, com o Toada só para os amigos do Jean (DEC-205): o "Pedir para entrar" já filtra
  quem entra.
- `sitemap.xml` com o `lastmod`
  de cada página publicada, e o JSON-LD da página inicial: `Organization`, `WebSite`, `SoftwareApplication` (sem
  preço nem nota inventada) e `FAQPage` (as mesmas perguntas visíveis da parte 10).
- Os guias: a fonte em Markdown, montados por script, sem JavaScript; o rascunho com `noindex` e fora do sitemap até
  publicar; um PR por guia; cada guia com autoria, data de revisão e fontes, assinado por "Equipe Toada" (DEC-155). A lista possível está na seção 5.2
  da pesquisa.
- `app/` e `prototipo/` continuam com `noindex` e fora do sitemap. A página do link do e-mail
  (`/pedir/confirmar/`) também: ela só serve a quem chega pelo e-mail.

## O protótipo, para o Jean aprovar

No `toada`, em `prototipo/site/` (com `noindex`), com as capturas em [telas.md](../design/telas.md), na seção do site.

## Ordem de implementação

1. Este fluxo e o protótipo em `prototipo/site/` (com `noindex`), aprovado pelo Jean em 06/12/2026 (DEC-152).
2. **Feito (06/12/2026):** o site de verdade na raiz do `toada` (SI1 a SI6 e SI8, o `robots.txt`, o `sitemap.xml` e o
   JSON-LD), com o pedido ligado ao workflow 16 (`assets/site/pedido.js`, com o endereço do `assets/config.js` que a
   Action "Publicar o site" grava). Os Guias (SI6) saíram no estado vazio. O `verificar_design.mjs` passou a conferir
   as páginas do site (as mesmas regras das telas) e a regra 12: o `noindex` do app e do protótipo, o `sitemap.xml` e o
   `lastmod` de cada página, o `FAQPage` igual às perguntas visíveis e o `robots.txt`.
3. Os guias (SI7), um PR por guia; os guias 5, 6 e 9 depois da leitura jurídica do Jean (DEC-036).
3a. **Feito (09/12/2026):** o Pulso na página inicial (DEC-290 a DEC-293): o 3D, as cenas, os gestos, a versão leve,
   com a pesquisa em [site-3d.md](../pesquisa/site-3d.md).
3b. **Feito (09/12/2026):** "Por dentro" e "A pesquisa" na página inicial (DEC-295, DEC-296), com as fontes contadas
   pelo `scripts/contar_fontes.mjs` ([fontes.md](../pesquisa/fontes.md)).
4. **Feito (06/12/2026):** a Política de Privacidade com o pedido de acesso e o tempo de uso
   ([politica.md](../juridico/politica.md)), aprovada pelo Jean com a base legal do tempo de uso e o contato de
   privacidade ajustados (DEC-152, DEC-159), na página `privacidade/`; a versão 2026-12-v2 trouxe a seção da Dani,
   uma IA de fora do Brasil (DEC-167, DEC-168); a 2026-12-v3, o prazo do provedor (até 30 dias), o "sem treino por
   padrão" e a autorização própria como a única base da transferência, sem prometer retenção zero (DEC-172); e a
   2026-12-v4, de 09/12/2026, a Dani como uma IA da Anthropic, com o prazo e o que ela guarda mais (DEC-186); e a
   2026-12-v5, também de 09/12/2026, "Quem cuida dos seus dados", com o controlador e o encarregado como "Admin" e o
   contato de privacidade (DEC-204), e o que o responsável de 14 a 17 vê, com os exames (DEC-200, DEC-206); e a
   2026-12-v6, também de 09/12/2026, a troca do responsável pelo adolescente, a qualquer hora (DEC-208), e o exame de
   14 a 17 lido pela Anthropic como o de adulto, sem a Dani conversar sobre ele (DEC-209); e a 2026-12-v7, também de
   09/12/2026, a cidade para o clima do dia, com o Open-Meteo (DEC-252), aprovada pelo Jean como está; e a 2026-12-v8, de
   11/12/2026, os avisos no aparelho, com o serviço de push (DEC-212); e a 2026-12-v9, também de 11/12/2026, o "Trocar
   e-mail" do responsável aberto no app (DEC-213).

## Questões abertas para o Jean

- Q-296: publicar a lista inteira das fontes numa página do site, ou manter só as principais na página inicial (ver
  [questoes-abertas.md](../questoes-abertas.md)). A Q-295 virou a DEC-294: a chamada continua "Pedir para entrar".

As anteriores: as do site viraram as DEC-154 e DEC-155, e as do pedido, a DEC-153 (06/12/2026). A Q-270 (o site indexado)
virou a DEC-205 (09/12/2026).
