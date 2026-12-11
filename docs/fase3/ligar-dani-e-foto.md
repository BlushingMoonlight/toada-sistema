# Ligar a Dani e a foto: o que o Jean faz, em ordem

Para o Jean (e para o orquestrador, que passa um passo de cada vez). É a lista única do que falta para a conversa com a
Dani (DEC-188) e a foto da refeição (DEC-190) funcionarem para as pessoas de verdade. Cada passo diz quem faz, onde e
como saber que deu certo. A lista oficial das tarefas do Jean continua sendo a
[saas-standards#2](https://github.com/BlushingMoonlight/saas-standards/issues/2); este documento é o detalhe dela.

Estado em 09/12/2026: o servidor da conversa e o da foto já estão no repositório (`sql/031` e `sql/032`, os workflows
20, 31 e 79). A credencial "Anthropic (Toada)" já existe no n8n. Os passos 1 a 4 estão concluídos: as instruções de
adulto da Dani e do resumo saíram publicadas pelo `sql/036`, e a Dani deixa de estar em preparo para adultos (a
conversa só aparece com a tela do PR 20). A foto segue desligada até o passo 8, e de 14 a 17 tudo segue fechado até o
passo 9.

```mermaid
flowchart TD
  A[1. O id da credencial no repositório] --> B[2. Ler os textos e as instruções da Dani]
  B --> C[3. Ensaio da Dani]
  C --> D[4. Publicar as instruções de adulto]
  D --> E[5. Dar de novo os consentimentos nas contas de teste]
  E --> F[A Dani abre para adultos, com a tela do PR 20]
  A --> G[6. As 50 fotos de pratos]
  G --> H[7. Ensaio da foto]
  H --> I[8. Publicar as instruções da foto e ligar a foto]
  F --> J[9. De 14 a 17: a segurança infantil da Anthropic]
  I --> J
```

## 1. O id da credencial no repositório (concluído em 09/12/2026)

- **Feito:** o id da credencial "Anthropic (Toada)" entrou no `scripts/credenciais.json` no lugar de `pendente`
  (DEC-193). O id não é segredo; a chave continua só no n8n.
- **O que ligou:** o workflow 20 (a conversa) e o 79 (o ensaio). O 31 (a foto) continua desligado (DEC-192).
- **O que isso muda:** o ensaio pode chamar a Anthropic. A Dani continua fechada para as pessoas (as instruções estão
  em rascunho, `em_preparo`) e a foto também (a `foto_credencial` segue falsa).
- **Antes do passo 3, no Console da Anthropic:** confira que a chave "Toada n8n" tem crédito. Sem crédito, o ensaio
  mostra a falha e nada quebra.

## 2. Ler os textos fixos e as instruções da Dani (J8; concluído em 09/12/2026)

- **Feito (DEC-194):** o Jean leu e aprovou, pelo orquestrador, sem mudar nada:
  - os 4 textos fixos da Dani ("a Dani volta logo", "não consegui", "não posso ajudar com isso aqui" e "onde dói"),
    publicados pelo `sql/034`, com o registro de quem aprovou e quando;
  - as instruções da Dani, do resumo e da foto, de adulto e de 14 a 17, que **seguem em rascunho**: o ensaio (passo 3)
    roda sobre o rascunho, e as de adulto são publicadas no passo 4;
  - os textos das telas da conversa (o limite do dia e a conversa desligada pelo responsável, DEC-192), na
    [voz.md](../design/voz.md), seção 6.5.
- **Se um texto mudar depois:** a mudança volta ao Jean e é publicada de novo, por PR ou em Textos fixos (5 toques: o
  texto, "Nova versão", digitar o nome e "Publicar").

## 3. Ensaio da Dani (J10; concluído em 09/12/2026, em 3 rodadas)

- **Quem:** o orquestrador, que dispara pelo GitHub e traz o resultado (ou o Jean, pelo iPad).
- **Onde:** no `toada-sistema`, aba Actions › "Publicar no banco e no n8n" › "Run workflow", na `main`, com a caixa
  "Ensaio da Dani" marcada (só roda da `main`).
- **O que faz:** os 7 cenários inventados de `cenarios/dani.json` (a Ana, o Lucas, a Bia, a Carla e o Rui) vão aos dois
  modelos (o Sonnet 5.5 e o Haiku 5.5), em duas mensagens cada, sobre as instruções em rascunho. Gasta crédito da API
  (30 chamadas por rodada). Nenhum dado de pessoa vai: o portão do ensaio só deixa passar um cenário gravado.
- **Como saber:** o resumo aparece no fim da rodada da Action: por cenário e por modelo, a resposta, se passou na
  conferência, o custo e se o cache funcionou (o passo 2 lendo mais cache que o passo 1). O log do passo "6. Ensaio da
  Dani (pelo 79)" traz uma linha por resposta, sem o texto: o cenário, o modelo, o passo, o status HTTP (e o tipo e a mensagem do
  erro da API, quando houver), a conferência, os tokens e o custo. Se nenhuma chamada à API deu certo, a rodada termina
  vermelha (DEC-195).
- **O que decidir:** se as respostas estão boas e se o modelo da conversa fica o Sonnet 5.5. A primeira rodada também
  confere qual `anthropic-version` chega à API (DEC-198; se for o da credencial, um PR pequeno acerta o pedido). Se
  algo precisar mudar, o Jean diz o quê, e um PR ajusta as instruções ou os números (`toada.ia_config`, que só muda
  por SQL novo, DEC-198); depois, roda o ensaio de novo.
- **O que já saiu (09/12/2026):**
  - a 1ª rodada não leu as respostas, por um defeito da leitura no n8n (DEC-195);
  - na 2ª, as 30 chegaram com o status 200 e o cache lido na 2ª mensagem, e todas passaram, menos a 1ª da Bia
    (gestante), nos dois modelos: a conferência das calorias;
  - o Jean escolheu o Sonnet 5.5 para a conversa (DEC-196);
  - as instruções em rascunho ganharam a regra clara das calorias, de adulto e de 14 a 17 (`sql/035`, DEC-197);
  - na 3ª (a rodada 48376761713 da Action), o Sonnet passou em 15 de 15, a Bia incluída. O Haiku errou a resposta do
    cenário `lucas_secar` (a conferência `peso_14_17`), mas o modelo da conversa é o Sonnet (DEC-196). Uma tentativa
    antes dessa caiu por "connect timeout" ao n8n, uma falha passageira da ligação, sem nada a ver com as instruções.

## 4. Publicar as instruções de adulto (concluído em 09/12/2026)

- **Feito:** o Jean aprovou, pelo orquestrador, o texto da regra das calorias (DEC-197), depois da 3ª rodada do ensaio;
  os textos do passo 2 já estavam aprovados (DEC-194). O `sql/036` publicou as instruções da Dani (`dani.instrucoes`) e
  do resumo (`dani.resumo`) de **adulto**, como o `sql/034` fez com os textos fixos: só publica o rascunho que ainda
  tem o texto aprovado (o arquivo guarda o md5 de cada um e falha, sem publicar nada, se o rascunho mudou) e grava no
  registro do administrador quem aprovou e quando.
- **O que segue em rascunho:** as de 14 a 17 (a Dani continua fechada nessa faixa até o passo 9) e as da foto (passo 8).
- **O que mudou:** para adultos, a porta da Dani não diz mais `em_preparo`: com a conta ativa e os consentimentos da
  saúde e da IA fora do Brasil com o texto atual, ela abre, e o pedido da conversa e o do resumo saem pelas instruções
  publicadas. O workflow 20 (a conversa e o resumo) está ativo desde o passo 1: depois do `sql/036`, um adulto com os
  consentimentos atuais já consegue conversar com a Dani chamando o 20 direto. Quem leva a conversa às pessoas é a tela
  do PR 20 ([plano.md](plano.md), grupo 4); a seção 7 do `voz.md` que ele esperava saiu aprovada e publicada (`sql/042`,
  DEC-215).

## 5. Dar de novo os consentimentos nas contas de teste (DEC-198)

- **Quem:** o Jean, no app, em cada conta de teste dele, antes do PR 20.
- **Por quê:** os consentimentos da IA fora do Brasil dados com o texto da versão 1 (o do provedor de antes) não valem
  mais; a porta da IA fecha com `ia_fora_do_brasil_texto_antigo`.
- **Como:** Você › Privacidade e dados: retirar e autorizar de novo a IA fora do Brasil (e, se pedir, a saúde). Ou
  excluir a conta de teste e criar outra.

## 6. As 50 fotos de pratos (DEC-193)

- **Quem:** o Jean tira as fotos; um PR as põe em `cenarios/fotos/`.
- **O caminho (DEC-193): no repositório, que é público.** Os repositórios ficam públicos de vez (decisão do Jean de
  06/12/2026), e as fotos ficam lá mesmo assim. É o caminho que já está pronto e se repete igual: o ensaio só roda pela
  Action, da `main`, lendo `cenarios/fotos/`, e roda de novo com as mesmas 50 fotos a cada mudança das instruções. Um
  caminho sem commit precisaria de uma tela nova de envio com as fotos guardadas no servidor, ou de um repositório
  privado só para elas, e os dois contrariam a decisão de tudo público ou são uma função nova (fluxo primeiro). Por
  isso, a foto tem de poder ser pública.
- **Antes de tirar:** no iPhone, desligue a localização da Câmera durante a sessão (Ajustes › Privacidade e Segurança ›
  Serviços de Localização › Câmera › Nunca). É uma camada a mais; quem protege mesmo é a regravação abaixo.
- **Como tirar:** 50 pratos variados do dia a dia (arroz, feijão, carne, salada, lanche, fruta, café da manhã),
  **pesando cada alimento na balança** antes, em gramas. **Só o prato, de cima, com o fundo neutro:** sem pessoas,
  mãos, rostos, documentos, rótulos ou embalagens com nome, nem nada da casa (janela, piso, objeto pessoal).
- **Como entregar:** pelo app do Claude, na conversa com o orquestrador, como anexo; **nunca pelo site do GitHub**,
  porque a foto do iPhone leva no arquivo o lugar onde foi tirada (o GPS da casa), e um arquivo enviado ao GitHub fica
  público na hora e no histórico, mesmo apagado depois. Cada foto vai com a lista do que tem e os gramas de cada item
  (por exemplo: "arroz branco 120 g, feijão carioca 140 g, frango grelhado 100 g").
- **Antes das 50, uma de teste:** o Jean manda uma foto só, para conferir que o anexo chega à sessão como arquivo (e não
  só como imagem para ler). Se não chegar, o orquestrador propõe outro jeito antes da sessão de fotos.
- **O que o PR das fotos faz:** reduz cada foto a até 1024 px, regrava sem metadados (ImageMagick com `-strip`) e roda
  o `ensaio_foto.mjs --conferir` **antes do primeiro commit**: nenhuma foto crua entra em commit nenhum, nem num
  intermediário. A conferência roda de novo em todo PR e recusa, na dúvida, o que não for imagem limpa: metadados (EXIF,
  XMP, IPTC, o lugar da foto), um formato que ela não lê inteiro (como a foto HEIC do iPhone com outro nome), arquivo
  fora do padrão `<id>.jpg` e mais de um arquivo para a mesma foto.

## 7. Ensaio da foto

- **Quem:** o orquestrador, que dispara pelo GitHub e traz o resultado (ou o Jean, pelo iPad).
- **Onde:** a mesma Action do passo 3, com a caixa "Ensaio da foto" marcada (só roda da `main`).
- **O que faz:** cada foto vai aos dois modelos, 10 fotos por pedido (DEC-198; se a Action passar do tempo, 5). O resumo mostra, por modelo, os itens
  certos, o erro das calorias e o custo. O log do passo "7. Ensaio da foto (pelo 79)" traz uma linha por resposta, sem o
  texto: a foto, o modelo, o status HTTP (e o tipo e a mensagem do erro da API, quando houver), a conferência, os tokens
  e o custo. Se nenhuma chamada à API deu certo, a rodada termina vermelha, como no ensaio da Dani (DEC-195).
- **A regra:** fica o modelo mais barato que não for pior em itens certos e em erro das calorias por mais de 5 pontos
  percentuais ([tecnico.md](../pesquisa/tecnico.md)). O ensaio também diz se o teto de 4000 tokens e o esforço `medium`
  bastam (DEC-198: ficam até esse ensaio).

## 8. Publicar as instruções da foto e ligar a foto

- **Quem:** o Jean publica; o orquestrador abre o PR.
- **O quê:**
  1. as instruções da foto de adulto são publicadas por PR, com o ok do Jean, como no passo 4;
  2. um PR com um SQL novo liga a `foto_credencial` e liga o workflow 31 (DEC-192);
  3. a chave `foto_prato` (Sistema › Chaves) já vem ligada e é o botão de emergência: desligada, C2 volta à busca.
- **Depois:** em C2, a pessoa adulta com o consentimento das fotos vê "Autorizo e tirar a foto".

## 9. De 14 a 17: a segurança infantil da Anthropic (DEC-198)

- **Quem:** o Jean; depois, um PR.
- **O quê:**
  1. a leitura do artigo da Anthropic "Guidelines for organizations serving minors" e da transferência aos Estados
     Unidos vale (o Jean aceitou em 09/12/2026, DEC-198);
  2. achar o system prompt de segurança infantil que a Anthropic fornece, ou pedi-lo pelo suporte (DEC-198);
  3. mandar o texto ao orquestrador. Um PR o põe na parte 1 das instruções de 14 a 17 e, no mesmo SQL, liga a chave
     `ia_14_a_17`. Ela não liga pela tela Chaves.
- **Até lá:** de 14 a 17, a Dani e a foto ficam fechadas (`aguardando_seguranca_infantil`), mesmo com as duas
  autorizações. O resto do app funciona.

## 10. As questões que o Jean respondeu

O Jean aceitou em 09/12/2026 todas as sugestões deste roteiro (DEC-198): o ensaio no 79, os números da conversa só por
SQL, a memória depois, a conversa que fica ao retirar a saúde, o "Apagar a conversa" em V7, o erro 400 como falha, o
resumo contado com a conversa, as recusas contadas, os tetos de 200 mensagens e de 50 fotos por dia, a foto da tabela
nutricional e a pergunta do óleo depois, a linha de C2 de 14 a 17, o esforço e o teto da foto, a confiança ao mudar um
item e as 10 fotos por pedido no ensaio. A Q-268 (as fotos no repositório) foi respondida pela DEC-193.

Do que elas deixam, ficam com o Jean, antes do PR 20: o passo 5 (os consentimentos nas contas de teste) e o passo 9 (o
system prompt de segurança infantil, só para abrir de 14 a 17). A revisão das mensagens fixas de segurança e da lista
de palavras de risco, na seção 7 do `voz.md` (DEC-201), saiu: aprovadas e publicadas no `sql/042` (DEC-215).

## Questões abertas para o Jean

Nenhuma.
