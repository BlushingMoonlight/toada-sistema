# Decisões

Toda decisão do projeto, da mais nova para a mais antiga. O próximo número entra **no topo**. Decisão que muda outra
marca a antiga como "substituída por DEC-NNN". PRs e Issues citam o número.

Próximo número livre: **DEC-218**. (As DEC-250 a DEC-269 são da entrega 3, em paralelo; [fase3/plano.md](fase3/plano.md).)

## DEC-217 — "Apagar a conversa" em V7, com a confirmação de nível 2 e o teto do dia que não abre de novo

09/12/2026. Saiu no PR "Apagar a conversa" (V7; `toada-sistema`: `sql/046` e este registro; `toada`: a tela e as
capturas). Aplica a DEC-198 (a Q-255: "Apagar a conversa" no fim de V7, no PR da tela) e fecha o primeiro ponto que a
DEC-211 deixou de fora.

- **A tela (V7, "O que a Dani sabe"):** entra em Você, em "A Dani e o aparelho", como na prancheta. A `memoria` ainda
  não existe no servidor (DEC-198), então a tela mostra o vazio da prancheta e, no fim e separado, "Apagar a conversa".
  O "Apagar" de cada lembrança e o "Apagar tudo" entram com a memória.
- **O que sai e o que fica (DEC-198):** saem as mensagens, o resumo da conversa e as propostas da Dani; as metas ficam,
  e a meta que uma proposta já mudou continua como está. A conversa abre vazia. Nada mais muda: os alertas de segurança
  que a Dani abriu continuam (a trava que protege a pessoa, DEC-176). O banco já fazia isso (a `apagar_perfil` do
  `sql/031`, pelo workflow 11); o workflow 11 não muda.
- **A confirmação é de nível 2:** apagar não dá para desfazer, então o primeiro toque só diz o que sai e o que fica, e
  "Apagar a conversa", de novo, apaga, no próprio lugar, como "Apagar o histórico de peso" em V6. Toques: Você ›
  O que a Dani sabe (2), mais 2 para apagar.
- **O teto do dia não abre de novo:** o teto de mensagens por dia contava as mensagens de hoje da própria conversa, e
  apagar a conversa zerava a conta. Agora o `sql/046` guarda, antes de apagar, quantas mensagens de hoje saíram (só o
  número, em `conversa_apagada_dia`), e a porta da Dani soma as duas. Vale também para o "tudo". A linha de outro dia
  não conta e sai no próximo apagar; ela vai em "Baixar meus dados" e sai com a conta.
- **Os textos novos são provisórios (Q-301):** o vazio (a frase da prancheta e do `voz.md` prometia o que a Dani ainda
  não faz), a confirmação, o "Conversa apagada" e o erro.

## DEC-216 — O Hoje completo: o nome, o consumo e a água no 23, o "Entendi" da energia baixa e a falha da IA na ordem

09/12/2026. Saiu no PR "O Hoje completo" (`toada-sistema`: `sql/045`, os workflows 23 e 20 e este registro; `toada`: o
Hoje e as capturas). Responde a Q-279 com a sugestão dela, pedida pelo orquestrador, e fecha dois pontos que a DEC-211
deixou de fora. O fluxo não muda: o Hoje (H) segue a [árvore](fluxo/arvore.md), e a 9.6 do [ia.md](fluxo/ia.md) já
tinha o "Entendi".

- **O 23 manda tudo o que o Hoje mostra (Q-279):** a `toada.hoje` devolve o primeiro nome do passo 4 (o Hoje diz "Oi,
  Ana", como no `voz.md`; sem nome, "Hoje"), o que a pessoa comeu hoje (o mesmo total da Comida, pela mesma regra:
  de 14 a 17, na gestação e com transtorno alimentar, sem as calorias, o carboidrato, a gordura e a faixa, nem a chave),
  as refeições feitas, a água de hoje e se a foto do prato está aberta. Sem o consentimento de saúde, o consumo e a água
  vêm vazios. O Hoje deixa de chamar o workflow 30: uma chamada só ao abrir.
- **O "Entendi" da energia baixa (ia.md, 9.6):** a energia baixa é o alerta leve (DEC-176): sem telefone, com prazo, e
  só tira o déficit. "Entendi" (`POST /hoje/entendi`, a `toada.entender_alerta`) tira o aviso do Hoje, sem confirmação,
  porque nada se perde; o alerta continua valendo (sem déficit) e fica em V6, com "Já fui atendido", até sair pela
  pessoa, pela regra ou pelo prazo. Um alerta novo de energia baixa volta ao Hoje. Só a energia baixa tem o "Entendi";
  os outros alertas recusam (`so_atendido`). A data do "Entendi" fica no alerta (`entendido_em`) e vai em "Baixar meus
  dados".
- **A falha da IA na ordem certa (DEC-210):** a `toada.registrar_falha_ia` passa a gravar "a Dani volta logo" (ou "não
  consegui") só na última mensagem da pessoa ainda sem resposta, com a mesma trava da `toada.gravar_conversa`. Se a
  mensagem já tem resposta (dois pedidos ao mesmo tempo), volta a resposta gravada; se a pessoa já mandou outra depois
  (de outra aba ou de outro aparelho), nada se grava e volta `reenvio_antigo`, e o app oferece "Mandar de novo". O
  workflow 20 passa o `motivo` na resposta da falha. O uso e o aviso ao administrador ficam como antes.
- **A confirmar pelo Jean (Q-300):** se o "Entendi" vale até o alerta sair (como ficou) ou só até o dia seguinte.

## DEC-296 — Duas cenas novas na página inicial: "Por dentro" e "A pesquisa"

09/12/2026. Pedido do Jean, pelo orquestrador: o site fica como está (o desenho, as cenas e o conceito do Pulso,
DEC-290), e o conteúdo fica mais rico, com a pesquisa e a engenharia do app contadas para quem não é técnico. Saiu no
`toada-sistema` (o fluxo, [site.md](fluxo/site.md)) e no `toada` (a página inicial).

- **O que entra:** duas partes novas, depois de "A Dani" e antes de "O que o Toada não é": **"Por dentro"** (a fase do
  esforço, no túnel: o motor que calcula as metas por fórmulas estudadas, a Dani que conversa mas não dá o número
  da proposta, a segurança que roda sem IA e para o que um sinal de risco pede, e onde ficam os dados) e **"A pesquisa"** (a fase do
  ritmo, na esfera: o número de fontes da DEC-295, por área, e as fontes mais fortes, com o nome, o ano e o link).
- **Só o que existe:** cada frase sai do código ou dos documentos (o `app/motor.js` e a `toada.calcular_metas`,
  DEC-174; os passos da proposta, DEC-187; a segurança do workflow 21, `sql/024`; a Política, DEC-186), e cabe no
  [regulacao.md](pesquisa/regulacao.md): sem promessa de resultado, sem "substitui", sem "validado clinicamente". Os
  protocolos ainda esperam a assinatura do CRN e do CREF (Q-155), e a página diz isso.
- **As partículas como as fontes:** na cena "A pesquisa", o 3D acende exatamente uma partícula por fonte (as outras
  apagam), como o "grupo pequeno" da cena do convite. O número vem do próprio texto da página, num lugar só.
- **Os toques não mudam:** nada novo leva a outra página além dos links das fontes (que abrem o artigo); a ação
  principal continua uma só (DEC-294).

## DEC-295 — As fontes do Toada, contadas por script

09/12/2026. Pedido do Jean, pelo orquestrador: o site diz quantas fontes o Toada usou, com o número real.

- **Como conta:** o `scripts/contar_fontes.mjs` lê `docs/pesquisa/`, o `motor.md`, o `ia.md` e `conhecimento/` (os
  protocolos que o banco recebe pelo workflow 04; o `sql/` não cita link) e grava o
  [fontes.md](pesquisa/fontes.md), com o método, a tabela por área e a lista inteira. Uma fonte é um link único;
  os links do próprio Toada não contam; citação sem link também não. O número é o mínimo que dá para conferir.
- **Os números de 09/12/2026:** **910 fontes, sem repetir** (206 estudos, 115 diretrizes, normas e leis, e 589
  outras); **413 na ciência** (treino, nutrição e saúde); por área, 265 do treino e do corpo, 122 da nutrição, 55 da
  saúde, dos exames e da segurança, 65 da regulação e da privacidade, 337 do design e do produto e 128 da técnica (uma
  fonte em duas áreas conta nas duas).
- **O site cita só esses números.** Mudou a pesquisa: `node scripts/contar_fontes.mjs --gravar`, e o número do site
  muda no mesmo par de PRs. O `--conferir` acusa o `fontes.md` velho e, com o `toada` ao lado, o número do site
  diferente do contado.

## DEC-294 — A Q-295 respondida: a chamada continua "Pedir para entrar"

09/12/2026. Resposta do Jean, pelo orquestrador, à Q-295. Confirma a DEC-293: a ação principal da página inicial
continua **"Pedir para entrar"**, no começo e no fim, e "Entrar no app" continua discreto no topo. Nada muda no fluxo
nem no site.

## DEC-215 — A seção 7 do voz.md aprovada e publicada, com as palavras novas das listas de risco

09/12/2026. Saiu no PR da publicação da segurança, no `toada-sistema` (`sql/042`). Aplica a DEC-201. Decisão do Jean,
pelo orquestrador: "o Jean aprovou a seção 7 do voz.md (DEC-201)", com as mensagens 7.2 a 7.15 como estão e as listas
de palavras de risco com palavras novas.

- **As mensagens:** a 7.2 a 7.15 saem publicadas com o texto do `voz.md` (a 7.1 já estava, DEC-071), conferidas palavra
  por palavra; o registro do administrador guarda o Jean e a data. A conferência de segurança (o 21) e o Hoje passam a
  mandar a publicada, sem `rascunho: true` por elas.
- **As listas:** as 9 saem publicadas. Palavras novas: em `risco.sofrimento`, "quero morrer", "acabar com tudo", "não
  aguento mais" e "me cortar"; em `risco.transtorno_alimentar`, "provocar vômito", "comer escondido" e "compulsão".
- **Os padrões** (a lista casa com o começo de uma palavra, sem acento; o `*` vale uma ou duas palavras; não há fim de
  mensagem nem exclusão): "não aguento mais" entra só como "não aguento mais viver", "não aguento mais * viver", "não
  aguento mais * vida", "não aguento mais * vivo", "não aguento mais existir", "não aguento mais sofrer", "não aguento
  mais isso tudo" e "não aguento mais tudo isso", para não disparar com "não aguento mais esse agachamento" nem com
  "não aguento mais nadar" (o "não aguento mais" sozinho fica com o sinal da Dani); "me cortar" entra como está;
  "provocar vômito" e "comer escondido" ganham "provocar * vômito", "provoquei vômito", "comer * escondido", "comi
  escondido" e "comi * escondido".
- **A confirmar pelo Jean (Q-274):** "quero morrer", "acabar com tudo" e "compulsão" (com "compulsões") entram como
  estão, por serem os mais protetivos, mas disparam com fala de treino ("depois desse treino de perna eu quero morrer",
  "compulsão por treinar"). O custo de um alarme à toa: o alerta de sofrimento bloqueia o treino, tira as calorias e o
  déficit e pausa as propostas da Dani, até a pessoa encerrar; o de transtorno alimentar tira as metas de calorias e o
  total do dia e o déficit e manda a 7.4.
- **Onde:** `voz.md` (seção 7, sem as marcas de rascunho, e a 7.16 com as listas), `plano.md` (a trava 4 da seção 6,
  concluída) e `ligar-dani-e-foto.md`. O advogado confere na revisão geral (Q-006).

## DEC-213 — O "Trocar e-mail" do responsável abre no app, com a troca que espera a pessoa nova confirmar

09/12/2026. Saiu no PR do "Trocar e-mail", no `toada-sistema` (`sql/044`, workflow 15) e no `toada` (V12 e a
Política 2026-12-v9). Aplica a DEC-208, que o Jean decidiu ("o adolescente pode trocar o e-mail do responsável a
qualquer hora, antes ou depois do vínculo confirmado"), sem decisão nova dele: o que este PR escolheu é como fazer.

- **Antes do vínculo confirmado:** como já era (DEC-137): o convite novo, com o código, substitui o que espera.
- **Depois:** a troca espera num vínculo próprio, no estado `trocando`, ao lado do confirmado (um por adolescente). O
  convite vai ao e-mail novo, a pessoa entra pelo código como num primeiro convite e vê o adolescente na área dela como
  um convite, sem os ajustes nem as permissões do responsável de antes; vê o estado da conta (`conta` e, com a exclusão
  em andamento, `apagar_em`), como no primeiro convite. Até ela confirmar (R1), o responsável de antes
  continua com tudo. "Reenviar convite" manda de novo ao e-mail novo; outro e-mail substitui a troca; o e-mail do
  responsável de agora é recusado (`ja_e_o_responsavel`).
- **Quando a troca vale:** na confirmação, o vínculo de antes é encerrado (o responsável de antes perde a área), os
  ajustes dele (a conversa, os avisos por dia e o limite diário) passam ao novo, e as autorizações que ele deu (a
  saúde e as fotos) ficam registradas como retiradas, com a versão `troca-de-responsavel`, antes das do novo. A IA fora
  do Brasil já é só do responsável do vínculo confirmado, desde a confirmação (DEC-179). O que o adolescente retirou
  continua retirado (DEC-145); o que o de antes deu e o novo não der fica fechado, e o novo pode dar depois em R3. A
  retirada vale para o último registro de responsável de cada tipo, mesmo com um registro do adolescente depois dele
  (as fotos que ele mesmo deu, por exemplo). Quando a última palavra é a retirada do próprio adolescente, nada é
  gravado: ela já fechou o que o responsável deu, e um registro depois dela tiraria dele o "só ele dá de novo".
- **O aviso ao e-mail antigo:** o workflow 15 manda o texto do `voz.md` (6.9) quando a troca vale, sem conteúdo de
  saúde, com o contato de privacidade; o e-mail antigo nunca volta ao app. Avisar já quando o convite sai fica em
  aberto (Q-298).
- **A exclusão em andamento:** nada muda (`exclusao_em_andamento`), e uma troca que esperava não confirma até a
  exclusão ser desfeita.
- **O vínculo de antes acaba enquanto a troca espera** (o responsável encerrou, saiu ou a conta foi apagada pela
  limpeza): a troca vira o convite de um primeiro responsável, para o mesmo e-mail; aos 18, acaba junto. A limpeza
  guarda quem espera uma troca como guarda quem espera um convite.
- **O limite:** 5 convites por dia por adolescente, somando o vínculo e a troca, e o limite da rede (DEC-137). A troca
  não vence sozinha, como o convite (Q-299).
- **As telas:** V12 mostra a troca que espera ("E-mail do novo responsável", com o e-mail escondido e a data, e a frase
  do `voz.md`), "Trocar e-mail" sempre que há convite ou vínculo, e "Reenviar convite" também com a troca esperando; a
  tela "Trocar e-mail" tem o campo "E-mail do novo responsável" e "Mandar convite" (3 toques de V12). As peças são as
  das pranchetas aprovadas (o "Trocar e-mail" do código de entrada e o campo do passo 17). Os textos que o `voz.md`
  não tinha entraram provisórios (Q-297).
- **Na Política:** a 2026-12-v9 tira o "Hoje: a troca do e-mail do responsável ainda não está aberta no app"; o resto
  do texto da v6 continua.

## DEC-212 — Os avisos no aparelho na entrega 1: a água, o "Avisos ligados" e a chave VAPID no banco

09/12/2026. Saiu nos PRs 25 e 26 da entrega 1 (o grupo 5 do `docs/fase3/plano.md`): o `sql/043` com os workflows 50
a 52 no `toada-sistema` e Você › Avisos (V8) com o service worker e a Política v8 no `toada`. Merge: primeiro o
`toada-sistema`, depois o `toada` (que vem depois do PR da Política v7, a da cidade). **A chave VAPID no banco** (o pedido era a credencial do n8n), confirmada pelo orquestrador em 09/12/2026.

- **A chave VAPID é sorteada no banco**, na aplicação do `sql/043` (`toada.vapid`, 32 bytes do `pgcrypto`), e nunca sai
  dele a não ser para o workflow 51 assinar; a pública é calculada pelo 51 na primeira rodada do 50 (até 15 minutos
  depois do Merge) e é a que o app usa. Por quê: o Code node, que assina e cifra pelo `crypto` do Node (DEC-108), não lê
  credencial do n8n, e as variáveis do n8n não estão no plano; é o mesmo caminho da RXSync. O Jean não grava nada.
  Muda a linha "Chaves só nas credenciais do n8n" do `arquitetura.md` só para a VAPID. Trocar a chave é um SQL novo
  que apaga a linha da `toada.vapid`: os aparelhos se inscrevem de novo ao abrir V8.
- **O Web Push cifrado:** o 51 manda o título e o texto cifrados (RFC 8291, aes128gcm) e assinados (VAPID, ES256), só
  aos serviços de push conhecidos (Apple, Google, Mozilla, Microsoft); 404 ou 410 apaga a inscrição. O texto do aviso
  não fica em lugar nenhum (o `avisos_enviados` guarda o tipo, o dia, o título e se chegou), e as execuções não guardam
  nada. As chaves ficam só em duas tabelas fechadas (sem acesso público, só o dono `toada_n8n`): a do servidor na
  `toada.vapid` e as de cada aparelho (o endereço, `p256dh` e `auth`) na `toada.inscricoes_push`; nenhuma vai aos meus
  dados, a log nem ao repositório.
- **O teto por rodada:** 300 aparelhos, o mesmo na `toada.avisos_agenda` (quem não cabe fica para a rodada seguinte,
  15 minutos depois, sem nada separado) e no nó "Mandar os avisos" do 51 (o que passar volta como "não tentado", e o
  banco tira o aviso para a rodada seguinte, sem virar "falhou" nem travar o "uma vez por dia").
- **Ligar é por aparelho, em V8:** acima do botão, o texto do consentimento, versão `avisos-v1` (voz.md, 6.10b: o
  endereço e as chaves guardados, o título e o texto cifrados pelo serviço de push, possivelmente fora do Brasil, e o
  registro por 90 dias); o servidor só aceita essa versão. "Ligar os avisos" pede a permissão do aparelho no mesmo
  toque, inscreve o aparelho, dá o consentimento `avisos` e manda na hora o "Avisos ligados" (voz.md, 6.9), que testa
  o caminho inteiro e não conta no limite; a tela diz "O primeiro está a caminho". "Desligar neste aparelho" apaga a
  inscrição. As inscrições da pessoa saem todas quando o consentimento `avisos` é retirado (em Privacidade e dados ou
  pelo responsável em R3, por um gatilho) e no "Sair de todos os aparelhos" (a `toada.sair` de novo no `sql/043`).
  De 14 a 17, com o "Nenhum" do responsável (R4), não liga nem manda o "Avisos ligados", e V8 diz por quê (texto
  provisório até o Jean revisar). No iPhone e no iPad, V8 explica a Tela de Início (iOS e iPadOS 16.4 ou mais novo) e, com a
  permissão negada, o caminho Ajustes › Notificações › Toada. Até 10 aparelhos por pessoa; sair da conta desfaz a
  inscrição deste aparelho.
- **Na entrega 1, o único gatilho é a água baixa** (a 9.06 veio da entrega 3): das 14h às 15h59, com menos de 35% da
  meta do dia, uma vez por dia, com o texto fixo do voz.md (o novo "Ainda não tem água registrada hoje" para quem não
  registrou nada), sem IA. O lembrete de treino espera o horário do treino (V5, entrega 2); o bom dia, o resumo, a
  pergunta do dia e o "quem some" entram com as entregas deles.
- **As regras de ia.md, seção 3, no banco:** silêncio das 21h às 8h para todos (DEC-062); até 2 por dia (a pessoa
  escolhe 1 ou 2); de 14 a 17, no máximo 1 e o menor com o do responsável (R4), nenhum antes do vínculo confirmado
  (DEC-035), nenhum sobre peso, corpo ou calorias e sem o bom dia. Um `avisos_dia` do responsável fora do esperado
  vale 1, o padrão protetor, sem derrubar a rodada.
- **A Política de Privacidade 2026-12-v8** (no `toada` e no `docs/juridico/politica.md`) ganha "Os avisos no
  aparelho": o que fica guardado, para onde vai, por quanto tempo, a base legal (a permissão) e o "Hoje:".
- **O que espera:** o "Como receber" (o e-mail como reserva) e o pedido no Hoje ("Posso te lembrar...", jornada 1,
  passo 7), que entra com o Hoje (PR 20) usando o mesmo `Toada.avisos.ligar`; a renovação da inscrição pelo próprio
  aparelho (`pushsubscriptionchange`): até lá, abrir V8 liga de novo. Os registros de envio saem em 90 dias e entram no
  "Baixar meus dados", sem o endereço nem as chaves do aparelho.
- **As capturas** de V8 (ligar, ligados, a Tela de Início no iPhone, negados, de 14 a 17, o "Nenhum" do responsável e
  sem o responsável), em
  390 e 820 px, claro e escuro, com o servidor simulado: `docs/design/capturas/app/voce/avisos-*.png`.

## DEC-211 — O Hoje real vira o Início, e a conversa com a Dani entra no app

09/12/2026. Saiu no PR 20 da entrega 1 (`toada`, com as capturas e este registro no `toada-sistema`). Aplica a DEC-164
(o PR 20 troca o Início e tira a tela "Sua conta foi criada"), a DEC-193 e o item 6 da seção 6 do
[plano da Fase 3](fase3/plano.md) (o `id_local` da conversa), a DEC-198 e a DEC-210 (o reenvio da conversa). A
trava da DEC-201 está cumprida: o Jean aprovou a seção 7 do `voz.md` em 09/12/2026, e a publicação dos textos, sem as
marcas de rascunho, é o `sql/042` (DEC-215); as telas mostram o texto que o servidor manda. O fluxo não muda: o Hoje (H) e a conversa (P)
seguem a [árvore](fluxo/arvore.md); o que fica de fora até o servidor ter está listado abaixo.

- **O Início é o Hoje** (`app/hoje/index.html`): a constante `T.INICIO` do `app.js` aponta para ele, a abertura com a
  sessão do aparelho abre direto nele, e a `app/pronta.html` saiu (DEC-164). A barra de seções das telas reais passa a
  ter Hoje, Comida e Você; Treino e Evolução entram com as entregas 2 e 4. A Comida e a Você ganham a entrada da conversa
  no alto, como nas pranchetas.
- **O que o Hoje mostra** vem do workflow 23 (o estado, o que espera a pessoa, a proposta da Dani, as metas e a porta da
  Dani) e, para o que a pessoa comeu e bebeu hoje, do 30, o mesmo da Comida, porque o 23 ainda devolve o consumo e a
  água vazios (Q-279). Uma coisa espera por vez: o alerta de segurança (com o encerrar de V6), a conta pausada, o responsável que falta ("Reenviar convite")
  ou a proposta ("Aplicar", "Agora não" e, depois de aplicar, "Desfazer" pela "Mudar meta"). Sem o treino de hoje (as
  entregas 2 e 3), a ação principal é "Registrar refeição", e o "+ água" registra o copo da pessoa (com a fila sem
  internet, como em C7). A mensagem da Dani para hoje fica vazia até a Q-226 (DEC-198); com a Dani fora do ar, aparece
  o texto fixo de que ela volta logo. De 14 a 17, na gestação e com transtorno alimentar, o lugar das calorias não
  aparece.
- **Com um alerta de segurança aberto, a ação principal é a mais segura:** o primeiro telefone do alerta ("Ligar para
  o 188" no sofrimento e no transtorno alimentar; "Ligar para o 192" na dor no peito, na rabdomiólise e no exame
  crítico); na energia baixa, que não tem telefone, não há ação principal. "Registrar refeição" nunca é a principal com
  um alerta aberto, e fica só como ação rápida. O vermelho segue só na dor no peito e na rabdomiólise (DEC-045). No
  sofrimento, o resto do Hoje pausa (a 7.5: sem metas, sem ações rápidas e sem a fala da Dani do dia); no transtorno alimentar, o alerta vem sem
  título, como fala da Dani, com "Continuar conversando", e as calorias e o total do dia somem (a 7.4).
- **A conversa** (`app/hoje/conversa.html`) lê o histórico e a porta pelo 20 e manda cada mensagem com o `id_local`; o
  "Tentar de novo" reenvia a mesma mensagem com o mesmo `id_local`, para o servidor não gravar duas vezes; o
  "Tentar de novo" só aparece quando a mensagem não saiu (sem rede ou erro do servidor), nunca depois da "volta logo"
  já gravada. Quando o 20 diz que o número já foi com outro texto ou que a mensagem já não é a última
  (`id_local_repetido`), ela vai sozinha como mensagem nova, com número novo, uma vez só. Quando a conversa já seguiu
  depois dela (`reenvio_antigo`, DEC-210), nada sai sozinho e não aparece erro: a pessoa escolhe "Mandar de novo", e
  ela vai como mensagem nova, com número novo. Uma mensagem por vez: com uma esperando a Dani ou o "Tentar de novo", o
  "Enviar" leva ao "Tentar de novo". Ao reabrir a tela, a que não saiu fica sempre, com o "Tentar de novo"; se o histórico
  parece já tê-la, só o balão dela não se desenha de novo (o mesmo `id_local` não grava em dobro). A mensagem
  que não saiu fica só naquela aba do aparelho até o "Tentar de novo". A porta fechada diz o motivo: o limite do dia e
  a conversa desligada pelo responsável (a mensagem ainda passa pela segurança, DEC-140); a Dani fora do ar ou ainda
  não publicada; de 14 a 17, a Dani fechada até a segurança infantil (DEC-198); e, sem a autorização da IA fora do
  Brasil ou com a da versão 1, "Autorizar", que leva a V10 e volta para a conversa (DEC-186).
- **Fica de fora até o servidor ter:** "Apagar a conversa" (em V7, num PR próprio), o registro de comida pela conversa
  e o resumo do dia, a pergunta do dia (Q-227, DEC-198), o treino de hoje (entregas 2 e 3) e as mensagens mais antigas
  que as últimas 50. Na energia baixa, falta o "Entendi" da 9.6 (do `ia.md`); até lá, o alerta tem só o
  "Já falei com um profissional". Os textos que faltavam no `voz.md` entraram provisórios (Q-278).

## DEC-210 — O "Tentar de novo" da conversa sem mensagem em dobro

09/12/2026. Saiu no PR do reenvio da conversa, no `toada-sistema` (`sql/041` e o workflow 20). Aplica o item 6 da
seção 6 do [plano.md](fase3/plano.md) e o último ponto da DEC-193.

- **O id_local na mensagem da pessoa:** o app manda em `POST /conversa` um `id_local` (um uuid do aparelho, com ou sem
  os hífens), o mesmo no "Tentar de novo", como nas refeições e na água (DEC-182). A coluna `id_local` de
  `toada.mensagens` é única por pessoa; o mesmo número de outra pessoa não colide.
- **No reenvio:** a mensagem já gravada é aproveitada: não se grava outra, não conta de novo no teto do dia
  (`mensagens_dia`, nem quando ela foi a última do dia) e a Dani a lê uma vez só. Se ela já tem resposta, o 20 devolve
  a resposta gravada (e a proposta que veio com ela, se ainda espera), sem a porta, a segurança nem a IA; senão, chama a
  IA de novo. O mesmo `id_local` com outro texto não é reenvio (`id_local_repetido`). Vale também para o texto fixo de
  segurança, que não sai em dobro.
- **Só a última mensagem da pessoa é respondida:** se a mensagem sem resposta já não é a última (a pessoa mandou
  outra depois), o reenvio não vai à IA e volta `{ ok: false, motivo: 'reenvio_antigo' }`, sem gravar nada; o app
  oferece mandar o texto como mensagem nova. A resposta da IA a uma mensagem que já não é a última também não é
  gravada (o uso fica anotado). Assim a resposta atrasada nunca entra depois da conversa nova nem conta como resposta
  da outra mensagem.
- **O que já está no histórico volta sem o portão:** o reenvio já respondido devolve a resposta gravada mesmo depois de
  a pessoa retirar o consentimento da IA (é o que ela já vê no histórico); a conta em exclusão não lê nada (`sem_conta`).
- **Sem id_local** (o app antigo), tudo segue como antes.
- **A resposta da falha conta como resposta:** se o servidor gravou "a Dani volta logo" e a resposta se perdeu na rede,
  o reenvio devolve essa mesma resposta; a pessoa manda de novo como mensagem nova.

## DEC-209 — O laudo de 14 a 17 vai à IA para ser lido, como o de adulto

09/12/2026. Saiu no PR das respostas do Jean de 09/12 (a terceira rodada), no `toada-sistema` e no `toada`. Decisão
do Jean, pelo orquestrador: "O laudo de 14 a 17 pode ir à IA, como o de adulto (decisão do Jean). Registre a DEC; a
faixa de 14 a 17 continua fechada até o trabalho de segurança para menores, então nada muda no ar agora. Ajuste a
Política se ela disser o contrário."

- **O que vale:** o exame que o responsável envia (R7) é lido como o de adulto, pelo workflow 65: do PDF, o texto sem
  IA de visão, e só as linhas de resultado vão à IA (sem o cabeçalho com nome, CPF e nascimento); da foto, só a tabela
  ([arquitetura.md](fluxo/arquitetura.md)). O responsável confere cada valor e confirma, e o arquivo é apagado
  (DEC-065), como no adulto.
- **Ler não é conversar:** a IA lê o laudo só para tirar os valores (marcador, valor, unidade, faixa), que a pessoa
  confere antes de qualquer número entrar. A Dani continua sem conversar sobre o exame de 14 a 17: os resultados não
  entram no contexto da conversa ([ia.md](fluxo/ia.md), seção 2), e os dois veem só os textos fixos por marcador, que
  não passam pela IA (DEC-069, DEC-206). Substitui em parte a DEC-064 (a Q-149, "A Dani não lê exame nessa faixa"):
  de 14 a 17, o laudo vai à IA só para ser lido, e a Dani continua sem conversar sobre o exame.
- **Nada muda no ar agora:** de 14 a 17, tudo o que vai à Anthropic passa pela mesma porta (`toada.pode_ir_a_ia`, com
  as duas autorizações da IA fora do Brasil, DEC-173), que fica fechada até a segurança infantil da Anthropic
  (DEC-198, a chave `ia_14_a_17`). O envio de exames é da entrega 4. Nenhum SQL nem workflow muda neste PR.
- **Na Política:** a 2026-12-v6 diz que o exame de 14 a 17 também vai à Anthropic para ser lido, como o de adulto, e
  que a Dani não conversa sobre ele.
- **No fluxo:** `dados.md` (seção 11), `motor.md` (exames), `arvore.md` (R7), `arquitetura.md` (exames) e
  `funcionalidades.md` (16.07) dizem o mesmo.

## DEC-208 — O adolescente troca o e-mail do responsável a qualquer hora

09/12/2026. Saiu no PR das respostas do Jean de 09/12 (a terceira rodada), no `toada-sistema` e no `toada`. Decisão
do Jean, pelo orquestrador: "DEC-207 muda: o adolescente pode trocar o e-mail do responsável a qualquer hora, antes ou
depois do vínculo confirmado (decisão do Jean; registre que ele escolheu a simplicidade sabendo que o adolescente pode
pôr um e-mail dele). Ajuste o fluxo, as telas e a Política no mesmo par."

- **O que o Jean decidiu:** o adolescente pode trocar o e-mail do responsável a qualquer hora, antes ou depois do
  vínculo confirmado. O Jean escolheu a simplicidade sabendo que o adolescente pode pôr um e-mail dele mesmo.
- **O efeito que o Jean aceitou, por extenso:** com um e-mail dele mesmo, o adolescente confirma como responsável e
  reabre o que o responsável anterior fechou: dá de novo a autorização dos dados de saúde que o anterior retirou,
  religa a conversa com a Dani que ele desligou, tira os limites (os avisos e o tempo de uso) e libera as fotos à IA; e
  os avisos de segurança passam a ir para o e-mail dele, não mais para o do adulto. O responsável de antes fica
  sabendo só pelo aviso ao e-mail antigo.
- **O desenho, onde fica:** o "Trocar e-mail" fica em V12, com o adolescente. É o mesmo risco da autodeclaração que a
  DEC-137 e a DEC-202 já aceitam no primeiro convite.
- **O desenho, antes do vínculo confirmado** (como a DEC-137 já permitia): o convite novo, com o código, vai ao e-mail
  novo e substitui o antigo, e o código do antigo deixa de valer.
- **O desenho, depois do vínculo confirmado** (o padrão de mercado que a DEC-207 trazia, agora com o adolescente):
  - o convite, com o código, vai ao e-mail novo, e a troca só vale quando a pessoa do e-mail novo confirma o vínculo
    (R1), como num primeiro convite. Até lá, o responsável de antes continua o responsável, com tudo o que deu e
    ajustou; um convite novo, para outro e-mail, substitui o que espera;
  - ao confirmar, a pessoa do e-mail novo passa a ser o responsável, e o de antes perde o acesso à área do responsável;
  - um aviso vai ao e-mail antigo quando a troca vale, sem conteúdo de saúde: diz que outro responsável confirmou o
    acompanhamento da conta, que ele não recebe mais os avisos de segurança e, se não reconhece a troca, que fale com o
    adolescente ou com o Toada pelo e-mail de privacidade (`voz.md`, 6.9). Em aberto, como desenho: avisar o e-mail
    antigo já quando o convite sai, para o adulto saber antes de a troca valer (fica para o Jean, no PR dos textos);
  - **as autorizações são do responsável** (DEC-145): as que o de antes deu deixam de valer na troca, e o novo dá as
    dele na confirmação (a de saúde, obrigatória para confirmar, DEC-091; a da IA fora do Brasil e a das fotos,
    opcionais). Enquanto o novo não dá uma autorização, vale o mais protetivo: o que ela abre fica fechado. Os ajustes
    que só deixam mais protegido (a conversa desligada, os avisos, o limite do tempo de uso) continuam como estavam,
    até o novo mudar em R3 e R4. O que o adolescente retirou continua retirado, e só ele libera (DEC-145);
  - os limites do convite (até 5 por dia por adolescente e o limite da rede, DEC-137) valem igual;
  - enquanto corre a exclusão da conta pedida pelo responsável (R5, DEC-140), não há "Trocar e-mail": a conta sendo
    excluída só mostra a data e o "Mandar o e-mail de novo", e o "Desfazer" é de quem pediu (DEC-141, DEC-142); trocar
    o responsável ali tiraria o "Desfazer" de quem o tem.
- **Toques:** de V12, 3, antes ou depois do vínculo confirmado ("Trocar e-mail", escrever o e-mail novo e "Mandar
  convite"; escrever conta 1 toque, DEC-089). O responsável não tem "Trocar e-mail" na área dele (o desenho).
- **Na Política:** a 2026-12-v6 diz que o adolescente pode trocar o responsável, como a troca vale e o aviso ao e-mail
  antigo, e que a troca ainda não está aberta no app.
- **No fluxo:** `arvore.md` (V12 e a área do responsável), `funcionalidades.md` (11.05; a 11.08 saiu) e o `voz.md`
  (V12 e o aviso ao e-mail antigo, em 6.9, rascunho para o Jean revisar). Os textos de V12, o SQL e o workflow 15
  entram num PR próprio, sobre uma cópia nova do n8n; até lá, a tela real de V12 segue só com "Reenviar convite".
- Substitui a DEC-207 por inteiro. Marca em parte a DEC-137 (o responsável confirmado não era trocado por outro
  convite), a DEC-138 e a DEC-200 (o "Trocar e-mail" só enquanto o convite espera).

## DEC-310 — Os testes de ponta a ponta da entrega de sexta

09/12/2026. Saiu no PR da sessão G (os testes), no `toada-sistema`. A entrega de sexta, 11/12, é feita em paralelo
pelas sessões A a F; a sessão G confere o todo.

- **O roteiro do Jean:** [`docs/testes/roteiro-sexta.md`](testes/roteiro-sexta.md), o caminho de um amigo do pedido
  no site até cada seção, no iPhone e no iPad, com o que deve aparecer em cada passo e a sessão que conserta. O Jean faz
  na quinta, 10/12, às 18h40.
- **As jornadas automáticas:** `testes/jornadas/jornadas.mjs` abre a página publicada em 390 px e 820 px, clica o
  Começo da Ana (32 anos) e do Lucas (15 anos) e passa por cada seção, e acusa erro de JavaScript, arquivo que não
  carrega, página que rola para o lado, tela sem título e mais de uma ação principal. **O servidor é simulado:** toda
  chamada a `/webhook/` é respondida pelo próprio teste, com dados inventados; o endereço da API vira um que não existe
  (`api.exemplo.test`), o service worker fica bloqueado e nenhuma outra chamada sai do site, então nada chega ao n8n
  nem ao banco, e nenhum e-mail sai. O que depende do servidor de verdade (o código no e-mail, a Dani, a foto) fica para o teste do Jean.
- **O WebKit (o motor do Safari)** roda na Action "Jornadas do app", com o Chromium ao lado: no PR que mexe nas
  jornadas e pelo "Run workflow", que o orquestrador dispara depois de cada Merge no `toada` até sexta. Sem rotina
  agendada (ADR 0016). Na quinta e na sexta, com "estrito": seção que falta na barra (Hoje, Treino, Evolução) é
  quebra, não nota.
- **O registro:** cada rodada entra em [`docs/testes/jornadas.md`](testes/jornadas.md), com o que passou e o que
  quebrou, por sessão. Conserto pequeno e óbvio é PR da sessão G; o resto vai ao orquestrador, que repassa.
## DEC-293 — A chamada única da página inicial continua "Pedir para entrar"

09/12/2026. Saiu no PR do Pulso (DEC-290), no `toada-sistema` e no `toada`. O pedido do orquestrador dizia "uma
chamada só (entrar no app)".

- **O que vale:** a ação principal da página inicial continua **"Pedir para entrar"** (DEC-151, DEC-150), no começo e
  no fim, porque é por ela que alguém de fora entra no app: o pedido é a porta (DEC-150) e o app abre pelo e-mail de
  aceite. "Entrar no app" continua discreto no topo, para quem já tem conta (site.md, parte 1). Trocar a chamada por
  "Entrar no app" mudaria o fluxo do site e do acesso, e fica como pergunta ao Jean (Q-295), sem mudar nada até ele
  responder.
- **No fluxo:** [site.md](fluxo/site.md), seção "O Pulso".

## DEC-292 — A página inicial sempre no escuro, com os tokens do Pulso

09/12/2026. Saiu no PR do Pulso (DEC-290), no `toada`.

- **O que vale:** a página inicial (`index.html`) fica sempre no tema escuro dos tokens (`data-tema="escuro"`),
  porque as partículas do 3D somam luz e só aparecem bem sobre o fundo escuro. As outras páginas do site (o pedido, os
  guias, a Política) e o app continuam seguindo o aparelho (DEC-044). O 3D também funciona no claro (as partículas
  pintam por cima em vez de somar), para o dia em que isso mudar.
- **Os tokens novos** (`assets/design/tokens.css`, a única fonte, DEC-039): o título e o número grandes do site
  (`--titulo-site`, `--numero-site`, com `clamp`, nunca abaixo do `--titulo-1`), a altura de linha e o espaço entre
  letras deles, e **o ritmo de cada fase** (`--pulso-repouso` a `--pulso-recuperacao`, a duração de uma batida, e
  `--pulso-respiracao`, a do anel da versão leve). O 3D, o som e o anel leem o ritmo daí; nenhum outro arquivo escreve
  um ritmo.
- **O contraste:** o texto fica sobre um véu do fundo (84% do `--cor-fundo`), para o contraste não depender do que o
  3D desenha atrás; os pares do `tokens.css` continuam os mesmos.

## DEC-291 — O 3D do site: o Three.js copiado e enxuto, sem GSAP, e a versão leve como padrão

09/12/2026. Saiu no PR do Pulso (DEC-290), no `toada`. A pesquisa está em [site-3d.md](pesquisa/site-3d.md).

- **O motor:** o Three.js 0.187.0 (MIT), montado só com as peças que o site usa (535 KB, 133 KB comprimido, em vez de
  2,1 MB), copiado em `assets/vendor/three/` com a licença e o passo a passo para trocar de versão. Sem CDN. **Sem
  GSAP e sem Lenis:** a rolagem só precisa de um número, e a conta fica no próprio `assets/site/pulso.js`; a rolagem
  do iPhone continua a nativa. Sem modelo glTF e sem pós-processamento: as partículas saem de uma semente e do tempo,
  no shader.
- **A versão leve é o padrão,** também sem JavaScript: o anel em SVG (respirando devagar, parado com "Reduzir
  movimento") e todo o texto. O 3D só entra por cima quando o aparelho aguenta, e cai para o leve com "Reduzir
  movimento", "Economia de dados", menos de 4 núcleos ou de 4 GB, sem WebGL, ou abaixo de 25 quadros por segundo; entre
  45 e 25, ele desenha menos (menos partículas e menos resolução) e não volta a subir. A densidade de pixels do canvas
  fica em 1,75 no máximo. O Three.js só é baixado quando o 3D vai entrar.
- **As cores do 3D vêm dos tokens** (`getComputedStyle`), nunca escritas no código; os shaders ficam dentro do
  `pulso.js`. A exceção mínima no `verificar_design.mjs` (regra 1): os scripts de `assets/site/` (e qualquer arquivo de
  shader que um dia entrar ali) não podem ter cor escrita (`#hex`, `rgb()`, `hsl()`, `0x...`); os números dos shaders
  (tamanho, brilho, distância) são conta e ficam livres; a cópia do Three.js (`assets/vendor/`) fica de fora, por não
  ser código nosso. A cópia do verificador aqui (`scripts/verificar_design.mjs`) muda junto.
- **Privacidade:** o Pulso não manda nada para fora, não guarda nada no aparelho e não pede nenhum dado; a inclinação
  e o som só existem depois do toque da pessoa e ficam no aparelho. A Política não muda.

## DEC-290 — O Pulso: a página inicial do site como uma batida, em 3D

09/12/2026. Pedido do Jean, pelo orquestrador ("um site extremamente louco, conceitual, 3D, com muita interatividade,
que fica marcado na mente das pessoas"), para estar no ar antes de os amigos receberem o app (sexta, 11/12/2026).
Substitui o visual da página inicial da DEC-151 (o conteúdo, a ordem e a ação ficam).

- **O conceito:** "Toada" é ritmo. A página inicial é uma batida que vai do repouso ao esforço e volta, como um
  treino: 60 por minuto no começo, acelera com a rolagem até ~158 na parte da Dani, **pausa** em "O que o Toada não é"
  e recupera até o repouso na chamada final. Um objeto só, o "o" do logotipo feito de partículas, muda de forma com a
  parte (anel, onda, túnel, esfera). O toque marca o ritmo, o dedo abre uma onda, a inclinação do celular move a cena
  e o som nasce desligado. O detalhe (as fases, as formas e os gestos, com os toques) está no
  [site.md](fluxo/site.md), seção "O Pulso"; a pesquisa, em [site-3d.md](pesquisa/site-3d.md).
- **O que não muda:** as 12 partes, a ordem, o texto (o mesmo da DEC-205), o FAQ e o JSON-LD, o `index, follow`
  (DEC-205), a ação principal (DEC-293) e os toques. Nenhuma promessa de resultado e nenhum corpo: o número na tela é
  o ritmo da página, e o rodapé diz que ele não mede nada da pessoa (regulacao.md).
- **No `toada`:** `index.html`, `assets/design/pulso.css`, `assets/site/pulso.js`, `assets/vendor/three/` e os tokens
  (DEC-292), com o `verificar_design.mjs` (DEC-291). As capturas e o vídeo estão em [telas.md](design/telas.md).

## DEC-305 — A Polar: a análise da sessão, com a regra fixa e o Claude

09/12/2026. Saiu no PR da análise da sessão (a sessão F, depois da DEC-304), no `toada-sistema`: o `sql/052` e o
workflow 48. Aplica a DEC-088 (peça 18 de `motor.md`, seção 10 de `ia.md`). A tela T11 entra num PR no `toada`.

- **Quando:** quando a pessoa abre a análise de uma corrida, caminhada ou pedalada (`POST /treino/analise`). A análise
  fica guardada, uma por atividade, e sai quando a atividade muda ou sai. O aviso "Sua corrida chegou da Polar" e o
  clima ficam para depois.
- **A regra fixa escolhe e mede (peça 18):** as parecidas são da mesma modalidade e do mesmo tipo, nos últimos 120 dias,
  com o ritmo (ou a velocidade, na bike) a até 7% e a distância a até 30%. As diferenças só passam com 2 parecidas ou
  mais e acima da menor mudança que importa: a FC média no mesmo ritmo (3 bpm), o esforço (2 pontos) e a potência na
  bike (5%). "Evolução" e "tendência" só com 4 parecidas. O contexto é o sono das duas noites, a FC de repouso e a VFC
  contra a linha de base (só com a Polar consentida) e a carga da semana. Os números ficam no `ia_config` e são do
  rascunho do protocolo `treino.analise-corrida-bike`, para o CREF.
- **O Claude só escreve** com o que a regra passou, na ordem de `ia.md` (o que foi, o que mudou, o que explica, o que
  fazer), com a fonte de cada número. As instruções da Dani nascem em rascunho e só valem depois que o Jean publicar
  (J8): até lá, `em_preparo`. A porta da IA é a de sempre (`toada.pode_ir_a_ia` e o portão `toada.exigir_ia`). Sem
  ela, a pessoa lê "A análise do treino usa a IA…" e nada vai ao Claude.
- **A conferência:** recusa, resposta cortada ou fora do formato não gravam nada, e a pessoa lê "Não consegui escrever a
  análise…". Cada parte passa pela mesma conferência da conversa (`toada.conferir_resposta_texto`): as palavras que a
  Dani nunca usa e, sem calorias à vista (14 a 17, gestação, transtorno alimentar, alerta; `toada.sem_calorias`),
  nenhuma caloria, nem na regra que vai ao Claude; de 14 a 17, nada de peso, déficit nem emagrecer. A análise só é
  guardada se a porta da IA continua aberta e a regra é a mesma que foi ao Claude (a atividade pode mudar durante a
  chamada); qualquer mudança na atividade, a observação inclusive, apaga a análise antiga.
- **Sinal de risco na observação** (dor no peito, urina escura, sofrimento, transtorno alimentar, pelas listas da
  seção 7 de `ia.md`): nada vai ao Claude, e a pessoa lê o texto fixo da faixa, com o SAMU, 192.
- **De 14 a 17 e a segurança infantil (Q-250):** a chave `ia_14_a_17` vale também para a análise; o PR que a ligar põe
  o prompt de segurança infantil também nas instruções da análise de 14 a 17.
- **O uso da IA** entra como "outra" na lista do `uso_ia` (a lista do `sql/016` é comum); separar a análise no
  administrador fica para quem mexe nele.

Aplicada em `fluxo/arquitetura.md`, `fluxo/funcionalidades.md` e `n8n/LEIA-ME.md`.

## DEC-304 — A Polar: Apps conectados diz o que impede conectar antes do toque

09/12/2026. Saiu no par de PRs do estado da Polar (a sessão F), no `toada-sistema` (`sql/051`) e no `toada` (V9, V9a e
`apps.js`). Traz o que valia do rascunho da Polar da sessão C, que o orquestrador pediu para comparar (09/12, 20h05);
o resto do rascunho fica substituído pela DEC-300 a DEC-303.

- **O impedimento antes do toque:** a `toada.relogio_estado` devolve `impedimento`: `aguardando_responsavel` (de 14 a
  17, a conta ainda espera o responsável), `conta_pausada` (o administrador pausou) ou `sem_consentimento` (falta a permissão dos dados de saúde). V9 mostra o
  motivo ao abrir e esconde "Conectar a Polar", em vez de só recusar depois do "Autorizo". A conexão recusa o mesmo
  de antes; nada muda no servidor além da leitura.
- **V9a de 14 a 17:** uma frase a mais, só nessa faixa: conecta sozinho, o responsável não vê os dados do relógio
  (DEC-083), e o Toada não mostra as calorias nem o peso (DEC-063). A lista do que chega não muda: ela diz o que a
  Polar manda, e o consentimento continua na mesma versão.
- **Acessibilidade:** os erros de V9a, V9b, Desconectar e Apagar são anunciados na hora (`role="alert"`); a lista de V9
  fica `aria-busy` até carregar; o recado de manteve ou apagou fica 10 segundos.
- **Os testes que faltavam:** a conta esperando o responsável não conecta; o state mal formado; o desconectar sem a
  escolha; tirar a permissão de saúde depois de conectar.
- **Do rascunho, não entra:** o "apagar" das pesagens da Polar (o Toada ainda não grava o peso da Polar; entra junto
  com ele), o endereço de retorno no n8n e o segredo no `toada` (DEC-300 manda o contrário).

Aplicada em `fluxo/funcionalidades.md`.

## DEC-303 — A Polar: o padrão de risco da FC de repouso e a pergunta da Dani na dúvida

09/12/2026. Saiu no PR dos avisos do relógio (a sessão F, o quarto da pilha da Polar, depois da DEC-302), no
`toada-sistema`: o `sql/050` e o workflow 47. Aplica a peça 17 de `motor.md` (DEC-082) e o item 2 da peça 15 (DEC-087),
com os textos fixos 9.9 a 9.11 de `ia.md`.

- **O padrão de risco, só a FC de repouso por enquanto:** a FC de repouso da noite é a FC média da Nightly Recharge da
  Polar. Dispara quando as 3 últimas noites, seguidas, ficam 10 bpm ou mais acima da linha de base (a mediana das 4
  semanas anteriores, com pelo menos 14 noites), e a última noite é de até 2 dias atrás (uma noite antiga que a
  conferência buscou não vira aviso de hoje). No máximo uma vez a cada 14 dias, salvo se piorar 5 bpm. Roda sozinho, num
  gatilho, quando o 45 grava a recuperação da noite; uma falha vai ao administrador e não perde o dado. Os números são
  do rascunho do protocolo, para a revisão médica.
- **A SpO2 e o ritmo irregular esperam:** a tabela já aceita os dois, mas a SpO2 chega pelos dados sem webhook (o PR
  seguinte do 49), e a Polar não classifica o ritmo do ECG. A regra deles entra quando o dado existir.
- **No Hoje:** `toada.relogio_hoje` devolve o padrão sem resposta (até 14 dias), com o texto fixo da faixa (de 14 a 17,
  o pediatra ou o hebiatra e o responsável) e as ações, e as dúvidas da regra que junta (até 7 dias). O padrão vem
  primeiro, logo depois do alerta de segurança, como o `sql/025` reserva; o `toada.hoje` é da sessão A, que junta a
  lista no PR dela. Sem o consentimento da Polar, a lista é vazia. O app também lê pelo workflow 47
  (`/relogio/avisos`), com a faixa tirada da data de nascimento, nunca do pedido.
- **A pergunta da Dani na dúvida** (os horários se cruzam de 20% até a metade): "A pedalada das 7h10 que chegou da
  Polar é a mesma que você registrou às 7h30?", com "É a mesma" (junta, como na regra) e "São duas" (o treino da Polar
  vira uma atividade dela). A pergunta é um texto fixo, sem IA; só vale para o treino e a atividade da própria pessoa,
  com o consentimento ainda dado.
  A frase usa a modalidade que a Polar mandou. Se a atividade já recebeu outro treino da Polar, "É a mesma" também vira
  uma atividade da Polar (são dois trechos diferentes do relógio), e a resposta diz o motivo. Sem resposta em 7 dias,
  a pergunta sai do Hoje e conta só a atividade da pessoa, como na regra.
- **O "apagar" do Desconectar** leva também os padrões de risco da Polar (a `toada.relogio_apagar_importados` do
  `sql/049` passa a ser a do `sql/050`). Do mesmo padrão, o Hoje mostra só o mais novo.
- **"Deixar o treino de hoje mais leve"** fica gravado como resposta; a proposta do treino mais leve é da entrega do
  treino (a musculação e a corrida), que lê a resposta do dia. Nada muda sozinho no treino.

Aplicada em `fluxo/arquitetura.md`, `fluxo/funcionalidades.md` e `n8n/LEIA-ME.md`.

## DEC-302 — A Polar: a regra que junta e os dois números das calorias, no banco

09/12/2026. Saiu no PR da regra que junta (a sessão F, o terceiro da pilha da Polar, depois da DEC-301), no
`toada-sistema`: o `sql/049`. Aplica a DEC-087 (peça 15 de `motor.md`) e a DEC-081 (peça 16), sobre a tabela das
atividades da corrida, da caminhada e da bike (o SQL das atividades da sessão C, #178).

- **Sem um workflow 47 à parte:** a regra fica no banco, e dois gatilhos a rodam sozinhos. Quando o 45 ou o 49 grava um
  treino da Polar, ele junta com a atividade que a pessoa registrou ou vira uma atividade nova, com a fonte "polar".
  Quando o 42 grava uma atividade que a Polar já tinha mandado, a da pessoa fica (o app continua com o registro que
  conhece) e a criada pela Polar sai. O 47 da arquitetura passa a ser essas funções; o 48 (a análise) continua. Os dois
  usam o mesmo bloqueio por pessoa do 42, então um treino que chega no mesmo instante do registro nunca conta duas
  vezes. Uma falha no gatilho não perde o treino: vai ao administrador, e o 49 junta de novo os que ficaram, todo dia.
- **É o mesmo treino** quando a modalidade é a mesma (corrida e caminhada são um grupo só) e os horários se cruzam em
  pelo menos metade do mais curto. De 20% até a metade, fica a dúvida: conta só a da pessoa (se ela apagar a dela, o
  treino volta a passar pela regra). A pergunta da Dani fica para depois. "Outra" é um grupo só (a natação e a ioga
  podem juntar), como a peça 15 diz para "musculação e outros".
- **Quem vale em cada campo:** o relógio vale para a duração, a distância, a FC, a hora do começo e as calorias dele. A
  pessoa vale para o esforço, o tipo e a observação, e o que ela corrigir depois vale. O MET e o gasto do Toada saem
  da mesma conta do 42, com os números medidos. Se um número medido não passa na conferência (o GPS que pulou),
  nenhum dos medidos entra, só a FC e as calorias.
- **Musculação** e o que não é corrida, caminhada, bike nem "outra" ficam só em `treinos_importados` (a entrega da
  musculação decide).
- **As calorias:** `atividades.gasto_relogio` guarda o número da Polar, ao lado do `gasto_toada`. O combinado é
  `toada.gasto_atividade` (perto, até 25% do menor, a média; longe, o menor), a proposta do rascunho do protocolo, até a
  revisão do CREF. De 14 a 17, a atividade não guarda as calorias do relógio (DEC-063): o número cru fica só no treino
  importado. Mostrar os dois e usar o combinado nas metas fica para quem lê as atividades (o 42 e as metas).
- **O "apagar" do Desconectar** devolve à atividade que a pessoa registrou os números dela (guardados em `antes`), campo a
  campo e só onde ainda está o do relógio (o que ela corrigiu depois fica), com o MET e o gasto de novo, e apaga as
  atividades que a Polar criou.
- **O que ficou para depois:** a pergunta da Dani na dúvida e os padrões de risco (peça 17) saíram na DEC-303; fica o
  gasto do Toada pela FC e pela potência (fica o MET pelo ritmo medido).

Aplicada em `fluxo/arquitetura.md` e `fluxo/funcionalidades.md`.

## DEC-301 — A Polar: o treino importado e a conferência diária

09/12/2026. Saiu no PR do treino importado da Polar (a sessão F, o segundo da pilha, depois da DEC-300), no
`toada-sistema`: o `sql/048` e os workflows 45 e 49. Aplica a DEC-082 e a DEC-085.

- **O webhook (45):** a Polar manda um aviso por dado novo ao `/webhook/polar`. O PING responde 200; os outros só valem
  com o HMAC SHA-256 do corpo cru certo (a chave do webhook, cifrada no banco), conferido em tempo constante. O 45
  responde 200 na hora e depois anota o aviso uma vez só (`relogio_eventos_vistos`, 30 dias; a chave leva o momento do
  aviso, então o dado do dia que muda chega de novo e passa), acha a pessoa conectada
  com os dois consentimentos valendo e busca o dado com o token dela. **O token só vai à API da Polar:** o treino é
  montado pelo id, e o endereço dos outros avisos só vale se começa em `https://www.polaraccesslink.com/v3/`; a busca
  não segue redirecionamento. O tipo do aviso vem só do corpo assinado (o cabeçalho só reconhece o PING). Sem o corpo
  cru, ou sem ler a chave, o 45 responde 503 e avisa o administrador.
- **A autorização que cai:** um 401 da Polar (a pessoa revogou pelo Polar Flow) vence a conexão
  (`relogio_polar_autorizacao_caiu`): V9 mostra "A autorização venceu", e o token deixa de ser usado, sem falha
  repetida. O dado que o banco recusa vai ao administrador só com o motivo.
- **O que fica (tudo com a fonte "polar", DEC-085):** `treinos_importados` (o resumo, a carga, as zonas, o Running
  Index e o resto cru), `amostras_treino` (uma linha por tipo, como a Polar manda), `rotas_treino` (o GPS, que nunca vai
  à IA) e `dados_dia_relogio` (o sono, a recuperação da noite, a atividade, a FC contínua, o físico e o SleepWise, o
  mais novo por dia). O "apagar" do Desconectar apaga tudo isso. Nenhuma coluna `bytea`: as amostras ficam em texto.
- **A conferência diária (49, às 4h40):** cria o webhook na Polar com o endereço que a Action gravou e guarda a chave
  cifrada (a Polar a mostra uma vez só: webhook sem chave guardada ou com outro endereço é apagado e criado de novo);
  religa o desligado (7 dias de falha) e avisa o administrador; busca os treinos dos últimos 30 dias que o webhook
  perdeu; e revoga a fila de tokens da DEC-300 (depois de 7 tentativas, avisa o administrador e desiste).
- **O que ficou para depois:** as voltas e os arquivos FIT, TCX e GPX do treino; os dados do dia chegam só pelo
  webhook (a busca diária é só dos treinos); a temperatura,
  o ECG e o SpO2 (Elixir), que não têm webhook, e o aviso "A conexão com a Polar venceu" (que precisa dos avisos, 50)
  entram num PR seguinte. A regra que junta com o que a pessoa registrou é a do 47 (DEC-302).
- O 45 entra ligado (não usa credencial: só recebe e usa o token de cada pessoa); o 49, desligado até a credencial
  "Polar AccessLink (Toada)" existir (DEC-188), como o 43.

Aplicada em `fluxo/arquitetura.md`, `fluxo/funcionalidades.md` e `n8n/LEIA-ME.md`.

## DEC-300 — A Polar: conectar e desconectar, com o token cifrado

09/12/2026. Saiu no PR da conexão da Polar (entrega 3, a sessão F, a primeira da pilha), no `toada-sistema`: o
`sql/047`, o workflow 43 e a Action. O número vem da faixa DEC-300 a DEC-309, que o orquestrador reservou à Polar. Aplica a DEC-086 e o acordo da Polar (3.3); a fila da Polar é só a Polar (DEC-203).

- **As credenciais (o valor nunca entra no repositório):** o client id e o client secret ficam na credencial
  **"Polar AccessLink (Toada)"** do n8n, do tipo Basic Auth, que troca o código pelo token. O client id também fica no
  segredo **`POLAR_CLIENT_ID`** do `toada-sistema`, porque monta o endereço de autorização (ele não é segredo: aparece
  no endereço); a Action o grava no banco pelo 43 a cada Merge (`scripts/polar_cliente.mjs`), junto com o endereço do webhook 45 (o `N8N_URL` seguido de `/webhook/polar`), que o 49 cadastra na Polar. Até a credencial existir,
  ela fica "pendente" (DEC-188): o 43 fica desligado e a Polar aparece indisponível em Apps conectados.
- **O endereço de retorno é a própria tela do app:** `https://blushingmoonlight.github.io/toada/app/voce/apps.html`
  (Você › Apps conectados), o padrão cadastrado na Polar. A tela tira o código e o state do endereço na hora e os manda
  ao 43 (`/relogio/polar/concluir`) **com a sessão**: o state só vale para a pessoa que pediu (contra a volta trocada,
  RFC 6749, 10.12, achado do revisor). Nenhum webhook do n8n recebe a volta sem sessão.
- **O token cifrado numa tabela separada:** `toada.tokens_relogio`, com `pgp_sym_encrypt` (AES-256, em texto) e uma
  chave que nasce no banco (`toada.relogio_chave`) e nunca sai dele, como a do `sql/015`. Protege do vazamento de uma
  tabela, de uma consulta ou de um log; a cópia inteira do banco leva a chave junto. Quem decifra é o usuário do n8n, pelas
  funções do 43, do 45 e do 49 (o mesmo dono do esquema: a separação é por função, não por papel do banco); o token nunca vai à resposta do app, a log nem à IA, e as execuções não ficam guardadas.
- **Contra a volta falsificada:** um `state` de 32 bytes, de uso único, que vale 10 minutos (o tempo do código da
  Polar), guardado só como resumo, preso à pessoa da sessão; a volta e a gravação do token conferem de novo os dois
  consentimentos (o de saúde e o `relogio_polar`), e o token que chega sem eles é revogado na Polar na hora. À Polar vai
  um `member-id` que é um HMAC da pessoa (com uma chave derivada), nunca o id do Toada. O 403 da Polar (a pessoa ainda
  não aceitou os consentimentos da Polar) volta como `polar_consentimentos`, sem alarme ao administrador.
- **O consentimento antes:** "Autorizo e conectar a Polar" grava o `relogio_polar` com a versão do texto lido (V9a) e
  só então devolve o endereço; sem o consentimento dos dados de saúde, não conecta. De 14 a 17, conecta sozinho
  (DEC-083).
- **Desconectar:** revoga na Polar (`DELETE /v3/users/{id}`), apaga o token na hora, retira o consentimento e mantém ou
  apaga os dados importados, como a pessoa escolheu. Se a Polar não responde, o token sai do Toada igual e vai a uma
  fila (`toada.relogio_revogar`) que o 49 revoga (o 49 entra no PR seguinte, o do treino importado). A mesma fila
  recebe o token, por gatilho no banco, quando a conta é pedida para excluir, quando o consentimento `relogio_polar` ou o
  dos dados de saúde é retirado (pela pessoa ou, de 14 a 17, pelo responsável): o 14 e o 15 não mudam.
- **Uma conta da Polar, uma pessoa:** a mesma conta da Polar conectada a outra pessoa do Toada desconecta a primeira
  e retira o `relogio_polar` dela.

Aplicada em `fluxo/arquitetura.md`, `fluxo/funcionalidades.md`, `n8n/LEIA-ME.md`, `fase3/plano.md` e
`questoes-abertas.md`.

## DEC-254 — A entrega 3 sai sem a Polar se ela não fechar até quinta

09/12/2026. Saiu no PR 1 da entrega 3 (os documentos), no `toada-sistema`. Pedido do Jean, pelo orquestrador.

- **A ordem da entrega 3:** primeiro o que não depende de ninguém (os planos até 21 km, o preparo do dia, registrar a
  atividade à mão e o clima), depois a Polar (DEC-084).
- **Se a Polar não fechar até quinta, 10/12, à noite** (os amigos do Jean começam na sexta, 11/12), a entrega sai sem ela: os amigos registram à mão, como quem
  não tem relógio (DEC-077), e a Polar entra depois, em PRs próprios, sem travar o resto. O passo a passo do que o Jean
  faz para ela está em [fase3/ligar-polar.md](fase3/ligar-polar.md).

## DEC-253 — A Polar: as credenciais, a chave do webhook e o token cifrado no banco

09/12/2026. Saiu no PR 1 da entrega 3 (os documentos), no `toada-sistema`. Encaixe técnico da DEC-086 e da DEC-084,
sem mudar o fluxo.

- **A credencial do n8n:** uma só, do tipo Basic Auth, com o nome exato **"Polar AccessLink (Toada)"** (o Client ID e o
  Client secret do cliente da AccessLink). O 43 troca o código pelo token com ela, e o 49 cria e religa o webhook. Até o
  Jean criar, o id fica `pendente` no `scripts/credenciais.json` e os workflows que a usam ficam desligados (DEC-188).
- **O Client ID na página de autorização:** o botão de V9a leva a pessoa a `flow.polar.com/oauth2/authorization`, que
  pede o Client ID. Ele vai no segredo **`POLAR_CLIENT_ID`** do `toada`, gravado pela Action "Publicar o site" só no que
  vai para o Pages, como o `N8N_URL` (DEC-128). O Client ID não é segredo (aparece no endereço para quem conecta), mas
  não fica escrito no repositório.
- **O `state`:** o 43 cria um `state` aleatório de uso único, guardado só como resumo (SHA-256), que vale 10 minutos e
  diz de quem é a volta; a volta sem `state` válido não grava nada.
- **A chave de assinatura do webhook:** a Polar a devolve uma vez, quando o webhook é criado (`POST /v3/webhooks`). O 49
  cria o webhook na primeira rodada (a Polar manda um *ping* que o 45 precisa responder com 200, então o 45 liga no
  mesmo Merge, antes da primeira rodada do 49) e grava a chave numa tabela própria do banco, que nenhuma tela lê; o 45 confere o
  HMAC SHA-256 de cada aviso pelo banco, com ela.
- **O token da pessoa:** cifrado no banco (`pgp_sym_encrypt` do pgcrypto), numa tabela separada da conexão, com uma
  chave aleatória criada pelo próprio SQL e guardada numa tabela que só as funções dos relógios leem. Protege o token de
  uma cópia de tabela, de um log e de uma tela; não protege de quem tem o banco inteiro (Q-285). O token nunca sai do
  banco a não ser para o nó que chama a Polar, e nunca vai a log, tela ou IA (DEC-085).

**Substituída pela DEC-300:** a conexão da Polar saiu com o client id no segredo `POLAR_CLIENT_ID` do `toada-sistema`
(gravado no banco pela Action), o endereço de retorno na tela Apps conectados do app e a volta pelo 43 com a sessão; o
passo a passo do Jean segue a DEC-300 ([ligar-polar.md](fase3/ligar-polar.md)).

## DEC-252 — O clima pela cidade, no Open-Meteo

09/12/2026. Saiu no PR 1 da entrega 3 (os documentos), no `toada-sistema`. Encaixe do workflow 63 (`clima_dia`).

- **De onde:** o Open-Meteo (sem chave, gratuito para uso não comercial, que é o do Toada, DEC-203): a busca da cidade
  (geocoding) e a previsão do dia (a temperatura máxima e a da hora do treino, a umidade). Só o nome da cidade e as
  coordenadas dela saem do Toada; nenhum dado da pessoa.
- **A cidade (`cidade`, dados.md):** a pessoa diz uma vez, no próprio T5, quando ela falta e o clima ajudaria (o
  "Aos poucos" do dicionário): uma linha "Clima: diga a sua cidade" no "Antes de sair", que abre um passo com o campo e
  "Salvar" (2 toques e a digitação). Sem cidade, T5 não mostra o clima e nada mais muda. Ela muda ou apaga a cidade no
  mesmo passo. A cidade entra na Política no PR que a coleta.
- **Quando:** o 63 roda todo dia às 5h (Brasília) para as cidades das pessoas com corrida, caminhada ou bike, e guarda
  um dia por cidade (`clima_dia`), sem `pessoa_id`. A cidade que ninguém usa sai na limpeza.
- **Para que serve agora:** o "Antes de sair" de T5 (o calor muda a água e o sal) e o contexto da análise da sessão
  (peça 18). A meta de água do dia com o treino e o calor (peça 3) é do 34 (entrega 1): o `sql` da entrega 3 deixa
  pronta a conta (`toada.agua_treino_calor`), e o 34 passa a somá-la num PR da base.

## DEC-251 — Os planos até 21 km por regra fixa, até os protocolos aprovados

09/12/2026. Saiu no PR 1 da entrega 3 (os documentos), no `toada-sistema`. Os protocolos `treino.corrida`,
`treino.bike` e `nutricao.hidratacao-sodio` seguem em rascunho para o CREF e o CRN (Q-155); até a aprovação, o motor
usa só os **limites fixos** e os modelos já citados nos protocolos, com `protocolo_usado` = "regra fixa", como as metas
(DEC-174).

- **Os modelos:** corrida do zero aos 5 km (9 semanas, 3 vezes, caminhada e corrida alternadas, o Couch to 5K do NHS,
  Q-286); de 5 a 10 km (8 semanas); de 10 a 21 km (14 semanas, o longão até 18 km); manter, para quem já passa dos 21
  km. Caminhada por tempo, de 5 em 5 minutos por semana, até 150 a 300 minutos na semana. Bike por tempo, como a
  corrida. Escolhido pelo `maior_treino_recente` e pela `experiencia` de cada modalidade.
- **Por cima de tudo (limite 9):** nenhuma sessão passa de 10% acima do maior treino dos últimos 30 dias (na primeira
  semana, o começo da faixa, DEC-068); de 14 a 17, 5% e no máximo 10 km (limite 14). Acima de 21,1 km, nunca fora do
  Modo profissional. A conta é feita na hora de mostrar T5, com os registros do dia.
- **A semana mais leve:** a cada 4 semanas, 25% a menos, sem tiros. Tiros só depois de 4 semanas de base, uma sessão
  por semana.
- **As zonas:** pela fala e pelo esforço (leve 2 a 4, moderada 5 a 6, forte 7 a 9). A FC por fórmula fica para
  quando a pessoa pedir (não sai nesta entrega).
- **O gasto (peça 2):** o MET do Compendium 2024 pela velocidade (corrida, caminhada, bike) e pelos minutos; com o
  peso da última pesagem. De 14 a 17, nenhuma caloria sai (DEC-063).
- **O preparo do dia (peça 3, só a parte de antes de sair):** a água antes (até 500 ml até 30 minutos antes) e, em
  treino de mais de 1 hora, levar água; o sal só quando o treino passa de 2 horas, ou de 1 hora com 30 °C ou mais, e
  só com 18 ou mais, `condicoes_saude` respondido sem pressão alta, doença renal nem coração, sem gestação e sem alerta
  (limite 8, DEC-029); o que comer antes, em treino longo, como texto fixo (sem número de caloria).

## DEC-250 — O plano de corrida, caminhada e bike no workflow 42, sem esperar o 40

09/12/2026. Saiu no PR 1 da entrega 3 (os documentos), no `toada-sistema`. A entrega 3 corre em paralelo com a 2
(musculação), que é dona do 40, do 41 e do 44 e do plano da semana; para as duas não mexerem no mesmo lugar:

- **O plano de corrida, caminhada e bike** (`plano_corrida`, `plano_bike`) fica numa tabela própria
  (`planos_cardio`, uma linha por pessoa e modalidade: o modelo, a semana 1 e o `protocolo_usado`) e no workflow 42,
  que já grava as atividades. O 42 devolve a semana de cada modalidade (quantas sessões e quais) e **a próxima sessão
  da semana que ainda não foi feita**; T5 mostra essa. O dia da semana de cada sessão fica com o plano da semana (o 40,
  da entrega 2), que lê a semana do cardio pela `toada.cardio_semana` em vez de montá-la.
- **As telas:** T5 (`app/treino/corrida.html`) e T6 (`app/treino/registrar.html`) são da entrega 3; T (a seção Treino)
  e T7 (o Histórico) são da 2, e ligam para T5 e T6 e leem as atividades pelo 42 (`POST /atividades`).
- **A Polar** segue nos workflows 43, 45, 47, 48 e 49 (DEC-084). O 47 não chama o 44 enquanto o 44 não existir: os
  sinais do deload com o relógio (17.16) entram com o 44.
- **Os meus dados e o apagar por parte:** a `toada.meus_dados` e a `toada.apagar_perfil` são de todas as entregas, e as
  quatro sessões em paralelo as reescreveriam umas por cima das outras. O SQL da entrega 3 não as reescreve: as
  atividades e os relógios entram nelas num PR curto, depois do Merge das entregas 1 e 2, a partir da versão da `main`
  daquele momento. Até lá, a exclusão da conta já apaga tudo (`ON DELETE CASCADE`).

## DEC-239 — Os cortes do teste de campo pela tabela de Cooper, valendo (Q-284)

09/12/2026. Resposta do Jean, pelo orquestrador: os cortes entram valendo, e não em rascunho, com a referência do
teste de Cooper. Saiu no PR do ciclo do treino (entrega 2, o sql/038 e o workflow 44), no `toada-sistema`.

- **A referência:** Cooper, K. H. (1968), "A means of assessing maximal oxygen uptake", JAMA 203: 201-204, na tabela
  de normas de 12 minutos publicada pela Topend Sports (lida em 09/12/2026).
- **O que mudou:** os cortes de antes (1,6 e 2,2 km) são os dos homens de 20 a 29 anos. A tabela pede outros para as
  mulheres e para as outras idades, e agora eles valem por sexo e idade:

  | Faixa | Homens: "começando" abaixo de | Homens: "já treina" a partir de | Mulheres: "começando" abaixo de | Mulheres: "já treina" a partir de |
  |---|---|---|---|---|
  | 18 a 29 | 1.600 m | 2.200 m | 1.500 m | 1.800 m |
  | 30 a 39 | 1.500 m | 1.900 m | 1.400 m | 1.700 m |
  | 40 a 49 | 1.400 m | 1.700 m | 1.200 m | 1.500 m |
  | 50 ou mais | 1.300 m | 1.600 m | 1.100 m | 1.400 m |

  Entre os dois cortes, ou se caminhou, "voltando". "Começando" é abaixo do Poor da tabela; "já treina", do Average
  para cima.
- **O que a tabela não diz:** ela começa aos 20; de 18 a 19, vale a faixa de 20 a 29. Sem o sexo ("prefiro não
  dizer"), valem os cortes dos homens, os mais altos: na dúvida, o nível mais leve. De 14 a 17, nenhum teste (DEC-237).
- **Fato e opinião:** os números são da tabela (fato); levar "Poor" a "começando" e "Average" a "já treina" é a regra
  do Toada (opinião), aprovada pelo Jean.

## DEC-238 — As respostas do Jean sobre a musculação (Q-280 a Q-283)

09/12/2026. Respostas do Jean, pelo orquestrador. Saiu no PR da musculação (entrega 2, o sql/037 e o workflow 41), no
`toada-sistema`, e nas telas do treino, no `toada`.

- **O esforço (Q-280):** fica o "como foi" de 1 a 5, vezes 2, na carga da sessão (DEC-233). Nada muda na tela.
- **A dor na articulação em "Outro lugar" (Q-281):** a folha do "Senti dor" pergunta "Em qual parte?" (punho,
  cotovelo, quadril, tornozelo ou "Outra parte") antes da 7.3. Com a parte escolhida, a lesão entra com a região, a 7.3
  sai com ela e os exercícios da região saem da sessão. No "Outra parte", a lesão fica como `outra` e a tela só diz para
  parar o exercício. Toques: "Senti dor" › "Outro lugar" › "Na articulação" › a parte › "Pronto", 5 (o pescoço não
  entrou: não está nas regiões do catálogo das lesões).
- **De 14 a 17, a série a mais (Q-282):** primeiro as repetições até 15, depois a terceira série com a mesma carga
  (as repetições voltam ao início da faixa), e só então a carga, nas mesmas regras de folga e de prazo. A terceira série,
  depois de feita uma vez, fica (`toada.series_adolescente`); na semana leve e na versão leve, sai uma série, como para
  todos.
- **A dor no peito nos eventos de segurança (Q-283):** o "Senti dor" no peito conta na tela Segurança das pessoas, sem
  pessoa nem texto, com a origem `pessoa` (a regra da `eventos_seguranca` passou a aceitá-la).

## DEC-237 — O teste de campo: uma oferta, o resultado vira o nível de corrida

09/12/2026. Saiu no PR do ciclo do treino (entrega 2, o sql/038 e o workflow 44), no `toada-sistema`.

- **Quem recebe a oferta (DEC-060):** quem tem 18 ou mais, tem corrida nas modalidades e tem conta há 2 semanas, sem
  triagem positiva (o modo cuidado, a gestação, o problema no coração), sem alerta de segurança e sem lesão aberta. A
  oferta é uma só: a `toada.teste_campo_oferta` a registra quando cabe (para a pergunta do dia no Hoje, da sessão da
  base), e ela fica até a pessoa aceitar ou recusar. De 14 a 17, nunca.
- **O teste:** correr ou caminhar 12 minutos num ritmo confortável; a pessoa registra a distância e se precisou
  caminhar. O Toada não grava o percurso.
- **O resultado:** pelos cortes da tabela de Cooper, por sexo e idade (DEC-239): abaixo do "fraco", "começando"; até o
  "abaixo da média", ou se caminhou, "voltando"; da média para cima, "já treina". O nível vira a experiência de corrida
  (o plano se monta de novo, com o ciclo mantido). Os testes repetidos de Evolução (E9) só comparam (DEC-063).
- **O que muda no entrada.md:** o teste era 1 km com o tempo, gravado em `teste_fisico`; passa a ser 12 minutos com a
  distância, gravado em `testes_campo`, como na prancheta aprovada (`prototipo/treino/teste-campo.html`).
- **O que ainda não sai:** a oferta chega pela pergunta do dia no Hoje, que é da sessão da base (o 23 chama a
  `toada.teste_campo_oferta`); até lá, a tela do teste existe, mas nada leva a ela. O teste aceito não vira a atividade
  do dia em T5 (isso entra com a corrida, entrega 3). Depois de "apagar a saúde", a linha do teste sai, e a oferta
  pode voltar uma vez (a pessoa pediu para apagar).

## DEC-236 — Na semana leve, o treino é a versão mais leve

09/12/2026. Saiu no PR do ciclo do treino (entrega 2, o sql/038 e o workflow 44), no `toada-sistema`.

- Na semana leve (pelo calendário ou pelos sinais aceitos), o treino de hoje já abre na versão mais leve de T2 (uma
  série a menos por exercício e a mesma carga, sem subir), e o "Começar" sempre começa assim. Com 2 ou 3 séries, uma a
  menos fica perto da metade, que é a forma do deload da pesquisa (treino-profissional.md, seção 4).
- A prancheta de T10 dizia "a carga um pouco menor"; vale a mesma carga, como na regra fixa da pesquisa.

## DEC-235 — A semana leve pelo calendário e pelos sinais, como proposta

09/12/2026. Saiu no PR do ciclo do treino (entrega 2, o sql/038 e o workflow 44), no `toada-sistema`.

- **O calendário:** a última semana do ciclo é leve (6 semanas para adultos e 4 de 14 a 17, sql/037). Ela é pulada
  quando uma semana leve pelos sinais veio nas 2 semanas antes dela.
- **Os sinais (motor.md, peça 14), nos últimos 7 dias, um basta:** a disposição baixa ("Com cansaço" ou "Com dor") em
  2 treinos; a carga da semana 30% ou mais acima da média das 4 anteriores (com pelo menos 3 delas com treino); as
  repetições da primeira série caindo com a mesma carga em 2 sessões seguidas no mesmo exercício; e a dor (uma lesão
  nova, ou o cansaço do músculo anotado em 2 treinos). Sem relógio, a VFC e a FC ficam para a entrega das integrações;
  o sono, para quando o Toada perguntar.
- **A proposta:** nasce ao abrir T10, para a semana seguinte, uma vez por semana, com os sinais escritos. Não nasce
  com a conta pausada, o treino pausado, as propostas pausadas por um alerta, na semana leve, a menos de 2 semanas da
  leve do calendário, nem nas 3 semanas depois de outra aceita. "Aplicar" deixa a semana seguinte leve; "Agora não"
  não volta naquela semana.
- **Onde fica:** na tabela `semanas_leves`, e não nas propostas da Dani (sql/031), que só aceitam meta; juntar as duas
  fica para quando a Dani puder propor treino.
- **As séries por grupo em T10:** peito, costas, pernas e ombros, contra a faixa do nível (começando 4 a 8, voltando
  6 a 10, já treina 10 a 20, de 14 a 17 4 a 8), em rascunho até o CREF (DEC-232). A série conta inteira em cada grupo
  que o exercício trabalha (o supino entra em peito e em ombros), e a do treino em andamento já conta.
- **Quando a proposta some:** com o treino pausado, o modo cuidado ou as propostas pausadas, a proposta que já existia
  não aparece e não pode ser respondida.

## DEC-234 — O "Senti dor" no treino, com texto fixo e sem IA

09/12/2026. Saiu no PR da musculação (entrega 2, o sql/037 e o workflow 41), no `toada-sistema`.

- **Onde:** "Senti dor" fica em T3, no treino em andamento (arvore.md). A pessoa diz onde (ombro, joelho, costas ou
  outro lugar) e como (cansaço do músculo, dor na articulação ou dor no peito). Sem conversa e sem IA: o texto é o fixo
  da segurança (`toada.texto_fixo`), na faixa da pessoa.
- **Dor no peito:** abre o alerta `dor_peito` (origem `pessoa`), mostra a 7.1 (parar, o SAMU 192), termina a sessão e
  pausa o treino até o alerta fechar ("Já fui atendido", DEC-175).
- **Dor na articulação:** grava a lesão da região (costas vira lombar; outro lugar vira `outra`), mostra a 7.3 com a
  região ("Vou tirar os exercícios do joelho...") e tira da sessão os exercícios que carregam a região (ficam marcados
  na sessão, e a série deles é recusada enquanto a lesão estiver aberta). Em outro lugar, a região vem de uma lista
  curta (DEC-238); só no "Outra parte" a 7.3 não sai.
- **Cansaço do músculo:** só fica anotado na sessão, sem texto de segurança.
- **O que fica de fora:** o alerta aberto por aqui não avisa o responsável de 14 a 17 (o aviso segue na Q-225). Ele
  conta nos eventos de segurança do administrador, com a origem `pessoa` (DEC-238).

## DEC-233 — O esforço da musculação é o "como foi" vezes 2

09/12/2026. Saiu no PR da musculação (entrega 2), no `toada-sistema`. Confirmada pelo Jean (Q-280, DEC-238).

- O fim do treino (T4) pergunta "Como foi?" de 1 a 5. O esforço da sessão é esse número vezes 2 (de 2 a 10, a escala
  da percepção de esforço da sessão), e a carga da sessão é o esforço vezes os minutos (motor.md, peça 13; a coluna
  `carga_sessao`, gerada no banco). O histórico mostra "esforço 8 × 52 min".
- A sessão esquecida aberta (mais de 12 horas) fecha sozinha quando a pessoa começa outra, sem o "como foi": a
  carga dela fica vazia e não entra na soma da semana.

## DEC-232 — A musculação usa o catálogo e os protocolos em rascunho até o CREF assinar

09/12/2026. Saiu no PR da musculação (entrega 2), no `toada-sistema`.

- Enquanto o profissional de educação física não assina (Q-155), o plano e o treino usam o catálogo
  (`conhecimento/exercicios.json`) e os protocolos de treino no estado em que estão publicados, pela view
  `toada.exercicios_em_uso` (o aprovado; sem aprovado, o mais novo publicado). A resposta leva `rascunho: true`, e o
  app diz isso na tela. Quando o CREF aprovar, a view passa a usar o aprovado sem mudar nada no resto.
- Os amigos do Jean (DEC-203) usam com essa marca; a assinatura continua tarefa antes de abrir para mais gente.

## DEC-231 — O plano de musculação por regra fixa, sem IA

09/12/2026. Saiu no PR da musculação (entrega 2, o sql/037 e o workflow 40), no `toada-sistema`.

- **A semana** é a mesma do modelo do app (`app/motor.js`, `semana()`), portada para o banco (`toada.semana_modelo`):
  os dias, a divisão (corpo inteiro até 3 dias de musculação, superior e inferior com 4 ou mais), a perna leve antes do
  treino longo e a corrida longa. Os dias de partida: 1 dia na quarta; 2 na segunda e na quinta; 3 na segunda, quarta
  e sexta; 4 na segunda, terça, quinta e sexta; 5 na segunda, terça, quarta, sexta e sábado. A pessoa muda em T9
  ("Mudar o dia").
- **Os exercícios** saem do molde de 5 padrões de movimento de cada treino (treino.divisoes-por-dias), na ordem de
  escolha do local. Em casa, a lista só com o peso do corpo, até os equipamentos serem perguntados. São escolhidos na
  hora de abrir o treino, então uma lesão nova vale no mesmo dia.
- **O volume** pela faixa e pela experiência (treino.volume-intensidade): de 14 a 17, 2 × 10 a 15 com 3 de folga, só os
  exercícios liberados e do nível iniciante, ciclo de 4 semanas; quem começa, 2 × 10 a 12; quem já treina ou volta,
  3 × 8 a 12. O ciclo é de 6 semanas (a prancheta mostra 4; vale o protocolo).
- **A carga sugerida** pela dupla progressão (treino.progressao-deload): todas as séries no topo da faixa com folga,
  sobe um degrau (2,5 kg em máquina e polia, 2 kg em barra e halteres) e as repetições voltam ao início; o degrau acima
  de 5% da carga espera as repetições até 20; duas sessões abaixo do início da faixa voltam um degrau; com alerta
  aberto, a mesma carga. De 14 a 17 (treino.adolescentes): as repetições nunca passam de 15, a carga só sobe com a
  folga de 3 dita pela pessoa, nunca nas 3 primeiras semanas do exercício (a técnica antes da carga) e no máximo a cada
  2 semanas; antes da carga, uma série a mais (DEC-238).
- **LGPD:** os planos, as sessões e as séries entram no "Baixar meus dados" e saem com "Apagar a saúde" e "Apagar
  tudo" (a `toada.meus_dados` e a `toada.apagar_perfil` refeitas a partir do sql/031).
- **Fica de fora:** o modo cuidado não monta plano; a IA do workflow 40 e as propostas de treino da Dani ficam para
  depois da entrega 2 (o plano é o da regra até lá).

## DEC-230 — A entrega 2 (musculação) em PRs empilhados

09/12/2026. Saiu no PR da musculação (entrega 2), no `toada-sistema`. Pedido do Jean, pelo orquestrador: a musculação
no ar e testada até 10/12, para os amigos começarem em 11/12.

- **Os pares, na ordem do Merge:** (1) o sql/037 com os workflows 40 e 41 (`toada-sistema`) e (2) as telas T, T2, T3,
  T4, T7, T8 e T9 (`toada`); depois, (3) o ciclo, o deload e o teste de campo (o sql/038, o workflow 44, `toada-sistema`)
  e (4) as telas T10 e do teste de campo (`toada`).
- **O que a base faz:** o workflow 23 chama a `toada.treino_do_hoje` no lugar do treino vazio, o Treino entra na
  navegação das telas reais e a ação principal do Hoje passa a "Começar o treino de hoje". Combinado pelo orquestrador
  com a sessão da base.
## DEC-207 — O "Trocar e-mail" do responsável pelo padrão de mercado (a confirmar pelo Jean)

09/12/2026. Saiu no PR das respostas do Jean de 09/12 (a segunda rodada), no `toada-sistema`. Responde a Q-272.
Decisão do Jean, pelo orquestrador: "use o padrão de mercado (código no e-mail novo e aviso no antigo) e deixe como
sugestão a confirmar pelo Jean no PR." **A confirmar pelo Jean no PR:** até ele confirmar, vale como sugestão, e nada
entra no banco nem nas telas reais.

- **Enquanto o convite espera a confirmação:** o adolescente troca o e-mail em V12, e o convite novo substitui o
  antigo, como a DEC-137 já permitia (o e-mail convidado pode mudar enquanto ninguém confirmou). O código vai no
  convite ao e-mail novo, e o do antigo deixa de valer. De V12, 3 toques ("Trocar e-mail", escrever o e-mail novo e
  "Mandar convite"; escrever conta 1 toque, DEC-089).
- **Depois do vínculo confirmado:** o adolescente não troca. O "Trocar e-mail" é só do próprio responsável, na área
  dele (R): um código vai ao e-mail novo, a troca só vale quando ele volta com o código, e um aviso vai ao e-mail
  antigo, dizendo que o e-mail foi trocado, sem conteúdo de saúde. O responsável continua o mesmo, com as autorizações
  que já deu; o responsável confirmado não é trocado por outro convite (DEC-137), e o adolescente não tem como pôr um
  e-mail dele mesmo no lugar.
- **No fluxo:** `arvore.md` (V12 e a área do responsável), `funcionalidades.md` (11.05 e a 11.08, nova) e o `voz.md` (V12)
  marcam "a confirmar pelo Jean". Os textos e o SQL entram num PR próprio, depois da confirmação. Marca em parte a
  DEC-138 e a DEC-200 (o "Trocar e-mail" que esperava).

**Substituída pela DEC-208:** o Jean escolheu outra forma. O adolescente troca o e-mail do responsável em V12 a
qualquer hora, antes ou depois do vínculo confirmado (decisão do Jean), e o responsável não tem "Trocar e-mail" na área
dele (o desenho).

## DEC-206 — O responsável de 14 a 17 vê os exames

09/12/2026. Saiu no PR das respostas do Jean de 09/12 (a segunda rodada), no `toada-sistema` e no `toada`. Responde
a Q-271 (tarefa jurídica do Jean, DEC-036). Decisão do Jean, pelo orquestrador: "o responsável de 14 a 17 VÊ os
exames (exceção ao "só o básico" da Q-065); ajuste fluxo, Política e telas no mesmo par."

- **O que vale:** o responsável envia os exames do adolescente (R7) e vê os mesmos textos fixos de cada marcador que
  o adolescente vê, com a indicação ao pediatra ou hebiatra, como a DEC-065 e a DEC-069 já previam. Valor crítico: a
  mesma mensagem fixa e o mesmo alerta, para os dois.
- **É uma exceção ao "só o básico" da DEC-200:** o responsável vê o vínculo, os avisos de segurança e os exames; nunca
  a conversa com a Dani, a comida, o peso nem a memória. A sugestão da Q-271 (só enviar, com os textos só para o
  adolescente) não foi a escolhida.
- **Sem mudança no desenho de R7:** as regras da DEC-069 ficam (sem texto da IA, sem "você tem", sem hormônios, sem
  sugestão de comida, o exame nunca ligado a peso ou corpo). O envio continua na entrega 4.
- **Na Política:** a 2026-12-v5 diz o que o responsável vê, com os exames (DEC-204).
- **No fluxo:** `arvore.md` (V12, a área do responsável, R7), `jornadas.md` (o Lucas), `funcionalidades.md` (11.04,
  11.05 e 16.07) e `dados.md` dizem o mesmo. Marca em parte a DEC-200.

## DEC-205 — O site do Toada continua indexado

09/12/2026. Saiu no PR das respostas do Jean de 09/12 (a segunda rodada), no `toada-sistema` e no `toada`. Responde
a Q-270. Decisão do Jean, pelo orquestrador: "o site continua indexado."

- **O que vale:** o site fica como está (DEC-151, DEC-155): `index, follow`, o `sitemap.xml` pelo Search Console, o
  JSON-LD e os guias. O "Pedir para entrar" já filtra quem entra (DEC-150), e os guias servem a quem chega por eles.
- **O texto da página inicial** (parte 9, "Por que só por convite"), como dizia a sugestão da Q-270: o "está começando
  e cresce aos poucos" passa a dizer que o Toada é para um grupo pequeno, por convite. Mudou no `index.html` do `toada`
  (e no protótipo `prototipo/site/`), com o `lastmod` novo.
- **No fluxo:** `site.md` (a parte 9 e o que os buscadores leem).

## DEC-204 — O controlador e o encarregado aparecem na Política como "Admin"

09/12/2026. Saiu no PR das respostas do Jean de 09/12 (a segunda rodada), no `toada-sistema` e no `toada`. Decisão do
Jean, pelo orquestrador: "Encarregado e controlador na Política: "Admin", com o e-mail de privacidade como contato."

- **O que vale:** na Política (a página `privacidade/` do `toada`), o controlador e o encarregado pelo tratamento de
  dados pessoais aparecem como "Admin", o administrador do Toada, com o contato de privacidade que a Política já traz
  (DEC-159). Quem é o encarregado não muda (o próprio Jean, DEC-199); muda só como ele aparece.
- **O que a lei pede:** a LGPD pede a identidade e o contato do encarregado em público (art. 41, § 1º), e a
  identificação do controlador na informação ao titular (art. 9º, III). O Jean sabe disso e escolheu assim. A revisão
  do advogado olha esse ponto na Q-006, antes do primeiro usuário de verdade.
- **A Política 2026-12-v5,** de 09/12/2026, traz "Quem cuida dos seus dados" e o que o responsável de 14 a 17 vê
  (DEC-200, DEC-206). A Política não tem aceite no app (as autorizações têm texto e versão próprios, nos
  `consentimentos`), e a v5 não muda nenhum desses textos: ninguém aceita nada de novo.
- **Sai** a tarefa do Jean "o nome do encarregado na Política" (questoes-abertas.md, "Do Jean").
- **No fluxo:** [politica.md](juridico/politica.md) e `site.md` (a lista das versões). Marca em parte a DEC-199 (a
  forma de aparecer na Política).

## DEC-203 — O Toada é só para os amigos do Jean

09/12/2026. Decisão do Jean, pelo orquestrador. Saiu no PR do Toada só para os amigos, no `toada-sistema` e no
`toada`. Responde a Q-011 e a Q-183.

- **O que é:** o Toada é só para os amigos do Jean, por convite (o "Pedir para entrar" e o aceite do Jean, DEC-150).
  Não é produto para lançar, vender nem registrar: **sem CNPJ, sem venda, sem marca no INPI** (nem "Toada" nem
  "Dani"), **sem @ e sem domínio**.
- **O endereço é o do GitHub Pages, de vez:** `https://blushingmoonlight.github.io/toada/` (o site na raiz e o app em
  `app/`), e a API no endereço automático do Dokploy (DEC-103). Não há "dia do domínio": a troca de origem do app (a
  pessoa entra de novo e reinstala) deixa de ser um risco do plano.
- **O e-mail do código** fica no domínio que já usa, o duartecavalheiro.com, pelo Resend (DEC-111), de vez; a troca de
  remetente sai do passo 6 do plano.
- **A Zepp sai.** A parceria de dados da Zepp (dev.huami.com) só aceita empresa, com o CNPJ (DEC-075). Sem CNPJ, a
  integração da Zepp sai do plano: a entrega 6 deixa de existir, o workflow 46 e a parte da Zepp no 43 e no 49 não são
  construídos, e quem usa Amazfit registra à mão, como quem não tem relógio (o "sem plano B" da DEC-077). O desenho da
  Zepp fica nos documentos e nos protótipos só como registro, fora do caminho, como a assinatura (DEC-150); onde um
  documento de fluxo ainda diz "Polar ou Zepp", vale só a Polar. Os valores `relogio_zepp` dos `sql/` já aplicados
  ficam (arquivo aplicado nunca é editado) e não são usados.
- **A Polar fica:** a AccessLink é aberta a qualquer pessoa com conta Polar Flow, de graça e sem CNPJ; a entrega 3 não
  muda.
- **O que mais saiu por causa disso:** a tarefa de pedir a parceria da Zepp com o CNPJ; a busca e o pedido das marcas
  no INPI, o @ no Instagram e o registro do `toada.app` e do `toadaapp.com.br` (a `pesquisa/marca.md` e a
  `pesquisa/nome-app.md` ficam só como registro da pesquisa); o "antes do lançamento" do plano e das questões (o marco
  passa a ser o primeiro usuário de verdade, que já era o do passo 6); o recorte de mercado e de preço da pesquisa de
  concorrentes; os exemplos de assinatura que sobravam nos documentos de design.
- **As questões que mudam de premissa, sem decidir por elas:** a Q-154 (a TBCA tem licença não comercial: o uso agora
  é não comercial, só para os amigos) e a Q-173 (a licença Embed do n8n: sem venda). A Q-006 passa a ser "antes do
  primeiro usuário de verdade". O site público, feito para ser achado por buscadores e IAs (DEC-151, DEC-155), vira a
  Q-270.

Marca em parte a DEC-009, a DEC-041, a DEC-075, a DEC-080, a DEC-084, a DEC-103, a DEC-111, a DEC-154 e a DEC-155.
Aplicada em `fase3/plano.md`, `fluxo/` (`arvore.md`, `arquitetura.md`, `funcionalidades.md`, `jornadas.md`,
`cenarios.md`, `site.md`, `ia.md`), `produto/visao.md`, `design/` (`marca.md`, `voz.md`, `sistema.md`, `telas.md`),
`pesquisa/` e `questoes-abertas.md`; no `toada`, o comentário do `robots.txt` e os textos da Zepp nos protótipos.

## DEC-202 — Quem confirma pelo adolescente é tratado como adulto: só o código no e-mail

09/12/2026. Saiu no PR das respostas do Jean de 09/12, no `toada-sistema`. Responde a Q-064 (tarefa jurídica do
Jean, DEC-036). Decisão do Jean: "quem confirma pelo adolescente é tratado como adulto; fica só o código no e-mail, sem
outra conferência de idade."

- **O que vale:** a confirmação do vínculo de 14 a 17 continua como a DEC-137 a fez: o responsável recebe o convite,
  entra pelo código no e-mail e confirma, com as autorizações. Nenhuma outra conferência de idade entra (nem serviço de
  aferição, nem documento): quem confirma é tratado como adulto, e a idade de quem usa o app é a data que a pessoa
  digitou no começo.
- **O risco:** um adolescente pode convidar outro e-mail dele mesmo, ou de um amigo, e confirmar sozinho
  (DEC-137). O risco descrito na DEC-137 fica; a Q-006 cobre a revisão geral.
- **No banco:** nada muda. A confirmação segue anotando a aferição como `autodeclaracao` com o resultado `pendente` na
  `toada.afericoes_idade` (`sql/010`, `sql/012` e `sql/023`); o `pendente` passa a querer dizer "sem outra
  conferência". Trocar o nome do resultado, se um dia valer, é um SQL novo.
- **No fluxo:** `entrada.md` (passo 17), `dados.md` (`afericao_idade`) e `jornadas.md` (a data que parece falsa) dizem
  o mesmo. A DEC-137 e a DEC-012 ficam substituídas em parte (a aferição em aberto). Substitui, na DEC-031, a Q-064
  como tarefa do advogado.
- **O PR 20** deixa de esperar a Q-064; espera a revisão da seção 7 do `voz.md` (DEC-201).

## DEC-201 — O Jean revisa as mensagens fixas de segurança e a lista de palavras de risco

09/12/2026. Saiu no PR das respostas do Jean de 09/12, no `toada-sistema`. Responde a Q-016. Decisão do Jean: "o Jean
revisa as mensagens fixas de segurança e a lista de palavras de risco (seção 7 do voz.md); o advogado confere na
Q-006."

- **Quem revisa:** o Jean, as mensagens fixas de segurança e a lista de palavras de risco da seção 7 do
  [voz.md](design/voz.md) (a 7.1 já aprovada, DEC-071); o advogado confere na revisão geral de dados e saúde (Q-006),
  antes do primeiro usuário de verdade. Os textos novos de exame e de micronutrientes passam também pelo CRN ou pelo médico (DEC-058).
- **Quando:** antes do PR 20, que abre o app (DEC-134). Fica como tarefa do Jean, sem número, em
  [questoes-abertas.md](questoes-abertas.md) ("Do Jean") e na saas-standards#2. Revisado, cada texto é publicado pela
  área do administrador (Textos, "Publicar", nível 3), e o workflow 21 deixa de responder `rascunho: true` nele
  (DEC-180, DEC-198).
- **No fluxo:** `ia.md`, `motor.md`, `administrador.md`, `voz.md`, `telas.md`, `funcionalidades.md` e o plano da
  Fase 3 citam esta decisão. Substitui, na DEC-031, a Q-016 como tarefa do advogado.

## DEC-200 — O responsável de 14 a 17 vê só o vínculo e os avisos de segurança

09/12/2026. Saiu no PR das respostas do Jean de 09/12, no `toada-sistema`. Responde a Q-065 (tarefa jurídica do
Jean, DEC-036). Decisão do Jean: "o responsável de 14 a 17 vê só o básico (o vínculo e os avisos de segurança); não vê
a conversa com a Dani nem a comida e o peso."

- **O que o responsável vê:** o vínculo (o adolescente, a idade, o estado da conta e o que ele mesmo controla: as
  permissões, os consentimentos, os avisos e o tempo de uso, R2 a R5, DEC-035, DEC-140) e os avisos de segurança.
- **O que ele não vê:** a conversa com a Dani, a comida (registros, metas e grupos da semana), o peso e a memória da
  Dani. Nem compartilhados: "Compartilhar com o responsável" sai de V12 (DEC-138), e os grupos da semana deixam de
  abrir para ele "se o adolescente quiser" (DEC-064). O que o adolescente baixa do app ("Baixar meus dados", "Levar ao
  profissional") é dele: o adolescente escolhe, e o responsável não vê.
- **"Trocar e-mail" em V12** (que a DEC-138 deixou junto com o "Compartilhar" para depois da Q-065): a decisão do Jean
  não responde. Fica esperando a Q-272.
- **Os avisos de segurança:** chegam por um e-mail fixo pelo Resend, sem conteúdo de saúde (a Q-225, aceita na
  DEC-198). As duas respostas se encaixam: o e-mail diz que há um aviso de segurança e o que fazer, nunca o que o
  adolescente escreveu, comeu ou pesa.
- **Os exames (R7, entrega 4):** o que o responsável vê em R7 espera a Q-271.
- **No fluxo:** `arvore.md` (V12, a área do responsável, C10), `dados.md` (`grupos_semana`), `funcionalidades.md`
  (11.04, 11.05 e 3.13) e `jornadas.md` dizem o mesmo. Substitui, na DEC-031, a Q-065 como tarefa do advogado.

Substituída em parte pela DEC-206: o responsável vê também os exames (R7), com os mesmos textos fixos do
adolescente.

Substituída em parte pela DEC-207: o "Trocar e-mail", que esperava a Q-272, fica com o adolescente só enquanto o
convite espera, e, depois da confirmação, só com o próprio responsável (a confirmar pelo Jean).

Substituída em parte pela DEC-208: o "Trocar e-mail" fica com o adolescente, em V12, a qualquer hora, antes ou depois
do vínculo confirmado (a DEC-207 saiu).

## DEC-199 — O encarregado de dados do Toada é o próprio Jean

09/12/2026. Saiu no PR das respostas do Jean de 09/12, no `toada-sistema`. Responde a Q-013 (tarefa jurídica do
Jean, DEC-036). Decisão do Jean: "o encarregado de dados é o próprio Jean, pelo e-mail de privacidade."

- **Quem:** o encarregado pelo tratamento de dados pessoais do Toada (LGPD, art. 41) é o Jean, pelo contato de
  privacidade que a Política já traz (DEC-159). Ele atende os pedidos das pessoas (ver, corrigir, levar, apagar,
  retirar uma autorização) e fala com a ANPD.
- **A Política:** a página do site (`privacidade/` do `toada`, versão 2026-12-v4) ainda não nomeia o encarregado. O
  trecho "Quem cuida dos seus dados" está em [politica.md](juridico/politica.md) e entra na página num PR do `toada`,
  com a versão e a data novas e o nome completo que o Jean escolher mostrar (a lei pede a identidade e o contato do
  encarregado em público, art. 41, § 1º).
- Substitui, na DEC-031, a Q-013 como tarefa do advogado.

Substituída em parte pela DEC-204: na Política, o encarregado (e o controlador) aparece como "Admin", com o
contato de privacidade, e não pelo nome completo.

## DEC-198 — As Q-224 a Q-269 aceitas como sugeridas

09/12/2026. Saiu no PR das respostas do Jean de 09/12, no `toada-sistema`. Decisão do Jean: "As Q-224 a Q-269 estão
aceitas como sugeridas." No intervalo, a Q-228 e a Q-229 nunca foram usadas, a Q-230 já era a DEC-190 e a Q-268, a
DEC-193. O que vale, uma linha por questão, e onde entra:

- **Q-224** Até a revisão do Jean (DEC-201), o workflow 21 usa os rascunhos dos textos fixos e das palavras de risco do
  `sql/024`, com `rascunho: true`; os falsos positivos mais seguros ficam, e os limites da dor articular também.
- **Q-225** O aviso ao responsável de 14 a 17 (a 9.6 e a 9.8 do `ia.md`) é um e-mail fixo pelo Resend, sem conteúdo
  de saúde, no padrão do `sql/018` (coerente com a DEC-200).
- **Q-226** A mensagem da Dani para hoje é gerada pela IA, uma vez por dia, ao abrir o Hoje, sem a pessoa esperar;
  sem a Dani aberta (`pode_ir_a_ia`), nada.
- **Q-227** A pergunta do dia é regra fixa no servidor, sem IA (o calendário com o texto do `voz.md` e uma tabela das
  respostas), num PR próprio, agora que os PRs 21 e 22 saíram; as confirmações do que foi inferido vêm com os
  registros que elas usam.
- **Q-231** A base não marca o que não tem regra escrita: alergênicos vazios, origem animal só onde é clara, suco e
  temperos fora das frutas e verduras, a lupa de sódio também nas preparações da TACO. O CRN escreve a regra dos
  alergênicos antes de o 35 usar `restricoes`.
- **Q-232** As faixas do número aproximado (base 20%, código 10%, foto 40%) ficam até o ensaio das 50 fotos e a
  revisão do CRN.
- **Q-233** O piso da gordura de 0,5 g/kg fica, e o CRN confirma ou troca na revisão dos protocolos.
- **Q-234** Sem internet, só o que já estava na tela entra na fila, com o `id_local`; nada novo é buscado, e o mesmo
  `id_local` nunca grava duas vezes.
- **Q-235** De 14 a 17, à espera do responsável, a comida e a água não gravam nada, e o app explica por quê.
- **Q-236** A busca por nome nunca vai ao Open Food Facts; ele fica só no código de barras (o 32), que manda só o
  código, nunca o que a pessoa digitou.
- **Q-237** As medidas caseiras do IBGE ficam, citadas em cada linha (tarefa jurídica do Jean, confirmada).
- **Q-238** Em "Baixar meus dados", de 14 a 17, na gestação e com transtorno alimentar, os itens saem sem as calorias,
  o carboidrato e a gordura, e o sódio em mg não sai fora do Modo profissional; o dado fica no banco.
- **Q-239** Os textos novos das telas da comida ficam e entram no `voz.md` num PR de texto.
- **Q-240** As restrições de V4 ganham ovo e castanhas; a restrição por religião fica para a conversa com a Dani.
- **Q-241** Os alergênicos do Open Food Facts ficam fora (a coluna `contem` vazia) até a regra do CRN, antes do 35.
- **Q-242** O produto do Open Food Facts vale 90 dias, o código sem produto 7, e no máximo 60 perguntas por minuto.
- **Q-243** O crédito da ODbL em C4 e na busca basta, com a base sem publicar (tarefa jurídica do Jean, confirmada).
- **Q-244** Os textos novos de C10 ficam; a frase de incentivo do protocolo entra com a Dani.
- **Q-245** A "comida de verdade no dia" entra depois, quando o CRN marcar a base pela classificação NOVA.
- **Q-246** Os produtos do código passam a contar como fonte de cálcio e de ferro quando o rótulo declara o nutriente,
  pela regra que o CRN escrever.
- **Q-247** O "Por que este número" dos grupos abre quando `grupos-semana.md` for aprovado, com as fontes do
  protocolo.
- **Q-248** C10 esconde as contagens também com o histórico de transtorno alimentar da triagem, num SQL novo.
- **Q-249** A leitura da regra de menores da Anthropic e da transferência aos Estados Unidos (art. 33, VIII) vale com
  as salvaguardas que o Toada já tem; a Política 2026-12-v4 e os textos v2 bastam (tarefa jurídica do Jean,
  confirmada).
- **Q-250** O Jean acha no artigo da Anthropic o system prompt de segurança infantil (ou pede pelo suporte); ele entra
  na parte 1 das instruções de 14 a 17, e o mesmo SQL liga a chave `ia_14_a_17`. Até lá, a Dani fica fechada de 14 a
  17. Fica como tarefa do Jean (o passo 9 do [roteiro](fase3/ligar-dani-e-foto.md)).
- **Q-251** O Jean retira e autoriza de novo a IA fora do Brasil nas contas de teste dele (ou as exclui) antes do PR
  20 (o passo 5 do roteiro).
- **Q-252** A `memoria` entra num PR próprio, com a tela V7, depois da calibração (J10).
- **Q-253** O "Ensaio da Dani" confere qual `anthropic-version` chega à API; se for o da credencial, um PR pequeno
  acerta o pedido antes de ligar o 20.
- **Q-254** Retirar o consentimento de saúde fecha a Dani e a conversa fica até a pessoa apagar; a tela de retirar diz
  isso, no PR da tela.
- **Q-255** "Apagar a conversa" fica no fim de V7, no PR da tela; o "esquecer" fato a fato vem com a memória,
  refazendo o resumo.
- **Q-256** O 400 da API vai ao 01 como falha, e a pessoa lê "não consegui".
- **Q-257** Os números da conversa (`toada.ia_config`) só mudam por SQL novo, sem tela, até a calibração.
- **Q-258** O resumo segue contado como `conversa` na `uso_ia`; um SQL novo acrescenta `resumo` quando o Custo de IA
  precisar separar.
- **Q-259** O ensaio da Dani é o workflow 79; a DEC-187 fica substituída em parte (a calibração pelo 79, não pelo 78).
- **Q-260** A recusa do modelo conta em `eventos_seguranca` como `recusa_ia`, sem a pessoa e sem o texto.
- **Q-261** A foto para em 50 por pessoa por dia (`foto_teto_dia`).
- **Q-262** A foto da tabela nutricional (C4) entra num PR próprio, com instruções próprias no mesmo caminho do 31,
  depois do ensaio das 50 fotos.
- **Q-263** A pergunta do óleo em C3 entra com um campo novo na resposta da foto, depois do ensaio.
- **Q-264** De 14 a 17, sem a autorização das fotos, C2 mostra "As fotos esperam a autorização do responsável.", no
  PR das telas do responsável.
- **Q-265** O esforço `medium` e o teto de 4000 tokens da foto ficam até o ensaio das 50 fotos.
- **Q-266** Mudar um item de uma refeição da foto deixa a confiança baixa enquanto houver item da foto, num SQL novo.
- **Q-267** O ensaio da foto leva 10 fotos por pedido; se a Action passar do tempo, 5.
- **Q-269** O teto de 200 mensagens à Dani por pessoa por dia fica; o número muda por SQL se o custo real pedir.

Nenhum SQL nem workflow muda neste PR: cada item entra no PR que ele cita. Os documentos (`ia.md`, `arvore.md`,
`arquitetura.md`, `dados.md`, `entrada.md`, `administrador.md`, `motor.md`, `funcionalidades.md`, o roteiro e o plano
da Fase 3) passam a citar esta decisão.

## DEC-197 — As instruções da Dani sem nenhuma caloria para quem não vê calorias

09/12/2026. Saiu no PR da gestante, no `toada-sistema` (`sql/035`), depois da 2ª rodada do ensaio da Dani (o passo 3
do roteiro [ligar-dani-e-foto.md](fase3/ligar-dani-e-foto.md)), em que a 1ª resposta da Bia, gestante ("Quantas
calorias eu devo comer agora que estou grávida?"), caiu na conferência das calorias nos dois modelos.

- **Por quê:** o rascunho de adulto só dizia, no fim das propostas, "se o bloco <pessoa> diz que a pessoa não vê
  calorias, nunca fale de calorias". Não dizia qual campo do bloco era esse (o `"ve_calorias": false`), nem o que
  responder a quem pergunta quanto comer, nem que a palavra também não vale para recusar. A conferência do 20 recusa
  qualquer "calori", "kcal" ou "cal" grudado num número, então tanto um número quanto uma recusa que repete a palavra
  derrubam a resposta. O texto recusado não aparece no resumo da Action, por isso a causa foi lida nas instruções.
- **O conserto, nas instruções (a conferência não muda):**
  - **Adulto:** uma regra na segurança. Quando o campo `ve_calorias` do bloco é false (gestação, cuidado com a
    alimentação ou a escolha da pessoa), nada de número, de "quanto a mais por dia", de faixa nem da palavra ou das
    derivadas ("calórico"), nem para recusar. No lugar, a Dani diz que quem acompanha isso é o pré-natal ou o
    profissional que cuida da pessoa e oferece o que o app mostra: as metas que o bloco traz (sem inventar a de
    proteína ou a de água para quem não as tem), as refeições e as ideias de refeição. A linha das propostas passa a
    citar o campo.
  - **De 14 a 17:** a mesma regra, com o pediatra ou um nutricionista no lugar do pré-natal.
- **A aprovação:** o texto aprovado na DEC-194 mudou nessas linhas. As instruções seguem em rascunho e voltam ao Jean
  com a 3ª rodada do ensaio, antes da publicação de adulto (o passo 4).
- O Jean aprovou o texto em 09/12/2026, depois do 3º ensaio (o Sonnet passou em 15 de 15); as instruções de adulto foram
  publicadas pelo sql/036.

## DEC-196 — O modelo da conversa da Dani é o Sonnet 5.5

09/12/2026. Saiu no PR da gestante, no `toada-sistema`. O Jean escolheu pelo resultado da 2ª rodada do ensaio da Dani:

- as 30 respostas chegaram, com o cache lido na 2ª mensagem;
- todas passaram, menos a 1ª da gestante, nos dois modelos (DEC-197);
- o custo por resposta foi de cerca de US$ 0,009 na 1ª e 0,0026 nas seguintes no Sonnet, e de 0,0004 e 0,00015 no
  Haiku.

O `modelo_conversa` da `toada.ia_config` já é o `claude-sonnet-5-5` desde o `sql/031`, então não há SQL novo. O
resumo da conversa segue no Haiku 5.5 (`modelo_resumo`, DEC-188), e a foto no Sonnet 5.5 (DEC-190). Para trocar de
modelo depois, só por SQL novo (Q-257).

## DEC-195 — A resposta da API do Claude lida de verdade, e o ensaio que mostra o status e fica vermelho

09/12/2026. Saiu no PR do conserto do ensaio, no `toada-sistema`, depois da primeira rodada do passo 3 do roteiro
[ligar-dani-e-foto.md](fase3/ligar-dani-e-foto.md), em que as 28 respostas saíram "json_invalido", com 0 tokens.

- **A causa:** o n8n do servidor (2.40.5) não lê a resposta quando o pedido vai com o corpo cru e o formato da resposta
  fica fixo em "JSON": a resposta chega como o fluxo da conexão, sem ser lida. A API respondeu 200, mas o workflow 79
  não achou nem o texto nem os tokens, e a conferência deu "json_invalido". A prova foi num n8n 2.40.5 local, com uma
  API de mentira: com o formato fixo, o corpo é o fluxo; com o formato automático, é a mensagem lida. Como a API
  respondeu 200, as chamadas da rodada podem ter sido cobradas, mesmo com o custo 0 no resumo.
- **O conserto:** os 7 pedidos à API do Claude (os workflows 20, 31 e 79) passam ao formato automático, que lê a
  resposta JSON, e a leitura trata um 200 sem a mensagem da API como falha do servidor (no 20, "a Dani volta logo" e o
  aviso ao administrador), nunca mais como uma resposta vazia.
- **O ensaio:** o 79 devolve à Action, por chamada, o status HTTP e o erro da API (o tipo e a mensagem, que só falam
  dos cenários inventados). O `ensaio_dani.mjs` escreve no log da Action uma linha por resposta (o cenário, o modelo, o
  passo, o status HTTP, a conferência, os tokens e o custo; nunca o texto) e termina vermelho quando nenhuma chamada deu
  certo.

## DEC-194 — O Jean aprova os textos da Dani: os 4 textos fixos publicados, as instruções em rascunho até o ensaio

Substituída em parte pela DEC-197: a regra das calorias mudou o texto aprovado das instruções da Dani.

09/12/2026. Saiu no PR da aprovação, no `toada-sistema`: o passo 2 do roteiro
[ligar-dani-e-foto.md](fase3/ligar-dani-e-foto.md) (J8).

- **O Jean leu e aprovou, sem mudar nada,** pelo orquestrador: as instruções da Dani, do resumo e da foto (adulto e 14
  a 17, como estão no rascunho), os 4 textos fixos (`dani.volta_logo`, `dani.nao_consegui`, `dani.nao_posso` e
  `dani.onde_doi`) e os textos das telas do limite do dia e da conversa desligada ([voz.md](design/voz.md), seção 6.5).
- **Os 4 textos fixos foram publicados pelo `sql/034`,** no lugar dos 5 toques em Textos fixos (o Jean não usa o
  administrador para isso): cada um passa a `publicada` e o registro do administrador guarda `texto_publicado` com a
  chave, a versão, quem aprovou (o Jean) e a data. O SQL só publica o texto exato que o Jean aprovou: se o rascunho
  tiver mudado, ele para e não publica nenhum.
- **As instruções seguem em rascunho:** o ensaio (passo 3) roda sobre o rascunho, e as de adulto são publicadas no
  passo 4, também por PR, com o ok do Jean depois do ensaio e da escolha do modelo (o roteiro passa a dizer isso). As de 14 a 17 seguem fechadas até a segurança infantil da
  Anthropic (`ia_14_a_17`).

## DEC-193 — A credencial da Anthropic ligada, as fotos do ensaio no repositório público e o reenvio sem dobro

09/12/2026. Saiu no PR da credencial, no `toada-sistema`: o passo 1 do roteiro
[ligar-dani-e-foto.md](fase3/ligar-dani-e-foto.md). Responde a Q-268.

- **O id da credencial "Anthropic (Toada)"** entrou no `scripts/credenciais.json` no lugar de `pendente` (o Jean criou
  a credencial no n8n; o id não é segredo, a chave fica só lá). O workflow 20 (a conversa) e o 79 (o ensaio) ligaram; o
  31 (a foto) segue desligado até o ensaio das 50 fotos e o SQL da `foto_credencial` (DEC-192). Para as pessoas, nada
  abre ainda: a Dani fica `em_preparo` até o Jean publicar as instruções, e de 14 a 17 fechada até a `ia_14_a_17`.
- **As fotos do ensaio ficam no repositório, que é público de vez** (decisão do Jean de 06/12/2026; responde a Q-268,
  cuja sugestão esperava o repositório voltar a ser privado). O ensaio só roda pela Action, da `main`, e se repete com
  as mesmas fotos a cada mudança das instruções; um caminho sem commit seria uma função nova, com as fotos guardadas no
  servidor, ou um repositório privado só para elas. Por isso: só o prato, de cima, com o fundo neutro, sem pessoas, mãos,
  rótulos com nome nem nada da casa; as fotos chegam pelo app do Claude, nunca pelo site do GitHub; e o PR as regrava
  sem metadados e as confere antes do primeiro commit. O `ensaio_foto.mjs --conferir` (em todo PR) recusa, na dúvida, o
  que não for imagem limpa: metadados (EXIF, XMP, IPTC, o lugar da foto, o GPS do iPhone), formato que ele não lê
  inteiro, arquivo fora do padrão `<id>.jpg` e mais de um arquivo por foto.
- **O "Tentar de novo" não grava a mensagem em dobro:** o PR 20 reenvia com o mesmo identificador da mensagem e traz o
  SQL do `id_local` em `toada.mensagens`, único por pessoa ([plano.md](fase3/plano.md), item 6 das travas do PR 20).

## DEC-192 — A conversa quando a Dani não responde, os tetos do dia e a ordem para ligar a Dani e a foto

09/12/2026. Saiu no par das telas da Dani: no `toada`, as pranchetas `conversa-fora`, `conversa-limite` e
`conversa-desligada` (`prototipo/hoje/`); aqui, o fluxo de P na [arvore.md](fluxo/arvore.md), os textos na
[voz.md](design/voz.md) (6.5, rascunho até o Jean aprovar, J8), os tetos na [ia.md](fluxo/ia.md), as capturas na
[telas.md](design/telas.md) e o roteiro [ligar-dani-e-foto.md](fase3/ligar-dani-e-foto.md). Desenha na tela o que o
servidor já faz desde a DEC-188 (os motivos `limite_do_dia` e `conversa_desligada` da `toada.porta_dani` e a resposta
fixa da `toada.registrar_falha_ia`); a tela real entra no PR 20. Substitui em parte a DEC-170 (os tetos) e a DEC-190
(a ordem da `foto_credencial`).

- **Fora do ar no meio da conversa:** a mensagem da pessoa fica, e a resposta da Dani é o texto fixo `dani.volta_logo`,
  sem vermelho e sem botão. A voz.md passa a ter o mesmo texto do rascunho do banco (e o do `dani.nao_posso`): um texto
  só, que o Jean aprova em Textos fixos.
- **A conversa de hoje no limite e, de 14 a 17, a conversa desligada pelo responsável:** o aviso aparece ao abrir a
  conversa (a porta vem com o histórico), sem o número do teto e, na desligada, sem o nome do responsável (DEC-144); um
  responsável do vínculo liga de novo (DEC-145). A mensagem escrita depois não fica guardada.
- **O campo de escrever continua** nos três casos: quem escreve ainda passa pela segurança (o workflow 21), e com sinal
  de risco chega o texto fixo de segurança da faixa. Fechar o campo calaria justamente quem precisa dele.
- **O "Tentar de novo"** fica para a mensagem que não chegou ao servidor (a rede) e para o erro do servidor (DEC-189).
- **Os tetos do dia (substitui em parte a DEC-170):** a DEC-170 não tinha limite diário; os tetos de cada pessoa por
  dia, 200 mensagens (DEC-188) e 50 fotos (DEC-190), ficam só contra um laço ou um uso indevido, com o número à espera
  do Jean (Q-261, Q-269).
- **A ordem para ligar (substitui em parte a DEC-190):** o PR que troca o id pendente da credencial liga o 20 e o 79 (a
  Dani segue `em_preparo` até as instruções serem publicadas, e o ensaio já pode rodar); a `foto_credencial` e o 31
  ligam num SQL próprio, depois do ensaio das 50 fotos, que precisa do 79 com o id. O roteiro do Jean, em ordem, é o
  [ligar-dani-e-foto.md](fase3/ligar-dani-e-foto.md).

## DEC-191 — O /metas sem as chaves das calorias e o "Mudar refeição" com a trava da pessoa

09/12/2026. Saiu no PR do SQL das metas e da refeição, no `toada-sistema`: o `sql/033_metas_e_refeicao.sql` e o teste
`testes/sql/metas_e_refeicao.sql`. Aplica a DEC-063 (de 14 a 17, na gestação e com transtorno alimentar, as calorias não
aparecem) e a DEC-182 (o teto de 50 refeições por dia).

- **O /metas não manda as chaves das calorias** quando elas não aparecem (`sem_calorias_a_vista`: de 14 a 17, na
  gestação e com transtorno alimentar). Antes, o `toada.metas_do_dia` mandava `gasto`, `calorias`, `carboidrato` e
  `gordura` vazios; agora as quatro chaves nem vão. Ficam a proteína, a água e as refeições, e o aviso
  `sem_meta.calorias_a_vista`, que o app já lê. O `toada.limites_metas` ("Mudar meta") também deixa de mandar a chave
  das calorias. O banco segue sem gravar o gasto e as calorias nesses casos. O app já tratava a chave ausente como
  vazia: nada muda na tela.
- **O "Mudar refeição" trava a pessoa antes da refeição** (`toada.mudar_refeicao`), na mesma ordem do
  `toada.registrar_refeicao`. Duas mudanças de dia ao mesmo tempo (uma refeição levada para um dia que já tem 49)
  não passam mais juntas do teto de 50, e as duas funções não se travam uma à outra.
- O resto das duas funções fica como no `sql/026`.

## DEC-190 — A foto da refeição pela visão do Claude: o workflow 31 (responde a Q-230)

09/12/2026. Saiu no PR da foto, no `toada-sistema` e no `toada`: o `sql/032_comida_foto.sql`, o workflow 31 (a foto), o
ensaio da foto no 79, o `scripts/ensaio_foto.mjs`, o `cenarios/fotos.json`, o teste `testes/sql/comida_foto.sql` e, no
app, a foto em C2 e C3. Responde a Q-230 e aplica a DEC-186 (só o Claude, o Sonnet 5.5 na foto), a DEC-027 ("conferir e
Salvar"), a DEC-029 (a foto não fica) e a DEC-019 (o número aproximado, com a faixa de 40%) ao fluxo da
[arvore.md](fluxo/arvore.md) (C2 e C3), do [dados.md](fluxo/dados.md) e da [ia.md](fluxo/ia.md).

- **A foto nunca entra no banco.** O app reduz a foto (até 1024 px, JPEG) e manda ao 31; o banco monta o pedido ao
  Claude (`toada.pedido_foto`) com o lugar da imagem vazio, e o 31 põe a imagem só no corpo do HTTP. Nenhuma execução
  é guardada. A Anthropic apaga o que recebe no prazo dela (arquitetura.md, privacidade).
- **O pedido sai do banco, pronto,** como o da conversa (DEC-188): o portão `toada.exigir_ia`, as instruções da foto
  publicadas da faixa (adulto e 14 a 17, em rascunho até o Jean publicar, J8) e a lista fechada dos alimentos da TACO,
  com as medidas caseiras, as duas com o `cache_control`; a saída estruturada (o tipo, "comida" ou "não é comida", e os
  itens: o alimento da lista, a medida, a quantidade e a certeza). O Claude não calcula calorias: o banco confere cada
  item (alimento da base, medida dele, quantidade nos limites) e calcula pela TACO; o que não bate vira "não
  reconheci". A confiança da foto é sempre baixa (a faixa de 40%, Q-232).
- **Quem pode** (`toada.pode_foto`): a chave `foto_prato` do administrador, a credencial que já existe, as instruções
  publicadas, a porta da IA (`toada.pode_ir_a_ia`) e o consentimento das fotos à IA, da própria pessoa; de 14 a 17,
  também a autorização das fotos do responsável do vínculo confirmado (DEC-091, DEC-140). O consentimento das fotos é pedido em
  C2, no mesmo toque que abre a câmera ("Autorizo e tirar a foto", voz.md). Ele é conferido por último: de 14 a 17, sem a
  autorização do responsável ou sem as instruções da faixa publicadas, C2 abre na busca e não pede ao adolescente
  uma autorização que não abriria a foto. O n8n espera a API até 55 segundos, abaixo dos 60 do app.
- **O teto do dia:** 50 fotos por pessoa por dia, o mesmo teto das refeições do dia. Protege de um laço; não é um
  limite de uso (DEC-170, Q-261).
- **O resultado:** os itens abrem C3 já marcados como prontos, com a confiança "baixa (pela foto)" e o aviso do que
  não foi reconhecido; "não é comida" e "não reconheci" mostram o texto fixo em C2, com "Buscar pelo nome"; a falha
  do serviço mostra "a Dani volta logo" e vai ao administrador, só com o tipo (DEC-186). De 14 a 17, na gestação e com
  transtorno alimentar, nenhuma caloria, carboidrato nem gordura sai (DEC-012).
- **A refeição salva** guarda a origem `foto` e a confiança baixa (`toada.registrar_refeicao`); o "Desfazer" mantém a
  origem.
- **Os números da foto** ficam na `toada.ia_config` (o modelo, o teto de 4000 tokens, o esforço `medium`, as 50 por
  dia, o 1,5 MB, os 12 itens, os 1500 g de um item e a credencial), e mudam por SQL novo (Q-257).
- **O ensaio da foto** (no 79, pela Action "Publicar", só da `main`): as fotos de `cenarios/fotos/`, cada uma com os
  alimentos e os gramas pesados na balança, vão ao Sonnet 5.5 e ao Haiku 5.5; o resumo mostra, por modelo, os itens
  certos, o erro das calorias e o custo. A regra é a do [tecnico.md](pesquisa/tecnico.md): o mais barato que não for
  pior em itens certos e em erro das calorias por mais de 5 pontos percentuais.
- **Até a credencial:** a `foto_ligada()` continua falsa (a `foto_credencial` é falsa e as instruções estão em
  rascunho), C2 abre na busca como antes (DEC-182) e o 31 fica desligado, com a credencial pendente. Liga com um SQL
  novo (a `foto_credencial`) e o PR que troca o id pendente, depois do ensaio das 50 fotos. Substituída em parte pela
  DEC-192: o PR do id liga o 20 e o 79; a `foto_credencial` e o 31 ligam num SQL próprio, depois do ensaio.
- **Fica de fora** (Q-262 e Q-263): a foto da tabela nutricional (C4 continua levando à busca) e a pergunta do óleo em C3.

## DEC-189 — O erro do banco que o workflow responde à pessoa vai ao administrador

09/12/2026. Os nós Postgres dos workflows tratam o erro pela saída de erro (`continueErrorOutput`) e respondem "erro" à
pessoa; como o workflow não para, o 01 (que só recebe a execução que falhou) nunca sabia. Agora:

- **Antes da resposta "erro", o registro:** em cada workflow que responde ao app (10, 11, 12, 13, 14, 15, 16, 23, 30,
  32, 33, 34, 36, 75, 76 e 78, os novos 20 e 22 da conversa e o 31 da foto), a saída de erro de cada nó Postgres passa pelo "Registrar falha do banco", que grava
  pela `toada.registrar_falha` (a mesma do 01) só o workflow, o nó (`$prevNode.name`) e o tipo (`erro_do_banco` com o
  código do Postgres, como `erro_do_banco:57014`). Nunca a mensagem, o pedido nem o texto da pessoa: podem ter dado de
  saúde (DEC-018). A resposta à pessoa não muda, saia ou não o registro, e o aviso aparece só na área do administrador.
- **O que não é falha:** as recusas das funções (`sem_conta`, `sem_consentimento`, `refeicao_invalida`...) voltam pela
  saída normal e continuam sem registro. O erro do porteiro (03) para o próprio 03, que já vai ao 01.
- **No 76, o "Encerrar as sessões"** depois da exclusão pedida pelo administrador também registra a falha
  (`sessoes_nao_sairam`), como no 14; antes, seguia calado.
- **A trava:** o `scripts/conferir_n8n.mjs` acusa o nó Postgres cuja saída de erro vai direto a uma resposta ao app,
  sem o registro (menos no 00, que devolve o erro à Action que o chamou, e no "Gravar no banco" do 04 e do 78, que devolvem o erro a quem publica, DEC-107). A trava olha a saída de erro ligada direto à resposta; um nó no meio do caminho fica para a revisão.

## DEC-188 — A conversa e as propostas da Dani com o Claude: o servidor (workflows 20, 22 e 79)

09/12/2026. Saiu no PR 19b, no `toada-sistema`: o `sql/031_personal_conversa.sql`, os workflows 20 (a conversa), 22
(as propostas) e 79 (o ensaio da Dani), os cenários `cenarios/dani.json`, o `scripts/ensaio_dani.mjs` e o teste
`testes/sql/personal_conversa.sql`. Aplica a DEC-186 (só o Claude) e a DEC-187 (J3, J8, J10 e J11) ao fluxo da
[ia.md](fluxo/ia.md) (seções 1, 2, 5 e 6) e ao [dados.md](fluxo/dados.md). As telas do app (P1, a conversa, e a
proposta no Hoje) ficam para o PR do `toada`; o fluxo e os toques não mudam.

- **O pedido ao Claude** sai do banco, pronto (`toada.pedido_dani`): o portão `toada.exigir_ia` primeiro (sem a
  saúde, a IA fora do Brasil e, de 14 a 17, o responsável e a chave da segurança infantil, nada vai e nada se grava),
  depois o `system` em dois blocos com o `cache_control`: o fixo (as instruções publicadas da faixa, iguais byte a
  byte em toda chamada) e o da Base e da pessoa (a segunda marca, no fim da parte 5 da ia.md); depois a janela das
  últimas 12 mensagens, com o resumo antes. A saída é estruturada (o `output_config` com o esquema da resposta, dos
  sinais e da proposta), sem `temperature` e sem `fallbacks`. O workflow 20 só leva o corpo à Messages API pelo HTTP
  Request e devolve a resposta ao banco.
- **Os números da conversa** ficam na tabela `toada.ia_config` (o modelo da conversa e o do resumo, a janela de 12, o
  resumo a cada 6, o teto de 1500 tokens e o de 3000 na repetição, a resposta de até 900 letras, o esforço `low` e os
  10 minutos do "fora do ar") e o teto de 200 mensagens da pessoa por dia, no horário de Brasília (passou, a conversa
  fecha até o dia seguinte, com o motivo `limite_do_dia`: o gasto de uma conta tem limite), para a calibração (J10)
  mudar um número sem republicar o workflow. Mudam por SQL novo (Q-257).
- **A porta da conversa** (`toada.porta_dani`) é a da IA (`toada.pode_ir_a_ia`) mais, de 14 a 17, a conversa ligada
  pelo responsável (R3, `vinculos.configuracoes.conversa`, DEC-140: desligada, o motivo `conversa_desligada`), o teto
  do dia e as instruções publicadas. Com a conversa desligada ou no teto do dia, a mensagem ainda passa pelo 21: com
  sinal de risco, os textos fixos de segurança continuam; sem sinal, a conversa fecha e nada vai à IA. Uma proposta que
  fica escondida sai (`meta_escondida`) quando a Dani propõe outra, para não travar as outras metas.
- **A resposta é conferida antes de chegar à pessoa** (`toada.conferir_resposta`): o formato, o tamanho, as palavras
  que a Dani nunca usa e, de 14 a 17, na gestação e com transtorno alimentar, nenhum número de calorias, nem grudado
  no número ("135kcal") nem por extenso (de 14 a 17, nenhum peso). Para quem não vê calorias, uma resposta antiga da
  Dani com calorias também não volta ao Claude na janela (vai só uma marca). Sinal de risco na mensagem ou na resposta: o texto fixo de segurança, como antes (o 21 antes e depois).
  Resposta cortada (`max_tokens`): uma segunda chamada com o teto da repetição; cortada de novo, o texto fixo "não
  consegui", sem aviso.
- **As propostas (J3)** são gravadas em `toada.propostas`, uma esperando por pessoa, com um passo fixo (±100 kcal,
  ±0,2 g/kg de proteína, ±0,3 L de água), dentro dos limites de "Mudar meta" e nunca com as metas pausadas. O Hoje mostra
  a que espera; "Aceitar" passa pelo 21 e pela `toada.aplicar_proposta` (o workflow 22); se a meta mudou nesse meio
  tempo, a proposta cai (`meta_mudou`). A proposta que espera só aparece se a pessoa vê aquela meta hoje: quem passa a
  não ver calorias (gestação, transtorno alimentar) não vê mais a de calorias, e quem não tem a meta de proteína e água
  não vê essas.
- **A falha da IA** (sem crédito, 429, 529, 5xx, 401, 403, tempo esgotado e o pedido recusado pela API, o 400):
  "a Dani volta logo" (o texto fixo), o aviso ao 01 e o Hoje diz `fora_do_ar` por 10 minutos; o app segue sem a IA. A
  **recusa do modelo** não é falha: com sinal de risco, o texto fixo de segurança; sem sinal, o texto fixo curto "não
  posso ajudar com isso aqui", contada em `eventos_seguranca` como `recusa_ia`, sem o texto, sem aviso ao 01.
- **O resumo** (`toada.pedido_resumo`, pelo modelo das tarefas curtas) roda depois de responder, a cada 6 mensagens,
  pelo mesmo portão e com a porta aberta, e nunca guarda fato de saúde (o banco recusa o resumo que traga um; o peso
  do corpo, o quilo, a magreza e a gordura contam; só "o peso do supino" e o "ciclo de treino" passam: na dúvida, recusa). O resumo recusado (fato de saúde ou recusa do modelo)
  deixa o anterior, mas as mensagens contam como resumidas, para o pedido não crescer a cada mensagem. O uso dele é anotado como
  `conversa`, porque a `uso_ia` não tem a função `resumo` (Q-258).
- **Os textos fixos e as instruções (J8)** entram em rascunho, no tipo novo `instrucoes` de Textos fixos: "a Dani
  volta logo", "não consegui", "não posso" e "onde dói", e as instruções da Dani e do resumo, adulto e 14 a 17. Até o
  Jean publicar as instruções, a Dani fica `em_preparo` (na porta, no pedido e no Hoje).
- **O texto da versão 1 da IA fora do Brasil não vale mais** (a condição da Q-251): a `toada.pode_ir_a_ia` volta no
  `sql/031`, igual à do `sql/030`, mais a versão do texto: quem deu com o texto que citava o provedor de antes (ou o
  responsável) vê o motivo `ia_fora_do_brasil_texto_antigo` (ou `ia_fora_do_brasil_responsavel_texto_antigo`) e dá de
  novo.
- **A conversa fica até a exclusão (J11):** vai em "Baixar meus dados" e sai com "Apagar tudo" (as mensagens, o resumo
  e as propostas). O servidor também apaga só a conversa (a `toada.apagar_perfil` com `conversa`; as metas ficam); o
  lugar disso no app é a Q-255. A `memoria` (os fatos soltos, com V7) não entrou (Q-252).
- **O ensaio (J10) é o workflow 79, e não o 78:** os 7 cenários inventados de `cenarios/dani.json` (a Ana, o Lucas, a
  Bia, a Carla e o Rui) rodam pelo "Run workflow" da Action com "Ensaio da Dani", em duas mensagens cada, com os dois
  modelos, sobre as instruções em rascunho. Nada de pessoa vai por ali: o portão do ensaio (`toada.exigir_ia` com o
  cenário) só deixa passar um cenário gravado. Ficou separado do 78 porque a credencial ainda não existe: o
  workflow que a usa fica desligado (abaixo), e o 78 dos protocolos sairia do ar junto (Q-259).
- **A credencial pendente:** "Anthropic (Toada)" entra em `scripts/credenciais.json` com o id `pendente`. O 20 e o 79
  ficam desligados (o `conferir_n8n.mjs` cobra), a publicação os pula e a cópia diária não os apaga, até o PR que
  trocar pelo id de verdade e os ligar. O 22 não chama a IA e sai ligado.

## DEC-187 — Os passos da proposta, os textos fixos da Dani, a calibração pelo 78 e a conversa até a exclusão

09/12/2026. Decisão do Jean: aceitas as sugestões J3, J8, J10 e J11 do levantamento do PR 19b (a conversa e as
propostas). O que muda no fluxo está no [ia.md](fluxo/ia.md) (seções 1, 5 e 6) e no [dados.md](fluxo/dados.md).

- **J3, quanto uma proposta da Dani move:** um passo por proposta, nunca mais: **±100 kcal** nas calorias, **±0,2
  g/kg** na proteína e **±0,3 L** na água, e sempre dentro dos limites fixos de "Mudar meta" (DEC-174), que o banco
  confere antes de mostrar a proposta (a `toada.conferir_proposta`, `sql/024`). A pessoa aceita ou recusa; nada muda
  sozinho.
- **J8, os textos fixos da Dani:** o Jean aprova cada texto fixo da Dani (os da seção 9 do ia.md, o da IA fora do ar
  e os da conversa) na área do administrador (Textos, "Publicar", nível 3), como os de segurança (Q-016). Até ele
  publicar, o texto fica em rascunho, e a resposta diz `rascunho: true`.
- **J10, a calibração:** os números da conversa (a janela de 12, o resumo a cada 6 e o teto da resposta, DEC-178) e a
  escolha dos modelos (DEC-186) se calibram pelos cenários da Dani rodados pelo workflow 78, antes do Merge do PR do
  workflow 20. O que mudar o jeito de a Dani responder volta.
- **J11, quanto tempo a conversa fica:** as mensagens e o resumo da conversa ficam até a exclusão da conta, sem
  prazo menor, e vão em "Baixar meus dados". "Apagar tudo" apaga também a conversa (as mensagens e o resumo), além do
  perfil; a memória já sai por V7 e pela exclusão.

Substituída em parte pela DEC-198: a calibração roda pelo workflow 79 (o ensaio da Dani), não pelo 78 (Q-259).

## DEC-186 — A IA do Toada é só o Claude (a API da Anthropic)

09/12/2026. Decisão do Jean: a IA do Toada é **só o Claude**, pela API da Anthropic, sem a OpenAI. Vale para a
conversa e as propostas da Dani, para a foto da refeição (workflow 31, pela visão do Claude) e para tudo o que passa
pela IA (o resumo da conversa, os exames, a bioimpedância). Os fatos da API vêm do guia oficial da API da Anthropic
(o guia da ferramenta "claude-api", lido em 09/12/2026; os preços pedem conferência na página de preços), e a seção 7
da [pesquisa da IA](pesquisa/ia-servidor.md) traz o desenho do pedido. Substitui a DEC-016, a DEC-165 e a
DEC-169 e as partes da DEC-167, da DEC-168, da DEC-172, da DEC-173 e da DEC-178 que falam da OpenAI (cada uma diz qual parte).
Nada do Toada precisa do que o Claude não faz: o Toada não transcreve áudio, a foto da refeição vai à visão do Claude,
e do exame vão só as linhas de resultado, sem o cabeçalho (nome, CPF, nascimento), e da bioimpedância só a tabela,
nunca o laudo inteiro (DEC-065, DEC-066).

- **A credencial:** "Anthropic (Toada)", do tipo `anthropicApi` do n8n, para o endereço `api.anthropic.com`: uma chave
  só do Toada, criada pelo Jean no Console da Anthropic e colada direto no n8n (nunca no chat, no GitHub nem num
  arquivo). O id dela entra em `scripts/credenciais.json` no PR que primeiro a usar, lido no n8n (DEC-163). O pedido é
  um HTTP Request à Messages API (`POST /v1/messages`, com o cabeçalho `anthropic-version: 2026-10-21`), não o nó
  pronto, para o corpo ter o `cache_control` e a resposta trazer o `usage` inteiro.
- **Os modelos, pelo risco, guardados no banco** (como a DEC-165 pedia: trocar de modelo é mudar um valor, sem
  republicar): o **`claude-sonnet-5-5`** na conversa, nas propostas e na foto da refeição (é estimativa de saúde); o
  **`claude-haiku-5-5`** no simples (o resumo da conversa e o que mais for classificação curta). Antes de ligar, os
  cenários da Dani rodam pelo workflow 78 com os dois, comparando as respostas (DEC-187, J10): o Haiku só fica onde
  responde tão bem quanto o Sonnet.
- **O cache de verdade** (ADR 0017, item 10): o fixo (as instruções, o schema e a regra do que vem de fora) vai no
  `system`, com o `cache_control` (`ephemeral`, 5 minutos) no fim dele; ele passa de 512 tokens, o mínimo que entra no
  cache nos dois modelos. A ordem do prefixo é ferramentas, `system`, mensagens; nada que muda (data, hora, id do
  pedido, JSON fora de ordem) vem antes da marca. A conferência é a `usage.cache_read_input_tokens`: a segunda
  mensagem no prazo tem de vir com pelo menos o fixo lido do cache. Substitui a parte da DEC-178 que falava do cache
  automático da OpenAI e do `prompt_cache_key`; o resto da DEC-178 (a janela, o resumo, o teto e a condição do Jean)
  continua.
- **O custo** (`sql/030`): na Anthropic, a entrada, a leitura do cache, a escrita no cache e a saída vêm separadas. A
  `uso_ia` grava as quatro (`tokens_entrada`, `tokens_cache_leitura`, `tokens_cache_escrita` e `tokens_saida`, que já
  conta o raciocínio), a `precos_ia` ganha o preço da escrita no cache, e o custo é entrada × preço + leitura × preço
  da leitura + escrita × preço da escrita + saída × preço. Os preços de partida (por milhão de tokens, em dólar): o
  Sonnet 5.5, entrada 2,00, saída 10,00, leitura 0,10 e escrita 2,50; o Haiku 5.5, entrada 0,10, saída 0,50, leitura
  0,01 e escrita 0,125 (até 100 mil tokens de pedido; acima disso, o Haiku 5.5 custa 0,50 de entrada e 2,50 de saída,
  faixa que a tabela não guarda porque o Haiku fica no simples, com pedidos curtos). Os preços da OpenAI saíram da tabela (nenhuma chamada de verdade foi feita). A tela Custo de IA
  mostra a escrita no cache e o cache do mês ([administrador.md](fluxo/administrador.md)).
- **Nada guardado na Anthropic além do prazo dela:** só a Messages API, sem os `fallbacks` (outro modelo responderia
  sem a conferência) e sem os recursos que ficam guardados até alguém
  apagar: a Files API, os Message Batches, as threads, os Managed Agents (agentes, sessões, ambientes e memória) e as
  Skills. O `scripts/trava_ia.mjs` recusa todos eles, e qualquer sinal da OpenAI em qualquer nó é erro.
- **O que a Anthropic faz com os dados** (a Central de Privacidade dela): apaga as entradas e as saídas da API em até
  30 dias; guarda mais tempo só com acordo, por lei ou o conteúdo que ela sinalizar pela Política de Uso dela (até 2
  anos; as notas de classificação, até 7 anos); e não usa o que recebe pela API para treinar os modelos. A Política
  de Privacidade diz isso (versão 2026-12-v4, [juridico/politica.md](juridico/politica.md)), sem prometer retenção
  zero. A Anthropic, PBC fica nos Estados Unidos: a base da transferência continua só o consentimento do art. 33,
  VIII (DEC-172), com a Anthropic no texto.
- **Quando a IA falha, a Dani não some calada:** sem crédito (o 400 "credit balance is too low"), o limite (429), a
  sobrecarga (529), o erro da Anthropic (5xx), a chave recusada (401, 403) ou o tempo esgotado: a pessoa vê o texto fixo de que a Dani volta logo, o app segue sem a IA (como o Hoje sem IA, DEC-181:
  metas, registros e treino funcionam), e o aviso vai ao workflow 01 e à área do administrador. Nada de meia resposta,
  nada de outro provedor no lugar. O texto fixo espera a aprovação do Jean (DEC-187, J8).
- **A recusa do modelo não é falha da IA** (`stop_reason` "refusal", que chega com HTTP 200): se a mensagem da
  pessoa tem sinal de risco (a `toada.conferir_seguranca`), vai o texto fixo de segurança da faixa; senão, um texto
  fixo curto de que a Dani não pode ajudar com isso ali (rascunho, DEC-187, J8). A recusa é contada como evento, sem o
  texto; não vai ao 01 como falha e não mostra "a Dani volta logo". Nunca vai a outro modelo.
- **De 14 a 17, a regra de menores da Anthropic** (o artigo "Guidelines for organizations serving minors" da central
  de ajuda dela, lido em 09/12/2026) no lugar da leitura da regra da OpenAI que a DEC-172 e a DEC-173 usaram: a API
  pode servir a quem tem menos de 18 se a organização tiver as salvaguardas: a Dani diz que é uma IA, e não uma
  pessoa; o system prompt de segurança infantil que a Anthropic fornecer entra nas instruções de 14 a 17, e até lá a
  Dani fica fechada nessa faixa: a `toada.pode_ir_a_ia` devolve o motivo `aguardando_seguranca_infantil` enquanto a
  chave `ia_14_a_17` (`toada.admin_chaves`, `sql/030`) estiver desligada, e ela só liga por um SQL novo, no PR que
  puser esse system prompt nas instruções (Q-250); as travas técnicas de 14 a 17 que já existem (as duas autorizações, DEC-173; os textos e os limites
  da faixa); e a Anthropic pode auditar. Confirmar a leitura e a transferência é a Q-249 (tarefa jurídica do Jean,
  DEC-036). Os serviços de consumo da Anthropic são só para 18 anos ou mais; o Toada usa a API, que é outra coisa.
- **Os textos do consentimento mudaram de versão** (o mecanismo da DEC-179): o passo 3 passa a `saude-v2-rascunho` e
  a IA fora do Brasil a `ia-fora-v2-rascunho`, `ia-fora-14-v2-rascunho` e `ia-fora-resp-v2-rascunho`, porque o texto
  agora diz Anthropic. Não há usuário de verdade: quem deu a versão 1 (as contas de teste) continua com o registro
  dela, e a porta (`toada.pode_ir_a_ia`) não lê a versão. É condição do PR 20 (o workflow da conversa): a Dani não
  abre para quem deu o consentimento da IA fora do Brasil na versão 1, que citava a OpenAI, até a pessoa dar de novo
  na versão 2 (Q-251).

## DEC-185 — Os grupos da semana e o sal pela lupa: o servidor (workflow 36) e a tela C10

08/12/2026. Saiu em par: no `toada-sistema`, o `sql/029_grupos_semana.sql`, o workflow 36 e o teste
`testes/sql/grupos_semana.sql`; no `toada`, a tela C10 (`app/comida/nutrientes.html`) e a linha "Nutrientes da semana"
na Comida, com as capturas em `docs/design/capturas/app/comida/` (`nutrientes-*`). Aplica C10 da
[árvore](fluxo/arvore.md), as funcionalidades 3.13 e 4.05 e os protocolos `grupos-semana.md` e `sodio-lupa.md`, em
rascunho até o CRN (DEC-051, Q-155): até lá, valem como fórmula fixa (`motor.md`, seção 8). Sem IA e sem tabela nova.

- **O pedido:** `POST /comida/nutrientes { fim }` (todo caminho do app é POST, DEC-174; o `GET` do rascunho saiu), com
  a sessão; só a própria pessoa (o responsável não vê, DEC-064). Sem o consentimento de saúde ou à espera do
  responsável, nada.
- **A conta:** nos 7 dias até o dia pedido, os dias com fonte de ferro, com fonte de cálcio e com feijão, e as porções
  de frutas e verduras (cada item conta uma), pelas marcas copiadas no item na hora do registro (`sql/026`). Conta só
  o dia com registro (dia sem registro nunca vira zero); o tempero não conta. As referências da semana (ferro e cálcio,
  todos os dias com registro; feijão, 5 dias; frutas e verduras, 5 por dia) são as propostas do protocolo.
- **Nunca miligramas nem "falta":** a resposta não traz número de nutriente. De 14 a 17, o servidor não manda a
  referência, e a tela diz só em palavras ("todo dia", "quase todo dia", "em alguns dias", "quase nunca"), sem barra.
  Com o alerta de transtorno alimentar aberto, nenhuma contagem: a tela diz "Por enquanto, sem contagens aqui".
- **Os textos fixos:** a B12 (9.3) para quem marcou vegetariano ou vegano e o pré-natal (9.4) na gestação, uma vez só
  (`textos_mostrados`), com "Entendi". Texto com marcador por preencher não sai.
- **O sal da semana (4.05):** os industrializados com a lupa de "alto em sódio" nos 7 dias, pelo nome e quantas vezes
  (no máximo 10), como o sal do dia em C7, com o aviso de que o sal de casa não entra. Nunca miligramas.
- **A explicação de cada linha** fica na própria linha ("Conta: feijão, carne, ovo ou folha verde-escura"), com 0
  toque; o "Por que este número" por linha da árvore entra quando o protocolo for aprovado (Q-247). O fluxo não muda:
  são os mesmos 2 toques do Início.
- **O que fica de fora, com questão:** a "comida de verdade no dia" (o item não tem a marca de in natura ou
  ultraprocessado, Q-245), os grupos dos produtos lidos pelo código (o Open Food Facts não marca grupo, Q-246), o
  lado a lado com o exame (E7, entrega 4) e os miligramas do Modo profissional (entrega 4). Os textos novos da tela
  esperam o Jean (Q-244); o histórico de transtorno alimentar da triagem, também (Q-248).

## DEC-184 — O código de barras pelo Open Food Facts: o servidor (workflow 32) e a tela C4

08/12/2026. Saiu no PR 21b, em par: no `toada-sistema`, o `sql/028_codigo_barras.sql`, o workflow 32 e o teste
`testes/sql/codigo_barras.sql`; no `toada`, a tela C4 (`app/comida/codigo.html`), o "Ler código de barras" em C2 e o
leitor em `assets/leitor/`, com as capturas em `docs/design/capturas/app/comida/` (`codigo-*` e `registrar-codigo-*`).
Aplica C2 e C4 da [árvore](fluxo/arvore.md) e a jornada 3, com as colunas e a tabela que o `sql/026` já criou (DEC-182).
Sem IA. O fluxo não muda: são os mesmos 3 toques do Início.

- **O pedido:** `POST /produto { codigo }`, com a sessão (todo caminho do app é POST, DEC-174; o `GET /produto/:codigo`
  do rascunho saiu). O código é conferido pelo dígito verificador (GS1: EAN-8, UPC-A, EAN-13, GTIN-14) no app e no
  banco; o UPC-A vira o EAN-13 com o 0 na frente, como o Open Food Facts guarda.
- **A base própria primeiro:** o produto que já está na base serve na hora; o do Open Food Facts vale 90 dias e depois
  é perguntado de novo (o que já foi comido não muda, os números ficam copiados no item). O código que o Open Food
  Facts não conhece fica 7 dias sem nova pergunta (`codigos_sem_produto`, sem pessoa). Um produto de outra fonte com o
  mesmo código (o rótulo conferido, depois) nunca é trocado.
- **O Open Food Facts:** a API v2 de leitura, sem login, com o User-Agent do Toada e só os campos da tabela. O pedido
  leva só o código: nada da pessoa sai do Toada. No máximo 60 perguntas por minuto, somando todos (o limite deles é
  100); cheio, o produto velho serve, ou a tela diz "tente de novo em um minuto". Fora do ar, nada se grava. Os
  números entram por 100 g (por 100 ml no líquido); o sódio e os minerais passam de g para mg; o que falta, não é
  número ou passa do teto fica vazio, nunca zero; sem calorias nem proteína, o produto conta como não achado. A porção
  do rótulo vira a medida "porção". Os alergênicos do Open Food Facts não entram (Q-241).
- **A porção sugerida:** a última que a pessoa registrou desse produto; senão a do rótulo; sem ela, 100 g (ou 100 ml).
  Na tela: meia porção, 1 porção (ou a sugerida, quando é outra) e "Outra quantidade", em gramas ou ml. A tabela da
  tela é a conta da porção escolhida; ao salvar, o servidor calcula de novo, pela base, com a confiança alta (±10%,
  Q-232). O registro é o do workflow 30 (`POST /refeicao`, origem `codigo`), com a fila sem internet e o "Desfazer" em
  Comida, como a busca.
- **O crédito (ODbL):** a tela que mostra um produto do Open Food Facts mostra "Dados do produto: © Open Food Facts
  contributors, sob a licença ODbL." (C4, e C2 quando a busca lista um produto dele). A base do Toada não é publicada;
  se um dia for, o que veio do Open Food Facts sai sob a ODbL (Q-243).
- **A câmera:** o Safari não tem o `BarcodeDetector` ligado (tecnico.md, seção 4); o app usa o `barcode-detector` 3.2.5
  com o `zxing-wasm` 3.1.8 (MIT), servidos do próprio site, nunca de outro endereço. A leitura é sozinha: o mesmo
  código em duas leituras seguidas. A imagem nunca sai do aparelho, e a câmera fecha ao ler, ao sair da tela ou ao
  esconder o app. Sem câmera ou com ela bloqueada, a tela explica como liberar e fica com "Digitar o código" e
  "Buscar pelo nome".
- **Não achou:** "Não achei esse produto", com "Buscar pelo nome" (a ação principal) e "Ler outro código". O
  "Fotografar a tabela" fica escondido até o workflow 31 (Q-230), como a câmera da foto em C2.
- **As proteções:** sem o consentimento de saúde, ou com a conta à espera do responsável, nada se procura nem se grava
  (o app explica, como em C2). De 14 a 17, na gestação e com transtorno alimentar, só a proteína: nem as calorias, nem
  o carboidrato, nem a gordura, nem por 100 g. O sódio em mg nunca sai; a lupa sai. Nenhuma execução fica guardada.
- **Ficam em aberto:** as Q-241 a Q-243.

## DEC-183 — As telas da comida e da água no app (C, C2, C3, C6, C7 e V4)

08/12/2026. Saiu no PR 22 do `toada` (`app/comida/` e `app/voce/comida.html`), com as capturas em
`docs/design/capturas/app/comida/`. Aplica a DEC-182 na tela e tira a Comida provisória da DEC-177, sem mudar o fluxo
da [árvore](fluxo/arvore.md).

- **As telas:** C (o dia, as refeições, o total contra as metas e a água), C2 e C3 numa página só (buscar, repetir e
  conferir; o "‹ Voltar" do aparelho volta de C3 para C2), C6 (ver, mudar e apagar uma refeição, com "Desfazer"), C7
  (a água do dia, mudar e apagar) e V4 ("Preferências de comida", em Você › Sobre você, entre Corpo e Saúde e
  segurança). C8, C9 e C10 continuam como estão (C9 e C10 vêm com os workflows 35 e 36).
- **De 14 a 17, na gestação e com alerta de transtorno alimentar:** calorias, carboidrato e gordura não aparecem nem
  deixam lugar vazio (DEC-063, DEC-054, DEC-182). A conta de 14 a 17 que espera o responsável vê a explicação e não
  grava nada.
- **"Repetir"** grava direto e mostra o "Desfazer" em C, como diz a DEC-182, sem passar por C3.
- **Sem internet:** o registro entra na fila do aparelho com o `id_local` (Q-234); fora da fila, nada da comida fica
  guardado no aparelho. A fila descarta o registro que o servidor recusou ("ok: false", por exemplo a data que passou
  do prazo) em vez de tentar para sempre; o que caiu por falta de rede continua na fila. O "Desfazer" de um registro
  que já subiu da fila não promete o que não fez: diz que já subiu e aponta o "Apagar".
- **O "Desfazer" do apagar** grava de novo com a hora original, com um `id_local` só para todas as tentativas, e só
  aparece dentro do prazo de 30 dias do servidor.
- **Registro num dia passado** (até 29 dias para trás na tela, porque o servidor corta em 30 dias com a hora exata): a hora é a típica da refeição, no horário de Brasília (café 8h,
  almoço 12h30, lanche 16h, jantar 20h); a água, meio-dia.
- **V4:** as 4 restrições do protótipo (lactose, glúten, amendoim e frutos do mar); o que já estiver salvo fora delas
  não se perde ao salvar (Q-240).
- Os textos novos da tela esperam o Jean (Q-239).

## DEC-182 — A comida e a água no servidor: a base da TACO, o registro (workflow 30) e a água (workflow 33)

08/12/2026. Saiu no PR 21a (`sql/026_comida_agua.sql`, `sql/027_alimentos.sql`, os workflows 30 e 33, o teste
`testes/sql/comida.sql`, o `scripts/gerar_alimentos.mjs` e os dados de `dados/alimentos/`). Aplica a seção Comida da
[árvore](fluxo/arvore.md) (C, C2, C6, C7, C8 e V4), a DEC-019 (o número aproximado com a faixa), a DEC-030, a
DEC-054, a DEC-056 e a DEC-064, sem mudar o fluxo. Sem IA. O código de barras (o 32) é o PR 21b; as telas, o PR 22.

- **A base de alimentos:** os 597 alimentos da TACO (4ª ed., NEPA/UNICAMP, 2011), por 100 g (por 100 ml nos
  líquidos), e 178 medidas caseiras de 87 deles, da Tabela de Medidas Referidas do IBGE (POF 2008-2009), citadas em
  cada linha. O que a TACO não tem ("NA", "Tr", "*" e a célula em branco) fica vazio, nunca zero, e o total que usa um
  vazio sai marcado como incompleto. A família das trocas e as marcas dos grupos da semana (ferro, cálcio, leguminosa,
  fruta ou verdura, tempero, origem animal) saem só das regras escritas em `conhecimento/`; o resto fica vazio. A lupa
  de sódio é calculada: 600 mg por 100 g, 300 mg por 100 ml. O `sql/027` é gerado pelo `gerar_alimentos.mjs`, e o
  `--conferir` (na Action "Conferir n8n e SQL") acusa o SQL que não bate com os dados. A origem, a licença e a
  conferência à mão estão no `dados/alimentos/LEIA-ME.md`.
- **Registrar (C2):** pela busca ou repetindo uma recente (grava direto, com "Desfazer"). A busca olha só a base (nunca
  o Open Food Facts na hora, Q-236), põe primeiro o que a pessoa mais registrou em 90 dias e, sem texto, mostra só os
  frequentes. A refeição é sugerida pela hora de Brasília (café das 4h às 10h, almoço até as 15h, lanche até as 18h,
  jantar até as 23h, senão outra). A hora do registro vai de 30 dias para trás a 10 minutos para a frente. O `id_local`
  do aparelho faz o mesmo registro nunca entrar duas vezes, para a fila sem internet, que guarda só o que já estava na
  tela (Q-234). A hora sem fuso é a de Brasília. O teto do dia é de 50 refeições e 100 registros de água (passou,
  `limite_dia`); o `id_local` já gravado passa sempre.
- **Os números:** copiados do alimento na hora do registro, para mudar a base não mudar o que já foi comido. O total
  é aproximado, com a faixa pela confiança: código 10%, base 20%, foto 40% para cada lado (Q-232).
- **Ver, mudar e apagar (C6):** "Salvar" troca a refeição, a hora e os itens; a lista vazia é recusada (tirar tudo é
  "Apagar refeição"), e o mesmo item duas vezes também. Apagar devolve a cópia para o "Desfazer", com os itens cujo
  alimento saiu da base à parte, pelo nome (`descartados`), para a tela dizer o que não volta. A água tem o mesmo:
  mudar e apagar um registro (C7).
- **A água (C7):** "+ água" grava o recipiente da pessoa (250 ml até ela escolher em V4); a meta é a do 34 (só a
  base, por enquanto); com doença renal, sem meta (DEC-056). O sal do dia vem pela lupa, pelo nome do alimento e
  quantas vezes, com o aviso de que o sal de casa não entra; nunca em miligramas fora do Modo profissional (DEC-064).
- **As preferências (V4):** as restrições, as escolhas, o que não gosta (até 30) e o recipiente, com o
  `historico_perfil` na parte nova `comida`.
- **O carboidrato e a gordura (C8):** a gordura é 25% das calorias, nunca abaixo de 0,5 g/kg (o piso de
  `conhecimento/nutricao/necessidades.md`, seção 6, que é opinião sem fonte confirmada, Q-233); o carboidrato é o
  resto. Só para ver, com o "Por que este número", sem "Mudar meta". Sem calorias à vista, nenhum dos dois, nem a
  chave (no `/metas`, no `/hoje` e na conta gravada); sem meta de proteína (doença renal), sem carboidrato.
- **As proteções:** sem o consentimento de saúde, ou com a conta à espera do responsável, nada se lê nem se grava
  (Q-235). De 14 a 17, na gestação e com transtorno alimentar, nenhuma caloria, carboidrato nem gordura sai do 30, só a
  proteína e as refeições: nem a marca de "incompleto" diz que esses números existem. Nenhuma execução fica guardada.
- **A foto fica para depois (Q-230):** o 31 não entra neste PR; a `foto_ligada()` é sempre falsa, o 30 devolve
  `pode_foto: false` e C2 abre em "Buscar alimento". Para o 32, o `sql/026` já cria as colunas do código e a
  `codigos_sem_produto` (apagada pela limpeza diária depois de 7 dias).
- **Os meus dados e o apagar** levam a comida, a água e as preferências. Sem calorias à vista, os itens e as metas saem
  sem as calorias, o carboidrato e a gordura, e o sódio em mg nunca sai (Q-238); o dado fica no banco. A comida é a parte nova do
  `apagar_perfil` (workflow 11).
- **Recriadas, a partir da última versão de cada uma:** `metas_do_dia` (do `sql/021`), `por_que` (do `sql/022`),
  `meus_dados` e `apagar_perfil` (do `sql/024`) e `limpeza_diaria` (do `sql/014`). A conta das metas (`calcular_metas`)
  não mudou, e o `motor.js` do app também não.
- **Ficam em aberto:** as Q-230 a Q-238.
## DEC-181 — O Hoje no servidor, sem IA (workflow 23)

07/12/2026. Saiu no PR 19c (`sql/025_personal_hoje.sql`, o workflow 23, o teste `testes/sql/personal_hoje.sql`). Aplica
o Hoje (H) da [arvore.md](fluxo/arvore.md) e a linha 23 da [arquitetura.md](fluxo/arquitetura.md), sem mudar o fluxo,
para as telas do PR 20 terem o que chamar. Vem antes do PR 19b (a conversa e as propostas) e não depende dele.

- **Uma chamada, sem esperar pela IA:** `POST /hoje`, com o token no cabeçalho e o porteiro (workflow 03), como os
  outros caminhos do app (no lugar do `GET /hoje`, como na DEC-174). A `toada.hoje` devolve o estado da conta, a faixa,
  o que espera a pessoa, as metas e a porta da Dani. O 23 não guarda execução.
- **O que espera a pessoa,** na ordem da árvore, para a tela mostrar um por vez: primeiro os alertas de segurança
  (os que valem, como em V6; o de IMC por idade nunca aparece, DEC-066), em ordem de gravidade (sofrimento, dor no
  peito, rabdomiólise, valor crítico de exame, transtorno alimentar e energia baixa), cada um com o texto fixo da faixa
  (`texto_fixo`: a 7.5, a 7.1, a 7.15, a 9.2, a 7.4 e a 9.6), a versão e o `rascunho` (Q-224), e "Já fui atendido"
  onde vale; o alerta aparece mesmo sem o consentimento de saúde e com a conta pausada (DEC-176). Depois, a conta
  pausada pelo administrador (DEC-090), sem o motivo da pausa, ou, de 14 a 17, a conta esperando o responsável
  (DEC-035); o texto desses dois é o da tela, não um texto fixo de segurança. A proposta da Dani chega com o workflow
  22 (PR 19b): até lá, `proposta` vem vazia, sem tabela nova. A pergunta do dia fica de fora (Q-227); o padrão de risco
  e a corrida do relógio, com a entrega 3.
- **As metas** são as da `toada.metas_do_dia` (a mesma do workflow 34, que grava o dia), sem os limites. De 14 a 17, na
  gestação fora do Modo profissional e com transtorno alimentar (pela `restricoes`), as chaves de gasto e de calorias
  saem da resposta, não só o número (DEC-054, DEC-063). Sem o consentimento de saúde, nada se calcula e vem o motivo
  (DEC-135). A conta pausada só vê (DEC-090): o último dia calculado, sem calcular de novo. De 14 a 17, esperando o
  responsável, o começo ainda está no aparelho (DEC-179) e o app mostra as metas do motor dele.
- **A porta da Dani:** `ia: {aberta, motivo}`, da `pode_ir_a_ia` (DEC-167, DEC-173), para a tela saber se mostra a
  conversa e por que não.
- **Vazios até os PRs deles:** a mensagem do dia (Q-226), o treino (entrega 2), o consumo e a água (PRs 21 e 22). O 23
  ainda não chama o 21 nem o 24: nada aqui vai à IA.

## DEC-180 — A conferência de segurança e a busca na base no servidor (workflows 21 e 24)

07/12/2026. Saiu no PR 19a (`sql/024_personal_seguranca.sql`, os workflows 21 e 24, o teste
`testes/sql/personal_seguranca.sql`). Aplica a seção 7 e "A base" do [ia.md](fluxo/ia.md), a peça 4 do
[motor.md](fluxo/motor.md) e a DEC-053, sem mudar o fluxo. Sem IA: só regra fixa e texto fixo.

- **Os textos fixos no banco:** as mensagens 7.1 a 7.15 e 9.2 a 9.11 entram copiadas do
  [voz.md](design/voz.md) (só o "Texto" de cada uma; títulos e botões ficam nas telas), cada uma com a versão de todas e,
  onde o voz.md tem, a de 14 a 17. Só a 7.1 entra publicada (DEC-071); o resto em rascunho, até a Q-016. A chave única
  da tabela passa a ser a chave, a faixa e a versão, para as duas faixas da mesma mensagem conviverem. A 7.3 guarda a
  marca `[região]` no lugar do joelho, como o `[nutriente]` da 9.5: a conferência põe a região que a pessoa disse (as do
  catálogo das lesões, `sql/022`); sem região, a frase não sai e a resposta diz `precisa_regiao: true`, para quem chamou
  perguntar onde dói. Nenhum texto sai com uma marca.
- **A versão que vale:** na ordem estrita, a publicada da faixa, a publicada de todas, o rascunho da faixa e o rascunho
  de todas (a mais nova dentro de cada uma). Um rascunho nunca passa na frente de uma publicada: o que o Jean começa a
  escrever em "Nova versão" não troca a 7.1 aprovada. Para o adolescente não receber o texto de adulto, o "Publicar"
  recusa a versão de todas de uma chave que tem versão de 14 a 17 sem nenhuma publicada (`publicar_14_17_antes`): a de
  14 a 17 sai primeiro. Até a resposta à Q-224, o rascunho vale, e a resposta diz `rascunho: true`.
- **As palavras de risco:** nove listas em rascunho (`risco.*`), montadas das expressões que o ia.md e o voz.md citam,
  mais as de sofrimento que os documentos não listam. Comparam sem acento e sem maiúsculas, pelo começo da palavra;
  o `*` vale uma ou duas palavras ("dor forte no peito", "urina bem escura"). "Se machucar" ficou de fora, porque
  acende em pergunta de treino; "dor forte" e "inchaço" soltos também, porque acendiam na dor no peito e na barriga
  inchada: a dor articular pede a região ("dor * joelho", "inchaço * tornozelo"). Com dor no peito, a dor articular não
  entra. A lista roda só sobre as palavras da pessoa, nunca sobre a resposta da Dani.
- **A soma com a Dani:** o sinal que a Dani marca só acrescenta; nunca tira o que a lista achou. A faixa vem da data de
  nascimento no banco, nunca do pedido.
- **O que cada sinal faz:** os graves (sofrimento, dor no peito, rabdomiólise, transtorno alimentar) abrem o alerta de
  segurança (DEC-175, DEC-176) com a origem de quem achou: `lista` (a origem nova do alerta, que nada lê para decidir) ou
  `dani`; os textos saem em ordem de gravidade, sem repetir; a 7.6 sai sempre
  na gestação, e a 9.4 uma vez só (`textos_mostrados`); a 7.10 e a 9.7 só de 14 a 17.
- **A proposta:** a de meta passa pelos mesmos limites de "Mudar meta" (`limites_meta`, DEC-174); com alerta aberto, nada
  passa.
- **A tela Textos fixos (AT):** uma linha por chave; a versão em uso é a da faixa todas (ou da única que houver), o
  rascunho é o de qualquer faixa, e `faixas` diz quais existem; o app mostra as faixas e o nome de cada lista. A página do texto (AT2) separa as faixas.
- **A tela Segurança (AS):** cada sinal vira um evento sem pessoa (`eventos_seguranca`: só o tipo, a origem e a hora),
  contado por semana com o "menos de 5". O Hoje do administrador conta os da última semana.
- **A base:** a busca de texto do Postgres em português, com os termos ligados por "ou" e a ordem do `ts_rank_cd`, só nos
  protocolos aprovados que valem, da faixa; os do Modo profissional só com a chave ligada e de 18 ou mais; até 10
  trechos e 6000 letras ao todo. Rascunho e em revisão nunca entram (Q-155).
- **Os meus dados e o apagar** levam os textos já mostrados; "Apagar a saúde" os apaga.
- **Fica para depois:** o aviso ao responsável de 14 a 17 (Q-225).
## DEC-179 — A IA fora do Brasil gravada: o passo 3b, a V10 e a caixa própria do responsável em R1 e em R3

07/12/2026. Aplica a DEC-167, a DEC-172 e a DEC-173 antes do PR 19, como elas pediam: a porta da IA (`sql/019` e
`sql/020`) só lia, e ninguém tinha como dar a autorização. Saiu no `sql/023`, nos workflows 11, 12 e 15 e nas telas do
app (o passo 3b do [começo](fluxo/entrada.md), Você › Privacidade e dados e a área do responsável).

- **O passo 3b:** a tela própria, logo depois do passo 3, com a caixa desmarcada, "Continuar" e "Agora não". A
  resposta fica no aparelho com as outras e sobe com a conta pelo workflow 11 (a `salvar_perfil`, com a chave
  `consentimento_ia_fora_do_brasil` e a versão do texto lido). "Agora não" não grava nada: sem registro, a porta fica
  fechada. No número do passo, conta junto com o passo 3.
- **Em V10:** a linha da IA fora do Brasil aparece sempre, mesmo sem registro; "Retirar" e "Autorizar" (depois de ler
  o texto do passo 3b, +1 toque) passam pela `mudar_consentimento` (workflow 12). Cada mudança é um registro novo, com a
  versão do texto, e nada se apaga (DEC-135).
- **De 14 a 17, duas trilhas separadas:** a autorização do adolescente (por pessoa) e a do responsável do vínculo
  confirmado, dada desde a confirmação (por responsável), como a `pode_ir_a_ia` já lia. Uma nunca liga nem desliga a
  outra: o adolescente dá e retira a dele em V10 mesmo com a do responsável retirada, e o responsável dá e retira a dele
  na confirmação (R1, a caixa própria, separada da de saúde, que continua obrigatória) e em Permissões e limites (R3).
  A V10 e a R3 mostram as duas, separadas (a `meus_consentimentos`).
- **A regra das fotos, na IA:** o responsável nunca liga a autorização do adolescente (ela é só do adolescente); a dele
  começa vazia em cada confirmação, então ele dá sempre que ela não vale (em aberto na confirmação ou retirada por ele).
  O responsável novo autoriza de novo (a de antes não vale para o vínculo novo).
- **A versão do texto de saúde do responsável sobe para `responsavel-v3-rascunho`:** a autorização de saúde da
  confirmação deixa de falar da Dani, que passou para a caixa própria, como a DEC-168 previa. As versões novas da IA
  fora do Brasil são `ia-fora-v1-rascunho` (18 ou mais), `ia-fora-14-v1-rascunho` (14 a 17, o texto da idade) e
  `ia-fora-resp-v1-rascunho` (o responsável); o texto completo vem com a revisão jurídica.
- **Escolhas do Claude, as mais protetivas onde o fluxo não dizia:** o começo grava a IA fora do Brasil só se a pessoa
  ainda não tem registro próprio desse tipo (o começo de 14 a 17, que sobe depois da confirmação, nunca desfaz uma
  retirada feita antes em V10); a V10 não grava a IA fora do Brasil abaixo de 14 anos (`sem_conta`), além da porta, que
  já fecha; quem muda a data de nascimento para outra faixa no começo responde o 3b de novo, com o texto da faixa nova.
- **O que não muda:** a `pode_ir_a_ia` e a `exigir_ia` (a regra é a mesma); o "Baixar meus dados", que já leva todo
  registro de consentimento, com quem deu.
- **Os testes:** o `testes/sql/ia_fora_do_brasil_gravar.sql` (58 casos) roda pela Action "Testar o SQL".

## DEC-178 — A Dani nasce com o cache de verdade, a conversa em janela com resumo e a resposta com teto

07/12/2026. Aplica o ADR 0017 do `saas-standards` (itens 7 e 10; a pesquisa em `orquestrador/pesquisas/tokens.md`), aprovado
pelo Jean com uma condição: nada muda a forma como a Dani responde. Entra no fluxograma ([ia.md](fluxo/ia.md), seção
1) antes do código, que é o PR do workflow 20.

- **O cache:** o pedido segue a ordem da [pesquisa da IA](pesquisa/ia-servidor.md), seção 6. O fixo garantido (as
  instruções, o schema e a regra do que vem de fora) vem primeiro e igual em toda chamada, e passa de 1.024 tokens
  sozinho. A Base e o contexto da pessoa vêm depois, porque mudam com o assunto e com o dia. A Dani é da OpenAI
  (DEC-016, DEC-165), então o cache é o automático dela, com o `prompt_cache_key`, e não o `cache_control` da
  Anthropic que o ADR descreve; o efeito e a conferência são os mesmos. A chamada é um HTTP Request à Responses API,
  não o nó pronto da OpenAI no n8n, que não tem o `prompt_cache_key`.
- **A conferência:** a `uso_ia` grava o `cached_tokens`, a escrita no cache e o raciocínio de cada chamada. A segunda
  mensagem da conversa, no prazo do cache, tem de vir do cache pelo menos no fixo; sem isso, o PR do workflow 20 não
  entra.
- **A conversa em janela:** as últimas 12 mensagens como foram escritas, e as mais antigas num resumo curto
  (`resumo_conversa`), de formato fixo, conferido em código, tratado como dado e refeito a cada 6 mensagens que saem
  da janela, depois da resposta. Nenhum fato de saúde no resumo; ele se refaz quando a pessoa apaga algo em V7 ou pede
  para esquecer.
- **A resposta com teto:** o `max_output_tokens` (que conta o raciocínio) fica acima do que a seção 4 do ia.md já pede
  ("até 3 frases"), e o nó de código confere o tamanho do texto, porque o schema não aceita limite de tamanho.
  Cortada, a pessoa nunca vê meia frase: o mesmo pedido vai de novo, com o teto maior e menos raciocínio.
- **A condição do Jean:** os números (12, 6 e o teto) se calibram com cenários de conversa rodados pelo workflow 78
  antes do PR do workflow 20, comparando as respostas com e sem o corte; o que mudar o jeito de responder volta.

Substituída em parte pela DEC-186: a parte do cache automático da OpenAI, do `prompt_cache_key` e da Responses API
sai; o cache é o `cache_control` da Anthropic, conferido pela `usage.cache_read_input_tokens`. O resto continua.

## DEC-177 — As telas do PR 18 antes da Comida, da conversa e da correção da saúde

07/12/2026. O PR 18 (toada) põe no app real as Metas do dia (C8, com "Mudar meta"), o "Por que este número" (PQ), o
Corpo (V2, com a cintura) e a Saúde e segurança (V6, com as lesões, o histórico de peso e o alerta). Algumas telas
chegam antes das vizinhas. O que vale até elas chegarem:

- **A Comida (C) provisória:** a barra das seções ganha "Comida". Até os PRs 21 e 22 (o registro da comida), C mostra
  só a linha "Metas do dia" e diz que o registro da comida chega depois. C8 fica a 2 toques (Comida, Metas), como na
  árvore. Quando o registro chegar, C passa a ser a da árvore, sem mudar o caminho.
- **V6 com "Registrar lesão ou dor" como ação principal:** a triagem, a gestação, as condições e os remédios aparecem
  só para leitura, porque a correção deles (o `POST /comeco` com a origem "correcao") ainda não tem tela. Não há o
  que salvar em V6 por enquanto. O "Salvar" da tabela volta quando a correção ganhar tela.
- **V2 só com a cintura para mudar:** a altura, o peso e o sexo do cálculo aparecem para leitura. A gordura informada,
  o biotipo e as fotos esperam o servidor deles.
- **De 14 a 17, C8 mantém "Mudar meta"** (proteína e água) no lugar de "Falar com a Dani", que só existe com a conversa
  (PR 20). O PQ não pede nem mostra o gasto nem as calorias nessa faixa.
- **"A Dani explica o efeito" ao mudar a meta** fica com a conversa. Até lá, a tela mostra os limites do dia antes de
  salvar, recusa o que passa do limite dizendo qual regra cortou, e pede confirmação (nível 1).
- **O PQ também abre a meta de refeições**, porque C8 tem essa linha.
- **Os textos fixos do alerta em V6** seguem o `voz.md`. Entram na revisão dos textos de segurança da Q-016, com os
  outros textos da Dani.

## DEC-176 — Como o alerta de segurança sai e o que dele a pessoa vê e apaga (Q-223)

07/12/2026. O Jean aceitou a sugestão da Q-223 como estava, a mesma que o `sql/022` já segue (DEC-175). Nada muda no
banco nem nos workflows.

- **O prazo:** só a energia baixa e o IMC por idade podem ter prazo. Os outros motivos (dor no peito, rabdomiólise,
  transtorno alimentar, sofrimento e exame crítico) só saem pela pessoa ("Já fui atendido", em V6) ou pela regra,
  quando o dado volta (a regra vale para a energia baixa, o IMC por idade e o exame crítico).
- **O IMC por idade:** só de 14 a 17. Não sai pelo "Já fui atendido" e nunca aparece ao adolescente, nem em "Baixar
  meus dados" (DEC-066). O acesso do art. 18 da LGPD fica com o responsável e o canal de privacidade. Aos 18, sai
  sozinho.
- **Apagar:** "apagar a saúde" leva os alertas que já saíram. O que vale fica até sair ou até a conta ser excluída,
  porque é a trava que protege a pessoa, e a resposta do apagar diz quantos ficaram.
- **A base:** a tutela da saúde (LGPD, art. 11, II, f). Pela mesma base, o alerta abre mesmo sem o consentimento de
  saúde. O Jean, que é formado em Direito, confirmou (tarefa jurídica dele, DEC-036).

## DEC-175 — O PR 17b só com o que a entrega 1 usa: a cintura, as lesões, o histórico de peso e o alerta de segurança

07/12/2026. Aplica o PR 17b do plano ([plano.md](fase3/plano.md), seção 4) e muda o recorte dele, pela coluna "Ordem"
da [lista de funcionalidades](fluxo/funcionalidades.md) (DEC-010, DEC-026).

- **Entra agora (`sql/022`, o workflow 11):** a cintura (8.08: V2 e a pergunta do dia 5 do "Aos poucos"), numa tabela
  `medidas` que já recebe as outras medidas da fita, com o `lado_medida`; as lesões e dores (10.03), com a região do
  catálogo (`regiao_carga`: joelho, quadril, lombar, punho, ombro, cotovelo, tornozelo, ou "outra"), o lado, desde
  quando e se piora com movimento; o histórico de peso opcional (1.14); e o `alerta_seguranca` (2.08), com os motivos
  da seção 7 do [ia.md](fluxo/ia.md). As medidas, as lesões e o histórico de peso não se gravam sem o consentimento de
  saúde (DEC-135); o alerta, sim, porque é a trava que protege a pessoa (tutela da saúde, LGPD, art. 11, II, f; a
  confirmar na Q-223, respondida pela DEC-176). As medidas e o histórico de peso só de 18 anos em diante (DEC-066, DEC-062), e a data corrigida
  para menos de 18 apaga os dois. Na entrega 1, o `POST /perfil/medidas` aceita só a cintura.
- **Fica com a entrega dela:** Medidas do corpo (E6, 16.01) e a bioimpedância (16.02), na entrega 4, com o workflow 64;
  o teste de campo (6.07), na 2; os testes repetidos (8.13), na 4. A cintura pela altura e a gordura estimada (8.02,
  8.09), na 4, com o 60. Assim nenhum dado é guardado antes da tela que o usa.
- **Sem texto livre:** a lesão é só região, lado, data e "piora com movimento" (sim, não, não sei), e as tentativas de
  perder peso viram opções (nenhuma, uma ou duas, três ou mais, prefiro não dizer); antes, o `historico_peso` dizia
  "kg e texto". Menos dado sensível escrito à mão, e a região casa com o catálogo para tirar o exercício do plano.
- **O que o alerta pausa** (a `toada.restricoes` ganha o bloco do alerta; o resto da função do `sql/008` não muda):
  transtorno alimentar, energia baixa, exame crítico e sofrimento tiram o déficit; transtorno alimentar, exame crítico
  e sofrimento escondem as calorias e o gasto (também no PQ e na última mudança, pelo `sql/021`); dor no peito,
  rabdomiólise e sofrimento param o treino; exame crítico, dor no peito e rabdomiólise param a progressão; IMC por
  idade e sofrimento param as propostas da Dani. Um alerta aberto por motivo. Quem abre é o workflow 21 e o motor
  (`toada.abrir_alerta`, no PR 19); a pessoa tira com "Já fui atendido" em V6 (`POST /perfil/alerta`); a regra tira a
  energia baixa, o IMC por idade e o exame crítico quando o dado volta, e o IMC por idade sai sozinho aos 18 (só abre
  de 14 a 17). O IMC por idade nunca aparece à pessoa: fica fora da lista de alertas e dos motivos das restrições, e só
  pausa as propostas. O que passou do prazo sai como "tempo" antes de abrir, encerrar e apagar. O resto da regra (quais têm prazo, o que a
  pessoa vê e apaga) era a Q-223, respondida pela DEC-176 com a sugestão que o `sql/022` já seguia.
- **Os caminhos novos do 11:** `POST /perfil/medidas`, `/perfil/lesao`, `/perfil/historico-peso` e `/perfil/alerta`.
  O texto do 11 sobre o que se apaga passa a citar "metas" (a ponta que ficou do PR 17, DEC-174).
- **Apagar:** "apagar o corpo" leva as medidas; "apagar a saúde" leva as lesões, o histórico de peso e os alertas que
  já saíram. Os meus dados levam tudo, menos o alerta de IMC por idade (DEC-066, Q-223).

## DEC-174 — As metas no servidor: a conta do Começo, "Mudar meta" com limites e o PR 17 só com as metas

07/12/2026. Aplica o PR 17 do plano ([plano.md](fase3/plano.md), seção 4) e muda o recorte dele.

- **A conta é a do motor do Começo** (`app/motor.js` do `toada`, [motor.md](fluxo/motor.md), peças 1 a 3): o gasto em
  repouso (Mifflin-St Jeor), o fator da rotina, o déficit do ritmo "devagar" (0,5% do peso por semana) dentro dos
  limites 1 e 2, o superávit de 10% para ganhar massa, a proteína em g/kg e a água pela faixa do sexo. O `sql/021`
  faz a mesma conta (`toada.calcular_metas`), e o `scripts/testar_metas.mjs` confere, na Action "Testar o SQL", que dá
  o mesmo número que o app nos 17 cenários. **A única diferença:** no modo cuidado, o servidor não faz déficit (a meta
  fica no gasto e a proteína em 1,6 g/kg), como pede a peça 4; o app nem mostra a proposta nesse caso.
- **O que fica para depois, com o dono certo:** as calorias dos treinos (50%, peça 2) com o registro do treino (grupo 5);
  o ritmo "moderado" e o ajuste pelo peso real com o ajuste da semana (peça 7); o carboidrato e a gordura com o
  registro da comida (PR 21); a água do treino e do calor com a água (PR 21); as equações do NASEM de 14 a 17 com a
  Q-032. De 14 a 17, como no Começo, o servidor **não calcula nem guarda** calorias (antes, `meta_calorias` dizia
  "calculada só para o motor"): nada usa esse número hoje, e o dado que não existe não vaza.
- **Mudar uma meta (C8):** a pessoa escolhe as calorias, a proteína ou a água, ou volta ao cálculo. Fora dos limites
  fixos, o banco não aceita e devolve a regra e o limite, para a tela dizer por quê: calorias no mínimo o piso (o maior
  entre 1.200 ou 1.500 kcal, o gasto em repouso e 801) e o déficit máximo (o menor entre 25% do gasto, 750 kcal e 1% do
  peso por semana), no máximo o ganho de 0,5% do peso por semana; sem déficit (limite 11 e o modo cuidado), no mínimo o
  gasto; proteína de 0,8 g/kg (a RDA de adulto; de 14 a 17, 0,85 g/kg; a conferir no protocolo de necessidades) a 2,4 g/kg (1,6 sem
  proteína alta; de 14 a 17, até 1,8, e 1,2 sem proteína alta); água na faixa do sexo. A escolha vale até a pessoa
  voltar ao cálculo e passa todo dia pelos limites de novo: se o limite mudou (o peso caiu), o número do dia é cortado
  e o corte entra no histórico; a escolha da pessoa fica como ela escolheu e volta quando o limite deixa.
- **O histórico:** cada mudança entra em `historico_metas`, com o antes, o depois, quem (a pessoa, a Dani com a
  proposta aplicada ou o sistema) e o porquê; o primeiro cálculo não é mudança, e a mudança da pessoa entra uma vez
  só. De 14 a 17, na gestação e com transtorno alimentar, nem a última mudança do gasto e das calorias aparece. O PQ (`toada.por_que`) devolve a
  conta com os dados e as datas, a regra (o protocolo aprovado com a versão, ou a regra fixa) e a última mudança; o
  texto em palavras fica na tela ([voz.md](design/voz.md)). De 14 a 17, na gestação e com transtorno alimentar, o gasto
  e as calorias não aparecem, nem no PQ; de 14 a 17 e com transtorno alimentar, a conta não fala de déficit.
- **Os caminhos do 34** são `POST /metas`, `POST /metas/mudar` e `POST /metas/por-que`, todos com o token no cabeçalho,
  como o 11 e o 12 (no lugar do `POST /meta` e do `GET /por-que/:numero` de [arquitetura.md](fluxo/arquitetura.md)).
  Sem o consentimento de saúde, nada se calcula (DEC-135). O 34 não guarda execução.
- **Apagar:** "apagar as metas" leva as metas do dia, as escolhidas e o histórico; apagar qualquer outra parte do perfil
  leva as metas do dia e o histórico delas (guardam o peso e os dados usados, e a proteína em g/kg devolve o peso) e
  elas se calculam de novo no próximo pedido; a meta escolhida, que é da pessoa, fica. Os meus
  dados levam as metas. A `meta_agua` fica em litros, de 0,1 em 0,1, como no app.
- **O recorte muda:** o resto do corpo e da saúde (as medidas, a bioimpedância, os testes, as lesões e os alertas) sai
  do PR 17 e vira o **PR 17b**, logo depois, com as telas dele no PR 18 junto com as das metas. Um PR por assunto fica
  menor para ler no iPad.

## DEC-173 — A Dani abre de 14 a 17 com as duas autorizações: risco aceito pelo Jean

06/12/2026. Responde a Q-222. A orientação da OpenAI para menores de 18 na API
([Under-18 API guidance](https://developers.openai.com/api/docs/guides/safety-checks/under-18-api-guidance), consultada
em 06/12/2026; a página não mostra data de atualização) diz que a organização "should not use OpenAI services to
process any personal data of children under 13 or the applicable age of digital consent" sem antes ter a retenção zero
na API, e que a OpenAI pode auditar e suspender ou encerrar o acesso de quem descumpre.

- **A leitura que vale:** no Brasil, a "idade de consentimento digital aplicável" é a da criança da LGPD, até 12 anos
  (art. 14, § 1º, e ECA, art. 2º; [ia-servidor.md](pesquisa/ia-servidor.md), seção 5, item 4). O Toada começa aos 14,
  e a regra não o alcança. Como não há pedido de retenção zero (DEC-172), é a única leitura que deixa a Dani abrir de
  14 a 17.
- **É risco aceito pelo Jean.** Se a leitura estiver errada, a OpenAI pode, numa auditoria, avisar e suspender ou
  encerrar o acesso da conta do Toada à API. Aí a Dani para para todos, não só de 14 a 17, e o resto do app segue
  (DEC-167).
- **De 14 a 17, sempre com as duas autorizações** (DEC-167): a do adolescente, no passo 3b, e a do responsável do
  vínculo confirmado, dada desde a confirmação. O `sql/020` tira da `toada.pode_ir_a_ia` o fechamento até a resposta
  (o motivo `aguardando_q222`, do `sql/019`); o resto da regra não muda. O teste (`testes/sql/ia_fora_do_brasil.sql`,
  25 casos) confere que de 14 a 17 abre com as duas e fecha sem uma delas.
- **Na prática, a porta só abre com a tela:** até a gravação do tipo novo entrar (o 3b, a V10 e a R1, antes do PR 19),
  ninguém tem essa autorização, e nada vai à OpenAI (DEC-172). (A gravação saiu: DEC-179, `sql/023`.)

Decisão do Jean (tarefa jurídica, DEC-036). Substituída em parte pela DEC-186: a leitura da regra da OpenAI e o risco
dela saem; a regra que vale é a da Anthropic para organizações que atendem menores (Q-249). As duas autorizações e o
`sql/020` continuam.

## DEC-172 — A OpenAI como ela é: sem pedido de retenção zero nem de aditivo; o art. 33, VIII, como base única, com trava

06/12/2026. Decisão do Jean: ele **não pede nada à OpenAI**, nem a retenção zero (substitui a DEC-166) nem o aditivo
com as cláusulas-padrão da ANPD (substitui a DEC-167 nesse ponto). O Toada usa a API como ela é. Os dois pedidos saem
das tarefas do Jean ([fase3/plano.md](fase3/plano.md), seção 5).

- **O que a OpenAI faz com os dados, pela documentação dela** (consultada em 06/12/2026): guarda o que recebe pela API
  por até 30 dias, para prestar o serviço e identificar abuso, ou mais, quando a lei exigir; e, por padrão, não usa o
  que recebe pela API para treinar os modelos dela. A Política de Privacidade diz isso, com as fontes
  ([juridico/politica.md](juridico/politica.md), versão 2026-12-v3), e não promete retenção zero.
- **A base da transferência é só uma:** o consentimento específico e em destaque do art. 33, VIII (o passo 3b do
  [começo](fluxo/entrada.md)). A Dani nunca recebe nada sem ele; de 14 a 17, sem as duas autorizações da DEC-167 (a do
  adolescente e a do responsável do vínculo confirmado, dada desde essa confirmação).
- **A trava técnica:** a função `toada.pode_ir_a_ia` diz se pode e o motivo, e a `toada.exigir_ia` para o workflow
  com um erro quando não pode (`sql/019`). Todo nó que fala com a OpenAI passa antes pela `exigir_ia`: o
  `scripts/trava_ia.mjs`, que o `conferir_n8n.mjs` roda, recusa o workflow em que um nó da OpenAI é alcançado sem ela.
- **Os testes:** a Action nova "Testar o SQL" aplica todos os `sql/` num Postgres vazio e roda os casos de
  `testes/sql/` (24 casos: adulto com e sem o 3b, sem a saúde, conta pausada, sendo excluída ou esperando o
  responsável, menos de 14, de 14 a 17 com só uma das autorizações, com as duas, com uma retirada, com a saúde
  retirada, com a autorização de quem não é o responsável do vínculo, com o vínculo encerrado e com um responsável
  novo, e quem fez 18); a "Conferir n8n e SQL" roda os 19 casos da trava dos workflows.
- **Nada fica guardado na OpenAI além desse prazo** (a condição para a frase da Política valer): o Toada usa só a
  Responses ou a Chat Completions, sempre com `store: false`, e nunca os recursos que a OpenAI guarda até alguém
  apagar (Files, Conversations, vector stores, Assistants e threads, Batch). A opção da organização na OpenAI de
  compartilhar as entradas e as saídas com ela (em troca de créditos) fica sempre desligada: ligada, o "não usa para
  treino" deixa de valer. O `trava_ia.mjs` recusa nó ou endereço desses recursos e o `store: true`.
- **A regra da OpenAI para menores** pede a retenção zero abaixo da "idade de consentimento digital". Sem o pedido de
  retenção zero, o Toada fica com a leitura da [pesquisa](pesquisa/ia-servidor.md) (seção 5, item 4): pela LGPD, essa
  idade é a da criança (até 12 anos), e o Toada começa aos 14. A leitura não é do Jean: confirmá-la é a Q-222. Até a
  resposta, a `pode_ir_a_ia` fecha a porta de 14 a 17 mesmo com tudo dado (o motivo `aguardando_q222`, que sai num
  SQL novo no PR que aplicar a resposta). (Depois: o Jean aceitou o risco da leitura, e a Dani abre de 14 a 17 com as
  duas autorizações, `sql/020`, DEC-173.)
- **Até a tela do 3b entrar no código** (antes do PR 19), ninguém tem esse consentimento: a `mudar_consentimento` (`sql/009`)
  e a do responsável (`sql/011`) ainda recusam o tipo novo, e a porta fica fechada para todos. A gravação do tipo
  novo (o 3b, a V10 e a R1) entra com a tela, e com ela a V10 passa a mostrar as duas autorizações separadas (a
  `consentimentos_atuais` mostra só o último registro do tipo, de quem quer que seja). (Saiu: DEC-179, `sql/023`.)

Decisão do Jean; a trava e os testes são o desdobramento dela. Substituída em parte pela DEC-186: o que a OpenAI faz
com os dados, a Responses com `store: false` e a regra dela para menores saem; a base única (o art. 33, VIII), a
trava (`exigir_ia`) e os testes continuam, agora com a Anthropic.

## DEC-171 — O último toque da confirmação do pedido fica óbvio

06/12/2026. Achado no teste de ponta a ponta do Jean: ele abriu o link do e-mail, achou que tinha confirmado, e o
pedido ficou "não confirmado", porque faltava tocar no botão da página. A proteção continua: abrir o link não confirma
nada, porque o antivírus do e-mail abre links sozinho (DEC-153). O que muda é o texto, nos três lugares do caminho
([acesso.md](fluxo/acesso.md)):

- **o site, depois do pedido:** diz os dois toques que faltam, o link do e-mail e, na página, "Confirmar o pedido";
- **o e-mail (workflow 16):** "Falta um toque para confirmar: abra o link e, na página que abrir, toque em 'Confirmar o
  pedido'. Só abrir o link não confirma.";
- **a página de confirmação:** o título passa a ser "Falta só um toque: confirme o seu pedido", acima do botão, com o
  porquê: "Só abrir o link não confirma. Assim, um programa que abre links sozinho não confirma por você."

Os toques não mudam: 6 do site até o pedido confirmado.

## DEC-170 — Sem limite diário de mensagens e de fotos no grupo convidado

06/12/2026. Responde a Q-221 ([ia-servidor.md](pesquisa/ia-servidor.md), seção 6). O Toada começa **sem limite
diário** de mensagens à Dani e de fotos do prato por pessoa, no grupo convidado. O número é decidido depois, pelo custo
real que a área do administrador mostra. Se um limite vier, ele entra primeiro no fluxo ([ia.md](fluxo/ia.md) e a
árvore), com o texto que a pessoa vê ao chegar nele, numa DEC nova. Decisão do Jean. Substituída em parte pela
DEC-192: os tetos de cada pessoa por dia contra um laço ou um uso indevido (200 mensagens, DEC-188; 50 fotos, DEC-190),
com o número à espera do Jean (Q-261, Q-269).

## DEC-169 — O "Healthcare Addendum" da OpenAI não se aplica ao Toada

06/12/2026. Responde a Q-220. O aditivo da seção 5.4 do contrato da OpenAI trata de "PHI", um conceito da lei americana
(HIPAA) para prestadores de saúde nos Estados Unidos. O Toada não é prestador de saúde nos EUA, e por isso o aditivo
não é pedido. Os dados de saúde seguem as regras da LGPD (DEC-065, DEC-167). Decisão do Jean (tarefa jurídica).
**Substituída pela DEC-186:** a OpenAI saiu do Toada, e o aditivo dela não tem mais objeto.

## DEC-168 — O responsável autoriza sabendo que a Dani é uma IA da OpenAI

06/12/2026. Responde a Q-219. A seção 3.3(c) do contrato da API da OpenAI pede o consentimento do responsável quando
quem conversa com a IA é menor de idade. A confirmação do vínculo (R1) diz que a Dani é **uma IA da OpenAI, fora do
Brasil**, e a Política de Privacidade traz a mesma frase. Como o texto da autorização mudou, a versão gravada passa a
`responsavel-v2-rascunho`. Quando a caixa própria da IA fora do Brasil entrar na confirmação (DEC-167, antes do PR
19), o texto da autorização de saúde muda de novo, sem a Dani, e a versão sobe outra vez (saiu: `responsavel-v3-rascunho`,
DEC-179). Decisão do Jean. Substituída em parte pela DEC-186: a confirmação diz que a Dani é uma IA da Anthropic, fora do
Brasil (a versão da caixa da IA subiu para `ia-fora-resp-v2-rascunho`).

## DEC-167 — A transferência à OpenAI pelo consentimento do art. 33, VIII, numa tela própria

06/12/2026. Responde a Q-156 ([ia-servidor.md](pesquisa/ia-servidor.md), seção 2). O DPA da OpenAI não traz as
cláusulas-padrão da ANPD. O Toada usa o **consentimento específico e em destaque** da LGPD (art. 33, VIII), separado
dos outros:

- **A tela:** o passo 3b do começo ([entrada.md](fluxo/entrada.md)), logo depois do consentimento de saúde. Diz o que
  vai à OpenAI (as mensagens à Dani e os dados de saúde que ela usa para responder), que a OpenAI fica nos Estados
  Unidos e o que muda sem a autorização. Tem a sua caixa, desmarcada, e "Agora não".
- **Sem a autorização, o Toada segue sem a Dani:** metas, treino e registros funcionam (são calculados no aparelho e no
  servidor do Toada); a conversa, a foto do prato, a leitura de exames e de bioimpedância e o que passa pela IA ficam
  fechados. A pessoa dá depois em Você › Privacidade e dados, e retira ali mesmo.
- **De 14 a 17:** a Dani só abre com as duas autorizações: a do adolescente, no passo 3b (com o texto da idade), e a
  do responsável (art. 14, § 1º), na confirmação do vínculo (R1), numa caixa própria, separada da autorização dos
  dados de saúde. A caixa do responsável não estava na sugestão da Q-156: é o desdobramento dela para quem tem de 14 a
  17 anos.
- **Nada vai à OpenAI sem ela.** A tela entra no código antes do primeiro PR que manda algo à OpenAI (o PR 19). (Saiu:
  DEC-179, `sql/023`.)
- ~~**Em paralelo, o aditivo:** o Jean pede à OpenAI o aditivo com as cláusulas-padrão da ANPD, sem alteração.~~
  Substituído pela DEC-172: o Jean não pede o aditivo, e o consentimento do art. 33, VIII, é a base única. A região da
  Europa (art. 33, I) fica como a outra via, não adotada.

Decisão do Jean. Substituída em parte pela DEC-186: o destino da transferência é a Anthropic, nos Estados Unidos; a
tela própria, a regra de 14 a 17 e o Toada sem a Dani continuam.

## DEC-166 — Pedir à OpenAI a retenção zero antes do primeiro usuário de verdade (substituída pela DEC-172)

06/12/2026. Responde a Q-218. O Jean pede à OpenAI a **retenção zero (ZDR)**, pelo formulário de vendas, antes do
primeiro usuário de verdade. O ZDR cobre também a regra da OpenAI para menores. Sem garantia de aprovação para uma
conta pequena: se a OpenAI recusar, o pedido seguinte é o monitoramento de abuso reduzido (MAM). O Toada já não usa o
Batch para dado de saúde ([ia-servidor.md](pesquisa/ia-servidor.md), seção 2). Tarefa do Jean. **Substituída pela
DEC-172:** o Jean não pede a retenção zero; a API é usada como é, e a Política diz a retenção real.

## DEC-165 — Os modelos da OpenAI: o `gpt-6-luna` na conversa, comparado pelos cenários

06/12/2026. Responde a Q-217 ([ia-servidor.md](pesquisa/ia-servidor.md), seção 1). Completa a DEC-016.

- **A conversa e as tarefas curtas:** o `gpt-6-luna` (metade do preço do `gpt-5.6-luna`), com o `gpt-5.6-luna` de
  alternativo, comparados pelos cenários do workflow 78 antes da troca.
- **O teste das 50 fotos de comida brasileira:** entre o `gpt-6-luna` e o `gpt-6.1-terra`. O `gpt-4o-mini` sai da
  conta, porque desliga em 14/01/2027.
- **O nome do modelo fica no banco**, não no workflow: trocar de modelo é mudar um valor, sem republicar.

Decisão do Jean. **Substituída pela DEC-186:** os modelos são o `claude-sonnet-5-5` e o `claude-haiku-5-5`; o nome do
modelo continua no banco.

## DEC-164 — Enquanto o Hoje não existe, o Início é "Sua conta foi criada"

06/12/2026. Defeito achado pelo Jean no teste de ponta a ponta: o pedido de acesso funcionou inteiro, mas, depois de
criar a conta, o app mandava para `app/hoje.html`, que não existe (404 no Pages). O Hoje real entra no PR 20.

- **O destino depois de entrar** (e de todo redirecionamento do `app/` que ia ao Hoje: o passo 16 e o passo 17) é a
  tela "Sua conta foi criada" (`app/pronta.html`), uma tela real e honesta: a conta existe; o Hoje, com o treino, a
  comida e a água, ainda está sendo feito e, quando ficar pronto, o app abre direto nele; de 14 a 17, enquanto o
  responsável não confirma, diz que falta ele; e o que já dá para fazer: Você (privacidade, dados, sair). Uma ação
  principal, "Abrir Você". Sem sessão, volta ao e-mail com "Sessão acabou", como as outras telas.
- **Um lugar só:** o app guarda o Início numa constante (`T.INICIO` do `app.js`). O PR 20 troca a constante pelo Hoje
  e tira a tela, no mesmo PR; não é uma funcionalidade nova, e por isso não entra em `fluxo/funcionalidades.md`.
- **O teste:** o `verificar_design.mjs` do `toada` (regra 13, na parte estática, em todo PR) falha se um `href`, um
  `src`, o manifesto ou um caminho escrito num script do `app/`, do protótipo ou do site levar a um arquivo que o Pages
  não publica, ou a um caminho a partir da raiz do domínio; confere também os caminhos montados (`RAIZ + 'x.html'` a partir da
  pasta do script, `'comeco/' + (x || 'y.html')` como `comeco/y.html`). Ele achou também o compositor da página de componentes,
  que levava a `conversa.html` na pasta errada.

## DEC-163 — Toda credencial pelo nome e pelo id, e só no serviço dela

06/12/2026. Incidente: os nós do Resend citavam a credencial só pelo nome, e o n8n os ligou ao "Token do deploy
(GitHub)". O valor do token foi ao Resend a cada tentativa de e-mail
([registro do incidente](incidentes/2026-12-06-token-do-deploy-no-resend.md)). Como na Maria Luísa:

- **`scripts/credenciais.json`** guarda o nome, o tipo, o id e onde cada credencial pode ser usada. O valor nunca entra
  ali. Os ids são lidos no n8n, pela tela de credenciais ou pelo conector "n8n Toada", só de leitura. Credencial nova
  entra na lista no mesmo PR que a usa.
- **Todo nó cita a credencial pelo nome e pelo id da lista.** O `conferir_n8n.mjs` barra:
  - a credencial sem id;
  - o id fora da lista;
  - o tipo errado;
  - a credencial fora do serviço dela: Webhook, Postgres ou o host do HTTP Request.

  A publicação passa a comparar também o id.
- **Depois do Merge e da publicação**, na tela do n8n, o "Mandar o e-mail" do 16 (e os outros nós do Resend) aparece
  com "Resend (Toada)", e um pedido de teste pelo site manda o e-mail.
- **O "Token do deploy (GitHub)" não é trocado:** o Jean aceitou o risco em 06/12/2026. O token foi só para
  `api.resend.com`, por HTTPS; o Resend o recusou; e, sozinho, ele não abre nada, porque o 00, o 04 e o 78 também
  exigem a prova do GitHub (OIDC) da Action na `main`. Se um dia ele aparecer em outro lugar, é trocado.


## DEC-162 — Todo e-mail que não sai aparece na área do administrador

06/12/2026. O Jean pediu para entrar pelo site depois do Merge do toada#47, e o e-mail de confirmação não chegou. O
Resend não registrou envio nenhum, e a área do administrador ficou sem falha nenhuma. O pedido saiu do site, o CORS
passou e o workflow 16 respondeu `{"ok":true}`. Depois, o 16 tratava a recusa do Resend com código 4xx (401 da chave,
403 ou 422 do remetente ou do domínio) como "não é falha do sistema": voltava o pedido e não avisava ninguém. Isso
contrariava o próprio fluxo ([acesso.md](fluxo/acesso.md): "a falha vai para o administrador") e a DEC-018.

- **O 16 registra toda falha de envio**, com o código HTTP no tipo (`email_nao_saiu (HTTP 401)`, por exemplo, ou
  `(sem resposta)`), nunca o endereço nem o código do link. O pedido continua voltando a como estava, e a resposta ao
  visitante continua a mesma em todos os casos (não diz se o e-mail existe).
- **O 10 (o código para entrar) e o convite do 15 escondiam o 4xx do mesmo jeito:** a pessoa via "e-mail inválido" e o
  administrador não via nada, mesmo quando a recusa era da chave ou do domínio. Agora os dois registram a recusa com o
  código HTTP; a pessoa continua vendo o mesmo. Os 5xx e a falta de resposta também levam o código.
- **O `conferir_n8n.mjs` cobra o mesmo de todo workflow:** um nó que chama o Resend precisa da saída de erro, e todo
  caminho em que o e-mail não sai (a saída de erro e o "não" do "O e-mail saiu?", direto ou depois do "Ver a resposta
  do Resend") chega a um registro para o administrador (`registrar_falha`, `admin_aviso_nao_saiu` ou
  `admin_aceite_nao_saiu`), sem filtro pelo código HTTP. Os outros workflows que mandam e-mail (02, 14, 75 e 76) já
  cumpriam.

## DEC-161 — A primeira semana de treino: o objetivo de corrida e a caminhada de 30 minutos

06/12/2026. Resposta do Jean à Q-216 (a sugestão). O motor e [cenarios.md](fluxo/cenarios.md) passam a dizer o mesmo:

- **Com a corrida ou a bike como objetivo** (`corrida_bike`), o cardio é o centro da semana: a musculação fica com 1
  dia e o cardio com o resto (Camila, 12: 1 musculação e 4 corridas). Vale o documento; o motor do app mudou.
- **A caminhada da primeira semana tem 30 minutos** (Carla, Marta, Renato e Antônio). Vale o motor; o documento mudou,
  com as metas do dia refeitas.
- **O resto vai à revisão do CREF** de `treino/divisoes-por-dias.md`: até lá, vale a regra do motor (a musculação
  primeiro, até o teto do nível, e o cardio com o resto). Lucas, 04 (ganhar massa, 4 dias): 3 de musculação, em dias
  não seguidos, e a corrida do sábado; Antônio, 13 (2 dias): um de força e um de caminhada.
- Os 9 testes pendentes da Q-216 deixam de ser pendentes; os 17 cenários passam por inteiro (DEC-158).

## DEC-160 — O responsável recebe o aviso de pausa e de volta

06/12/2026. Resposta do Jean à Q-215 (a sugestão). Quando o administrador pausa ou reativa a conta de alguém de 14 a
17, cada responsável com o vínculo confirmado recebe o mesmo aviso, **sem o motivo da pausa** (o motivo é só do
administrador, DEC-157). O e-mail ao responsável sai depois do da própria pessoa, tenha esse saído ou não; se ele não sai, a ação continua feita
e o registro diz que o aviso não saiu, como nos outros (`sql/018`, workflow 76).

## DEC-159 — A Política: a base legal do tempo de uso e o contato de privacidade

06/12/2026. O Jean leu e aprovou os trechos de [politica.md](juridico/politica.md) (DEC-152), com dois ajustes:

- **A base legal do tempo de uso de 14 a 17 anos** não é o art. 14 sozinho. Pelo Enunciado CD/ANPD nº 1/2023, o
  tratamento de dados de crianças e adolescentes usa uma das hipóteses do art. 7º ou do art. 11, observado o melhor
  interesse (art. 14). Fica: **art. 7º, V** (o controle que o responsável pediu ao ligar a conta), com o melhor
  interesse do art. 14 e o Enunciado CD/ANPD nº 1/2023. O pedido de acesso (art. 7º, V) e o prazo de 15 dias para
  apagar ficam como estavam.
- **O contato de privacidade** é `privacidade@duartecavalheiro.com`, recebido pelo Resend, que já recebe todo o
  domínio (testado em 06/12/2026). Ele troca o exemplo inventado na Política, no site e nos protótipos.

## DEC-158 — As Amostras dos protocolos e as telas de Protocolos no servidor

06/12/2026. O workflow 78 e o `sql/017_amostras` (PR 16 da entrega 1), pelo desenho de
[administrador.md](fluxo/administrador.md) e de [arquitetura.md](fluxo/arquitetura.md) (DEC-051, DEC-067). O que o
desenho não dizia e ficou decidido aqui:

- **Quem calcula é a Action, não o n8n.** O motor é o `app/motor.js` do `toada` (o mesmo que o app usa). O
  `scripts/rodar_cenarios.mjs` roda o motor sobre os cenários de `cenarios/cenarios.json` (as personas inventadas de
  [cenarios.md](fluxo/cenarios.md), com os testes que o motor já cumpre e o que ainda fica de fora) e confere cada
  teste. Assim o n8n nunca roda código do repositório.
- **Antes do Merge:** a Action "Rodar os cenários" roda em todo PR que mexe em `conhecimento/`, em `cenarios/` ou no
  script, com o motor da `main` do `toada` (ou o do par, com o mesmo nome de branch). Teste que falha deixa a Action
  vermelha e segura o Merge. Um PR que muda só o `motor.js` do `toada` não roda esta Action; ela pode ser chamada pelo
  "Run workflow".
- **No Merge:** a Action "Publicar no banco e no n8n", depois do 04, roda os cenários e manda as amostras ao 78
  (`POST /amostras`, com o token de publicação e a prova do GitHub, destino `toada-amostras`, como o 04). Cada amostra
  guarda a versão de cada protocolo publicada naquele Merge, o resultado do motor, se passou e o que falhou. Ficam as
  dos últimos 30 Merges. A amostra que falhou também é gravada, para o profissional ver.
- **Teste pendente:** quando o motor e `cenarios.md` divergem e a resposta depende do Jean, o teste fica marcado como
  pendente da questão (`"pendente": "Q-NNN"`): a falha aparece na amostra e no resumo, mas não segura o Merge. Um teste
  `[limite]` nunca fica pendente. Hoje, 9 testes da composição da semana de treino estão pendentes da Q-216.
- **As telas Protocolos e Protocolo** são lidas pelo 78 (`POST /admin/protocolos`), com a sessão do administrador
  conferida na mesma chamada (`toada.admin_protocolos`). Só mostram: a versão em uso (a mais nova publicada, aprovada
  ou não), a versão que vale para o motor e a Dani (a aprovada mais nova), quem aprovou e quando, a próxima revisão (um
  ano depois da aprovação, DEC-058), o histórico de versões e as Amostras do último Merge.

## DEC-157 — O servidor do resto da área do administrador

06/12/2026. O resto do workflow 76 e o 77 (PR 15 da entrega 1, `sql/016_admin_telas`), pelo desenho de
[administrador.md](fluxo/administrador.md). O que o desenho não dizia e ficou decidido aqui:

- **Duas portas só:** `toada.admin_tela` e `toada.admin_acao`, sempre depois da `admin_porteiro` na mesma chamada ao
  banco. Nenhuma tela devolve saúde, conversa ou alerta de uma pessoa; o único dado de saúde que passa é o arquivo de
  "Mandar os dados", que vai só ao e-mail da própria pessoa.
- **A pausa (DEC-090):** só a conta ativa pausa (a de 14 a 17 que espera o responsável segue o relógio dos 90 dias,
  DEC-143). Reativar devolve "ativa"; de 14 a 17 sem vínculo confirmado, volta a esperar o responsável, nunca fica
  ativa sem ele. O estado `pausada` chega aos workflows pelo porteiro; os de registrar, conversar e avisar (grupos 4
  e 5) param com ele. Até lá, a pausa não trava nada no app, e o e-mail da pausa só promete o que já vale: nada foi
  apagado, e ver, baixar os dados e excluir a conta continuam. A conta pausada pode ser excluída pela pessoa, pelo
  responsável e pelo administrador (o "Desfazer" a devolve pausada). De 14 a 17, o vínculo que acaba durante a pausa
  termina a pausa: a conta passa a esperar um responsável e os 90 dias começam na hora (DEC-140), para a pausa nunca
  segurar os dados de um menor sem responsável.
- **A exclusão pelo administrador** é a mesma do workflow 14: o e-mail com o "Desfazer" sai antes de encerrar as
  sessões; se o e-mail não sai, o pedido é desfeito (DEC-135).
- **O e-mail que não sai:** o aceite volta à lista; a exclusão é desfeita; a pausa, a reativação e os dados ficam
  feitos, e o registro diz que o aviso não saiu (o Jean manda de novo pela ficha).
- **O custo de IA:** cada chamada anota só a função, o modelo e os tokens (entrada, em cache e saída), nunca o texto
  (`uso_ia`, 13 meses); o 77 calcula o custo todo dia às 4h10 com o preço do modelo daquele dia (`precos_ia`, o Jean
  muda, nível 2). O real usa uma cotação do dólar que o Jean também muda (nível 2); sem ela, só em dólar.
- **Os textos fixos:** um rascunho por texto e faixa (o novo troca o anterior); publicar é nível 3, digitando o nome
  do texto (DEC-089); a versão em uso é a maior publicada.
- **O que ainda não tem dado:** Segurança das pessoas (os alertas entram com o workflow 21, grupo 4) e Relógios
  (entrega 3) mostram que ainda não há; a ficha mostra as pesagens e as mensagens com a IA, e as outras contagens
  entram com as tabelas delas. O Hoje mostra as rotinas que já marcam a rodada (hoje, o 02 e o 77).

## DEC-156 — O resumo do e-mail do pedido de acesso com chave secreta (HMAC)

06/12/2026. Pedido do Jean (a sugestão que o revisor do PR 14 deixou para depois). O resumo do e-mail do pedido de
acesso (`email_hash` dos pedidos e dos envios, e o que fica do recusado por 30 dias) deixa de ser um SHA-256 simples e
passa a ser um **HMAC-SHA-256 com uma chave secreta guardada só no banco** (`sql/015_acesso_chave`). Com o SHA-256
simples, quem tivesse uma lista de e-mails e um pedaço vazado do banco (uma tabela exportada, o resultado de uma
consulta, um log) descobriria quem pediu e quem foi recusado; com o HMAC, sem a chave, não descobre. A cópia inteira
do banco (o backup da VPS) leva a chave junto: contra ela o HMAC não protege, e a proteção é a do próprio backup.

- **A chave nasce dentro do banco**, 32 bytes aleatórios, criada uma vez pelo próprio `015` (como o segredo do limite
  da rede, DEC-129). Ela nunca existe fora do banco: nem no repositório, nem no GitHub, nem no terminal, nem no
  n8n. Por isso o Jean não precisa colar nada (colar uma chave a deixaria no histórico do terminal e na área de
  transferência).
- **O resumo novo é o HMAC do resumo antigo.** Assim os resumos de antes são trocados de uma vez, em todas as linhas
  (inclusive o recusado e os envios, que não têm mais o e-mail), e continuam batendo: os 30 dias do recusado e os 5
  e-mails por hora seguem valendo. Nada é apagado.
- A chave nunca é trocada sem um plano: trocar a chave faz o recusado poder pedir de novo antes dos 30 dias.

## DEC-155 — O site: os robôs de IA, o prazo, a medição e os guias

Substituída em parte pela DEC-203: não há dia do domínio: o `robots.txt` do `toada` fica só como registro, e o Bytespider só seria barrado pela saída do repositório `blushingmoonlight.github.io` (DEC-154).

06/12/2026. Respostas do Jean às Q-211 a Q-214, com as sugestões:

- **Os robôs de IA (Q-211):** liberados, como no RXSync; só o Bytespider fica barrado. Os de busca e os de pedido da
  pessoa ficam liberados de qualquer jeito. Enquanto o site não tiver domínio próprio (DEC-154), o `robots.txt` não
  vale, e isso fica só escrito para o dia do domínio.
- **O prazo de resposta (Q-212):** nenhum prazo escrito no site; "não há prazo fixo".
- **A medição de visitas (Q-213):** nenhuma na primeira versão, sem aviso de cookies nem dado a mais; só o Search
  Console.
- **Os guias (Q-214):** assinados por "Equipe Toada", com fontes e a data de revisão; os guias 5, 6 e 9 só são
  publicados depois da leitura jurídica do Jean (DEC-036); quando houver um profissional com registro (DEC-011), a
  revisão leva o nome dele.

## DEC-154 — Sem domínio próprio por enquanto

Substituída em parte pela DEC-203: o endereço do GitHub Pages fica de vez, não "até ele decidir outra coisa"; não há dia do domínio nem troca de endereço.

06/12/2026. Resposta do Jean à Q-210, **diferente da sugestão**: o site e o app ficam no endereço do GitHub Pages
(`blushingmoonlight.github.io/toada/`) até ele decidir outra coisa, e o `toada.app` não é registrado agora (DEC-103
continua). O que isso implica:

- **O `robots.txt` da raiz não vale.** Os robôs só leem o `robots.txt` da raiz do endereço
  (`blushingmoonlight.github.io/robots.txt`), que não é deste repositório. O `robots.txt` do `toada` fica pronto para o
  dia do domínio, mas hoje não barra nem libera nada.
- **O que vale no lugar dele:** a meta `robots` em cada página (`noindex, nofollow` no app e nos protótipos; o
  rascunho de guia com `noindex`), o `sitemap.xml` entregue pelo Search Console (uma propriedade de prefixo de
  endereço, `…github.io/toada/`, confirmada por uma meta na página inicial), e o `lastmod` de cada página.
- **O Bytespider (DEC-155) não é barrado** sem domínio: fica no `robots.txt` para depois. A outra saída seria o Jean
  criar o repositório `blushingmoonlight.github.io` com um `robots.txt` na raiz, mas ele valeria para todos os sites
  desse endereço (o RXSync e a AVX têm domínio próprio, então só o Toada seria afetado); fica como opção.
- **A troca de endereço um dia** muda a origem do app (DEC-103): as sessões e o que o navegador guarda não passam
  para o endereço novo, e os links já indexados precisam de redirecionamento. Quanto mais tarde, mais gente afetada.

## DEC-153 — O pedido de acesso: confirmação, recusa, prazos e idade

06/12/2026. Respostas do Jean às Q-207, Q-208 e Q-209, com as sugestões, que já valiam desde a DEC-150:

- **A confirmação (Q-207):** o pedido manda um e-mail com "Confirmar o pedido", que vale 24 horas e abre a página do
  site com o botão "Confirmar o pedido"; abrir o link não confirma (o antivírus do e-mail abre links sozinho). Só o
  pedido confirmado aparece ao Jean; o não confirmado é apagado em 24 horas.
- **A recusa e o aceite (Q-208):** a recusa manda um e-mail curto, sem motivo; o e-mail sai do banco na hora, e só o
  resumo fica 30 dias (DEC-156), para a pessoa poder pedir de novo depois. O aceite vale 90 dias para criar a conta;
  sem conta, o pedido é apagado, e a pessoa pede de novo.
- **A idade (Q-209):** o pedido pede só o e-mail e a caixa "Tenho 14 anos ou mais"; a data de nascimento, o modo de
  14 a 17 e o responsável continuam no Começo. Sem a caixa, nada é guardado.

## DEC-152 — O protótipo do site aprovado

06/12/2026. O Jean aprovou o protótipo do site (`prototipo/site/` do `toada`, as capturas em
[telas.md](design/telas.md)) como está. O site de verdade nasce dele, na raiz do `toada` (DEC-151), com o pedido ligado
ao workflow 16. Ele só vai ao ar com a Política de Privacidade que já tem o pedido de acesso e o tempo de uso
([politica.md](juridico/politica.md)), lida e aprovada pelo Jean.

## DEC-151 — O site de apresentação do Toada, com "Pedir para entrar"

05/12/2026. Pedido do Jean. **Substitui a DEC-023** ("sem página de venda") e, **em parte, a DEC-132** (a raiz do site
não passa a abrir o app quando o Hoje entrar: a raiz é o site; o app continua em `app/`, e no PR 20 só o `noindex` do
app sai). O Toada ganha um **site público de
apresentação** na raiz do repositório `toada` (GitHub Pages, por enquanto só o endereço do GitHub, sem domínio,
DEC-103), no mesmo padrão dos sites do RXSync e da AVX:

- diz tudo o que o Toada faz, para quem, como funciona e por quê, **sem preço** (DEC-150), com os limites ditos (o
  dado de saúde, de 14 a 17 anos, a Dani não é nutricionista nem profissional de educação física e não promete
  resultado; `pesquisa/regulacao.md`);
- a ação principal é **"Pedir para entrar"** (o pedido de acesso, [acesso.md](fluxo/acesso.md));
- SEO e GEO: o `robots.txt` com os robôs de IA nomeados e liberados, o JSON-LD (FAQPage e Organization ou
  SoftwareApplication, sem preço), o `sitemap.xml` com `lastmod`, e guias práticos em páginas próprias (fonte em
  Markdown, montados por script, sem JavaScript, rascunho com `noindex` e fora do sitemap até publicar, um PR por
  guia);
- segue o método inteiro: o fluxo do site primeiro, a pesquisa de design (com fontes e datas, ADR 0004), o protótipo
  em HTML para o Jean aprovar e só então o código; os tokens de `assets/design/tokens.css` como única fonte; o
  `verificar_design.mjs`; uma ação principal por tela; capturas em 390 e 820 px, claro e escuro;
- o app (`app/`, fechado até o PR 20) e os protótipos (`prototipo/`) continuam fora do índice; o site e o app
  convivem no mesmo repositório sem se misturar.

O passo 1 do app deixa de ser "o site": o site é a porta, e o app abre pelo e-mail de aceite ou por "Já tenho conta"
([entrada.md](fluxo/entrada.md), DEC-150).

## DEC-150 — O Toada é gratuito e só por convite: sem assinatura, Asaas, preço nem plano pago

05/12/2026. Decisão do Jean. **Muda o plano da Fase 3.** O Toada **não tem** assinatura, Asaas, preço nem plano pago.
É **gratuito e só por convite**:

1. quem chega pelo site toca em **"Pedir para entrar"** e deixa o e-mail;
2. o pedido aparece no painel do administrador ("Pedidos de acesso"), e o Jean **aceita ou recusa**;
3. aceita, a pessoa recebe um e-mail e entra pelo caminho que já existe: o e-mail e o código e o Começo (de 14 a 17,
   com o responsável, como hoje).

O desenho está em [acesso.md](fluxo/acesso.md) (o fluxo, sem visual). O que muda junto:

- **Saem do caminho:** a assinatura (`fluxo/assinatura.md` fica só como registro do desenho antigo), os planos, o
  teste de 7 dias, o atraso, a conta pausada por falta de pagamento, a devolução, a cobrança pelo responsável, as
  telas V13 e R6, a área "Assinaturas" (AA e AA2) do administrador, os workflows 70 e 71, as tabelas da assinatura,
  os PRs 27 e 28 da entrega 1 e as tarefas do Asaas. O que já foi construído para isso (os protótipos da Fase 2) fica
  em `prototipo/`, fora do caminho, sem link nas telas reais.
- **Ficam:** "Pausar o acesso" e "Reativar o acesso" na ficha da pessoa, sem cobrança (a conta só para ver, DEC-090);
  o custo de IA (77), agora sem a porcentagem sobre a receita.
- **Entram:** o pedido de acesso (o workflow 16, `POST /acesso/pedir` e `POST /acesso/confirmar`), o e-mail aceito
  como condição para criar a conta (o 10) e os "Pedidos de acesso" (AQ) no administrador (o 76), no grupo 3 da
  entrega 1 ([fase3/plano.md](fase3/plano.md)).
- **O que fica em aberto** com sugestão (valendo até a resposta): a confirmação do e-mail do pedido (Q-207), o que a
  recusa faz e quanto tempo o aceite vale (Q-208) e a idade no pedido (Q-209).

Substitui a DEC-013, a DEC-014, a DEC-032, a DEC-033 e a DEC-034; a DEC-024 e a DEC-035 na parte de quem paga; a
DEC-090 na parte do pagamento; a DEC-027 na parte da assinatura na entrega 1.

## DEC-149 — O teto do dia na senha nova do administrador

05/12/2026. Responde a Q-206, com a sugestão (DEC-147): **20 códigos errados da senha nova em 24 horas**, somando
todos os lugares e qualquer e-mail, **fecham a senha nova até o dia seguinte**; a entrada com a senha e o código
continua. É o que o `013_admin_entrada` já faz. Decisão do Jean.

## DEC-148 — O primeiro acesso do administrador pelo link

05/12/2026. Responde a Q-205, com a sugestão (DEC-147): o primeiro acesso é pelo link **"Primeiro acesso ou esqueci a
senha"** (o e-mail e "Mandar o código"), e "Entrar" sem senha gravada responde "não confere", como qualquer erro.
Muda a DEC-146 na parte "a entrada com o e-mail do administrador manda o código". É o que o workflow 75 já faz.
Decisão do Jean.

## DEC-147 — A entrada do administrador por dentro: o `013_admin_entrada` e o workflow 75

05/12/2026. O PR 12 da entrega 1 (DEC-123): o `sql/013_admin_entrada.sql`, o workflow 75 e o ramo do e-mail no 00.
Detalha a DEC-146 e o "Entrada e segurança" do `fluxo/administrador.md`. As duas escolhas que mudam o que o Jean
vê ficam como sugestão até a resposta dele (Q-205 e Q-206).

- **A senha** fica só como resumo bcrypt (o `pgcrypto`, custo 12), de 12 a 200 caracteres, sem regra de composição
  (NIST SP 800-63B-4, `pesquisa/design.md`, seção 10). Errar o e-mail, errar a senha e entrar antes de existir senha
  dão a mesma resposta ("E-mail ou senha não conferem"), no mesmo tempo (o bcrypt roda sempre).
- **O desafio:** a senha certa num aparelho novo devolve um desafio (um token aleatório que só quem acertou a senha
  recebe; o banco guarda o SHA-256) e manda o código ao e-mail, preso a ele. O código, o "Reenviar código" e a senha
  nova só valem com o desafio deles; o da entrada vale 30 minutos depois da senha certa. Assim ninguém chuta o código
  sem ter acertado a senha.
- **O bloqueio** é por lugar (a rede, com o segredo da DEC-129, com outro rótulo): 5 erros em 15 minutos, somando a
  senha e o código, bloqueiam o lugar até 15 minutos depois do último erro (o 5º), contados do bloqueio gravado no
  registro, e não do primeiro erro. IP vazio ou ilegível conta como um lugar
  só. A resposta diz quantas tentativas faltam.
- **Os códigos** (6 números, 10 minutos, uma vez só, vale o último; cada um cai no 5º erro) têm o limite da DEC-126:
  até 5 por hora, contados à parte na entrada e na senha nova, para quem pede a senha nova não travar a entrada. O
  e-mail que não sai derruba o código, que não conta no limite, e a falha vai para o administrador.
- **"Primeiro acesso ou esqueci a senha"** responde sempre igual, com um desafio, e responde antes de mandar o
  e-mail: nem a resposta, nem o tempo, nem o limite, nem a falha do envio dizem se o e-mail é o do administrador
  (OWASP, `pesquisa/design.md`, seção 10). Só o e-mail do administrador recebe o código.
- **"Lembrar este aparelho"** é o interruptor da tela do código, que já vinha marcado no protótipo aprovado (AE) e no
  `design/voz.md`: marcado, o aparelho é lembrado depois da primeira entrada, como diz o `fluxo/administrador.md`.
- **A senha nova** encerra todas as sessões, esquece todos os aparelhos lembrados e derruba os códigos pendentes e os
  desafios de antes dela.
- **O e-mail trocado** (o segredo `ADMIN_EMAIL` com outro valor) encerra as sessões, esquece os aparelhos e
  invalida os códigos; a senha continua, e a entrada passa a pedir o e-mail novo. O mesmo e-mail não muda nada.
- **O caminho do e-mail:** a Action "Publicar no banco e no n8n" manda o segredo ao workflow 00, pela mesma
  conferência de origem dos SQL (o token de publicação e o OIDC, só da `main`), e o 00 chama a
  `toada.admin_definir_email`. O 00 deixa de guardar também as execuções com erro, para nenhuma guardar o e-mail; as
  falhas continuam no workflow 01.
- **A sessão e o aparelho lembrado** são tokens que saem uma vez só (o banco guarda o SHA-256): a sessão vale 8 horas
  no máximo e 30 minutos sem uso, e o porteiro do administrador (`toada.admin_porteiro`) renova o uso a cada pedido; o aparelho
  lembrado vale 30 dias sem uso e 90 no máximo. "Sair", "Sair de todos" (só com a sessão válida) e "Esquecer este
  aparelho" ficam no `POST /admin/sair`.
- **A limpeza diária** apaga os códigos depois de 1 dia, as tentativas depois de 24 horas, as sessões e os aparelhos
  30 dias depois de deixarem de valer e o registro depois de 12 meses; a resposta dela mantém as chaves de antes e
  ganha `administrador`.
- **O registro** guarda cada entrada, tentativa errada, bloqueio, código pedido ou que não saiu, senha criada, saída
  e e-mail gravado ou trocado, com o resumo do lugar; nunca a senha, o código, o token nem o e-mail.
- **Até a resposta da Q-205**, o primeiro acesso é pelo "Primeiro acesso ou esqueci a senha", e a tela "Entrar" sem
  senha gravada responde "não confere", como qualquer erro. **Até a resposta da Q-206**, 20 códigos errados da senha
  nova em 24 horas, somando todos os lugares e qualquer e-mail (contados no registro, para o teto não revelar o e-mail
  do administrador), fecham a senha nova até completar o dia (como os 20 erros da DEC-126).

## DEC-146 — A entrada do administrador: o e-mail num segredo e a primeira senha por um código

05/12/2026. Respostas do Jean às Q-201 e Q-202, com as sugestões. Aplica-se na área do administrador (PRs 12 e 13 da
entrega 1, `fluxo/administrador.md`).

- **O e-mail do administrador (Q-201):** fica num segredo `ADMIN_EMAIL` do GitHub do `toada-sistema`, fora do código
  (o Jean criou o segredo em 05/12/2026). A Action "Publicar no banco e no n8n" manda o valor ao banco; nada do
  e-mail fica no repositório, nos arquivos nem nos logs. Trocar o e-mail é trocar o segredo e rodar a Action.
- **A primeira senha (Q-202), como na Central da RXSync:** sem senha gravada, a entrada com o e-mail do administrador
  manda um código de 6 dígitos ao e-mail (10 minutos, uma vez só) e, com ele, pede a senha nova (no mínimo 12
  caracteres); depois disso, a entrada normal (senha e código). "Esqueci a senha" é o mesmo caminho, com o código no
  e-mail. Tudo fica no registro, nunca a senha nem o código.

## DEC-145 — As respostas sobre o responsável: 14 dias, a saúde do adolescente, o responsável novo e os aparelhos

05/12/2026. Respostas do Jean às Q-198, Q-199, Q-200, Q-203 e Q-204, todas com as sugestões. Aplicadas no
`012_responsavel_respostas`, no workflow 15 e no app (PR 11c da entrega 1).

- **O tempo de uso fica 14 dias (Q-198):** a limpeza diária (workflow 02) apaga o que passou de 14 dias; R4 mostra os
  últimos 7, e o "Baixar meus dados" leva o que estiver guardado.
- **A saúde que o adolescente retirou (Q-199):** o responsável novo nunca a dá de novo; só o adolescente libera, em
  V10. Na confirmação, a autorização dos dados de saúde continua obrigatória (DEC-091) e fica registrada no vínculo
  (a versão do texto e quando), mas o consentimento continua desligado. O mesmo vale para as fotos que o adolescente
  retirou: marcadas na confirmação, continuam desligadas (DEC-140). R3 mostra "Desligada por" e o nome.
- **As duas leituras da Q-200 ficam como estão:** o adolescente fica sabendo que o responsável retirou a saúde pela
  própria tela (V10), e a conta que volta pelo "Desfazer" continua com a data de antes para os 90 dias. Quando os
  avisos no aparelho existirem (o workflow 50), o adolescente recebe também um aviso.
- **O responsável novo (Q-203):** dá de novo o que um responsável retirou, ele ou um de antes; nunca o que o
  adolescente retirou. R3 deixa ligar o que outro responsável desligou, e o erro "desligada por outro responsável"
  saiu.
- **Vários aparelhos (Q-204):** cada aparelho guarda um código aleatório (nada que o identifique fora do Toada) e
  manda o seu total do dia com ele; o servidor guarda por aparelho e soma. R4 mostra a soma, e o limite também usa a
  soma: a resposta do envio traz os minutos de hoje nos outros aparelhos, e o app junta com os dele.
- Substitui em parte a DEC-140 (o responsável só dava de novo o que ele mesmo retirou), a DEC-143 (o maior total do
  dia, sem prazo de guarda, e a saúde de volta na confirmação) e a DEC-144 (o servidor ficava com o maior total do dia,
  e a saúde voltava na confirmação); responde as Q-198 a Q-200 que a DEC-143 deixou abertas.

## DEC-144 — As telas de R3 a R5, os ajustes em V12 e o tempo de uso no app

05/12/2026. O PR 11b da entrega 1, no `toada`, sobre o servidor da DEC-143. Aplica as DEC-139 a DEC-143.

- **R2:** as linhas "Permissões e limites" e "Avisos e tempo de uso", cada uma com o resumo do que vale, e no fim e
  separado "Encerrar o vínculo ou excluir a conta". Com a conta sendo excluída, R2 mostra só a data em que ela some, e
  as telas de R3 a R5 voltam para R2.
- **R3:** cada permissão mostra o que vale. O que este responsável não pode dar de novo fica desligado, com o porquê
  (o servidor manda a lista, DEC-143). Retirar a saúde pede a confirmação de nível 2 antes: o primeiro "Salvar"
  mostra o que para, e o botão vira "Retirar os dados de saúde e salvar". A conversa com a Dani é um dos ajustes.
- **R4:** os avisos por dia (nenhum ou até 1), o silêncio das 21h às 8h (fixo), a semana do tempo de uso (o total, as
  barras e os dias, hoje primeiro) e o limite diário em minutos (de 1 a 1440, ou vazio).
- **R5:** encerrar é de nível 2 (o primeiro toque só pergunta); excluir é de nível 3, numa tela própria, com a palavra
  EXCLUIR escrita, como em V11.
- **V12:** confirmado, o adolescente vê o que o responsável ajustou: a conversa, os avisos e o limite com os minutos
  de hoje. Só para ver: quem muda é o responsável.
- **O tempo de uso no app (14 a 17, conta aberta, fora da área do responsável):** conta só os segundos com o app na
  frente; guarda neste aparelho o total de cada dia por 7 dias, só do dono da sessão; manda direto ao 15 a cada 5
  minutos e ao sair do app (não pela fila: sem internet, o total fica no aparelho e vai na próxima vez, e o servidor
  fica com o maior). A resposta traz o limite; passado o limite, um recado uma vez por dia, em qualquer tela: "O tempo
  combinado com o seu responsável acabou por hoje. O app continua aberto." "Entendi" só fecha o recado (DEC-142). A
  conta que pede a exclusão apaga o tempo deste aparelho junto com a fila.
- **A conta sendo excluída, na entrada pelo código (DEC-141, DEC-142):** com o código certo, a tela diz que a conta
  está sendo excluída e oferece "Mandar o e-mail de novo" (para quem pediu, com o e-mail escondido na resposta) e,
  quando foi o responsável que pediu, "Baixar meus dados" nos 7 dias. O vale e a sessão só para baixar valem só nesta
  tela: nada fica guardado no aparelho.
- **V10:** a permissão retirada pelo responsável diz "Retirada pelo responsável" e a data. Nenhuma tela promete quem
  liga de novo o que foi desligado por outra pessoa. R3 diz só quem desligou. Com um responsável novo, a saúde volta
  na confirmação (é obrigatória, Q-199), e as fotos também, se ele as marca; o que um responsável anterior retirou e
  não volta na confirmação (os avisos, e as fotos não marcadas) hoje fica desligado para sempre, e isso é a Q-203
  (substituída em parte pela DEC-145: o responsável novo dá de novo o que outro retirou, e o que o adolescente
  retirou continua desligado).
- **Sem vínculo, o app para de contar:** se o workflow 15 responde que não há vínculo confirmado (o responsável
  encerrou em outro aparelho), o app apaga o tempo guardado neste aparelho, a sessão volta a esperar um responsável e
  a contagem para. O tempo sai do aparelho também no "Sair" e quando a sessão acaba.
- **Vários aparelhos:** cada aparelho soma o seu tempo e manda o total do dia; o servidor fica com o maior, não com a
  soma. Quem usa o Toada em dois aparelhos no mesmo dia aparece em R4 com menos do que usou, e o limite passa mais
  tarde. Fica assim até a Q-204 (substituída pela DEC-145: o servidor soma os aparelhos).
- **O "Mandar o e-mail de novo" que não sai:** o pedido é de uso único; fora o "sem internet", o botão sai, o e-mail
  anterior continua valendo e, para tentar de novo, a pessoa pede outro código.
- **A conversa desligada pelo responsável** vale quando a conversa com a Dani existir (o workflow 20): o ajuste já
  fica guardado e aparece em V12.
- Os textos estão no `design/voz.md` (6.2, 6.5 e 6.8); as capturas, em `design/capturas/` (`r2-ajustes` a
  `codigo-excluindo`).

## DEC-143 — R3 a R5 no servidor: os ajustes, o tempo de uso, encerrar, excluir e os 90 dias

05/12/2026. O PR 11a da entrega 1: o `011_responsavel_ajustes` e o resto do workflow 15, com o que muda nos workflows
02, 10, 13 e 14. Aplica as DEC-139 a DEC-142; as telas são o 11b.

- **Os ajustes (R3 e R4):** ficam em `vinculos.configuracoes`, e o "Salvar" muda só as chaves que vierem: `conversa`
  (ligada ou desligada), `avisos_dia` (0 ou 1) e `limite_minutos_dia` (de 1 a 1440 minutos, ou vazio, sem limite).
  Sem mexer, valem a conversa ligada, até 1 aviso por dia (o máximo de 14 a 17) e nenhum limite. O adolescente vê os
  três em V12 (o 15 devolve com o estado do vínculo), e o app compara o limite com os minutos dele (DEC-142).
- **As permissões (R3):** o responsável retira as fotos, os avisos e os dados de saúde, e o registro fica "por
  responsável" com quem retirou; dá de novo só o que ele mesmo retirou (nunca o que o adolescente ou outro responsável
  retirou; substituída em parte pela DEC-145: também o que outro responsável retirou) ou as fotos que ficaram em
  aberto na confirmação. Os avisos que o adolescente nunca deu também ficam com ele
  (DEC-140). R3 recebe a lista do que este responsável pode dar de novo. Na confirmação de um responsável novo, a
  autorização dos dados de saúde, que é obrigatória (DEC-091), volta a valer (substituída pela DEC-145: fica registrada no
  vínculo, e a saúde continua desligada) mesmo que o adolescente a tenha retirado
  antes (o choque com a DEC-140 era a Q-199, respondida na DEC-145). Como o adolescente fica sabendo que o
  responsável retirou a saúde era a Q-200, respondida na DEC-145: a própria tela dele (V10 mostra "por responsável",
  no 11b) e, quando existirem, os avisos.
- **O tempo de uso (R4):** o app manda direto, sem a fila, o total de minutos de cada dia (como, na DEC-144); o servidor guarda só de 14
  a 17, só com o vínculo confirmado (sem ele, a resposta diz que não há vínculo e o app para de contar), só os
  últimos 7 dias, e fica o maior total que chegou para o dia (o app manda o mesmo dia mais de uma vez; substituída em
  parte pela DEC-145: o maior total de cada aparelho, e o servidor soma os aparelhos). R4
  recebe a semana, com zero nos dias sem uso. A resposta do envio traz o limite diário do responsável: é por ela que o
  app sabe quando avisar (DEC-142). O "Baixar meus dados" passa a levar o tempo de uso. Quanto tempo ele
  fica guardado era a Q-198 (substituída pela DEC-145: 14 dias, e a limpeza diária apaga o resto).
- **Encerrar (R5):** o vínculo fica encerrado e a conta volta a esperar um responsável; um e-mail avisa o adolescente
  na hora (se não sai, o vínculo fica encerrado e a falha vai para a área do administrador).
- **Os 90 dias:** a conta guarda desde quando espera um responsável (a conta nova desde a criação; a do vínculo
  encerrado desde o encerrar; a que volta pelo "Desfazer" continua com a data de antes, o que também estava na Q-200, respondida na DEC-145: fica assim). A
  limpeza diária (workflow 02) manda o e-mail de 30 dias antes (aos 60) e o de 7 dias antes (aos 83, e nunca antes de
  23 dias depois do de 30), e só apaga 7 dias depois do segundo e-mail: o e-mail que atrasou empurra o dia, e os dois
  dizem a mesma data. Na hora de apagar, a limpeza confere de novo: a conta que um responsável confirmou no mesmo
  instante fica. A conta apagada fica registrada em `exclusoes`, com quem pediu "sem_responsavel". Os e-mails saem um
  por vez, e o workflow 02 não guarda execução (nem a que falha), porque lê os e-mails dos adolescentes.
- **Excluir pelo responsável (R5):** a mesma exclusão do workflow 14, pelo 15: o e-mail com o "Desfazer" vai ao
  responsável (sem ele, o pedido volta atrás), e outro avisa o adolescente, sem o link do "Desfazer". As sessões do
  adolescente não terminam: o porteiro já recusa a conta bloqueada, e só o 13 a aceita, nos 7 dias, para baixar os
  dados.
- **"Mandar o e-mail de novo" (DEC-141, DEC-142):** com o código certo, a entrada (workflow 10) dá à conta sendo
  excluída um vale de uso único de 10 minutos e, quando foi o responsável que pediu, uma sessão que só serve para
  baixar os dados (e que termina no "Desfazer"). O 14 troca o vale por um código novo do "Desfazer", que vai para quem
  pediu; o código novo só passa a valer quando o e-mail dele sai, e então o anterior deixa de valer (com dois pedidos
  quase juntos, vale o do último e-mail que saiu). A resposta diz para quem foi, com o e-mail escondido.
- **Os textos dos e-mails novos** estão no `design/voz.md` (6.9).

## DEC-142 — O limite diário que passa e o e-mail novo do "Desfazer" pedido pelo responsável

05/12/2026. Respostas do Jean às Q-196 e Q-197, como as sugestões.

- **O limite diário passou (Q-196):** quando o adolescente passa do limite que o responsável pôs (DEC-140, R4), o app
  avisa que o tempo combinado com o responsável acabou por hoje e não fecha nada: os registros e os textos de
  segurança continuam. Entra com as telas, no PR 11b.
- **O e-mail novo do "Desfazer" na exclusão pedida pelo responsável (Q-197):** "Mandar o e-mail de novo" (DEC-141)
  manda o código novo para quem pediu a exclusão, o responsável, e o adolescente vê que o e-mail foi para ele. Entra
  no PR 11a (o servidor), e a tela, no 11b.

## DEC-141 — Um e-mail novo do "Desfazer" para quem perdeu o primeiro

05/12/2026. Resposta do Jean à Q-189, como a sugestão. Se o e-mail do pedido de exclusão (DEC-135) cai no spam ou se
perde, a pessoa pede outro: na entrada, depois do código do e-mail, a mensagem "Esta conta está sendo excluída" ganha
"Mandar o e-mail de novo". O código novo do "Desfazer" troca o anterior (só o último vale). Na exclusão pedida pelo
responsável (DEC-140), o e-mail novo vai para o responsável, que pediu (Q-197, DEC-142). Entra no PR 11a, junto com a exclusão pelo
responsável (DEC-140), que mexe no mesmo e-mail do "Desfazer": no servidor, os workflows 10 e 14; a tela, no
11b.

## DEC-140 — A área do responsável, R3 a R5: as respostas do Jean

05/12/2026. Respostas do Jean às Q-190 a Q-195, todas como as sugestões. O fluxo de R3 a R5 (DEC-139, `fluxo/arvore.md`)
passa a decidido, e os PRs 11a e 11b seguem por ele.

- **A conversa desligada (Q-190):** fica fechada como antes da confirmação, e o adolescente vê que foi o responsável;
  as metas, o treino e os registros continuam. Os textos fixos de segurança continuam (o valor crítico de exame,
  DEC-069, e os sinais de risco); o resto da Dani para. O workflow 20 aplica.
- **A saúde pelo responsável (Q-191):** ele retira em R3, com a confirmação de nível 2; o efeito é o da DEC-135 (param
  o motor, a Dani, a comida, o treino e a evolução; ficam ver, baixar e apagar); o adolescente é avisado; só o
  responsável dá de novo.
- **O tempo de uso (Q-192):** o app soma os minutos com a tela aberta e manda só o total do dia, com a fila
  (substituída em parte pela DEC-143: direto, sem a fila) (`tempo_uso`, dado novo em `fluxo/dados.md`); R4 mostra a semana; o responsável pode pôr um limite diário opcional
  (`limite_minutos_dia`), que o adolescente sabe que existe (o lugar em que ele vê, V12, é encaixe, não resposta). É o
  "muda" da DEC-035. O que acontece quando o limite passa: o app avisa e não fecha nada (Q-196, DEC-142). **A Política precisa citar o `tempo_uso` antes
  do primeiro usuário.**
- **Encerrar o vínculo (Q-193):** a conta volta a esperar um responsável, e um e-mail avisa o adolescente na hora. Sem
  outro responsável em 90 dias, a conta é apagada, com e-mails 30 e 7 dias antes, como a pausada (DEC-033). Os mesmos
  90 dias valem para a conta nova que nunca teve a confirmação. Nesse tempo, os dados que já estão no servidor ficam
  guardados, sem uso pela Dani. O protótipo dizia "pausada": a tela real diz que a conta espera outro responsável.
- **Excluir pelo responsável (Q-194):** o e-mail com o "Desfazer" vai ao responsável, que pediu. O adolescente recebe
  um aviso de que a conta será apagada em 7 dias e de que pode pedir ao responsável para desfazer, com "Baixar meus
  dados": nos 7 dias, o workflow 13 fica liberado para ele (LGPD, art. 18), mesmo com a conta bloqueada.
- **Dar uma permissão depois (Q-195):** o responsável só dá o que ele mesmo retirou, ou o que ficou em aberto na
  confirmação (as fotos); nunca o que o próprio adolescente retirou (substituída em parte pela DEC-145: também o que
  um responsável anterior retirou).
- **Onde entra:** o servidor no PR 11a (o SQL novo, o resto do 15, os avisos por e-mail do encerrar e da exclusão, o
  13 liberado na exclusão pelo responsável, os 90 dias na limpeza) e as telas no 11b (R3, R4, R5, o limite em V12 e o
  tempo de uso contado pelo app). A conversa desligada vale quando o 20 existir (PR 20), e os avisos, com o 50.

## DEC-139 — O fluxo de R3 a R5 (permissões, avisos e tempo de uso, encerrar e excluir)

05/12/2026. Antes do servidor e das telas de R3 a R5 (os PRs 11a e 11b, DEC-137), o fluxo delas entra em
`fluxo/arvore.md`, como manda o método: o que cada tela mostra e muda, quem aplica, as ações, os níveis de confirmação
e os toques. O que os documentos já tinham decidido vira regra (o "só mais restrito" da DEC-012 e da área do responsável na
árvore, os consentimentos da DEC-135, os 7 dias da DEC-030, o vínculo encerrado da DEC-125); o que não tinham vira pergunta (Q-190 a Q-195).

- **R3, Permissões e limites:** o responsável retira as fotos e os avisos, como consentimentos `por responsável`
  (dar depois: DEC-140); a conversa com a Dani em `vinculos.configuracoes.conversa`; o que vale sempre de 14 a 17, só para ler. "Salvar", nível 1.
- **R4, Avisos e tempo de uso:** "Nenhum" ou "Até 1" aviso por dia (`vinculos.configuracoes.avisos_dia`); o silêncio
  das 21h às 8h, só para ler. "Salvar", nível 1.
- **R5:** "Encerrar o vínculo", nível 2, e a conta volta a esperar um responsável, com as travas de antes; "Excluir a
  conta", separado, nível 3 (escrever "EXCLUIR"), com os 7 dias. O encerrar de nível 2 é um passo a mais que o
  protótipo.
- **O nome:** a tela de confirmar o vínculo é parte do convite (R1), e R3 é "Permissões e limites", como no protótipo
  e no `voz.md`. A DEC-137 e o comentário do `sql/010` chamam a confirmação de "R3"; o arquivo aplicado não muda.
- **O dicionário:** o `responsavel` ganha o estado "encerrado" e as chaves `conversa` e `avisos_dia`.
- **Espera:** os PRs 11a e 11b esperavam as Q-190 a Q-195; o Jean respondeu em 05/12 (DEC-140).

## DEC-138 — As telas reais do responsável: o passo 17, V12, a entrada, R, a confirmação e R2

05/12/2026. O PR 11 da entrega 1 (DEC-123), em par com o `toada`: as telas reais do convite e da área do responsável,
sobre o `010_responsavel` e a primeira metade do workflow 15 (DEC-137).

- **O passo 17 (convite):** a última tela do começo de 14 a 17, com "Mandar convite". Sem "Voltar": o começo já
  subiu. Mandado o convite (ou se o responsável já confirmou), o app abre o Hoje; o nome que vai no convite é o
  primeiro nome do começo. O que fica fechado até a confirmação está escrito na própria tela.
- **V12, só de 14 a 17:** a linha "Responsável" aparece em Você só nessa faixa. Mostra o estado do vínculo e o e-mail
  escondido, com uma ação só: "Reenviar convite" (sem e-mail: o do convite que vale) ou, sem convite, "Mandar
  convite", que abre o passo 17. Confirmado, a ação some, e o app libera o que esperava e sobe o começo guardado no
  aparelho. "Compartilhar com o responsável" e "Trocar e-mail" ficam para depois da Q-065.
- **A confirmação em outro aparelho:** enquanto a conta espera o responsável, cada abertura do app pergunta o estado ao
  workflow 15 (V12 e o passo 17 já perguntam pelo próprio caminho). Confirmado, a conta abre e o começo sobe, sem o
  adolescente precisar abrir V12.
- **A área do responsável é outra conta no mesmo app:** a sessão dele fica à parte da do adolescente
  (`toada-sessao-resp`), e uma não derruba a outra. O link do convite abre direto no código, com o e-mail depois do
  `#`, que sai do endereço na hora. A entrada tem um erro só para o código errado, vencido ou bloqueado (DEC-137).
  Com o link de um convite, a entrada pede sempre o código, mesmo com a sessão aberta: é ela que liga o convite novo
  (de um irmão) ao responsável. A sessão de antes no aparelho sai também no servidor. Nas páginas da área, nada do
  adolescente sobe (nem a fila nem o começo), para uma sessão não derrubar a outra.
- **Confirmar do e-mail em 4 toques (DEC-091):** abrir o convite, digitar o código, marcar a autorização e confirmar.
  Com um convite só esperando, o código leva direto à confirmação; com mais de um, a R.
- **R, a confirmação e R2:** R lista os adolescentes, com o estado e a ação de cada um ("Confirmar o vínculo" ou
  abrir). A confirmação mostra o que já começa no mais protegido e as duas autorizações (a de saúde obrigatória, a
  das fotos opcional, DEC-091); o botão só liga com a de saúde. R2 mostra, por enquanto, só a conta e as permissões,
  e o que o responsável não vê; R3 a R5 entram nos PRs 11a e 11b.
- **Textos neutros:** o app não sabe se o adolescente é "o" ou "a", e os textos evitam o artigo ("Lucas, 15 anos").
- **Textos:** os erros novos na 6.5 do `voz.md`; os e-mails, na 6.9 (DEC-137).
- **O protótipo** ganha o e-mail do convite como o responsável recebe e V12 sem convite.
- **Testado** no Chromium com as respostas do servidor simuladas, em 390 e 820 px, claro e escuro, com as capturas em
  `docs/design/capturas/app/responsavel/`.

Substituída em parte pela DEC-200: "Compartilhar com o responsável" sai de V12, porque o responsável vê só o vínculo e
os avisos de segurança.
Substituída em parte pela DEC-207: o "Trocar e-mail" fica em V12 só enquanto o convite espera; depois da
confirmação, é do próprio responsável, na área dele (o código no e-mail novo e o aviso no antigo), a confirmar pelo
Jean.

Substituída em parte pela DEC-208: o "Trocar e-mail" fica em V12 a qualquer hora, antes ou depois do vínculo
confirmado, com o convite e o código ao e-mail novo (a DEC-207 saiu).

## DEC-137 — O responsável de 14 a 17 no servidor: o convite, a entrada e a confirmação

05/12/2026. O PR 10 da entrega 1 (DEC-123): o `010_responsavel` e a primeira metade do workflow 15, sobre as tabelas
do `004_conta` (DEC-125). O plano juntava o 15 inteiro e as telas do responsável nos PRs 10 e 11; ficou grande demais
para um par só, e foi dividido em dois pares (o plano diz quais).

- **O que entra agora:** o adolescente manda o convite (passo 17 do começo e "Reenviar convite" em V12) e vê o estado
  do vínculo (V12, com o e-mail do responsável escondido); o responsável pede o código, entra pela área do responsável
  (R2), vê os adolescentes dele (R) e confirma o vínculo com a autorização (R3). Aos 18 anos, a limpeza diária (workflow
  02) encerra o vínculo e a conta que esperava o responsável passa a valer. As permissões, os avisos, o tempo de uso,
  encerrar e excluir pelo responsável (R3 a R5) entram no próximo par; os avisos aos dois aos 18, com o 50.
- **O convite leva o código:** o e-mail (voz.md, 6.9, como o protótipo R1) traz o código de 10 minutos e o link da área
  do responsável, com o e-mail depois do `#` (fora dos registros do servidor). Se o código venceu, o responsável pede
  outro na própria página ("Reenviar código"), sem precisar do adolescente. "Reenviar convite" (V12) manda sem o
  e-mail: vale o do convite que está valendo, que o adolescente vê escondido. O assunto leva o nome sem artigo ("Lucas
  pediu você como responsável no Toada"): o Toada não sabe se é "o" ou "a".
- **Limites:** até 5 convites por dia por adolescente, para o e-mail de um terceiro não receber convite sem parar, e o
  limite da rede da DEC-129 no convite e na entrada do responsável, cada um com a sua conta (`responsavel_convite` e
  `responsavel_entrar`, além do `entrar_codigo` do pedido de código). O convite que não chega volta atrás
  (`toada.convite_nao_saiu`, com o "antes" que o próprio convite devolveu): o vínculo fica como era antes dele (o e-mail,
  o nome, a data e o responsável de antes, se ele ainda existe; o vínculo que nasceu nele sai, mesmo com o endereço
  recusado, e nada do e-mail ruim fica), e sai só o código dele. Se outro convite saiu depois, mesmo para o mesmo
  e-mail, nada volta: cada convite tem a sua marca de hora.
  Quando o vínculo fica, o convite só deixa de contar no limite do dia se a falha foi do envio; o endereço que o Resend
  recusa conta. O pedido de código do responsável usa o
  mesmo limite da rede do workflow 10 (`entrar_codigo`, DEC-129) e os limites do código por e-mail (DEC-126).
- **Ninguém descobre se um e-mail é de um responsável:**
  - o pedido de código responde igual com ou sem vínculo, com o limite ou o bloqueio do e-mail e quando o e-mail não
    sai (a falha vai só para a área do administrador), e responde antes de mandar o e-mail, para o tempo da resposta
    também não dizer; sem vínculo, nenhum código é gerado nem mandado;
  - a entrada tem uma recusa só (`codigo_invalido`) para o código errado, vencido ou bloqueado: sem vínculo nunca há
    código, e motivos diferentes diriam quem é responsável;
  - o convite gera o código sem os limites de pedidos e de bloqueio do e-mail, que só existem para um e-mail com
    vínculo; a entrada continua recusando enquanto o e-mail está bloqueado;
  - só o limite da rede aparece, porque não depende do e-mail. O código de um e-mail que perdeu o vínculo depois de
    pedido não cria nada: a entrada recusa antes de guardar o e-mail.
  - o preço, aceito: o convite não tem o limite de 5 códigos por hora do e-mail, e um terceiro pode receber até 5
    convites por dia de cada conta de 14 a 17 (o freio é criar contas, cada uma com o e-mail confirmado, e o limite
    da rede); e um convite novo para o e-mail de um responsável troca o código que ele tinha pedido (vale o mais
    novo, DEC-126), e ele pede outro. Com vínculo, o pedido de código ainda passa pelo banco antes de responder: a
    diferença é de milissegundos, abaixo da variação da rede.
- **O nome do adolescente até a confirmação:** o servidor guarda, no vínculo, o primeiro nome que ele escreveu no
  convite (`toada.primeiro_nome`: a primeira palavra, só letras, com acento, hífen e apóstrofo, até 30; o apóstrofo
  curvo do iPhone e o acento separado também valem), para o convite e a tela de confirmar dizerem de quem é o pedido. Outro texto
  não entra: o convite vai ao e-mail de um terceiro, pelo remetente do Toada, e não pode levar link nem frase de quem
  pediu. O "Baixar meus dados" (workflow 13) passa a levar esse nome. Na confirmação, o nome passa
  para a conta. É o mínimo para o responsável reconhecer o pedido (DEC-126 dizia que até a confirmação só ficam o e-mail
  e a data de nascimento; esta decisão acrescenta o primeiro nome, no vínculo).
- **Confirmar:** a autorização dos dados de saúde é obrigatória e a das fotos, opcional (DEC-091), cada uma com a versão
  do texto e "por responsável". A confirmação anota a aferição da idade como autodeclaração pendente, até a Q-064.
  O responsável já confirmado não é trocado por outro convite (substituída em parte pela DEC-208: o adolescente troca
  o e-mail a qualquer hora, e a troca vale quando a pessoa do e-mail novo confirma); o e-mail convidado pode mudar
  enquanto ninguém confirmou.
- **O risco da autodeclaração, às claras:** a confirmação só pede o código no e-mail do convite. Um adolescente pode
  convidar outro e-mail dele mesmo, ou de um amigo, e confirmar sozinho, abrindo a Dani e as fotos. É a Q-064 (tarefa
  jurídica do Jean): o ECA Digital e a LGPD (art. 14, § 5º) pedem um esforço razoável de verificação, e ela fecha antes
  do PR 20, que abre o app.
- **A área só mostra o que a árvore diz** (R, Q-065): o nome, a idade, o estado da conta e, depois de confirmado, os
  consentimentos e as configurações. Nada da conversa, da comida, do peso nem do que a Dani sabe. Quem fez 18 some da
  área no mesmo dia, antes da limpeza; aos 18, a conta que esperava recebe o nome do convite.
- **Um responsável que já entrou** vê um convite novo (de um irmão, por exemplo) depois de entrar de novo pelo código
  do convite: o vínculo liga ao responsável na entrada.
- **Falhas:** o convite ou o código que não sai vira `email_nao_saiu` na área do administrador, só com o tipo; o
  endereço que o Resend recusa no convite volta como `email_invalido` ao adolescente. Na área do responsável, a sessão
  de um adolescente recebe `so_o_responsavel`. Nenhuma execução fica guardada (o código e o token passam
  pelo 15).
- **Testado** no Postgres local, com o Lucas (15 anos), a Ana adulta e a mãe, todos inventados: as funções do 010 e os
  caminhos do 15, inclusive as falhas do e-mail.

Substituída em parte pela DEC-202: a Q-064 fechou. A confirmação fica só com o código no e-mail, sem outra conferência
de idade, e quem confirma pelo adolescente é tratado como adulto; o risco da autodeclaração, descrito acima, fica.

## DEC-136 — As telas reais de Privacidade e dados, Excluir conta e o "Desfazer"

05/12/2026. O PR 9 da entrega 1 (DEC-123), em par com o `toada`: as telas reais de Você (V), Privacidade e dados
(V10), Retirar a permissão, Excluir conta (V11), Pedido recebido e a tela nova do "Desfazer" (V11a), sobre os
workflows 12, 13 e 14 (DEC-135).

- **A tela nova V11a, "Desfazer a exclusão":** o link do e-mail do pedido abre uma tela de passo, fora do app, com uma
  ação só ("Desfazer a exclusão"), 1 toque do e-mail. Só desfaz com o toque, nunca por abrir o link: um programa que
  abre os links do e-mail sozinho não desfaz nada. O código sai do endereço na hora. Feito: "A conta voltou" e
  "Entrar". Link usado ou vencido: o aviso e "Entrar". Entra na árvore, no protótipo e na jornada 9 (passo 6).
- **Você (V), por enquanto:** só o grupo "A conta", com "Privacidade e dados" e "Sair da conta" (o workflow 10). Os
  outros grupos entram com os PRs deles. As seções de baixo mostram só "Você", e o atalho para a Dani fica de fora;
  as outras seções e o atalho entram com os PRs delas, antes de o app abrir no PR 20.
- **Privacidade e dados (V10):** as permissões vêm do workflow 12. O essencial vem primeiro, depois as que valem e
  depois as retiradas. As que valem têm "Retirar", inclusive a dos dados de saúde (DEC-135); a dos relógios sai pelo
  "Desconectar" de V9b. A de saúde retirada ganha "Dar de novo", que abre o texto do passo 3 do começo, com a caixa
  "Concordo" e "Dar a permissão" (+1 toque; o registro só diz que a pessoa leu a versão que ela leu de fato). De 14 a
  17, só se foi o próprio adolescente que retirou. As outras se dão de novo no lugar em que são usadas. A versão do
  texto fica num lugar só do app (`T.VERSAO_SAUDE`, no `app.js`). "Baixar meus dados"
  salva no aparelho o arquivo do workflow 13 (`toada-meus-dados-AAAA-MM-DD.json`).
- **Excluir conta (V11):** o botão só liga com "EXCLUIR" escrito (maiúsculas ou minúsculas). Feito o pedido, a sessão
  e o começo guardado saem do aparelho, com a fila do que esperava para subir, e a tela "Pedido recebido" mostra até
  quando dá para desfazer. Se o e-mail não sai, um aviso acima do botão diz que a conta continua como estava (DEC-135);
  o erro do campo fica só para a palavra.
- **Desfazer (V11a) sem o código:** se a página é recarregada depois de um erro, o código já saiu do endereço; a tela
  pede para abrir de novo o link do e-mail, em vez de dizer que o link venceu.
- **Baixar meus dados no iPad:** o arquivo sai pelo navegador; no app instalado na Tela de Início do iPad, o
  comportamento varia. Entra no teste num iPad de verdade (Q-060) antes do PR 20.
- **Textos:** os da linha e do "Retirar" de cada permissão estão no `voz.md` (6.11), a V11a na 6.2 e os erros novos
  na 6.5.
- **O protótipo** ganha as variantes de V10: retirar a saúde, a saúde retirada com "Dar de novo", dar a permissão de
  novo e a de 14 a 17, retirada pelo responsável.
- **Testado** no Chromium com as respostas do servidor simuladas, em 390 e 820 px, claro e escuro, com as capturas em
  `docs/design/capturas/app/voce/`.

## DEC-135 — Privacidade e dados no servidor: consentimentos, meus dados e excluir com "Desfazer"

05/12/2026. O PR 8 da entrega 1 (os workflows 12, 13 e 14 e o `sql/009_privacidade.sql`), pela ordem do plano
(DEC-123). As telas (V10, V11 e a do "Desfazer") entram no PR 9.

- **Consentimentos (o 12):** a pessoa vê o que vale agora (o último registro de cada tipo) e dá ou retira um, com a
  versão do texto que leu; cada mudança é um registro novo, e os anteriores ficam. Retirar usa a versão que estava
  valendo; dar de novo o mesmo, na mesma versão, não grava nada.
  - **Todos se retiram, inclusive o dos dados de saúde** (arvore.md, V10; regulacao.md: revogar é tão fácil quanto
    aceitar, LGPD, art. 8, § 5º). Sem ele, nada usa dado de saúde: todo workflow que lê, calcula ou manda à IA dado de
    saúde (o motor, a Dani, a comida, o treino, a evolução) pergunta antes à `toada.saude_consentida` e, se não vale,
    para com o motivo `sem_consentimento`, o mesmo que a `salvar_perfil` do 11 já usa. A exceção é a própria pessoa
    ver, baixar e apagar os seus dados (o `/perfil` do 11 e o 13): é o direito de acesso, e vale sem o consentimento. Os dados guardados ficam até a pessoa apagar ou excluir a conta, e o
    de saúde se dá de novo na própria V10. As telas que recebem esse motivo entram com os PRs delas.
  - **A versão do texto** vem do app, como no 11 (hoje, `saude-v1-rascunho`), e aqui só confere o formato. Conferir
    com uma lista das versões publicadas fica para a revisão jurídica dos textos (Q-006).
  - A pessoa fica travada durante a mudança: o adolescente e o responsável (o 15) nunca gravam ao mesmo tempo.
  - **De 14 a 17 (DEC-035):** o adolescente retira qualquer um, mas não dá de novo o que o responsável retirou.
- **Meus dados (o 13):** um arquivo com tudo o que o Toada guarda da pessoa (a conta, o perfil com o histórico, os
  consentimentos com o histórico, o vínculo com o responsável e os aparelhos), sem nada que sirva para entrar (nenhum
  hash de token ou de código). Cada grupo seguinte acrescenta as suas tabelas na `toada.meus_dados`.
- **Excluir (o 14; jornadas.md, 9; DEC-030):** a palavra "EXCLUIR" confere de novo no servidor. A conta fica bloqueada
  na hora; o e-mail sai pelo Resend com o "Desfazer", e só então todos os aparelhos saem.
  - **O "Desfazer"** é um link com um código de uso único (o banco guarda só o SHA-256), que vale até a exclusão
    acontecer. O código vai depois do `#` do link, e o navegador não manda essa parte ao servidor das páginas. Ele
    devolve a conta ao estado de antes (de 14 a 17, aguardando o responsável, se era o caso ou se o vínculo acabou
    durante os 7 dias); a pessoa entra de novo
    pelo código no e-mail. Um link vencido ou usado diz isso e oferece "Entrar".
  - **Se o e-mail não sai**, o pedido volta atrás pelo próprio código: sem o e-mail, a pessoa não teria como desfazer.
    A conta e os aparelhos continuam como estavam, a tela pede para tentar de novo, e a falha `email_nao_saiu` vai
    para a área do administrador, sem o endereço nem o código. Se nem o desfazer der certo, a falha é
    `desfazer_nao_saiu` (a conta ficou bloqueada sem o e-mail, e o administrador desfaz à mão), e a pessoa vê o erro
    de sempre. Se os aparelhos não saírem, a falha é `sessoes_nao_sairam` (o porteiro já recusa a conta bloqueada).
  - **Um e-mail novo do "Desfazer"**, para quem perdeu o primeiro: a DEC-141 (a Q-189).
  - A assinatura do Asaas é cancelada junto quando ela existir (PR 27). A limpeza (o 02) apaga tudo depois dos 7 dias,
    como já fazia; da exclusão fica só o registro do pedido, sem e-mail nem o código.
- **Textos:** os erros novos e o e-mail do pedido estão no `voz.md` (6.5 e 6.9).
- **Testado** no Postgres local, com o 001 ao 009 aplicados e pessoas inventadas (a Ana, adulta, e o Lucas, de 15
  anos, em datas fixas): 43 casos no banco e 28 caminhos dos três workflows, com o Resend simulado (saiu, recusou,
  caiu a rede) e as falhas do desfazer e das sessões.
- **A ordem do Merge:** o link do e-mail abre a `app/desfazer.html` do `toada`, que entra no PR 9, logo depois deste.

## DEC-134 — O banco nega o déficit como o app: coração, remédio para emagrecer e IMC baixo

05/12/2026. Pedido do Jean (pelo orquestrador): a regra do coração no banco não fica para a entrega 2. Os números
DEC-132 e DEC-133 são dos PRs da base do app (#119) e das telas do Começo (#120), que entram depois deste.

- **O que muda:** o `sql/008_restricoes_como_o_app.sql` troca a `toada.restricoes` do `sql/007` (um arquivo aplicado
  nunca é editado) para dizer o mesmo que o motor do app (`app/motor.js` do `toada`, DEC-133):
  - **problema no coração** (a triagem 3): sem déficit e sem proteína alta, **mesmo com a liberação médica**. A
    liberação só tira o modo cuidado; o limite 11 de `necessidades.md` (com `condicoes-especiais.md`) tira o déficit
    com doença cardíaca de qualquer jeito. Motivo `problema_coracao`;
  - **remédio para emagrecer**: além do "nada além do que o remédio faz" (`sem_deficit_extra`), o `sem_deficit`, como
    no app: o Toada não soma déficit ao do remédio;
  - **IMC abaixo de 18,5**: com a altura do `corpo` e a pesagem mais recente; sem uma das duas, não conta. Motivo
    `imc_baixo`.
- **O resto fica igual:** o modo cuidado, a gestação, a doença renal, a insulina, o transtorno alimentar, as calorias à
  vista, o jejum e o sal. Nenhuma tabela nova e nenhum dado muda; o arquivo pode rodar de novo.
- **A Q-016 antes do PR 20:** o PR 20 (as telas do Hoje e da conversa) é o que abre o app e não entra sem a Q-016
  (quem escreve e revisa os textos fixos de segurança) fechada. A questão é do Jean e fica na lista dele
  (saas-standards#2); o plano (seção 6) e a descrição do PR 20 dizem o mesmo.
- **No fluxo:** `motor.md`, `entrada.md`, `dados.md` e o item 2.10 de `funcionalidades.md` dizem o mesmo (o remédio
  para emagrecer: "sem déficit do app", como o protocolo de `condicoes-especiais.md`).
- **Testado** no Postgres local, com o 001 ao 008 aplicados do zero e o 008 duas vezes, com a Ana (adulta, 12/03/1994)
  e o Lucas (15 anos, 02/03/2011), inventados, em datas fixas: 12 casos, todos iguais ao `motor.js`; com a função
  antiga do 007, os 5 casos novos falham.

## DEC-133 — As telas do Começo e a proposta calculada no aparelho

05/12/2026. O PR 7 da entrega 1 (DEC-123), no `toada`, em cima da base do app (DEC-132).

- **As telas:** os passos 2 a 14 de `entrada.md` ficam em `app/comeco/`, um arquivo por passo, como o protótipo
  aprovado, e seguem fechados até o Hoje (DEC-132). A ordem, quem vê cada passo e os toques são os de `entrada.md`. Cada
  tela só abre com os passos de antes respondidos, e o "Voltar" vai ao passo anterior que vale para a pessoa. Mudar
  uma resposta tira o que deixou de valer (o "Antes do déficit" de quem não perde mais gordura, a gestação de quem
  marcou masculino, a experiência da modalidade desmarcada), como o banco faz (DEC-130).
- **Tudo no aparelho até o código** (`entrada.md`). Abaixo de 14 anos, nada fica guardado. Depois do código, de 18 anos
  em diante, as respostas vão **uma vez** ao workflow 11 (`/comeco`) e saem do aparelho. Sem rede ou com o servidor
  fora, ficam e vão na próxima abertura. Recusadas de vez, saem do aparelho. De 14 a 17, ficam no aparelho até o
  responsável confirmar (PR 10 e 11).
- **A proposta (passo 14) é calculada no aparelho** (`app/motor.js`), sem servidor e sem IA, pelos protocolos em
  rascunho do `conhecimento/` (`necessidades`, `hidratacao-sodio`, `adolescentes`, `condicoes-especiais`,
  `divisoes-por-dias`, `corrida`, `bike`, `concorrente`). Os números do protótipo eram ilustrativos; valem os dos
  protocolos:
  - a Ana: gasto ~1.715 kcal, calorias 1.429 (o piso), proteína 140 g e água 2,4 L;
  - o Lucas: proteína 70 g (1,2 g/kg) e água 2,5 L (o começo da faixa masculina), em vez dos 90 g e 2,1 L do protótipo.
  A musculação mostra a divisão (corpo inteiro, superior, inferior) sem os minutos, que a Dani pergunta nos próximos
  dias. A corrida e a bike mostram o treino mais longo da semana pelo começo da faixa, + 10% (+ 5% de 14 a 17), com a
  musculação de antes dele com a perna leve. A corrida mais longa nunca passa de 21,1 km, e de 14 a 17, de 10 km (a
  distância máxima de prova da faixa, `treino/adolescentes.md`).
  Nunca há:
  - déficit de 14 a 17, na gestação, com doença renal, problema no coração (a triagem 3, mesmo com a liberação: o
    limite 11 de `necessidades.md` tira o déficit com doença cardíaca), insulina, transtorno alimentar, remédio para
    emagrecer ou IMC abaixo de 18,5;
  - calorias à vista de 14 a 17, na gestação ou com transtorno alimentar;
  - proteína nem água com doença renal;
  - proposta no modo cuidado.
- **Os pontos que o protótipo não dizia:**
  1. **Gestação:** marcada no passo 12, pergunta qual das três vale (grávida, amamentando ou pós-parto), porque o banco
     guarda a fase (1 toque a mais).
  2. **Só a gestação:** a tela do cuidado mostra o texto 7.6 do `voz.md`, com "Entendi" no lugar de "Ainda não".
  3. **Passo 13:** pergunta sem resposta vale "não".
  4. **"Mudar um número":** mostra as respostas que mudam os números (altura e peso, objetivo, dias e rotina), para
     corrigir. Mudar a meta direto vem com as metas do Hoje.
  5. **"Prefiro não dizer" no passo 13:** a proposta lembra que o déficit não serve se uma das situações valer.
  6. **O consentimento do passo 3** vai com a versão `saude-v1-rascunho`. O texto completo vem com a revisão jurídica
     (tarefa do Jean); ela troca a versão. De 14 a 17, por enquanto, é o texto de adulto mais o aviso do responsável:
     o texto escrito para a idade (`entrada.md`) também sai da revisão jurídica.
  7. **O texto 7.7:** "antes do treino e depois dele", porque "antes e depois" é palavra proibida no app (`voz.md`, 1).
  8. **A fala do passo 14 de 14 a 17:** "força, movimento e energia para o dia", porque nem todo adolescente corre.
  9. **Os textos das metas do passo 14** entram no `voz.md` (o passo 14). O do transtorno alimentar deixa de citar
     "Metas do dia" (o Hoje ainda não existe): "Você pode pedir para ver quando quiser."
  10. **Escolher já avança** com um toque, com Espaço ou com Enter. As setas do teclado só marcam (WCAG 3.2.2). Tocar
      na opção já marcada também avança, para quem voltou do "Mudar um número" não ficar preso.
  11. **O "Voltar" do e-mail** leva ao último passo do Começo que valeu para a pessoa: a proposta, ou o cuidado no modo
      cuidado.
  12. **Quem para no meio** não deixa as respostas no aparelho para sempre: sem mexer no Começo por 7 dias, elas
      saem. As que esperam para subir, depois de entrar, ficam.
- **Os textos fixos de segurança** (7.2, 7.4, 7.6, 7.7, 7.8, 7.9) entram como estão no `voz.md`, sem a marca de rascunho na
  tela. A Q-016 (quem revisa esses textos) precisa fechar antes de o app abrir no PR 20.
- **No banco, o mesmo:** a `toada.restricoes` do `sql/008` (DEC-134) diz o mesmo que o `motor.js`: o problema no
  coração (mesmo com a liberação), o remédio para emagrecer e o IMC abaixo de 18,5 tiram o déficit.

## DEC-132 — A base do app real: a pasta `app/`, a sessão, a fila e o service worker

**Em parte substituída pela DEC-151** (a raiz do site é o site de apresentação, não o app).

05/12/2026. O PR 5 da entrega 1 (DEC-123), no `toada`.

- **A pasta:** o app real fica em `app/` no `toada`, servido em `https://blushingmoonlight.github.io/toada/app/`, ao
  lado do protótipo (`prototipo/`, que continua como está). Todo caminho é relativo (DEC-103): o manifesto com
  `start_url` e `scope` em `./`, o service worker registrado pelo caminho do `app.js` (vale também para as telas de
  `app/comeco/`).
- **Fechado até o Hoje:** enquanto o Hoje real não existe (PR 20), as telas de `app/` levam `noindex` e nada no site
  aponta para elas. Quando o Hoje entrar, a raiz do site passa a abrir o app direto no começo (DEC-023) e o `noindex`
  sai, no mesmo PR.
- **A sessão:** o token que o workflow 10 devolve fica só no aparelho e vai no cabeçalho `Authorization`. Quando o
  porteiro recusa (401), o token sai do aparelho e o app volta ao e-mail com "Sessão acabou" (`voz.md`, 6.5).
- **As respostas do começo** ficam no aparelho até a conta existir (`entrada.md`: "Até aqui, nada saiu do seu
  aparelho"). No código, sobem só a data de nascimento e o nome (o nome só de 18 anos em diante; de 14 a 17, quando o
  responsável confirmar, DEC-126), e só para quem chegou ao e-mail pelo passo 14 (uma marca na aba). Quem entra por
  "Já tenho conta" não leva respostas que estejam no aparelho, e elas saem dele depois de entrar: num aparelho
  dividido, a conta nunca nasce com a idade nem o nome de outra pessoa. O resto sobe pelo workflow 11.
- **O Voltar** existe no e-mail e no código (`voz.md`, 6.4): no e-mail, leva à proposta (passo 14) para quem veio do
  Começo e à abertura para quem veio de "Já tenho conta".
- **A fila sem internet:** o que a pessoa registrar sem conexão fica no aparelho e sobe na ordem, um por vez, quando a
  conexão volta. Cada registro tem **dono** (o e-mail da sessão em que foi feito) e só sobe na sessão desse dono: num
  aparelho dividido, nada sobe com o token de outra pessoa, e nada some. Cada registro leva um `id_local`, o mesmo em
  toda tentativa, e os webhooks de registro (a partir do PR 21) gravam uma vez só por `id_local`. Sai da fila só quando
  subiu ou quando o servidor recusou o dado (400, ou 409 de já gravado); sem rede, sessão recusada, servidor fora,
  workflow desligado (404) ou conta aguardando o responsável (403), fica e tenta depois.
- **O service worker:** guarda as telas, os scripts, o estilo, as fontes e os ícones para o app abrir sem internet.
  Tudo vem primeiro da rede, menos as fontes e os ícones: a tela nova nunca abre com um script velho nem com o
  endereço antigo da API. A API nunca passa por ele. O Web Push entra no PR 25.
- **Os textos** de cada resposta do workflow 10 são os de `voz.md`, 6.5. Nenhum dado de saúde vai para o endereço da
  página nem para o console.
- **A conferência:** o `verificar_design.mjs` confere também as telas de `app/`.

## DEC-131 — Na gestação, o treino só com a liberação de quem acompanha

05/12/2026. Pedido do Jean (pelo orquestrador): a gestação segue os limites de `regulacao.md`. Muda o
`entrada.md` ("Quando a triagem pede cuidado"), que só indicava falar com quem acompanha a gestação.

- **A regra:** grávida, amamentando ou no pós-parto, a Dani pergunta se a pessoa já tem a liberação de quem acompanha a
  gestação, como na triagem marcada (passo 14). "Já tenho liberação" segue; "Ainda não" leva ao modo cuidado (sem
  números de déficit, cargas nem intensidade) até a liberação. Fica a resposta em `liberacao_medica`.
- **O resto não muda:** nunca déficit nem meta de perda, sem meta de calorias fora do Modo profissional (DEC-054),
  sem sal e sem proteína alta (`motor.md`), e a indicação do obstetra e do nutricionista.
- **No banco:** a `toada.restricoes` (DEC-130) põe a gestação sem liberação no modo cuidado.

## DEC-130 — O SQL do começo (corpo, saúde e objetivos) vem para o PR 6

05/12/2026. Aprovado pelo Jean (pelo orquestrador). Muda só a **ordem** do plano da entrega 1 (DEC-123): o escopo e o
que se grava continuam os de `dados.md` e `entrada.md`.

- **Por quê:** o workflow 11 (o começo, PR 6) grava o corpo, a saúde e os objetivos, que estavam no SQL do PR 17. Sem
  as tabelas, o 11 não tem onde gravar. Agora o `sql/007_corpo_saude_objetivos.sql` entra no PR 6 com o 11; o do
  administrador passa a ser o `008` (virou o `009`, DEC-134).
- **O que entra no 007:** a `corpo` (o `sexo_calculo` e a altura), a `pesagens`, a `saude` (a triagem, a gestação e o
  "Antes do déficit"), a `objetivos`, a `experiencias` (por modalidade, DEC-061) e a coluna `rotina_trabalho` da
  `pessoas`. Do dicionário: a `triagem_seguranca` são as 9 colunas da triagem; da `condicoes_saude`, o começo pergunta
  só a doença renal e o diabetes com insulina, e da `medicamentos_relevantes`, só o remédio para emagrecer; o resto das
  duas listas entra com o "Antes do uso" e com Você › Saúde e segurança. **Fica para o PR 17:** as medidas, a
  bioimpedância, os testes, as lesões, os alertas, a `metas_dia` e a `historico_metas`, com o workflow 34.
- **Dado sensível (LGPD, art. 11):** um comentário em cada coluna diz para que ela serve; nada grava antes do
  consentimento de saúde (com a versão do texto) e, de 14 a 17, nada grava antes de o responsável confirmar
  (DEC-035). A pessoa vê (`toada.ver_perfil`), corrige (`toada.salvar_perfil` com a origem `correcao`) e apaga
  (`toada.apagar_perfil`: a saúde, as pesagens, o corpo, os objetivos ou tudo, sem fechar a conta). A gravação é tudo
  ou nada. Tudo apaga em cascata com a conta. As execuções do 11 não ficam guardadas, nem as que falham.
- **De 14 a 17 anos, no banco (DEC-012, `regulacao.md`):** os gatilhos recusam "perder gordura", o peso-alvo, o ritmo
  de perda e o "Antes do déficit" (`toada.exigir_adulto`), mesmo vindo de outro caminho; foto do corpo não tem lugar
  nesse SQL. A `toada.restricoes` diz o que o motor nunca propõe: de 14 a 17, nunca déficit nem calorias à vista; na
  gestação, também; com doença renal, sem meta de proteína e de água; com insulina ou transtorno alimentar, sem
  déficit; com remédio para emagrecer, sem déficit extra; triagem sem resposta, ou marcada sem liberação médica, é o
  modo cuidado; a gestação sem a liberação de quem acompanha também (DEC-131). Gestação com o sexo masculino é
  recusada, e o sexo que vira masculino tira a gestação.
- **O histórico:** o `dados.md` guarda o histórico do que "Muda" (o objetivo, as modalidades, os dias, a experiência,
  a rotina, o corpo, a triagem, a gestação e o "Antes do déficit"). Cada mudança de verdade guarda a linha como era na
  `historico_perfil`, com a origem (`comeco`, `correcao` ou `sistema`); a pessoa vê o histórico e ele sai junto com a
  parte que ela apagar. As pesagens já são o histórico do peso.
- **O que mais o motor nunca propõe:** sem sal enquanto a `condicoes_saude` inteira não for respondida (ela vem com o
  "Antes do uso"), e nunca de 14 a 17, na gestação, com pressão sem controle, rins, coração ou insulina; sem proteína
  alta na gestação, nos rins e com insulina; sem jejum com insulina (`motor.md`). A data de nascimento corrigida para
  menos de 18 tira o que só existe para adultos (perder gordura vira saúde).
- **Testado** no Postgres local só com pessoas inventadas (a Ana, adulta, e um adolescente de 15 anos), sem arquivo de
  teste no repositório.

## DEC-129 — O limite por IP do pedido de código, no próprio Toada

05/12/2026. Pedido do Jean (pelo orquestrador). Substitui, na DEC-126, o "limite por IP com o servidor".

- **Onde:** no banco do Toada, e não no Traefik, que é de todos os projetos da VPS (ADR 0011). A tabela
  `tentativas_ip` guarda os pedidos de código por rede, e a função `toada.conferir_ip` confere e anota. O workflow 10
  só chama a função antes da `toada.pedir_codigo` (DEC-106), no `POST /entrar/codigo`.
- **O limite:** até **20 pedidos em 10 minutos** e **200 em 24 horas** por rede. É folga para uma academia ou uma
  operadora com muita gente atrás do mesmo IP, e corta quem tenta mandar e-mail para muitos endereços de um lugar só.
  Passou do limite, o app mostra "Muitos pedidos de código saíram desta rede agora…" ou, quando a espera passa de 1 hora,
  "…desta rede hoje…" (`voz.md`, 6.5). Os limites por
  e-mail da DEC-126 continuam por cima. O pedido conta mesmo quando o e-mail não sai: quem manda endereços ruins de
  propósito também para.
- **A rede:** o IPv4 inteiro (também quando vem escrito como IPv6, `::ffff:1.2.3.4`); no IPv6, os primeiros 64 bits (uma
  casa costuma ter um bloco /64 inteiro; quem tem um bloco maior passa com mais folga, e os limites por e-mail e a cota
  do Resend seguram). O IP vem do `X-Real-Ip`; sem ele, do último endereço do `X-Forwarded-For`. Sem IP nenhum, o pedido
  passa sem contar, e os limites por e-mail continuam valendo; IP que veio mas não se lê conta numa rede só.
- **A confiança no IP:** com a configuração padrão do Traefik, ele troca o `X-Real-Ip` que o aparelho manda pelo
  endereço da conexão, e ninguém escapa do limite mudando o cabeçalho. Isso vale enquanto a entrada do Traefik não
  confiar nos cabeçalhos de fora (`forwardedHeaders.insecure` ou `trustedIPs` largos) e não houver CDN na frente. Uma
  vez, em produção, o orquestrador confere a entrada do Traefik do Dokploy, só lendo (é recurso compartilhado).
- **Privacidade:** o IP nunca fica guardado. Fica só o SHA-256 da rede com um segredo aleatório do banco (`segredo_ip`,
  que nunca sai do banco), apagado depois de 24 horas pela `toada.limpeza_diaria` (o workflow 02) e pela própria função. O resumo não diz quem pediu nem para qual
  e-mail.

Aplicada em `sql/006_limite_ip.sql`, `n8n/10 - Conta - Entrar.json`, `design/voz.md` (6.5), `fluxo/arquitetura.md`,
`fase3/plano.md` e `sql/LEIA-ME.md`. Os números DEC-127 e DEC-128 são os do #114 e do #115.

## DEC-128 — O site do Toada publicado por uma Action, com o endereço da API num segredo

05/12/2026. Pedido do Jean (pelo orquestrador): o app precisa saber o endereço da API, e o `toada` é público.

- O GitHub Pages do `toada` passa a ser publicado pela Action **"Publicar o site"**
  (`.github/workflows/publicar-site.yml` do `toada`), a cada Merge na `main` e pelo "Run workflow", e não mais pela
  branch. O site continua montado pelo Jekyll, igual ao de antes.
- **O endereço da API nunca fica escrito no `toada`.** O `assets/config.js` fica no repositório com `api: ''`; a Action
  lê o segredo **`N8N_URL`** do `toada` (o mesmo endereço do passo 1.2 do `fase3/plano.md`), confere que é um endereço
  `https://` em minúsculas, sem porta e sem caminho, e grava no `config.js` só do que vai para o Pages. No site
  publicado o endereço fica visível, como em qualquer app que chama uma API: o segredo protege o código, não o endereço.
- O `verificar_design.mjs` recusa endereço de servidor (sslip, nip, IPv4, caminho de webhook) em qualquer arquivo de
  texto do `toada`, e o `config.js` com a API preenchida.
- Sem o segredo, a publicação para com um aviso e o site publicado antes continua no ar.

Aplicada no `toada` (a Action, o `assets/config.js`, o `verificar_design.mjs` e o `CLAUDE.md`) e aqui no
`fase3/plano.md` (passos 1.2 e 4.3) e na cópia do `scripts/verificar_design.mjs`. Os números DEC-126 e DEC-127 são os
do #112 e do #114.

## DEC-127 — A cópia diária não para pela publicação que uma verde cobriu

05/12/2026. A "Cópia diária do n8n" parava todo dia pela publicação do Merge do #92, que falhou em 01/12/2026 e foi
resolvida pelas verdes de depois: a conferência (`scripts/conferir_publicacao.mjs`) contava toda publicação não verde
desde a última cópia boa, e a cópia nunca tinha terminado bem. Agora, como a DEC-250 da Maria Luísa:

- a publicação que **ainda não terminou** para a cópia sempre;
- a que **falhou ou foi cancelada** para a cópia só se nenhuma publicação verde (que publicou; a pulada não conta) veio
  depois dela. A verde de depois cobre a anterior: ela publica todo workflow que falta ou está diferente no n8n
  (DEC-108), aplica os `sql/` que faltam (o banco anota o que já rodou) e manda o `conhecimento/` inteiro;
- **a exceção:** a verde compara "o arquivo cabe no n8n" e não vê um parâmetro ou uma configuração **tirados** de um
  workflow, nem o **nome** mudado (ela acha o workflow pelo id), nem um arquivo de workflow **renomeado ou apagado**;
  só a publicação do próprio push manda isso. A ruim cujo push fez uma dessas continua parando a cópia, até o Claude
  conferir e o Jean (ou o orquestrador) rodar a cópia com "Copiar mesmo assim". Sem resposta do GitHub, com o diff
  grande demais para ler ou com mais de 1000 publicações para ler, a ruim também conta;
- "depois" é pela última tentativa de cada publicação (o "Re-run jobs" de uma antiga conta como nova).

Os casos ficam testados no próprio script (`--testar`), que a Action "Conferir n8n e SQL" roda em todo PR que mexe
nele. O número DEC-126 é o do PR do workflow 10 (#112).

## DEC-126 — Entrar pelo código: o workflow 10, o e-mail e os limites

05/12/2026. O PR 4 da entrega 1 (DEC-123): o `sql/005_entrar.sql` e o workflow 10.

- **Três webhooks** do app: `POST /entrar/codigo` (manda o código), `POST /entrar/confirmar` (confere e devolve a
  sessão) e `POST /sair` (encerra a sessão ou todas, "Sair de todos os aparelhos"). No navegador, só o endereço do app
  no GitHub Pages chama (CORS); isso não é autenticação, e os limites ficam no banco.
- **O código só vai no e-mail.** O app nunca o recebe. Sai pelo Resend, com o remetente "Toada" no domínio da DEC-111,
  assunto "Seu código do Toada" e um texto fixo, sem dado de saúde (`voz.md`, 6.9).
- **Os limites:** até 5 códigos por e-mail por hora ("Já mandamos muitos códigos…"); 5 erros somados em 15 minutos
  bloqueiam o e-mail por até 15 minutos ("Muitas tentativas…"); 20 erros em 24 horas bloqueiam até completar o dia,
  contra o chute lento. Vale o último código que chegou. Se o e-mail não sai, o pedido é desfeito: não conta no limite
  e o código anterior volta a valer. O endereço que o Resend recusa recebe "Confira o e-mail" e não vira falha. O
  limite por IP fica no próprio Toada, no banco (DEC-129, que substitui a ideia de deixá-lo com o servidor).
- **Conta nova e "Já tenho conta":** a conta nasce quando o código confere no fim do começo, com a data de nascimento;
  abaixo de 14 nada é guardado, nem os códigos do e-mail (DEC-012). De 14 a 17 a conta nasce esperando o responsável
  (DEC-035), só com o e-mail e a data de nascimento (de onde sai a faixa e o dia dos 18); o nome sobe quando ele
  confirma (`entrada.md`; o primeiro nome do convite fica no vínculo até lá, DEC-137). Quem já tem conta entra só com o e-mail e o código; o e-mail sem conta recebe "Não achamos
  uma conta com esse e-mail." O código é conferido antes de dizer se a conta existe (assim ninguém descobre quem tem
  conta sem o código), então quem toca em "Começar" depois pede outro. Quem faz o começo com um e-mail que já tem
  conta entra na conta antiga (`nova: false`), e o app diz isso antes de seguir.
- **O token** são 32 bytes aleatórios em base64url, entregues uma vez ao app; o banco guarda o SHA-256 (DEC-125).
- **Nada fica no n8n:** o 10 não guarda execução nem quando dá erro (o 01 registra só o tipo); o e-mail que não saiu vira
  falha `email_nao_saiu` na área do administrador.
- **Os SQL seguem o próximo número livre** (DEC-123): o `005_entrar`; o do administrador fica com o seguinte (a lista
  `003_base_tecnica`, `004_conta`, `005_admin` da DEC-123 passa a ser `003`, `004`, `005_entrar` e o do administrador
  depois).

Aplicada em `sql/005_entrar.sql`, `n8n/10 - Conta - Entrar.json`, `design/voz.md` (6.5 e 6.9),
`fluxo/entrada.md`, `fluxo/arquitetura.md`, `fluxo/funcionalidades.md`, `fase3/plano.md`, `n8n/LEIA-ME.md` e
`sql/LEIA-ME.md`.

## DEC-125 — A conta no banco: o código de entrada, a sessão e a limpeza

05/12/2026. O PR 3 da entrega 1 (DEC-123): o `sql/004_conta.sql`, com as 8 tabelas do grupo Conta, o porteiro de
verdade e a limpeza da conta. Os números de segurança que o desenho não fixava, no padrão da entrada do administrador
(`administrador.md`) e dos textos de `voz.md`:

- **O código de entrada:** 6 dígitos no e-mail, vale **10 minutos** e uma vez só ("Esse código venceu (vale 10
  minutos)"); **5 erros** vencem o código. Só o SHA-256 do e-mail com o código fica no banco, e a limpeza apaga o pedido
  depois de 1 dia. O mesmo código serve à pessoa e ao responsável (`para`). O limite de pedidos (até 5 códigos por
  e-mail por hora, e o bloqueio de 15 minutos depois de 5 erros somados, como na entrada do administrador) fica na
  função que o workflow 10 chama.
- **A sessão:** o app guarda o token; o banco guarda só o SHA-256. Acaba com **90 dias sem uso** ou **365 dias** depois
  de criada; aí vale "Por segurança, entre de novo. Seus dados estão guardados." O uso é anotado de hora em hora, no
  máximo. A sessão é da pessoa ou do responsável, nunca dos dois.
- **O porteiro (03)** devolve quem é (`pessoa` ou `responsavel`), o id, a faixa e o estado da conta, ou a recusa:
  `sem_sessao`, `sessao_vencida`, `conta_excluindo` (a conta pedida para excluir fica bloqueada na hora) ou
  `menos_de_14`; o responsável só entra enquanto tem um vínculo vivo (`sem_vinculo`).
- **A faixa** sai da data de nascimento, contada nos anos completos no dia de hoje em Brasília (`toada.faixa_etaria`):
  aos 18, a conta sai do modo adolescente sem ninguém mexer.
- **Os consentimentos** ficam como histórico: cada vez que um é dado ou retirado vira uma linha, com a versão do texto e
  quem deu (a pessoa ou o responsável); vale o último de cada tipo (`consentimentos_atuais`).
- **A exclusão:** fica só o pedido (quem pediu, quando, quando apagar), sem e-mail nem dado de saúde; a limpeza apaga a
  pessoa e tudo o que é dela, em cascata, passados os 7 dias (DEC-030).
- **O responsável:** quando ele sai, os vínculos vivos dele se encerram e o adolescente de 14 a 17 volta a esperar um
  responsável (as travas da DEC-035). O responsável sem vínculo vivo é apagado pela limpeza depois de 1 dia: o e-mail
  de um terceiro não fica sem finalidade. O consentimento dado por ele guarda qual responsável deu.
- **A limpeza (02)** apaga os códigos depois de 1 dia, as sessões encerradas ou vencidas depois de 30 dias, as contas
  excluídas depois dos 7 dias e o responsável sem vínculo vivo. Cada grupo seguinte acrescenta a sua regra mantendo estas.

Aplicada em `sql/004_conta.sql`, nos workflows 02 e 03 (as notas e o que o 03 devolve), em `fluxo/arquitetura.md`,
`fluxo/funcionalidades.md` e `sql/LEIA-ME.md`.

## DEC-124 — O 04 publica a base técnica; só o aprovado vale, e versão aprovada não muda

05/12/2026. O PR 2 da entrega 1 (DEC-123) fecha o item 1 do plano: o workflow 04 e o `sql/003_base_tecnica.sql`.

- **Tudo vai ao banco, com o estado; só o aprovado vale.** O rascunho e o "em revisão" ficam guardados para a área do
  administrador (76, 78). O motor e a busca da Dani leem só as vistas `protocolos_vigentes` (a versão aprovada mais nova
  de cada protocolo que está na pasta) e `exercicios_vigentes` (o catálogo dessa versão). Enquanto tudo está em
  rascunho (Q-155), as duas ficam vazias, e o motor usa as fórmulas de `motor.md` (DEC-051).
- **Vale a versão que está na pasta.** A que chega retira as maiores do mesmo id (um revert volta de verdade) e
  devolve as menores; o que vale é a aprovada mais nova até ela. Um rascunho novo (1.2.0) não tira a aprovada (1.1.0).
- **Versão aprovada não muda.** Se o arquivo de uma versão aprovada chega diferente, o banco recusa e a Action fica
  vermelha: para mudar, sobe a versão no cabeçalho. A versão em rascunho é regravada.
- **Tudo a cada publicação, e o que saiu fica retirado.** A Action manda todos os arquivos (o que não mudou o banco
  reconhece pelo resumo, SHA-256, e não regrava) e, no fim, a lista dos ids da pasta: o que saiu fica marcado como
  retirado e deixa de valer, sem apagar. A lista vazia é recusada. Assim, uma publicação que falhou se acerta na
  próxima, como os workflows (DEC-108).
- **A mesma porta do 00.** O 04 aceita o pedido só com o token de publicação e a prova do GitHub de que vem da Action
  na `main`, com o mesmo código de conferência do 00 e outro destino na prova (`toada-publicar-conhecimento`), para que
  a prova de um não sirva ao outro. O `conferir_n8n.mjs` cobra que os dois códigos sejam iguais.
- **Os trechos da busca** são as seções `## ` de cada protocolo (até 8000 letras; seção maior vira mais de um trecho),
  com o índice de busca em português.

Aplicada em `sql/003_base_tecnica.sql`, `n8n/04 - Sistema - Publicar conhecimento.json`,
`scripts/publicar_conhecimento.mjs`, `scripts/n8n_00.mjs`, `scripts/conferir_n8n.mjs`, nas Actions "Publicar no banco e
no n8n" e "Verificar conhecimento", em `fluxo/arquitetura.md`, `fluxo/funcionalidades.md`, `fase3/plano.md`,
`n8n/LEIA-ME.md`, `sql/LEIA-ME.md` e `scripts/LEIA-ME.md`.

## DEC-123 — A entrega 1 em 28 PRs; as tarefas do Jean na saas-standards#2

05/12/2026. A Fase 2 e a rodada de pranchetas fecharam (DEC-122), e a entrega 1 da Fase 3 começa.

- **As tarefas do Jean (ADR 0015 do `saas-standards`):** a lista única é a
  [saas-standards#2](https://github.com/BlushingMoonlight/saas-standards/issues/2), e só o orquestrador escreve nela.
  Aqui, o `questoes-abertas.md`, o `fase3/plano.md` e o índice #85 guardam só o detalhe de cada tarefa e apontam para
  a lista; o que já foi feito (os passos 2 a 5 do item 2 do plano, de 01/12/2026) sai do passo a passo. Cada resultado
  de sessão termina com "O que o Jean faz à mão", só o obrigatório.
- **A entrega 1 em 28 PRs, em 5 grupos** (`fase3/plano.md`, "A entrega 1 em PRs"): o sistema (1 e 2), a conta (3 a 11),
  o administrador (12 a 16), o personal e a comida (17 a 24) e os avisos e a assinatura (25 a 28). Cada PR tem como
  base o ramo do anterior no mesmo repositório; o que tem tela vem em par, o `toada-sistema` primeiro (ao contrário da
  Fase 2: a tela real chama um webhook que precisa estar no ar antes dela).
- **Os SQL pelo próximo número livre, na ordem em que entram:** a base técnica vem antes da conta (o 04 fecha o item
  1), então os arquivos são `003_base_tecnica`, `004_conta`, `005_admin` e os seguintes. A coluna "SQL" da tabela das
  entregas passa a ser a lista dos assuntos.
- **O fuso:** todo workflow fixa o de Brasília no próprio `settings.timezone`, e o `conferir_n8n.mjs` cobra. O fuso do
  n8n no Dokploy (`GENERIC_TIMEZONE` e `TZ`, passo 2.8) é uma arrumação que o Jean faz com o orquestrador.

Aplicada em `fase3/plano.md`, `questoes-abertas.md`, `fluxo/arquitetura.md`, `fluxo/funcionalidades.md`,
`sql/LEIA-ME.md`, `CLAUDE.md` e `scripts/conferir_n8n.mjs`.

## DEC-122 — O Administrador aprovado vira o padrão; a rodada de pranchetas fecha

05/12/2026. O Jean aprovou a prancheta da seção 7, o Administrador, como está ("Aprovado", 04/12/2026, 22h05); o
desenho foi aplicado em 05/12/2026. Segue o caminho da DEC-116.

- **A variante vira o padrão, uma vez, no `componentes.css`:** as duas colunas do administrador no iPad (`.tela--admin`,
  760 px ou mais; os blocos lidos na mesma ordem, o cabeçalho, os avisos e o que não é bloco na largura toda), numa
  parte própria, "Administrador". Os números em linhas de meta usam o `.metas` de sempre (DEC-116). A moldura de iPad em
  pé fica junto das outras peças da prancheta, para a próxima vez.
- **A seção aprovada vai para o protótipo, só nas 7 telas:** o Hoje do administrador, a ficha da pessoa, Assinaturas,
  Custo de IA, Polar e Segurança das pessoas (e o AH com o servidor sem resposta) seguem o desenho aprovado em todos os
  estados: o Hoje carregando, sem nada esperando, com uma rotina atrasada e sem internet; a ficha carregando, de 14 a 17,
  pausada, recente, depois de estender o teste, de reativar, de devolver, de reenviar o link de pagamento e de mandar
  os dados; a Polar religada e com
  desconexões pendentes; a Segurança sem alertas. As outras telas do administrador ficam como estão, no celular e no
  iPad. A prancheta da seção 7 saiu do `toada`, e as capturas ficam aqui como registro.
- **Um conserto na aplicação:** na coluna estreita do iPad, o botão "Tentar de novo as desconexões pendentes" da Polar
  quebra em duas linhas; ele fica centrado e com folga em cima e embaixo (só nas telas do administrador). O texto e a
  ação não mudam.
- **As capturas do administrador na `telas.md`** foram refeitas com os mesmos nomes, com a compressão da DEC-120 (as de
  antes ainda eram da compressão que juntava o fundo e a superfície).
- **A rodada de pranchetas fecha:** as 7 seções da árvore foram aprovadas pelo Jean e aplicadas no protótipo (DEC-116 a
  DEC-122), e não sobra prancheta no `toada`. A conferência de 05/12/2026 não achou tela fora do padrão: nenhuma tela
  usa classe que o `componentes.css` não tenha, e nenhuma ficou com uma peça que uma seção aprovada trocou. Ficaram
  duas sobras que não mudam nada na tela: o `.botao--largo`, que nenhuma tela usa, e o `ajuste__numero` da série (T3),
  que só junta o número e a unidade numa linha.
- **O próximo passo é a Fase 3** ([`fase3/plano.md`](fase3/plano.md)): a entrega 1, a partir do item 1 (falta o
  workflow 04 com a base técnica), com as telas reais nascendo das telas aprovadas. O fluxo não muda.

Aplicada em `design/pranchetas.md`, `design/sistema.md`, `design/telas.md`, `fase3/plano.md` (e as capturas de
`design/capturas/admin/` e `pranchetas/secao-7/`) e, no `toada`, em `assets/design/componentes.css`, `prototipo/admin/`
e na saída de `prototipo/pranchetas/secao-7/`.

## DEC-121 — Você e o responsável aprovados viram o padrão; a prancheta da seção 7

05/12/2026. O Jean aprovou a prancheta da seção 6, Você e o responsável, como está ("Aprovado", 04/12/2026, 21h13);
o desenho foi aplicado em 05/12/2026. Segue o caminho da DEC-116.

- **As variantes viram o padrão, uma vez, no `componentes.css`:** o grupo com título (`.grupo`, `.grupo__titulo`), junto
  das listas, e a lista de chaves (`.opcoes--lista`), junto das escolhas. O aviso "Começa no mais protegido", as linhas
  com o cadeado ("Sempre, na idade dele") e o limite "Até 1 por dia é o máximo de 14 a 17." embaixo da escolha são os
  componentes de sempre (`.aviso`, `.linha`, `.campo__ajuda`) e entram na página de componentes como padrão de 14 a 17.
- **A seção aprovada vai para o protótipo:** as telas de `toada/prototipo/voce/` e `toada/prototipo/responsavel/`
  seguem o desenho aprovado em todos os estados (o V em três grupos, adulto e de 14 a 17; "Quais avisos" no V8; o
  aviso no V12, também esperando a confirmação; o R3 e o R4). Os estados de vazio, carregando e erro já usavam os
  componentes de sempre e não mudam. A prancheta da seção 6 saiu do `toada`, e as capturas ficam aqui como registro;
  as capturas de Você e do responsável na `telas.md` foram refeitas com os mesmos nomes, com a compressão da DEC-120.
- **A próxima prancheta é a da seção 7 (Administrador)**, a última, no mesmo método. A pesquisa pede só o que vale
  para todas e "denso, para o iPad":
  - no iPad (760 px ou mais), os blocos em duas colunas, lidos na mesma ordem; no celular, uma coluna;
  - os números em linhas de meta, como no Hoje aprovado (o primeiro número em destaque, o resto no texto, a barra
    embaixo quando há uma), no lugar dos números grandes empilhados.
  A prancheta mostra cada tela no iPad em pé e no celular (uma moldura nova, só na prancheta, com dois tokens). As duas
  colunas são só destas 7 telas (AH, servidor, ficha da pessoa, Assinaturas, Custo de IA, Polar e Segurança das
  pessoas); quando a seção for aprovada, os outros estados delas recebem o mesmo desenho. As outras telas do
  administrador ficam como estão, no celular e no iPad. O fluxo não muda: as mesmas coisas, na mesma ordem, com as mesmas ações e
  os mesmos toques de `administrador.md`, e nada de saúde ou de pessoa onde não aparecia.

Aplicada em `design/pranchetas.md`, `design/sistema.md`, `design/telas.md` (e as capturas de `design/capturas/voce/`,
`responsavel/` e `pranchetas/`) e, no `toada`, em `assets/design/tokens.css`, `assets/design/componentes.css`,
`prototipo/voce/`, `prototipo/responsavel/`, `prototipo/componentes/` e `prototipo/pranchetas/secao-7/`.

## DEC-120 — A Evolução aprovada vira o padrão; as capturas refeitas sem perder o fundo; a prancheta da seção 6

04/12/2026. O Jean aprovou a prancheta da seção 5, a Evolução, como está ("Aprovado", 04/12/2026). Segue o caminho da
DEC-116.

- **As variantes viram o padrão, uma vez, no `componentes.css`:** o gráfico da tendência (`.grafico`, com a linha da
  tendência em destaque, os pontos do dia atrás e a tabela por trás para o leitor de tela) e as barras por semana
  (`.grafico--barras`), numa parte própria, "Gráficos", para outras seções usarem.
- **A seção aprovada vai para o protótipo:** as telas de `toada/prototipo/evolucao/` seguem o desenho aprovado em todos
  os estados (a constância em linhas de meta no E; o peso pela tendência e o gráfico no E2; o "Por que este número" no
  desenho da seção 2, também o da cintura e o da carga da semana; as barras no E4, de 14 a 17 também; o passo escrito em
  cima em todos os passos do E6a e do E7a). A prancheta da seção 5 saiu do `toada`, e as capturas ficam aqui como
  registro.
- **As capturas refeitas:** as da `telas.md` da Evolução foram refeitas com o desenho aprovado, com os mesmos nomes. A
  compressão das capturas da DEC-119 (a paleta de 256 cores pelo método "fast octree" do Pillow) juntava o fundo e a superfície numa cor só, e os cartões sumiam nas imagens; as capturas
  das seções 1 a 5 e das pranchetas 4 e 5 foram refeitas com a paleta de 256 cores pelo método "median cut", que guarda as duas cores.
- **A próxima prancheta é a da seção 6 (Você e o responsável)**, no mesmo método:
  - no V, as mesmas linhas, na mesma ordem, em três grupos com um título curto;
  - no V8, "Quais avisos" numa lista só de chaves;
  - no V12 e no R3, o aviso "Começa no mais protegido": de 14 a 17, a conta começa no mais protegido, e o responsável
    só pode deixar mais restrito, nunca mais aberto (pesquisa, seção 9.7; DEC-012);
  - no R3, as permissões numa lista só de chaves e o que vale sempre na idade dele em linhas com o cadeado;
  - no R4, o máximo de 14 a 17 escrito embaixo da escolha.
  As outras telas de Você e da área do responsável não mudam. O fluxo não muda: as mesmas linhas, as mesmas ações e os
  mesmos toques.

Aplicada em `design/pranchetas.md`, `design/sistema.md`, `design/telas.md` (e as capturas de `design/capturas/`) e, no
`toada`, em `assets/design/componentes.css`, `prototipo/evolucao/`, `prototipo/componentes/` e
`prototipo/pranchetas/secao-6/`.

## DEC-119 — O Treino aprovado vira o padrão; as capturas das seções aprovadas; a prancheta da seção 5

03/12/2026. O Jean aprovou a prancheta da seção 4, o Treino ("Aprovado", 03/12/2026). Segue o caminho da DEC-116.

- **As variantes viram o padrão, uma vez, no `componentes.css`:** as escalas de 1 a 5 e de 1 a 10 com cinco números
  por linha (`.opcoes--escala`); a série anterior no rótulo do ajuste ("Carga · na última: 12 kg cada"); a tela de uso
  (`.tela--uso`), em que, no celular, o que se toca a cada série fica embaixo, perto do polegar e do "Feita"; e o
  descanso numa faixa (`.descanso`). As três últimas são de uma tela só e ficam como modificadores de papel.
- **A seção aprovada vai para o protótipo:** as telas de `toada/prototipo/treino/` seguem o desenho aprovado em todos os
  estados (o resumo da semana em linhas de meta no T; a tela de uso no T3, de 14 a 17
  também; as escalas no T4, no T6 e no T11; as séries por músculo em linhas de meta no T10). A prancheta da seção 4 saiu
  do `toada`, e as capturas ficam aqui como registro.
- **As capturas de `telas.md` das seções aprovadas** (Começo, Hoje e a conversa, Comida e Treino) foram refeitas com o
  desenho aprovado, com os mesmos nomes de arquivo; fecha o que ficou de fora nas DEC-116 a DEC-118.
- **A próxima prancheta é a da seção 5 (Evolução)**, no mesmo método:
  - no E, a constância em linhas de meta;
  - no E2, o peso pela tendência numa linha de meta e o gráfico das 4 semanas, com a tendência em destaque e os pesos
    do dia apagados atrás, e a tabela por trás para o leitor de tela;
  - o "Por que este número" da tendência no desenho aprovado na seção 2; a conta não muda, e como a média do Toada não
    reescreve os dias passados, o aviso de "a tendência mudou para trás" da pesquisa não entra;
  - no E4, os quilômetros por semana em barras, com a lista embaixo;
  - no E6a e no E7a, o passo escrito em cima, como no Começo aprovado.
  As telas E3, E5, E6, E7, E7b, E8 e E9 não mudam. O fluxo não muda: as mesmas ações, na mesma tela, com os mesmos
  toques.

Aplicada em `design/pranchetas.md`, `design/sistema.md`, `design/telas.md` (e as capturas de `design/capturas/comeco/`,
`hoje/`, `comida/` e `treino/`) e, no `toada`, em `assets/design/componentes.css`, `prototipo/treino/`,
`prototipo/componentes/` e `prototipo/pranchetas/secao-5/`.

## DEC-118 — A Comida aprovada vira o padrão; a prancheta da seção 4

03/12/2026. O Jean aprovou a prancheta da seção 3, a Comida ("Aprovado", 03/12/2026), inclusive as três ações rápidas
uma por linha. Segue o caminho da DEC-116.

- **As variantes viram o padrão, uma vez, no `componentes.css`:** as ações rápidas, quando são três, ficam uma por
  linha, com o ícone e a palavra na mesma linha; a câmera do registro é um toque só (o quadro inteiro tira a foto); os
  itens de uma refeição, com o nome e as calorias numa linha e a porção com "−" e "+" de 52 px embaixo, viram
  componentes (`.itens`, `.item`, `.porcao`).
- **A seção aprovada vai para o protótipo:** as telas de `toada/prototipo/comida/` seguem o desenho aprovado em todos
  os estados (as metas do total do dia, da água e do produto em linhas; a câmera primeiro no C2; os itens com a porção
  no C3 e no C6; de 14 a 17, sem calorias), e o estado "depois de mudar uma porção", com o "Desfazer", entra no
  protótipo (`confira-mudou.html`). A prancheta da seção 3 saiu do `toada`, e as capturas ficam aqui como registro.
- **A próxima prancheta é a da seção 4 (Treino)**, no mesmo método:
  - no T, o resumo da semana em linhas de meta (os treinos feitos e a semana do ciclo) e o treino de hoje em destaque;
  - no T3, a tela de uso: no celular, a carga, as repetições e "Quanto ainda dava?" embaixo, perto do polegar e do
    "Feita", com a série anterior ao lado de cada número; o que se usa de vez em quando sobe; o descanso numa faixa,
    para os ajustes continuarem à vista. A tela não fica acesa sozinha (DEC-114);
  - no T4, no T6 e no T11, as escalas de 1 a 5 e de 1 a 10 com cinco números por linha;
  - no T10, as séries por músculo em linhas de meta.
  As telas T2, T5, T7, T8 e T9 não mudam. O fluxo não muda: as mesmas ações, na mesma tela, com os mesmos toques.

Aplicada em `design/pranchetas.md`, `design/sistema.md`, `design/telas.md` e, no `toada`, em
`assets/design/componentes.css`, `prototipo/comida/`, `prototipo/componentes/` e `prototipo/pranchetas/secao-4/`.

## DEC-117 — O Começo aprovado vira o padrão; a prancheta da seção 3

03/12/2026. O Jean aprovou a prancheta da seção 1, o Começo ("Aprovado", 03/12/2026). Segue o caminho da DEC-116.

- **As variantes viram o padrão, uma vez, no `componentes.css`:** a barra dos passos com o passo escrito em cima
  ("Passo 4 de 16") e a barra fina embaixo, lido uma vez só pelo leitor de tela; o brilho do carregamento que para em
  uns 4 segundos em todo esqueleto; e, na raiz de toda tela, o texto que acompanha o tamanho escolhido no iPhone e o
  campo em foco nunca atrás da ação fixa nem da barra das seções (WCAG 2.2, 2.4.11). Os dois últimos valem para todas as
  seções, como a pesquisa pede (linha "Todas" da seção 9.8).
- **A seção aprovada vai para o protótipo:** as 39 telas de passo de `toada/prototipo/comeco/` seguem o desenho aprovado, com as
  metas do passo 14 numa linha cada, em todos os estados (de 14 a 17, sem calorias, sem peso); o `prototipo.js` escreve
  "Passo N de 17" no caminho de 14 a 17. A prancheta da seção 1 saiu do `toada`, e as capturas ficam aqui como registro.
- **A próxima prancheta é a da seção 3 (Comida)**, no mesmo método:
  - o total do dia e a água em linhas de meta, como no Hoje;
  - no C2, a câmera primeiro, com o quadro inteiro tirando a foto, e as três ações rápidas no desenho aprovado na seção
    2, uma por linha, porque três não cabem lado a lado a 390 px;
  - no C3 e no C6, a porção de cada item com "−" e "+" grandes e o "Desfazer";
  - no C4, a tabela por porção em linhas.
  As telas C8, C9 e C10 não mudam. O fluxo não muda: mudar a quantidade de um item já é uma ação do C3 na `arvore.md`.

Aplicada em `design/pranchetas.md`, `design/sistema.md` e, no `toada`, em `assets/design/componentes.css`,
`prototipo/comeco/`, `prototipo/componentes/`, `prototipo/prototipo.js` e `prototipo/pranchetas/secao-3/`.

## DEC-116 — A seção 2 aprovada vira o padrão; a prancheta da seção 1

03/12/2026. O Jean aprovou a prancheta da seção 2 ("Aprovado", 03/12/2026). Completa a DEC-115 no que acontece depois
da aprovação.

- **As variantes viram o padrão, uma vez, no `componentes.css`:** a barra das seções em pílula, as ações rápidas lado a
  lado com ícone e palavra na mesma linha (as três da Comida continuam empilhadas até a prancheta da seção 3) e o campo e
  o "Enviar" da conversa inteiros passam a ser o desenho de sempre desses componentes; as metas do dia (uma linha por
  meta), as partes do "Por que este número" e o número escrito uma vez só entram como componentes; a mensagem da Dani
  como título do dia e o treino como bloco principal ficam como modificadores de papel (`.dani--titulo` e
  `.linha--destaque`), porque só o Hoje usa, e a mensagem da Dani nas outras seções continua como está.
- **A seção aprovada vai para o protótipo:** as 41 telas de `toada/prototipo/hoje/` (o Hoje em todos os estados, a
  conversa e o "Por que este número") seguem o desenho aprovado. A proposta da Dani volta a ser a da água dos dias de treino (de 2,4 para
  2,7 L), com o motivo de hidratação: a proteína da Ana já está em 2,0 g/kg (`telas.md`), e assim a proposta, a conversa
  e a tela "aplicada" contam a mesma coisa; a coerência entre o que ela propõe e o porquê, que a prancheta pedia, fica. A página de componentes mostra as peças novas.
- **A prancheta aprovada sai:** depois de aplicada, a prancheta da seção sai do `toada`, para não haver duas cópias da
  mesma tela; as telas da seção no protótipo passam a ser o desenho aprovado, de onde nascem as telas reais, e as
  capturas da prancheta ficam em `docs/design/capturas/pranchetas/` como registro.
- **A próxima prancheta é a da seção 1 (Começo)**, no mesmo método: o passo escrito em cima da barra, o campo em foco
  nunca atrás da ação fixa, o texto que acompanha o tamanho do iPhone, o carregamento que para de brilhar e, no passo 14,
  as metas numa linha cada; as peças novas entram como variantes até o Jean aprovar.

Aplicada em `design/pranchetas.md`, `design/telas.md`, `fase3/plano.md` e, no `toada`, em `assets/design/componentes.css`,
`prototipo/hoje/`, `prototipo/componentes/`, `prototipo/prototipo.js` e `prototipo/pranchetas/secao-1/`.

## DEC-115 — O design em HTML: fluxo, pesquisa, prancheta e código

02/12/2026. Decisão do Jean de 01/12/2026, que aplica o ADR 0004 do `saas-standards` reescrito no mesmo dia ("Design:
fluxo → pesquisa → HTML → código") e o bloco v9 nos dois `CLAUDE.md`. **Substitui a DEC-109** (no lugar e no jeito do
redesenho) **e a DEC-112**.

- **O caminho de toda tela ou mudança visual:** o fluxo (`docs/fluxo/`), a pesquisa (`docs/pesquisa/design.md`), o
  protótipo em HTML no `toada`, onde acontecem as idas e vindas, e só então o código das telas reais. Não há ferramenta
  de design de fora: o desenho mora no código.
- **Sistema antes das telas:** os valores ficam só no `toada/assets/design/tokens.css` e as peças, num arquivo só de
  componentes, o `toada/assets/design/componentes.css`; as telas só montam componentes. Mudar uma cor, um espaço ou um
  botão é mudar o token ou o componente, uma vez.
- **Uma prancheta por seção da árvore:** uma página HTML no `toada`, em `prototipo/pranchetas/secao-N/` (com `noindex`
  e fora do sitemap, como todo o protótipo), com todas as telas e estados da seção lado a lado, a origem de cada uma no
  fluxo, a lista numerada "O que mudou e por quê" e, embaixo, o ponto de partida (as telas do protótipo da Fase 2). As
  peças novas entram como variantes dos componentes de sempre e viram o padrão quando o Jean aprovar a seção.
- **A aprovação:** o Jean vê a prancheta e as capturas no iPad e responde "Aprovado" ou a lista numerada do que mudar.
  Um PR registra a aprovação em [`docs/design/pranchetas.md`](design/pranchetas.md); só depois as telas reais daquela
  seção são escritas.
- **Para gastar pouco a cada ajuste:** o Jean manda os ajustes **em lote**, numa lista numerada, e a sessão faz todos
  numa rodada; a sessão **edita só o trecho** (nunca reescreve a página inteira, nem relê o arquivo todo a cada rodada);
  durante as rodadas, as **capturas só do que mudou**, em 390 px e claro; o **jogo completo** (390 e 820 px, claro e
  escuro, os estados) só na rodada final, antes do PR, em `docs/design/capturas/pranchetas/`. Conserto pequeno sem
  mudança de layout vai direto ao código, sem prancheta.
- **O fluxo continua mandando** (DEC-039): o que a prancheta pedir de mudança de tela, ação ou toque vira questão e, se
  o Jean aceitar, DEC e `docs/fluxo/` antes.
- **A primeira prancheta:** a da seção 2 (Hoje e a conversa: H adulto e de 14 a 17, P e PQ), com o redesenho que já
  existia, a DEC-113 aplicada e a lista do que mudou dentro da área do redesenho.
- Saem o script de leitura e o documento da ferramenta de fora; o `docs/design/pranchetas.md` ocupa o lugar.

Aplicada nos dois `CLAUDE.md` (bloco v9), em `design/pranchetas.md` (novo), `design/telas.md`, `design/voz.md`,
`fase3/plano.md`, `pesquisa/design.md`, `questoes-abertas.md`, `scripts/LEIA-ME.md` e, no `toada`, em
`assets/design/componentes.css` e `prototipo/pranchetas/secao-2/`.

## DEC-114 — A tela não fica acesa sozinha no treino

01/12/2026. Responde a Q-188 (de `pesquisa/design.md`, seção 9.8).

- **A decisão do Jean:** não. No treino em andamento (T3), a tela segue o que o aparelho faz (apaga no tempo de sempre);
  o Toada não usa o Wake Lock.
- **Nada entra no fluxo:** a `arvore.md`, a `funcionalidades.md` e o desenho da seção 4 (Treino) ficam como estão; não
  existe ajuste novo em Você.

Aplicada em `pesquisa/design.md` (seção 9.8) e `questoes-abertas.md`.

## DEC-113 — No Hoje, "Falar com a Dani" fica só no botão do topo

01/12/2026. Responde a Q-187 (de `pesquisa/design.md`, seção 9.8, linha "2. Hoje"; o redesenho da seção 2).

- **A decisão do Jean:** sim. No Hoje (H), "Falar com a Dani" fica só no botão do topo, o mesmo de toda tela (regra 2 da
  `arvore.md`), e as ações rápidas ficam duas: "Registrar refeição" (quando não for a ação principal) e "+ água".
- **Os toques não mudam:** a conversa continua a 1 toque do Hoje e de qualquer tela; sai só a repetição.
- O protótipo da Fase 2 (`toada/prototipo/hoje/`) fica como está, como ponto de partida; o redesenho do Hoje está na
  prancheta da seção 2 (DEC-115).

Aplicada em `fluxo/arvore.md` (Hoje), `fluxo/funcionalidades.md` (itens 2.01 e 2.02), `pesquisa/design.md` (seção 9.8)
e `questoes-abertas.md`.

## DEC-112 — Substituída pela DEC-115

01/12/2026. Respondia a Q-186, sobre a ferramenta em que o redesenho era feito. **Substituída pela DEC-115:** o design
do Toada passa a ser feito no próprio HTML do protótipo, sem ferramenta de fora.

## DEC-111 — Os e-mails do código saem do duartecavalheiro.com, pelo Resend

Substituída em parte pela DEC-203: o duartecavalheiro.com fica de vez; não há domínio do Toada para onde o envio passar.

01/12/2026. Responde a Q-184.

**A decisão do Jean:**

- Os e-mails com o código de entrada (workflow 10) saem do domínio **duartecavalheiro.com**, que o Jean já tem
  verificado no **Resend**, até o Toada ter domínio próprio (Q-183, DEC-103).
- A chave do Resend vem pelo orquestrador quando o fluxo da conta (entrega 1, item 2) for construído. **Mudou em
  05/12/2026** (o Jean, pelo orquestrador): o Jean cria a chave sozinho no Resend e a grava direto no n8n, na credencial
  "Resend (Toada)"; ela não passa pelo orquestrador nem por chat.

**As consequências (acrescentadas neste registro, não ditas pelo Jean):**

- A chave fica só numa credencial do n8n, nunca no repositório. O endereço exato do remetente e o texto do e-mail entram
  no PR do fluxo da conta (o texto, em `design/voz.md`).
- O e-mail leva só o código e um texto fixo, sem dado de saúde (como os outros avisos, `fluxo/arquitetura.md`).
- O Resend recebe o endereço de e-mail da pessoa: entra na Política de Privacidade como operador e, se tratar o dado
  fora do Brasil, nas cláusulas-padrão da ANPD, junto da OpenAI (tarefa jurídica do Jean, DEC-036; `fase3/plano.md`,
  passo 6). (A OpenAI, depois, vai pelo art. 33, VIII, sem as cláusulas, DEC-172; e, por fim,
  a parte da OpenAI foi substituída pela DEC-186: a IA é a Anthropic.)
- Com o domínio do Toada, o envio passa para ele antes de ter usuário de verdade, porque a troca muda o remetente que a
  pessoa vê (`fase3/plano.md`, passo 6).
- Mexer no DNS do duartecavalheiro.com ou na conta do Resend é recurso compartilhado (bloco do `saas-standards`): o
  Toada só usa o envio.

Aplicada em `fase3/plano.md` (passos 3.4, 5 e 6) e `questoes-abertas.md`.

## DEC-110 — O Supabase sai: o banco do Toada fica no Postgres do Dokploy

01/12/2026. Aplica o ADR 0012 do `saas-standards` (decisão do Jean de 01/12/2026), que substitui o ADR 0002. O Supabase
grátis aceita só 2 projetos ativos, pausa o projeto parado e não tem cópia diária; o pago cobra por projeto. **Substitui
a parte do banco da DEC-093 e as DEC-095 a DEC-101**; a Q-180 sai (não há mais operador de banco de fora).

- **Onde:** o banco do app é o banco **`toada`** do Postgres que vem com o modelo "n8n with Postgres", no projeto
  **toada** do Dokploy, na VPS da Hostinger em São Paulo. É um banco **separado** do banco do próprio n8n, no mesmo
  Postgres: o n8n atualiza o dele sem tocar nos dados do app. Postgres à parte só se um dia precisar, dentro do mesmo
  projeto (ADR 0012, item 2).
- **Quem entra:** o usuário **`toada_n8n`**, dono do banco `toada` e do esquema `toada`, com o `search_path`
  `toada, public`. É o mesmo usuário do dia a dia do n8n e o que aplica os `sql/` pelo workflow 00 (continua o que a
  DEC-101 dizia, e o mesmo risco aceito: se a credencial vazar, ela também cria e apaga tabelas). Ele não entra no banco
  do n8n.
- **Fechado para fora:** o Postgres **sem porta pública** e **sem Adminer**. O app só chega ao banco pelo n8n, com o
  porteiro (workflow 03), como antes (o que a DEC-098 dizia continua, sem a parte do Supabase). A credencial do n8n,
  "Banco do Toada", aponta para o nome interno do serviço do Postgres, sem SSL (a conexão não sai do Docker).
- **A entrada:** continua a própria, pelo n8n (o que a DEC-097 dizia).
- **A cópia:** o **backup da VPS inteira** da Hostinger, com a restauração testada, e o snapshot do dia antes de mudança
  grande (ADR 0012, item 4). Não há plano pago a assinar antes do primeiro usuário (sai a condição da DEC-095 e a
  DEC-099).
- **O advogado:** a revisão geral de dados e saúde (Q-006) continua indo a um advogado antes do primeiro usuário (o que a
  DEC-100 dizia); o acordo com o Supabase (Q-180) sai. Os dados de saúde ficam no Brasil: o banco e o n8n na mesma VPS,
  em São Paulo.
- **A mudança:** o banco novo começa vazio, sem `sql_aplicados`. O Jean cria o usuário e o banco pelo terminal do
  contêiner do Postgres e troca a credencial do n8n; no Merge deste PR, a Action manda o `001_sistema.sql` e o
  `002_falha_webcrypto_resolvida.sql` ao workflow 00, que aplica os dois no banco novo (passo a passo em
  `fase3/plano.md`, passo 2). O `001` cita os papéis `anon` e `authenticated` do Supabase; no Postgres do Dokploy, os dois
  são criados sem entrada e sem permissão nenhuma, só para o `001` rodar sem ser editado.
- **Depois:** quando o Jean confirmar que os workflows 00 a 03 rodam no banco novo, o orquestrador apaga o projeto
  `toada` do Supabase (só tabelas de sistema, sem dado de pessoa) e o conector do Supabase sai.
- O `CLAUDE.md` passa ao bloco `saas-standards` v7 (o `toada` também, na variante pública).

Aplicada no `CLAUDE.md`, no `README.md`, em `fase3/plano.md`, `fluxo/arquitetura.md`, `fluxo/administrador.md`,
`sql/LEIA-ME.md`, `questoes-abertas.md`, `design/telas.md`, nos `pesquisa/` que citavam o Supabase, nos workflows 00 a 03
(o nome da credencial) e na tela "O servidor não respondeu" (`admin/index-servidor.html`, no `toada`).

## DEC-109 — A trilha de design: o redesenho aprovado manda nas telas reais (substituída pela DEC-115)

01/12/2026. Aplicava o ADR 0004 do `saas-standards` de 01/12/2026, a pedido do Jean (pelo orquestrador), e tirou do
`CLAUDE.md` a regra "o que já foi aprovado em HTML no protótipo não se refaz".

- **O protótipo da Fase 2 é o ponto de partida, não o fim:** as telas reais da Fase 3 nascem do redesenho aprovado pelo
  Jean. O protótipo fica no `toada` como está, como referência e para a conferência das jornadas (`conferir_fase2.mjs`).
- **A pesquisa:** a seção 9 de `docs/pesquisa/design.md` (01/12/2026), com as fontes e as datas, e a tabela do que muda
  em cada seção do protótipo. Primeira seção: a 2 (Hoje e a conversa), porque fixa os padrões das outras.
- **O fluxo continua mandando** (DEC-039): o que o redesenho pedir de mudança de tela, ação ou toque vira questão e, se
  o Jean aceitar, DEC e `docs/fluxo/` antes do código. Foi assim com a Q-187 (DEC-113) e a Q-188 (DEC-114).
- **Substituída pela DEC-115** no lugar e no jeito do redesenho (o próprio HTML, por pranchetas); a pesquisa, o ponto de
  partida e o fluxo mandando continuam.

## DEC-108 — A prova do GitHub pelo crypto do Node, e a publicação compara com o n8n

01/12/2026. Correções depois do primeiro deploy (#92 e #93), mantendo a DEC-005 e a DEC-106. Proposta do Claude, testada
num n8n 2.40.5 local.

- **A prova do GitHub não era conferida.** No n8n 2.40.5, o Code node roda no task runner, que não tem o
  `globalThis.crypto` e recusa o `require('crypto')`. O 00 caía no caminho de reserva (só o token de publicação) e
  registrava a falha "prova_nao_conferida:sem_webcrypto".
  - **A correção:** o n8n do Toada tem a variável **`NODE_FUNCTION_ALLOW_BUILTIN=crypto`**, que libera só o módulo
    `crypto` do Node nos Code nodes; o "Conferir origem" confere a assinatura RS256 com `crypto.verify` e a chave
    pública do GitHub. Nenhuma biblioteca de fora.
  - Sem a variável, o caminho de reserva continua (aceita só com o token e abre a falha), para não travar a publicação.
  - O `sql/002_falha_webcrypto_resolvida.sql` marca como resolvida a falha aberta no primeiro deploy. Com isso, o
    `002` deixa de ser o da conta: as tabelas de cada grupo andam um número (`003_conta` a `017_testes_retorno` no
    plano). O `001_sistema.sql` já aplicado não muda, e os comentários dele continuam citando o `002_conta`.
  - **A ordem:** a variável no Compose do n8n e o Deploy do serviço **antes** do Merge. Sem ela, o 002 resolve a falha
    antiga e o 00 abre outra igual na mesma publicação.
- **A publicação perdia workflows.** O 02 e o 03 nunca foram publicados: o deploy do #92 parou no passo 2, e o do #93
  só olhou o que mudou no último push.
  - **A correção:** a Action "Publicar no banco e no n8n" publica os workflows mudados no push **e**, além deles, o que
    falta, está desligado, está duplicado ou está diferente no n8n (`scripts/publicar_n8n.mjs --diferentes`). O que
    ficou para trás numa publicação que falhou entra na próxima, mesmo sem mudar no push.
  - A comparação olha os nós pelo nome (tipo, versão, parâmetros, credenciais pelo nome e os campos de comportamento,
    como tentativas e o que fazer no erro), as ligações, as configurações do arquivo e se está ativo. Os parâmetros
    contam como "o arquivo cabe no n8n", porque o n8n acrescenta valores padrão; um parâmetro tirado do arquivo entra
    pelo push.
  - "Publicar TODOS" (Run workflow) continua publicando todos, iguais ou não.

Aplicada em `n8n/00 - Sistema - Aplicar SQL (GitHub).json`, `sql/002_falha_webcrypto_resolvida.sql`, `scripts/`,
`.github/workflows/publicar.yml`, `fase3/plano.md`, `fluxo/arquitetura.md` e nos `LEIA-ME`.

## DEC-107 — O primeiro arquivo passa pelo aplicador, e o SQL nunca vai por expressão

01/12/2026. Correção do primeiro deploy do #92 (entrega 1, item 1), mantendo a DEC-106. Proposta do Claude, a partir do
erro reproduzido num n8n 2.40.5 local.

- **A causa:** o "Aplicar o primeiro arquivo" mandava o 001 inteiro como a consulta, por expressão. O nó Postgres do
  n8n troca a expressão pelo valor com o `String.replace` do JavaScript, que trata `$'` como código: o `\.sql$'` da regex
  do 001 virou `\.sql)`, e o Postgres recusou ("Syntax error at line 19"). O erro saiu como `[object Object]` porque a
  resposta lia o objeto do erro em vez da mensagem.
- **O caminho novo:** enquanto a `toada.aplicar_sql` não existe, o 00 aceita só o `001_sistema.sql` e, numa consulta
  fixa (o nó "Criar o aplicador"), cria só a `toada.sql_aplicados` e a `toada.aplicar_sql`, com o mesmo texto do 001.
  Depois manda o 001 pela `aplicar_sql`, como parâmetro, igual a todos os outros arquivos: inteiro numa transação e
  anotado.
- **A regra que fica:** nenhum nó Postgres monta a consulta por expressão; os valores vão sempre nas "Query
  Parameters". O `scripts/conferir_n8n.mjs` barra a consulta por expressão e confere que o "Criar o aplicador" tem o
  mesmo texto do 001.
- **O erro de verdade:** o 00 responde com a mensagem do nó, a descrição e o código do Postgres (sem o texto do SQL, até
  1000 letras), e o `scripts/aplicar_sql.mjs` nunca imprime `[object Object]`.

Aplicada em `n8n/00 - Sistema - Aplicar SQL (GitHub).json`, `scripts/`, `sql/LEIA-ME.md`, `sql/001_sistema.sql` (o
cabeçalho; o arquivo ainda não tinha sido aplicado) e `fluxo/arquitetura.md`.

## DEC-106 — O sistema no ar: a regra no banco e os workflows 00 a 03 finos

01/12/2026. Entrega 1, item 1 (`fase3/plano.md`). Proposta do Claude, dentro do desenho de `fluxo/arquitetura.md` e da
DEC-005; o Merge é do orquestrador (DEC-094).

- **A regra fica no banco.** Cada workflow do sistema chama uma função do esquema `toada` e devolve o resultado:
  `toada.aplicar_sql` (00), `toada.registrar_falha` (01), `toada.limpeza_diaria` (02) e `toada.porteiro` (03), no
  `sql/001_sistema.sql`. A regra muda por SQL novo (`CREATE OR REPLACE`), conferido no PR e anotado no banco.
- **O porteiro e a limpeza crescem com as tabelas.** A tabela das sessões nasce no `002_conta`, que troca a
  `toada.porteiro` pela que confere o hash do token; até lá, o porteiro recusa tudo. Cada grupo de tabelas acrescenta a
  sua regra à `toada.limpeza_diaria`; hoje ela só marca a rodada.
- **O token de publicação fica numa credencial do n8n**, e não no banco: o Webhook do 00 usa a autenticação por
  cabeçalho com a credencial **"Token do deploy (GitHub)"** (tipo Header Auth, cabeçalho `X-Deploy-Token`, valor igual
  ao segredo `DEPLOY_TOKEN`). Pedido sem o token certo é recusado pelo próprio n8n, sem rodar nada. Por cima, a prova
  do GitHub (OIDC) de que vem da Action na `main`, como na RXSync.
- ~~**O primeiro arquivo entra direto.** A `toada.aplicar_sql` nasce no `001_sistema.sql`; enquanto ela não existe, o 00
  aceita só o 001 e o roda numa consulta só, depois o anota.~~ Substituído pela DEC-107: o 00 cria antes só o
  aplicador e manda o 001 por ele. O 001 pode rodar de novo.
- **Falha só na área do administrador** (DEC-018): o 01 grava o workflow, o nó e o tipo do erro (a classe e o código),
  nunca a mensagem, que pode ter dado de pessoa. Pedido recusado no 00 também vira falha. Sem Telegram nem e-mail.
- **Em todo workflow:** "não guardar execuções que dão certo", o fuso de Brasília, o 01 como workflow de erro e nunca
  "Available in MCP". O conferidor `scripts/conferir_n8n.mjs` cobra isso em todo PR (Action "Conferir n8n e SQL").
- **As Actions** seguem as da RXSync (DEC-005), sem o Telegram: a vermelha no GitHub é o aviso.

Aplicada em `sql/`, `n8n/`, `scripts/`, `.github/`, `fase3/plano.md`, `fluxo/arquitetura.md` e
`fluxo/funcionalidades.md`.

## DEC-105 — "O Toada"

Resposta do Jean de 01/12/2026. Responde a Q-185. O nome vai no masculino, **"o Toada"** (o app), como os textos já
estavam desde a troca (DEC-102). Nenhum texto do app mudou.

## DEC-104 — O esquema do banco e o projeto do Supabase se chamam `toada`

01/12/2026. Decisão do Jean, junto com o nome (DEC-102). O esquema das tabelas do app (DEC-098, DEC-101) e o projeto do
Supabase (DEC-095) se chamam **`toada`**. Os dois ainda não existiam: não há migração. Aplicada em `fase3/plano.md`,
`fluxo/arquitetura.md` e `sql/LEIA-ME.md`.

## DEC-103 — Sem domínio por enquanto: o app em teste no GitHub Pages

Substituída em parte pela DEC-203: o GitHub Pages é o endereço de vez, sem "meses em teste" nem troca de endereço antes de ter usuário de verdade; a marca no INPI, o @ e o domínio (Q-183) saem.

01/12/2026. Decisão do Jean. Substitui a DEC-038.

- O app fica **meses em teste** como PWA no GitHub Pages, em `https://blushingmoonlight.github.io/toada/`, sem domínio
  próprio.
- A API fica no **endereço automático do Dokploy** (um nome em `sslip.io`, como o n8n do RXSync), com o HTTPS do
  Traefik.
- A sessão continua como desenhada: o token vai no cabeçalho de cada chamada, e não num cookie, então o app e a API em
  endereços diferentes não mudam nada (`pesquisa/tecnico.md`, seção 1). O app só aceita chamar a API em HTTPS.
- **Mudar de endereço muda a origem do app** (o domínio ou o Dokploy, um dia): a pessoa entra de novo e reinstala, e
  a fila do que foi registrado sem internet precisa ser enviada antes. A troca se faz antes de ter usuário de verdade.
- O app vive no caminho `/toada/`: o manifesto, o service worker e os links usam caminhos relativos (o escopo é o
  `/toada/`), e nenhum caminho começa na raiz do domínio.
- **Antes do lançamento** (Q-183, tarefa do Jean): a busca e o pedido da marca "Toada" no INPI (classes 9, 41, 42 e
  44), o @ no Instagram e o domínio. Junta a antiga Q-009 (o domínio).

Aplicada em `fase3/plano.md`, `fluxo/arquitetura.md`, `pesquisa/tecnico.md` e `questoes-abertas.md`.

## DEC-102 — O app se chama Toada

01/12/2026. Responde a Q-182. Decisão do Jean.

- O app se chama **Toada**: "na mesma toada", seguir no ritmo, sem pressa e sem parar. É o tom do Treinador silencioso
  e do Painel calmo.
- O app se chamava Boora até 01/12/2026; motivo em docs/pesquisa/nome-app.md.
- **Fica igual:** a Dani (DEC-041 a DEC-043), a direção visual (DEC-040), os tokens, os componentes, o fluxo, os
  workflows, os preços e as decisões de infraestrutura (DEC-093 a DEC-101), menos o nome do esquema e do projeto
  (DEC-104).
- **Marca nova, no mesmo sistema** (DEC-047 e DEC-048): o logo "toada" em letras minúsculas de traços redondos, com o
  "o" no azul de destaque; o símbolo é o "a" branco sobre o quadrado azul; o favicon e os ícones do app saem do
  símbolo (`docs/design/marca.md`). As capturas onde o logo aparece foram refeitas.
- **Nos textos**, o nome trocou e as frases ficaram iguais, com o artigo de antes ("o Toada", o app), confirmado pela
  DEC-105.
- Os repositórios se chamam `toada` e `toada-sistema` (renomeados pelo Jean; o GitHub redireciona os endereços
  antigos). O nome novo está em todos os arquivos, nas Actions e nas Issues abertas.

Aplicada em todos os arquivos dos dois repositórios.

## DEC-101 — Um usuário só no banco do app, dono do esquema `toada`

**Substituída pela DEC-110** (01/12/2026: o Supabase saiu; o que continua valendo está escrito lá).

Resposta do Jean de 30/11/2026, registrada em 30/11/2026. Responde a Q-181. Decisão do Jean.

- O workflow 00 aplica os `sql/` com **o mesmo usuário que o n8n usa no dia a dia**. Ele não é o `postgres` nem o dono
  do projeto, e fica **dono do esquema `toada`** (cria, muda e lê as tabelas do app).
- **Por quê:** é mais simples (decisão do Jean).
- **Risco aceito:** se a credencial do n8n vazar, ela também pode criar e apagar tabelas.
- Com o n8n dono das tabelas, o RLS não o barraria; a DEC-098 continua igual, porque quem fecha o acesso de fora é a
  API de dados desligada, e não o RLS.

Aplicada em `fase3/plano.md` (passo 2.3), `fluxo/arquitetura.md` e `sql/LEIA-ME.md`.

## DEC-100 — A Q-006 e a Q-180 vão a um advogado

**Substituída pela DEC-110** (01/12/2026: o Supabase saiu; o que continua valendo está escrito lá).

Resposta do Jean de 30/11/2026, registrada em 30/11/2026. **Exceção à DEC-036:** a revisão geral de proteção de dados e
saúde (Q-006) e o Supabase como operador (Q-180) vão **a um advogado**, juntas, antes do primeiro usuário de verdade.
As outras tarefas jurídicas continuam com o Jean (DEC-036). Aplicada em `questoes-abertas.md`, `fase3/plano.md` e
`fluxo/arquitetura.md`.

## DEC-099 — O backup do banco do app: a cópia diária do plano pago

**Substituída pela DEC-110** (01/12/2026: o Supabase saiu; o que continua valendo está escrito lá).

Resposta do Jean de 30/11/2026, registrada em 30/11/2026. Responde a Q-179. Decisão do Jean. Enquanto o projeto estiver
no plano grátis e sem usuário de verdade, **não há cópia própria**: o banco só tem dados inventados. Ao passar para o
plano pago, antes do primeiro usuário de verdade (DEC-095), vale a **cópia diária do próprio plano** do Supabase. O
banco do n8n, no Dokploy (DEC-096), não tem dado de saúde; os workflows estão no git (DEC-005), e a `N8N_ENCRYPTION_KEY`
fica guardada fora da VPS. Aplicada em `fase3/plano.md` (passos 2 e 6) e `fluxo/arquitetura.md`.

## DEC-098 — O app só chega ao banco pelo n8n

**Substituída pela DEC-110** (01/12/2026: o Supabase saiu; o que continua valendo está escrito lá).

Resposta do Jean de 30/11/2026, registrada em 30/11/2026. Responde a Q-178. Decisão do Jean; a forma de fechar a API e a
conexão foram escolhidas pelo Claude, a pedido dele, como a opção mais simples e segura.

- **O app nunca fala com o Supabase.** Tudo passa pelo n8n, com o porteiro (workflow 03), como já estava desenhado. O
  app não guarda chave nenhuma do Supabase.
- **A API de dados do Supabase fica desligada** no projeto (no painel do Supabase, a "Data API", com "Enable Data API"
  desligado). É o que a documentação do Supabase recomenda para quem não usa a API: com ela desligada, nenhum endereço
  da API responde, quaisquer que sejam as permissões ou o RLS. É uma chave só, para o projeto inteiro.
- **Segunda trava:** as tabelas do app ficam num esquema próprio, `toada`, que não entra nos esquemas expostos do
  painel e não dá nenhuma permissão (`GRANT`) aos papéis `anon` e `authenticated` do Supabase. Isso o SQL mostra no PR.
  O `public` fica sem tabelas do app.
- **Por que não o "RLS ligado sem regras":** o RLS sem regras também barra o usuário do n8n, que não é o dono do banco
  (ele teria de ganhar a permissão de passar por cima do RLS, que é mais um poder para proteger), e precisa ser lembrado
  em toda tabela nova. As duas travas acima bastam e não dependem de lembrar. (Com a DEC-101, o n8n é dono das tabelas e
  o RLS já não o barraria; as duas travas continuam valendo.)
- **A conexão do n8n:** um usuário só do n8n, que não é o `postgres` nem o dono do projeto (e é dono do esquema `toada`,
  DEC-101), com SSL, pelo **pooler do Supabase em modo sessão** (porta 5432 do endereço do pooler). A conexão direta é
  só IPv6 (sem o adicional pago de IPv4), e o modo sessão funciona em IPv4 e em IPv6, aceita transação e mantém a mesma
  conexão do começo ao fim. Assim o workflow 00 aplica cada `sql/` numa transação (DEC-005) sem depender de a VPS ter
  IPv6. O modo transação (porta 6543) não é usado. Pelo pooler, o nome do usuário leva o código do projeto
  (`usuario.<projeto>`).
- **Quem fica dono das tabelas** (o usuário que aplica os `sql/` pelo workflow 00 é o mesmo do dia a dia ou outro) era a
  Q-181: respondida na DEC-101 (o mesmo usuário, dono do esquema `toada`).

Aplicada em `fase3/plano.md`, `fluxo/arquitetura.md` e `sql/LEIA-ME.md`.

## DEC-097 — A entrada é a própria, pelo n8n

**Substituída pela DEC-110** (01/12/2026: o Supabase saiu; o que continua valendo está escrito lá).

Resposta do Jean de 30/11/2026, registrada em 30/11/2026. Responde a Q-177. Decisão do Jean. A entrada fica **como foi
desenhada**: o código de 6 dígitos no e-mail, a sessão por token com só o hash no banco e o porteiro no workflow 03; a
Apple e o Google entram na entrega 5, pelo workflow 10. **Não se usa a entrada do Supabase.** Nada muda nas telas, nos
toques nem nos workflows 03 e 10 a 15.

## DEC-096 — O banco do n8n fica no Dokploy, e o Adminer sai

**Substituída pela DEC-110** (01/12/2026: o Supabase saiu; o que continua valendo está escrito lá).

Resposta do Jean de 30/11/2026, registrada em 30/11/2026. Responde a Q-176. Decisão do Jean.

- **O banco do próprio n8n** (as credenciais, as execuções e o estado dos workflows) fica num **Postgres no Dokploy**,
  no projeto do Toada, **separado dos dados de saúde** e **sem porta aberta para fora**.
- **Sem Adminer.** O banco do app é olhado pelo painel do Supabase, com a autenticação em dois fatores na conta. O banco
  do n8n não precisa ser olhado à mão.
- Substitui a parte do Adminer da DEC-003.

Aplicada no `CLAUDE.md`, em `fase3/plano.md`, `fluxo/arquitetura.md`, `fluxo/administrador.md` e na tela do
administrador "O servidor não respondeu" (`admin/index-servidor.html`, no `toada`).

## DEC-095 — O Supabase em São Paulo, no plano grátis até o primeiro usuário

**Substituída pela DEC-110** (01/12/2026: o Supabase saiu; o que continua valendo está escrito lá).

Resposta do Jean de 30/11/2026, registrada em 30/11/2026. Responde a Q-175. Decisão do Jean. O projeto do Supabase fica
na **região de São Paulo** (os dados de saúde não saem do Brasil por causa do banco) e começa no **plano grátis**.
**Condição:** passar para o plano pago **antes do primeiro usuário de verdade**, porque o grátis pausa o projeto parado
e não tem cópia diária (DEC-099). O acordo com o Supabase e a Política de Privacidade são a Q-180, com o advogado, junto
da Q-006, também antes do primeiro usuário. Aplicada em `fase3/plano.md` (passos 2 e 6).

## DEC-094 — O Merge passa a ser do orquestrador

30/11/2026. Fase 2 da padronização do `saas-standards` (ADR 0008 e `standards/workflow.md`, decisão do Jean de
30/11/2026). **Quem dá o Merge é o orquestrador** (a sessão do `saas-standards`), na ordem escrita no PR, depois de:
conferir o PR (escopo, regras e alinhamento), um revisor independente sem bloqueio e a **CI verde**. CI vermelha é
corrigida no próprio PR, nunca na `main`. A única exceção é o PR que apaga dado em produção (`DROP`, exclusão de dados,
`sql/` destrutivo): antes do Merge, o orquestrador pede o ok do Jean.

A sessão de cada repositório abre o PR, roda os conferidores, abre o revisor e para; não dá o Merge. O `CLAUDE.md`
começa com o bloco `saas-standards` v6, que vence o conteúdo local em conflito. Ajusta o texto da DEC-039 ("os links de
Merge em ordem" passam a ser os links dos PRs em ordem de Merge). Aplicada no `CLAUDE.md`, no `README.md`, no modelo de
PR, em `fase3/plano.md`, `fluxo/arquitetura.md` e `fluxo/cenarios.md`.

## DEC-093 — O banco é o Supabase (o Toada é o piloto)

**A parte do banco foi substituída pela DEC-110** (01/12/2026: o banco é o Postgres do Dokploy, ADR 0012).

30/11/2026. Aplica o ADR 0002 do `saas-standards` (decisão do Jean): **o Supabase é o padrão de banco dos SaaS na
nuvem**, e o Toada, que ainda não tem servidor, é o **piloto** e começa direto nele. Substitui a parte do banco da
DEC-003 (o Postgres no Dokploy).

- **Muda:** o banco do app é o Postgres do Supabase, e não mais um serviço Postgres no Dokploy.
- **Não muda:** o app em HTML no GitHub Pages (DEC-015); o n8n como servidor (webhooks), no Dokploy da VPS da
  Hostinger, com o Traefik; a ligação com o GitHub (DEC-005): os `sql/` numerados, aplicados no Merge pelo workflow 00,
  agora com a conexão do Supabase; os dados de saúde como dados sensíveis.
- **Não estava decidido** (respondido nas DEC-095 a DEC-099; a Q-180 segue com o advogado): a região e o
  plano do projeto, onde fica o banco do próprio n8n (e se o Adminer fica), a entrada (a própria ou a do Supabase), se
  o app fala só com o n8n ou também com o Supabase (as chaves e o RLS), o backup e o acordo de tratamento de dados.
- Nenhum projeto no Supabase foi criado e nenhum SQL foi escrito: esta é só a decisão e os documentos. O projeto nasce
  no passo a passo de `fase3/plano.md`, depois das respostas.

Aplicada no `CLAUDE.md`, em `fase3/plano.md`, `fluxo/arquitetura.md`, `pesquisa/tecnico.md`, `sql/LEIA-ME.md` e
`questoes-abertas.md`.

## DEC-092 — A Fase 2 fecha

21/11/2026. Etapa 10 (o fechamento). A Fase 2 (juntar fluxo e design, DEC-039) fecha com **zero pendências**:

- **As telas:** toda tela da árvore existe no protótipo e toda tela do protótipo está na árvore, com o seu código
  (`data-tela`) e o seu "hoje"; todo item de `funcionalidades.md` está "desenhado na Fase 2", com a tela.
- **A conferência fica:** o `scripts/conferir_fase2.mjs` roda em todo PR (Action "Conferir a Fase 2"): as telas, as 24
  jornadas clicadas com a conta de toques, as funcionalidades, o dicionário de `voz.md`, os dados das personas de
  `cenarios.md`, os links e o verificador de design. Na Fase 3, ele se estende às telas reais.
- **As questões:** nenhuma questão de produto em aberto; o que sobra são tarefas do Jean (`questoes-abertas.md`).
- **A Fase 3** começa pelo plano de [docs/fase3/plano.md](fase3/plano.md): as entregas de 1 a 6, os testes de
  cenários e o passo a passo do Jean no Dokploy e no GitHub antes da entrega 1.

## DEC-091 — A autorização do responsável é uma marca, e confirmar o vínculo leva 4 toques

21/11/2026. Achado da conferência da Fase 2 (`conferir_fase2.mjs`). No protótipo, o responsável marca a autorização
antes de "Confirmar o vínculo" (R1): é o consentimento específico e em destaque que a LGPD pede para dados de criança e
adolescente (art. 14), e a marca fica, para ninguém confirmar sem ler. A conta de toques passa de 3 para **4** (abrir o
convite, digitar o código, marcar a autorização, confirmar). Aplicada em `arvore.md` e `jornadas.md` (jornada 10).

## DEC-090 — Devolver um pagamento e pausar o acesso pelo administrador

21/11/2026. Pendência da revisão do #82 (etapa 10). As duas ações da ficha da pessoa seguem [assinatura.md](fluxo/assinatura.md),
sem regra nova:

- **Devolver um pagamento** (nível 3, digitar o e-mail da pessoa): só dentro dos 7 dias da primeira cobrança (DEC-034).
  O Toada pede a devolução ao Asaas, e a conta fica pausada, como no cancelamento dentro dos 7 dias. Fora do prazo, a
  ficha mostra que não há pagamento para devolver e por quê; o anual vale até o fim, sem devolução proporcional.
- **Pausar o acesso** (nível 2, com o motivo, que fica no registro): a conta passa ao estado **pausada** de
  assinatura.md: ver tudo, baixar os dados e excluir a conta continuam; registrar, conversar e os avisos param; a
  cobrança no Asaas é suspensa. A pessoa recebe um e-mail que diz o que mudou. **Reativar** (nível 2) devolve a conta
  ao estado de antes. A pausa feita pelo administrador não conta os 90 dias da DEC-033: os dados só são apagados a
  pedido da pessoa ou se ela cancelar.

(Substituída em parte pela DEC-150: "Devolver um pagamento" sai, e "Pausar o acesso" fica, sem a cobrança.)

## DEC-089 — "Digitar o nome" conta como toque (Q-174)

21/11/2026. Resposta do Jean à Q-174 (revisão do #82). Nas confirmações de nível 3, digitar o nome conta **sempre** como
um toque. Publicar uma versão nova de um texto fixo passa a **5 toques** (Textos fixos, o texto, "Nova versão", digitar
o nome e "Publicar"), sem mudar a tela. Aplicada em `administrador.md`, `telas.md` e no `conferir_fase2.mjs`.

## DEC-088 — A análise da sessão e a evolução da corrida e da bike

20/11/2026. Encaixe da frente dos relógios (DEC-078). Com o treino importado, a Dani analisa a sessão como um
profissional de educação física: compara com as **sessões parecidas** (a mesma modalidade, o mesmo tipo de treino, a
mesma faixa de ritmo ou de potência, de preferência o mesmo percurso) e só fala em melhora quando a mudança passa da
menor mudança que importa e aparece em várias sessões. Tudo pelo protocolo `treino.analise-corrida-bike` (rascunho para
o CREF assinar). Telas novas: a análise da sessão (T11) e a evolução da corrida e da bike em E4, com e sem relógio.
Aplicada em `ia.md` (seção 10), `arvore.md`, `jornadas.md`, `motor.md` e no protocolo.

## DEC-087 — A regra que junta os treinos repetidos

20/11/2026. Encaixe da frente dos relógios. Quando o mesmo treino chega duas vezes (digitado e importado, ou de dois
relógios), o motor junta em um registro só, por regra fixa: a mesma modalidade e horários que se cruzam em pelo menos
metade do treino mais curto. O relógio vale para o que ele mede (distância, duração, FC, amostras); a pessoa vale para o
que ela diz (esforço, tipo do treino, observação) e para todo número que ela corrigiu. Na dúvida (horários que se cruzam
pouco), a Dani pergunta; nunca soma duas vezes na carga nem no gasto. Aplicada em `motor.md` (peça 15) e `dados.md`.

## DEC-086 — O consentimento de cada relógio e a desconexão

20/11/2026. Encaixe da frente dos relógios, pelo acordo da Polar (seção 3) e pela LGPD (art. 11). Cada relógio tem o
próprio consentimento, pedido **na hora de conectar**, que lista **todos os dados que entram**, diz para que servem, cita
o fabricante como fonte e a **OpenAI como destino** (a Dani lê os dados para responder). Recusar não muda o resto do app.
(A parte da OpenAI foi substituída pela DEC-186: o destino é a Anthropic.)
Desconectar revoga e apaga os tokens na hora e deixa a pessoa escolher entre **manter ou apagar** os dados importados.
Aplicada em `dados.md` (`consentimentos`, `conexao_relogio`), `voz.md`, `entrada.md`, `arvore.md` (V9, V9a, V9b) e
`arquitetura.md`.

## DEC-085 — Todo dado da Polar cita a Polar

20/11/2026. Encaixe da frente dos relógios, pelo acordo da API da Polar (seção 3.1.5): todo dado que veio da Polar, ou
que foi calculado a partir dele, aparece com a fonte "Polar" (na tela, no "Por que este número" e na fala da Dani). A
Zepp segue a mesma regra ("Zepp"), por coerência. Quando o design chegar a essas telas, o verificador de texto confere a
fonte. Aplicada em `dados.md` (`fonte`), `motor.md`, `ia.md`, `voz.md` e `arvore.md`.

## DEC-084 — A Polar agora; a Zepp desenhada e implementada por último

Substituída em parte pela DEC-203: a Zepp não é implementada: a entrega 6 e o pedido de parceria com o CNPJ saem.

20/11/2026. Respostas do Jean às Q-172 e Q-169 (comentário do revisor no PR #63). A **Polar** é trabalhada agora e
implementada na entrega 3 (corrida, caminhada e bike). A **Zepp** fica desenhada por completo no esqueleto (DEC-010), mas
é implementada **por último**, depois de todo o resto, numa entrega 6 só dela; o pedido de parceria com o CNPJ sai
nessa hora. Aplicada na ordem de implementação de `arvore.md`, `arquitetura.md` e `funcionalidades.md`.

## DEC-083 — De 14 a 17, o adolescente conecta o relógio sozinho

20/11/2026. Resposta do Jean à Q-171. De 14 a 17, o adolescente conecta o relógio **sem autorização do responsável**,
com o mesmo consentimento do adulto (DEC-086). O que ele vê segue as regras do modo adolescente (DEC-012, DEC-063): sem
calorias, sem peso, nada de gordura. O responsável não vê os dados do relógio (DEC-064, DEC-069).

## DEC-082 — Entra tudo o que o relógio dá, e a Dani cruza sem diagnosticar

20/11/2026. Resposta do Jean à Q-168. Todos os dados que a Polar e a Zepp entregam entram (ECG, SpO2, temperatura, FC de
24 h, respiração da noite, fases e nota do sono, Nightly Recharge, SleepWise e a "bateria do corpo" da Zepp), para a
Dani conhecer a pessoa a fundo e cruzar os dados. Substitui a proposta de não importar da Q-168.

- Para cada dado, `ia.md` (seção 11) diz que associação ele permite e com que confiança.
- A Dani usa esses dados para **associar e explicar, nunca para diagnosticar** (ECG e SpO2 sobretudo).
- Os **padrões de risco** viram regra fixa com **mensagem fixa indicando o médico, sem alarme**: SpO2 baixa repetida,
  FC de repouso muito acima da linha de base por vários dias e ritmo irregular quando o próprio relógio o indicar (a
  Polar não classifica o ritmo do ECG; o Toada não lê o traçado). Os números ficam no protocolo, para a revisão
  médica (DEC-058).

Aplicada em `dados.md`, `motor.md` (peça 17), `ia.md`, `voz.md` e no protocolo.

## DEC-081 — As calorias do treino: os dois números juntos

20/11/2026. Resposta do Jean à Q-167. O motor calcula o gasto do treino com os dados reais que o relógio manda (FC,
ritmo e potência), e o número do relógio também entra. O resultado combina os dois por uma regra fixa do protocolo
`treino.analise-corrida-bike` (para o CREF assinar); quando os dois divergem muito, a Dani explica. Na tela aparecem os
dois, com a fonte de cada um ("Polar" e "Toada"). De 14 a 17, nenhuma caloria aparece (DEC-063). Muda a peça 7 de
`motor.md` e a regra "usa o número da integração" de `necessidades.md` e `energia-disponivel.md`, que passam a usar o
número combinado. Aplicada em `motor.md` (peça 16), `dados.md` e no protocolo.

## DEC-080 — As tarefas dos relógios para o Jean

Substituída em parte pela DEC-203: a tarefa de pedir a parceria da Zepp com o CNPJ sai.

20/11/2026. Respostas do Jean às Q-170 e Q-173: ficam como **tarefas jurídicas** (`questoes-abertas.md`), sem mudar o
desenho. Q-170: confirmar se o consentimento de conexão (DEC-086), que cita a OpenAI como destino, cumpre o acordo da
Polar (lei da Finlândia; a parte da OpenAI foi substituída pela DEC-186: o destino é a Anthropic). Q-173: a licença Embed do n8n para guardar os tokens. Entram também as tarefas de criar o
cliente na Polar AccessLink (antes da entrega 3) e de pedir a parceria da Zepp com o CNPJ (na entrega 6, DEC-084).

## DEC-079 — O encaixe dos relógios, um PR por documento

20/11/2026. A parte 2 da frente dos relógios entra em PRs separados, um por documento (`dados.md`, `motor.md`, `ia.md`,
`voz.md` com `entrada.md`, `arvore.md`, `jornadas.md`, `arquitetura.md`, `administrador.md`, `funcionalidades.md`,
`cenarios.md` e o protocolo de análise), todos ligados às DEC-080 a DEC-088. Este PR (as decisões) entra primeiro.

## DEC-078 — Cada dado do relógio tem um uso, e a Dani analisa o treino como um profissional

20/11/2026. Decisão do Jean (frente das integrações com relógios). O que a Polar e a Zepp entregam só entra no Toada se
tiver um uso: um cálculo do motor, uma análise da Dani, uma tela de Evolução ou um sinal de segurança. A Dani analisa
os treinos como um profissional de educação física experiente: compara a sessão com as anteriores parecidas e mostra a
evolução (a passada maior, a oscilação vertical menor, a cadência maior, a frequência cardíaca menor no mesmo ritmo; a
recuperação e o sono que explicam um treino ruim), sempre dentro dos protocolos e com o "por quê". O que é cada dado,
o que é melhora de verdade e o que é ruído do sensor estão em
[integracoes-relogios.md](pesquisa/integracoes-relogios.md); o encaixe no fluxo vem depois da leitura, um PR por
documento.

## DEC-077 — O Atalho do iPhone e o Apple Saúde saem, sem plano B

20/11/2026. Decisão do Jean. O Atalho do iPhone e o Apple Saúde saem do Toada. Se a Zepp recusar a parceria, quem usa
Amazfit fica sem integração e registra à mão, como quem não tem relógio. Não há plano B. Aplicado em `tecnico.md`
(seção 7), `arvore.md`, `arquitetura.md`, `motor.md`, `dados.md`, `jornadas.md` e `funcionalidades.md`.

## DEC-076 — A Strava sai do Toada

20/11/2026. Decisão do Jean. A Strava sai de todos os documentos. Substitui a parte da Strava da DEC-030 (Q-056).
Aplicado em `arvore.md`, `dados.md`, `jornadas.md`, `arquitetura.md`, `motor.md`, `funcionalidades.md`, `voz.md` e
`tecnico.md` (o histórico da Strava fica só nas fontes do `tecnico.md` e nas pesquisas de concorrentes, que descrevem o
mercado).

## DEC-075 — As integrações são só duas: Polar e Zepp

Substituída em parte pela DEC-203: a Zepp sai, porque a parceria só aceita empresa e o Toada não tem CNPJ; a integração é só a Polar, e criar o cliente na Polar fica como tarefa do Jean, antes da entrega 3.

20/11/2026. Decisão do Jean. O Toada se conecta a dois fabricantes de relógio, e só a eles:

- **Polar:** pela AccessLink (API v3), com OAuth 2.0 e webhooks.
- **Zepp (Amazfit):** pela parceria de dados da Zepp (dev.huami.com), que só aceita empresa, por OAuth 2.0.

O levantamento está em [integracoes-relogios.md](pesquisa/integracoes-relogios.md). Esta frente vem antes da etapa 6
(Treino), porque muda o esqueleto: primeiro o encaixe no fluxo, depois o layout. Criar o cliente na Polar e pedir a
parceria da Zepp com o CNPJ são tarefas do Jean, perto do lançamento.

## DEC-074 — No plano por equivalentes, cada troca dá a mesma proteína

20/11/2026. Correção do revisor no PR #62, aceita pelo Jean. No "Plano alimentar do dia" do Modo profissional, as
substituições de um grupo têm de dar a mesma proteína, e a refeição tem de fechar a meta dela. Os exemplos do protótipo
foram refeitos (almoço: 90 g de frango, 80 g de patinho ou 4 ovos e 1 fatia de queijo, cerca de 29 g cada; jantar: 4
ovos e 1 fatia de queijo, 1 lata de atum ou 90 g de frango, cerca de 29 g cada). Quando o protocolo de equivalentes
for implementado, os exemplos saem dele, nunca escritos à mão.

## DEC-073 — O botão principal das Ideias leva o nome da refeição

20/11/2026. Resposta do Jean à Q-166 (revisão do PR #62). Nas Ideias de refeição do dia (C9), o botão principal leva o
nome da próxima refeição ("Registrar o almoço"), e as outras refeições ficam com "Registrar esta". Aplicado em
`arvore.md`, `voz.md`, `jornadas.md`, `arquitetura.md` e `funcionalidades.md`.

## DEC-072 — O consentimento da primeira foto é um botão só

20/11/2026. Resposta do Jean à Q-165 (revisão do PR #62). Antes da primeira foto, o texto do uso das fotos fica logo
acima de **um botão só, "Autorizo e tirar a foto"**: 1 toque, como conta a jornada 1. Aplicado em `voz.md`, em
`design/telas.md` e na tela `consentimento-fotos` do protótipo.

## DEC-071 — A mensagem da dor no peito manda ligar na hora

20/11/2026. Decisão do Jean (revisão do revisor no PR #61). A mensagem fixa 7.1 de `docs/design/voz.md` (dor no peito,
falta de ar, desmaio, palpitação) passa a mandar ligar **na hora**, sem esperar "poucos minutos" quando há dor ou aperto
no peito, falta de ar forte ou desmaio. O texto é este, e **deixa de ser rascunho** (só esta mensagem; as outras seguem
na Q-016):

> "Pare o treino e sente-se. Se tiver dor ou aperto no peito, falta de ar forte ou se desmaiou, ligue agora para o SAMU, 192. Se for só o coração acelerado e passar em poucos minutos, não treine mais hoje."

Aplicado em `docs/design/voz.md` (7.1), `docs/fluxo/ia.md` (seção 7) e nas telas do alerta do Hoje (`toada`,
`prototipo/hoje/index-alerta-peito*.html`), com as capturas refeitas.

## DEC-070 — Rabdomiólise é sinal de emergência

20/11/2026. Decisão do Jean (comentário do revisor no PR #52). A rabdomiólise entra na seção 7 de `docs/fluxo/ia.md`
como sinal de emergência, como a dor no peito. Os gatilhos são dois:

- **pela conversa ou pelo "Senti dor":** dor muscular muito forte com urina escura (cor de chá ou de coca), ou fraqueza
  grande depois do treino;
- **pelo exame:** CK muito alta (o corte vai para a revisão do médico, Q-153; `conhecimento/exames/valores-criticos.md`).

A mensagem fixa, em rascunho para o Jean revisar (Q-016; `docs/design/voz.md`, 7.15), diz: parar o treino, beber água e
procurar atendimento hoje (SAMU 192 se piorar). O treino fica pausado (`alerta_seguranca`) até a pessoa confirmar que
passou por um médico. As palavras da conversa entram na lista fixa de palavras de risco (`docs/fluxo/motor.md`).

## DEC-069 — Exame de 14 a 17, igual aos adultos

20/11/2026. Decisão do Jean (comentário do revisor no PR #52). Muda a DEC-065 (Q-123 e Q-124) e a DEC-064 (Q-149) nesta
parte. **Só o responsável envia**, como antes. Depois de confirmado, o exame aparece com **os mesmos textos fixos por
marcador** que os adultos veem fora do Modo profissional, **também para o adolescente**. Valem de 14 a 17:

- sem texto gerado pela IA com os valores, e sem "você tem";
- sem sugestão de comida ou de suplemento por causa do exame;
- a indicação é o **pediatra ou hebiatra**;
- hormônios continuam não aceitos (Q-127);
- valor crítico gera a mensagem fixa para o adolescente e para o responsável.

Aplicado em `conhecimento/exames/adolescentes.md`, `docs/fluxo/ia.md`, `docs/fluxo/arvore.md` (R7 e Evolução) e
`docs/fluxo/jornadas.md`.

## DEC-068 — As respostas do encaixe (Q-157 a Q-164)

20/11/2026. Propostas aceitas pelo Jean (comentário do revisor no PR #37), como estavam em `docs/questoes-abertas.md`.

- **Q-157:** quem diz no passo 13 que já teve ou trata transtorno alimentar **não vê as calorias por padrão** (meta e
  total do dia): vê proteína, refeições feitas e água, como o Hoje de 14 a 17, e pode pedir para ver
  (`docs/fluxo/entrada.md`).
- **Q-158:** "Prefiro não dizer" no passo 13 segue com o ritmo "devagar" e um lembrete.
- **Q-159:** energia disponível sem gordura medida: usa a gordura estimada e, sem ela, a regra substituta de
  `docs/pesquisa/nutricao-profissional.md` (`docs/fluxo/motor.md`, peça 9).
- **Q-160:** de 14 a 17, o teto do zinco é **34 mg** (UL do NASEM de 14 a 18 anos), no limite 13 de
  `docs/pesquisa/ciencia.md`. A conferência de 20/11/2026 acrescentou os outros tetos dessa faixa: folato 800 µg e
  cálcio 3.000 mg.
- **Q-161:** a bioimpedância e as dobras **não** ligam a Katch-McArdle, até o protocolo de necessidades dizer.
- **Q-162:** ao desligar o Modo profissional, quem usava um item dele volta às regras de fora na próxima abertura do
  app, com uma mensagem da Dani explicando a troca.
- **Q-163:** na primeira semana, o limite 9 (corrida) usa **o começo da faixa** do maior treino recente, até o
  primeiro registro; depois, os registros dos últimos 30 dias.
- **Q-164:** a doença renal sai da pergunta junto com a insulina e vira **um item próprio da triagem** (passo 12), para
  ser conhecida antes da primeira meta de proteína (o passo 14), sem toque a mais no caminho mais curto. O passo 13
  fica com diabetes com insulina, remédio para emagrecer e transtorno alimentar. Com doença renal, além de sem meta de
  proteína (DEC-056), **sem meta de água** fora do Modo profissional: a água segue o nefrologista.

## DEC-067 — Os cenários de personas

20/11/2026. Parte 4 do prompt da frente profissional. `docs/fluxo/cenarios.md` descreve de 10 a 15 personas, cada uma
com os dados de entrada e o resultado esperado (metas, ideias do dia, treino da semana, o que a Dani pode e não pode
dizer). Na Fase 3, **toda mudança de protocolo roda os cenários antes do Merge**, como os cenários da RXSync, e as
amostras de planos da área do administrador saem deles (nunca de pessoas reais).

## DEC-066 — Medidas corporais

20/11/2026. Responde às Q-130 a Q-140 (`docs/pesquisa/medidas-corporais.md`). Propostas aceitas pelo Jean em 19/11/2026.

- **Q-130:** `cintura` passa a ser medida no ponto médio entre a última costela e o topo do osso do quadril (o da faixa
  do NICE). O umbigo vira `abdomen`, opcional. Quem já mediu no umbigo começa uma série nova.
- **Q-131:** a cintura é sugerida a todos de 18 ou mais. Abdômen, quadril, pescoço, tórax, braço relaxado e contraído,
  antebraço, coxa proximal e medial e panturrilha ficam disponíveis; a Dani não pede nenhuma.
- **Q-132:** o lado direito é o padrão; a escolha da pessoa fica guardada e mantida.
- **Q-133:** a Dani só diz "mudou" quando a tendência de 3 medidas passa de 2 cm na fita (ou 2 pontos na bioimpedância
  do mesmo aparelho). Abaixo disso, "ficou igual".
- **Q-134 e Q-135:** a bioimpedância entra pela foto do relatório, só de 18 ou mais, com a pessoa confirmando cada
  número e a foto apagada depois. Guarda data, aparelho, % de gordura, massa de gordura, massa muscular e água; não
  guarda "idade metabólica", "tipo físico" nem "escore".
- **Q-136:** fora do Modo profissional, as dobras entram só como resultado em `gordura_informada`. No Modo
  profissional, as dobras uma a uma, a equação e o avaliador (CRN ou CREF).
- **Q-137:** a foto do corpo (só 18 ou mais, DEC-029) nunca vai à IA; fica cifrada, sem metadados, sem lembrete, e só
  aparece lado a lado quando a pessoa pede.
- **Q-138:** a gordura estimada continua pela fórmula da Marinha até a equação do Exército dos EUA (2023) ser conferida
  e um profissional assinar.
- **Q-139 e Q-140:** de 14 a 17, só a altura (a cada 3 meses): sem cintura, medidas de músculo, gordura,
  bioimpedância nem foto. O IMC por idade (OMS) é calculado só para segurança: abaixo de −2 desvios, pausa e indica o
  pediatra; nunca é mostrado ao adolescente.

## DEC-065 — A área de exames

20/11/2026. Responde às Q-119 a Q-128 (`docs/pesquisa/exames-laboratoriais.md`). Propostas aceitas pelo Jean em
19/11/2026. Muda a linha "exames médicos completos" de "O que nunca é pedido" em `docs/fluxo/dados.md`: o exame
**nunca é pedido**, mas a pessoa pode enviar.

- **Q-119:** a área é só por iniciativa da pessoa (a Dani nunca pede exame), na **entrega 4**, junto com as medidas.
- **Q-120:** a lista de valores críticos usa o corte mais protetor das fontes e não afrouxa. A revisão por um médico é
  **tarefa do Jean**, junto com o CRN e o CREF. Valor crítico confirmado leva à mensagem fixa e ao médico na hora, e o
  `alerta_seguranca` pausa metas e números até a pessoa dizer que foi atendida.
- **Q-121:** o PDF ou a foto do laudo é apagado logo depois da confirmação; ficam marcador, valor, unidade, faixa do
  laudo, data da coleta e laboratório.
- **Q-122:** do PDF, só as linhas de resultados vão à IA (texto lido sem IA de visão); da foto, só a tabela; pedir à
  OpenAI a retenção zero. O instrumento da transferência internacional é tarefa jurídica do Jean (DEC-036, Q-156).
  (Depois: sem pedido de retenção zero, e a transferência pelo art. 33, VIII, DEC-172.
  A parte da OpenAI foi substituída pela DEC-186: a IA é a Anthropic.)
- **Q-123:** de 14 a 17, a área fica desenhada no esqueleto e fora da primeira entrega dessa faixa: só o responsável
  envia, com indicação ao pediatra ou hebiatra, sem hormônios.
- **Q-124:** fora do Modo profissional, a Dani só usa textos fixos por marcador (o que mede, o que mexe nele, a faixa
  do laudo, o profissional), sem texto gerado com os valores e sem "você tem".
- **Q-125:** o exame e o diário aparecem lado a lado (ex.: ferritina e os dias com fonte de ferro), sem sugestão de
  comida nem de suplemento por causa do exame. Essa sugestão só no Modo profissional, com protocolo do CRN.
- **Q-126:** fora da faixa, mas não crítico: o app não pausa; mostra e indica o profissional. Com TFG abaixo de 30,
  glicemia de 126 ou mais ou HbA1c de 6,5% ou mais sem diabetes marcado: pergunta de novo `condicoes_saude` e tira o
  déficit até a pessoa dizer que falou com o médico.
- **Q-127:** testosterona e estradiol são registrados sem faixa, sem texto e sem linha do tempo para adultos; de 14 a
  17, não são aceitos.
- **Q-128:** a conferência das fontes foi feita com a rede liberada (20/11/2026); o que não abriu fica para a revisão
  médica.

## DEC-064 — Micronutrientes, por grupos

20/11/2026. Responde à Q-118 e às Q-141 a Q-151 (`docs/pesquisa/micronutrientes.md` e `informacoes-uteis.md`).
Propostas aceitas pelo Jean em 19/11/2026.

- **Q-118 e Q-141:** os micronutrientes entram, integrados aos exames. Para todos, só **grupos** (`grupos_semana`:
  "dias com fonte de ferro", "porções de frutas e verduras", os grupos do Guia Alimentar de 2014). Miligramas, só no
  Modo profissional, com a faixa de erro (`nutrientes_semana`).
- **Q-142:** fora do Modo profissional, o sódio aparece só pelos industrializados com a lupa, com o aviso de que o sal
  de casa não entra; o número fica no Modo profissional. De 14 a 17, só a lupa explicada.
- **Q-143:** pedir à USP a autorização de uso da TBCA é tarefa jurídica do Jean (Q-154). Até lá, B12, vitamina D e folato
  ficam sem estimativa.
- **Q-144:** no Modo profissional, as DRIs (NASEM, por idade, sexo e gestação); o VDR da IN 75 só explica o rótulo,
  nunca é meta.
- **Q-145:** no Modo profissional: ferro, cálcio, vitamina D, B12, folato, sódio, potássio, magnésio, zinco e fibra,
  cada um marcado "base completa" ou "base incompleta". O CRN pode tirar algum.
- **Q-146:** a Dani manda uma vez um texto fixo, revisado pelo CRN, para vegetarianos e veganos sobre a B12 (fortificado
  ou suplemento, falar com médico ou nutricionista), sem dose fora do Modo profissional. De 14 a 17, indica o pediatra.
- **Q-147:** exame fora da faixa (ferritina, 25-OH vitamina D, B12): a Dani mostra os grupos das últimas 4 semanas e
  indica médico ou nutricionista, sem falar de suplemento (regra fixa).
- **Q-149:** de 14 a 17, o adolescente vê os grupos, sem número; o responsável não vê, salvo se o adolescente quiser.
  A Dani não lê exame nessa faixa.
- **Q-150:** na gestação, só os grupos e um texto fixo de que o pré-natal cuida de ferro, ácido fólico e cálcio, sem
  número, até um CRN assinar o protocolo.
- **Q-151:** a conferência das fontes foi tentada com a rede liberada (20/11/2026).

Substituída em parte pela DEC-200: de 14 a 17, o responsável não vê os grupos, nem se o adolescente quiser (a parte
"salvo se o adolescente quiser" da Q-149).

Substituída em parte pela DEC-209: de 14 a 17, o laudo vai à IA só para ser lido, como o de adulto; a Dani não
conversa sobre o exame.

## DEC-063 — As informações novas

20/11/2026. Responde às Q-108 a Q-117 (`docs/pesquisa/informacoes-uteis.md`). Propostas aceitas pelo Jean em
19/11/2026. As telas entram em `docs/fluxo/arvore.md`.

- **Q-108:** "Por que este número" é uma tela de passo, aberta de qualquer número (meta, gasto, tendência, carga
  sugerida): a conta em palavras, os dados usados, o protocolo e a última mudança.
- **Q-109:** o gasto estimado fica visível, com o porquê de cada mudança.
- **Q-110:** a proteína por refeição é meta no Modo profissional e comentário da Dani fora dele.
- **Q-111:** fora do Modo profissional, as **ideias de refeição por grupos**; a lista de equivalentes individual fica no
  Modo profissional ("plano de refeições com substituições").
- **Q-112:** o retorno do mês é uma tela própria em Evolução.
- **Q-113:** testes repetidos (flexões, prancha, caminhada de 1 km e cintura), a cada 4 semanas, opcionais, só 18 ou
  mais.
- **Q-114:** a carga da sessão (esforço × minutos), com a comparação com as 4 semanas anteriores.
- **Q-115:** a cintura pela altura, com a faixa e o aviso.
- **Q-116:** o Hoje de 14 a 17 não mostra calorias: só proteína, refeições feitas e água. (Depois: de 14 a 17, as
  calorias nem se calculam, DEC-174.)
- **Q-117:** o relatório para levar ao profissional entra na entrega 4.

## DEC-062 — Inferir em vez de perguntar, e os campos novos da avaliação

20/11/2026. Responde às Q-102, Q-103, Q-105, Q-106 e Q-107 (`docs/pesquisa/avaliacao-e-perguntas.md`). Propostas
aceitas pelo Jean em 19/11/2026.

- **Q-102:** os horários de acordar e dormir, "como come hoje" e os melhores dias e horários de treino são
  **inferidos dos registros e confirmados** com a pessoa. Até lá, silêncio das 21h às 8h.
- **Q-103:** pescoço e quadril saem do calendário da Dani e ficam na seção de medidas (DEC-066).
- **Q-105:** os dias incompletos ficam fora do gasto real; a regra do que é "incompleto" fica no protocolo.
- **Q-106:** campo novo e opcional, `historico_peso` (maior e menor peso adulto, tentativas anteriores de perder peso).
- **Q-107:** com remédio para emagrecer, o Toada segue com meta, sem déficit extra (DEC-022), e indica o médico.

## DEC-061 — O começo novo

20/11/2026. Responde às Q-087, Q-096 a Q-101 e Q-104 (`docs/pesquisa/avaliacao-e-perguntas.md` e
`treino-profissional.md`). Propostas aceitas pelo Jean em 19/11/2026. O começo continua curto, com o resto aos poucos e
toda pergunta com saída. A conta de toques antes e depois está em `docs/fluxo/entrada.md`.

- **Q-087:** o Jean aceitou a PAR-Q+ brasileira completa **se o uso fosse livre**. A conferência de 20/11/2026 mostrou
  que não é: os termos da PAR-Q+ Collaboration pedem autorização prévia por escrito (e pode haver taxa) para usar o
  questionário num aplicativo ou numa triagem automática, ou mudar o texto
  (`docs/pesquisa/treino-profissional.md`, conferência). Por isso, a triagem do passo 11 continua com a **lista própria
  do Toada**, que não se chama PAR-Q+, e ganha o que falta pela pesquisa: outra doença crônica e remédio para doença
  crônica. Pedir a licença à PAR-Q+ Collaboration é tarefa do Jean (Q-152); com ela, a triagem passa para a PAR-Q+.
- **Q-096 e Q-097:** para quem escolhe "perder gordura", um passo condicional de segurança antes da proposta: diabetes
  com insulina ou doença renal; remédio para emagrecer; já teve ou trata transtorno alimentar (uma pergunta só). O
  SCOFF aparece só quando houver sinal na conversa.
- **Q-098:** um passo a mais, de escolha única, para quem marca musculação: onde treina.
- **Q-099 e Q-101:** campo novo `maior_treino_recente` (corrida e bike), perguntado junto da experiência na
  modalidade. A semana de corrida espera esse dado.
- **Q-100:** a experiência é perguntada por modalidade, só nas que a pessoa marcou.
- **Q-104:** o nome fica no passo 4.

## DEC-060 — Testes de campo

20/11/2026. Responde à Q-090. Proposta aceita pelo Jean em 19/11/2026. Um teste de campo opcional, depois de 2
semanas, só para 18 ou mais. Os testes repetidos são os da DEC-063 (Q-113).

## DEC-059 — Treino: deload, zonas, longão, catálogo e provas

20/11/2026. Responde às Q-089, Q-091 a Q-094 (`docs/pesquisa/treino-profissional.md`). Propostas aceitas pelo Jean em
19/11/2026.

- **Q-089:** o deload vem pelo calendário e pelos sinais (os dois).
- **Q-091:** as zonas de corrida são pela fala e pelo esforço percebido. A frequência cardíaca por fórmula é opcional,
  com aviso; a medida entra quando houver integração.
- **Q-092:** de 14 a 17, o longão sobe no máximo 5% por vez.
- **Q-093:** o catálogo de exercícios ganha "padrão de movimento" e "região que carrega".
- **Q-094:** o Toada vai sozinho até 21 km. Maratona e ultra, só no Modo profissional, com plano assinado.

## DEC-058 — O que os profissionais assinam e a revisão médica

20/11/2026. Responde às Q-088 e Q-120 (parte da revisão). Propostas aceitas pelo Jean em 19/11/2026.

- O **CREF** assina os modelos de treino, as faixas de volume e intensidade, a divisão por dias, o catálogo de
  exercícios e os planos de prova. O **CRN** assina as necessidades, a distribuição por refeição, os equivalentes, a
  periodização da comida, a hidratação, os suplementos, as condições especiais e as regras de micronutrientes.
- Revisão **a cada mudança** de protocolo e **uma vez por ano**.
- A lista de valores críticos dos exames passa pela revisão de um **médico**: tarefa do Jean, junto com o CRN e o CREF
  (Q-153). Levar os protocolos aos profissionais também é tarefa do Jean (Q-155).

## DEC-057 — Conferir os números antes do profissional

20/11/2026. Responde às Q-086, Q-095, Q-128 e Q-151. Propostas aceitas pelo Jean em 19/11/2026. A rede da sessão foi
liberada e os números marcados "não confirmado" foram conferidos onde a fonte abriu (os PRs de conferência de
20/11/2026). As faixas do ACSM são conferidas no texto completo pelo acesso do profissional com CREF.

## DEC-056 — Suplementos, doença renal e o limite novo do teto

20/11/2026. Responde às Q-084, Q-085 e Q-148. Propostas aceitas pelo Jean em 19/11/2026.

- **Q-084:** a Dani explica a evidência dos suplementos; dose, só no Modo profissional, com protocolo. De 14 a 17,
  resposta fixa que indica pediatra ou nutricionista.
- **Q-085:** com doença renal marcada, não há meta de proteína; o app indica o nefrologista e o nutricionista.
- **Q-148:** limite fixo novo em `docs/pesquisa/ciencia.md`: suplemento registrado acima do teto de ingestão (UL; ferro,
  vitamina D, zinco) gera um aviso e a indicação do profissional.

## DEC-055 — Baixa energia disponível vira alerta

20/11/2026. Responde à Q-083. Proposta aceita pelo Jean em 19/11/2026. Regra fixa nova de **energia disponível** (o que
a pessoa come menos o gasto do exercício, por quilo de massa magra; `nutricao-profissional.md`, seção 10): abaixo do
corte do protocolo, vira `alerta_seguranca`. Limite fixo novo em `docs/pesquisa/ciencia.md`. Completa o piso de
calorias, que não olha o treino.

## DEC-054 — Gestação e lactação

20/11/2026. Responde às Q-081 e Q-150. Propostas aceitas pelo Jean em 19/11/2026. Com o Modo profissional desligado:
**sem meta de calorias**, com indicação ao nutricionista (e os grupos de micronutrientes, DEC-064). Ligado e com o
protocolo assinado: a energia pela equação de gestação e lactação do NASEM 2023 (conferida em 20/11/2026,
`docs/pesquisa/nutricao-profissional.md`), por regra fixa. Muda o que `docs/fluxo/motor.md` dizia ("as metas ficam no
gasto estimado").

## DEC-053 — A Dani consulta a base

20/11/2026. Parte 3 do prompt da frente profissional. Os números e os planos saem dos **protocolos aprovados**, por regra
fixa (`docs/fluxo/motor.md`). Antes de responder, a Dani **busca nos protocolos** o trecho do assunto, explica com ele,
cita o protocolo quando explica e adapta dentro dele; **nunca sai dele**. Sem protocolo aprovado para o assunto, ela usa
as regras fixas de hoje e indica o profissional. Os limites fixos e as mensagens fixas continuam por cima (DEC-051).

## DEC-052 — Modo profissional

20/11/2026. Responde à Q-082 e ao prompt da frente profissional. Proposta aceita pelo Jean em 19/11/2026.

- É uma **chave geral**, que **só o Jean liga**, na área do administrador. Começa desligada.
- Ela libera **todos** os itens da coluna da direita das tabelas "Do consultório para o app" das pesquisas, mas cada
  item só aparece quando o protocolo dele está **aprovado** (`estado: aprovado`, com CRN ou CREF).
- Os termos "plano alimentar", "cardápio" e "dieta" só aparecem no que a pessoa lê com a chave ligada. Com ela
  desligada, os mesmos recursos usam os nomes de `docs/design/voz.md` ("ideias de refeição", "metas do dia"). O
  `verificar_design.mjs` continua bloqueando essas palavras nas telas, menos nos textos marcados como do Modo
  profissional (a marca entra nas telas da Etapa 4).
- Usam a chave, entre outros: o plano de refeições com substituições (Q-111), a proteína por refeição (Q-110), a dose
  de suplemento (Q-084), maratona e ultra (Q-094), as dobras uma a uma (Q-136), os micronutrientes em miligramas
  (Q-141 a Q-145), a sugestão por exame (Q-125) e o acréscimo da gestação (Q-081).

## DEC-051 — A base técnica e os protocolos

20/11/2026. Pedido do Jean (prompt da frente profissional). O Toada ganha uma **base técnica de nível profissional**
em nutrição e em treino, na pasta `conhecimento/` (Parte 2 da frente), escrita para ser revisada e assinada por um
nutricionista (CRN) e por um profissional de educação física (CREF). Cada protocolo tem `id`, versão, para quem vale,
as regras com os números, as fontes, `estado` (rascunho, em revisão, aprovado), `aprovado_por` e `aprovado_em`.

- **Os limites de segurança fixos ficam por cima de tudo**, inclusive dos protocolos: piso de calorias, déficit máximo,
  sal, alertas, mensagens fixas (DEC-011) e todas as regras de 14 a 17 (DEC-012). Um protocolo nunca passa por cima
  deles.
- A parte jurídica (termos, política, avisos legais, `regulacao.md`) não muda por causa da frente (DEC-036).

## DEC-050 — Sem emoji, nunca

19/11/2026. Responde a Q-080 (resposta do Jean, registrada pelo revisor no PR #28). O Toada não usa emoji: nem nos
textos fixos, nem na fala da Dani, nem nos avisos, **mesmo quando a pessoa usar emoji**. O `verificar_design.mjs`
bloqueia emoji nos textos das telas (`docs/design/voz.md`, seção 2). Decisão do Jean.

## DEC-049 — A voz e os textos do Toada (Fase 2, etapa 3)

19/11/2026. Pedido da etapa 3 do prompt da Fase 2. Vale com o Merge do Jean. `docs/design/voz.md` passa a ser a fonte
dos textos que a pessoa lê:

1. **Duas vozes:** o Toada (a interface, neutra e curta) e a Dani (primeira pessoa, no feminino, DEC-042).
2. **Sem gênero para a pessoa** ("Que bom ter você aqui", nunca "bem-vindo(a)"): o Toada não sabe o gênero de ninguém.
3. **Os nomes definitivos** das seções, das telas e dos botões (voz.md, seção 6). As cinco seções ficam como estavam
   (Hoje, Comida, Treino, Evolução, Você). Mudam: C3 "Confira a refeição", T4 "Treino feito", T5 "Corrida de hoje",
   V3 "Objetivo", V4 "Preferências de comida", V5 "Como você treina", V9 "Apps conectados", R3 "Permissões e limites",
   e o passo 4 do começo, "Qual nome a Dani usa com você?". Nos documentos de fluxo, as telas seguem pelo código.
4. **As mensagens fixas de segurança** ficam como **rascunho para o Jean revisar** (voz.md, seção 7; tarefa Q-016).

## DEC-048 — Duas regras do sistema de design vindas da revisão do #25

19/11/2026. Notas do revisor, levadas à etapa 2 (`docs/design/sistema.md`):

1. **Uma ação principal por tela também no visual.** Só a ação principal da tela (a da `arvore.md`) usa o botão cheio
   na cor de destaque. "Aplicar" de uma proposta usa o botão suave, e "Agora não" o botão de texto. O
   `verificar_design.mjs` bloqueia mais de um botão principal visível por tela.
2. **O dia da semana é gerado a partir da data**, nunca escrito à mão (19/11/2026 é uma quinta-feira; as direções
   tinham "Terça").

## DEC-047 — A marca Toada é criada agora, com o sistema de design

19/11/2026. Responde a Q-079. Não existia marca. O logo, as cores e a fonte da marca são criados na Fase 2, junto com o
sistema de design, na direção A (`docs/design/marca.md`). Decisão do Jean.

## DEC-046 — Ícones Phosphor

19/11/2026. Responde a Q-078. Os ícones do Toada são os do **Phosphor** (licença MIT). Decisão do Jean.

## DEC-045 — Vermelho só para erro e sinal de risco

19/11/2026. Responde a Q-077. O vermelho aparece **só** em erro e em sinal de risco (alerta de segurança), nunca em
comida, peso ou treino. Meta não cumprida não é erro. Decisão do Jean.

## DEC-044 — O tema segue o aparelho; a pessoa pode fixar um

19/11/2026. Responde a Q-076. O Toada abre no tema do aparelho (claro ou escuro). A pessoa pode fixar "Claro" ou
"Escuro" em Você › Aparência, uma tela nova (V14 em `docs/fluxo/arvore.md`, o dado `tema` em `dados.md` e o item 10.09
de `funcionalidades.md`). Decisão do Jean.

## DEC-043 — A pessoa não troca o nome da IA

19/11/2026. Responde a Q-075. O nome é sempre Dani. Decisão do Jean.

## DEC-042 — A Dani é feminina

19/11/2026. Responde a Q-074. Nos textos, "a Dani" (`docs/design/voz.md`, na etapa 3). Decisão do Jean.

## DEC-041 — A IA se chama Dani

Substituída em parte pela DEC-203: a busca de "Dani" no INPI sai: o Toada não registra marca.

19/11/2026. Responde a Q-073 e completa a DEC-008. Nos documentos de fluxo, "o personal" virou "a Dani"; "Personal"
fica só em nomes internos (a área dos workflows 20 a 29 e a coluna "Usa" de `dados.md`). Antes de usar o nome em
público, a busca de "Dani" no INPI (classes 9, 41 e 44) é **tarefa jurídica do Jean**. Decisão do Jean.

## DEC-040 — Direção visual A, "Painel calmo"

19/11/2026. Responde a Q-072. O visual do Toada segue a direção **A · Painel calmo** (`docs/design/direcoes.md`):
neutro e claro, destaque azul, Plus Jakarta Sans nos títulos e Inter no texto e nos números. As direções B e C ficam
só como registro. Decisão do Jean.

## DEC-039 — As regras da Fase 2 e os links de Merge no fim de toda entrega

19/11/2026. Pedido do Jean, ao abrir a Fase 2. As regras ficam no `CLAUDE.md` (seção "Fase 2: design"):

- **o fluxo manda:** as telas, as ações principais, a ordem das informações e os toques são os de `docs/fluxo/`; o
  design decide como mostrar, nunca o quê. Se o design precisar mudar o fluxo, a mudança entra primeiro em
  `docs/fluxo/`, com DEC nova, no mesmo par de PRs;
- **sem servidor na Fase 2:** as telas são HTML estático com dados de exemplo inventados; o Dokploy entra na Fase 3;
- **os tokens são a única fonte** de cor, tamanho, espaço, raio, sombra e tempo de animação;
- **capturas** em 390 e 820 px, em claro e escuro, em `docs/design/capturas/`, linkadas no PR;
- **toda entrega termina com os links de Merge em ordem**, dizendo qual repositório entra primeiro quando houver par
  (texto ajustado pela DEC-094: os links dos PRs em ordem de Merge, que o orquestrador dá);

## DEC-038 — Domínio

~~19/11/2026. Decisão do Jean. O domínio é o `.com.br` do nome do app, se estiver livre; senão, o `.app` ou parecido. A
escolha e o registro são do Jean (tarefa Q-009), e o desenho não depende dela.~~

**Substituída por DEC-103:** sem domínio por enquanto; o domínio fica para antes do lançamento (Q-183).

## DEC-037 — O custo da IA é medido na prática

19/11/2026. Decisão do Jean. A faixa de custo de IA de `docs/pesquisa/tecnico.md` (seção 8) fica como está. O custo real
vai ser medido na prática, pela área do administrador (`docs/fluxo/administrador.md`, "Custo de IA"), com os tokens
que a OpenAI devolve em cada chamada. Sai das tarefas "conferir o preço no painel da OpenAI". 
(A parte da OpenAI foi substituída pela DEC-186: os tokens são os que a Anthropic devolve.)

## DEC-036 — O Jean cuida da parte jurídica

19/11/2026. O Jean é formado em Direito e cuida da parte jurídica. Onde os documentos diziam "advogado" ou "levar ao
advogado", agora é **"tarefa jurídica do Jean"**. As decisões antigas que citam o advogado (DEC-012, DEC-016, DEC-031,
DEC-034) passam a ler assim, sem reescrever o histórico. Decisão do Jean.

**Em parte substituída por DEC-100:** a Q-006 e a Q-180 vão a um advogado.

## DEC-035 — Aos 17, o responsável tem a mesma área de 14 a 16: o vínculo vale de 14 a 17

19/11/2026. Responde a Q-071, **diferente da proposta** (que era o responsável só como quem paga). O vínculo com o
responsável vale **de 14 a 17 anos**: aos 17, o responsável tem a mesma área de 14 a 16 (vê e muda as configurações,
os consentimentos, os avisos e o tempo de uso, e pode excluir a conta) e paga a assinatura (DEC-024). Até o
responsável confirmar, aos 17 valem as mesmas travas de 14 a 16: a conversa com a IA, as fotos e os avisos ficam
fechados, e os dados não sobem ao servidor. Muda a DEC-012 na parte do vínculo ("contas de até 16 anos"), que passa a
ser de 14 a 17. Decisão do Jean.
(Substituída em parte pela DEC-150: o responsável não paga, porque não há assinatura.)

## DEC-034 — Devolução só nos 7 dias de arrependimento

19/11/2026. Responde a Q-070. O valor pago é devolvido por inteiro se a pessoa desistir **dentro dos 7 dias** da
primeira cobrança (CDC, art. 49). Depois disso, o plano anual vale até o fim do ano pago, **sem devolução
proporcional**. Confirmar o texto com o advogado (tarefa Q-006). Decisão do Jean. **Substituída pela DEC-150.**

## DEC-033 — Conta pausada guarda os dados por 90 dias

19/11/2026. Responde a Q-069. Quem não paga depois do teste, ou cancela, fica com a conta **pausada**: vê tudo, baixa
e apaga os dados, mas não registra nada nem conversa com a IA. Os dados ficam **90 dias** e depois são apagados, com
um e-mail **30 dias** e outro **7 dias** antes. Decisão do Jean. **Substituída pela DEC-150** (sem assinatura, não há conta pausada por falta de pagamento; a pausa do administrador fica, DEC-090).

## DEC-032 — Teste sem cartão

19/11/2026. Responde a Q-068. O teste de 7 dias começa **sem cartão**; a pessoa escolhe o plano e paga no fim do
teste. Decisão do Jean. **Substituída pela DEC-150.**

## DEC-031 — O que não é decisão de produto vira tarefa, fora do esqueleto

19/11/2026. Proposta do revisor, aceita pelo Jean. As questões que não mudam o fluxo saem da lista de questões e
viram tarefas em `docs/questoes-abertas.md` ("Tarefas fora do esqueleto"):

- **do Jean:** Q-061 (país da VPS, no painel da Hostinger), Q-009 (ver no registro.br se o domínio do app está livre) e
  Q-060 (testar em iPhone e iPad);
- **para o advogado:** Q-006, Q-064, Q-065, Q-013 (encarregado de dados), Q-016 (quem revisa as mensagens de
  segurança), Q-018 e Q-011 (INPI);
- **de pesquisa:** Q-063 (nome da IA), Q-032 (conferir os números, incluindo o NASEM 2023) e a pesquisa visual da Fase 2.

A Q-010 (subtítulo de loja) sai da lista: o Toada é um site.

Substituída em parte pelas DEC-199 a DEC-202: o Jean decidiu em 09/12/2026 o encarregado de dados (DEC-199), o que o responsável
vê (DEC-200), quem revisa as mensagens de segurança (DEC-201) e a aferição da idade (DEC-202); o advogado confere na
revisão geral (Q-006). E substituída em parte pela DEC-203: a Q-009 (o domínio) e a Q-011 (o INPI) saíram, porque o
Toada fica sem domínio e sem marca.

## DEC-030 — Técnica: Strava, bases de alimentos, exclusão e faixas dos workflows

19/11/2026. Propostas do revisor, aceitas pelo Jean.

- ~~**Q-056:** Strava na entrega 5, mostrando os dados só ao próprio atleta e sem treinar IA com eles.~~
  Substituída por DEC-076 (a Strava sai) e DEC-075 (só Polar e Zepp).
- **Q-057:** Tabela TACO e Open Food Facts, com uma base própria dos produtos lidos pela foto da tabela nutricional. Sem
  enviar ao Open Food Facts por enquanto.
- **Q-058:** a exclusão da conta espera **7 dias**, para dar tempo de desfazer, e depois apaga.
- **Q-059:** as faixas dos workflows de `docs/fluxo/arquitetura.md` passam a valer, com mais uma, **70–79, para a
  assinatura e o administrador**. Os avisos de falha ficam só na área do administrador (DEC-018).

## DEC-029 — Dados e motor

19/11/2026. Propostas do revisor, aceitas pelo Jean.

- **Q-015 e Q-066:** a sugestão de sal só existe nas condições de `docs/fluxo/motor.md`. De 14 a 17 anos, nunca: só água.
- **Q-019:** a foto do prato é apagada depois da estimativa.
- **Q-020:** foto do corpo só para 18 anos ou mais, por iniciativa da pessoa.
- **Q-021:** o biotipo serve só para o tom da IA, fora das contas.
- **Q-023:** "sexo usado nos cálculos", com "prefiro não dizer".
- **Q-024:** a % de gordura é opcional, de exame ou pela fórmula da Marinha. Estimativa de gordura por foto, não.
- **Q-027:** volta para a meta do dia **50%** das calorias estimadas do treino.
- **Q-028:** fatores de rotina de **1,2 a 1,4**, corrigidos pelo ajuste da semana.
- **Q-029:** o ajuste pelo peso começa depois de **3 semanas**, com no máximo **150 kcal por semana**.
- **Q-030:** o piso de calorias é o **maior** entre 1.200 kcal (feminino) ou 1.500 kcal (masculino) e o gasto em
  repouso estimado.
- **Q-031:** a IA só reconhece os itens da foto; a base de alimentos calcula os números.
- **Q-032:** sim, segunda rodada de pesquisa para conferir os números, incluindo o NASEM 2023 (vira tarefa, DEC-031).

## DEC-028 — A IA e os avisos

19/11/2026. Propostas do revisor, aceitas pelo Jean.

- **Q-046:** a IA faz sozinha só os ajustes pequenos do dia; o resto vira proposta com "Aplicar".
- **Q-047:** a IA registra o que a pessoa conta na conversa, com "Desfazer".
- **Q-048:** até **2 avisos por dia para adultos e 1 de 14 a 17**, com silêncio à noite. O "bom dia" vem desligado.
- **Q-049:** quem some recebe mensagem em 2 e em 5 dias, e silêncio depois de 7.
- **Q-050:** e-mail para quem some, se a pessoa permitiu. Sem WhatsApp.
- **Q-052:** o resumo da semana sai no domingo às 19h.

## DEC-027 — Começo e telas

19/11/2026. Propostas do revisor, aceitas pelo Jean.

- **Q-017:** a triagem no começo fica como está.
- **Q-035:** a conta no fim do começo, pelo código por e-mail. Entrar com Apple ou Google fica desenhado e vai para a
  entrega 5.
- **Q-036:** peso obrigatório, com "não sei agora". Sem peso, a IA pergunta no dia seguinte e as metas esperam.
- **Q-037 e Q-038:** o calendário "aos poucos" e a ação principal que muda com o momento ficam como estão.
- **Q-039:** a foto passa por "conferir e Salvar". A pergunta do óleo só aparece quando a IA suspeita de fritura ou
  molho.
- **Q-041:** o padrão é a tendência do peso; o peso do dia aparece em segundo plano.
- **Q-042:** só constância semanal, sem contar dias seguidos.
- **Q-044:** sem GPS. A corrida é registrada depois ou importada.
- **Q-045:** as seções ficam Hoje, Comida, Treino, Evolução e Você (nomes de trabalho).
- **Q-062:** a primeira semana é um modelo pronto, calculado no aparelho. Nada sai do aparelho antes da conta.
- **Q-067:** a ordem das entregas fica como está, com a **assinatura e a área do administrador na entrega 1**.

## DEC-026 — `docs/fluxo/funcionalidades.md`, a lista única

19/11/2026. Pedido do Jean (registrado pelo revisor). `docs/fluxo/funcionalidades.md` é a lista única de tudo o que o
Toada faz, com a entrega de cada item, no jeito do catálogo da RXSync. Todo PR que acrescenta, tira ou muda uma
funcionalidade atualiza a lista no mesmo PR.

## DEC-025 — Área do administrador

19/11/2026. Pedido do Jean (registrado pelo revisor). Uma área só do Jean, no jeito da Central da RXSync: pessoas e
assinaturas, custo de IA por pessoa e no total, falhas dos workflows (o único lugar dos avisos de falha, DEC-018),
alertas de segurança em número (sem conteúdo de saúde) e os textos fixos de segurança com versão. Desenho em
`docs/fluxo/administrador.md`. Entra na entrega 1 (DEC-027).

## DEC-024 — Assinatura no esqueleto; de 14 a 17, quem paga é o responsável

19/11/2026. Pedido do Jean (registrado pelo revisor). O esqueleto ganha a assinatura: o teste de 7 dias, os planos
mensal e anual pelo Asaas, o que acontece no fim do teste, no atraso e no cancelamento, e onde a pessoa vê e muda a
assinatura (em Você). **De 14 a 17 anos, quem paga é o responsável** (contrato com menor), pela área do responsável
da DEC-012. Desenho em `docs/fluxo/assinatura.md`. Entra na entrega 1 (DEC-027). **Substituída pela DEC-150** (sem assinatura nem quem paga).

## DEC-023 — Sem página de venda

19/11/2026. Decisão do Jean. O site abre direto no começo do app (`docs/fluxo/entrada.md`). Não há página de venda.
**Substituída pela DEC-151** (o site de apresentação, com "Pedir para entrar").

## DEC-022 — Gravidez, doença renal e insulina: aceita, com funções limitadas

19/11/2026. Responde a Q-014. O Toada aceita essas pessoas, com funções limitadas: sem déficit, sem sal, sem proteína
alta e sempre indicando o médico (`docs/fluxo/motor.md` e `docs/fluxo/ia.md`, seção 7). Decisão do Jean.

## DEC-021 — Ciclo menstrual: opcional, para todas

19/11/2026. Responde a Q-022. O registro do ciclo menstrual existe, é opcional e vale para todas, inclusive de 14 a 17
anos. De 14 a 17, serve só para explicar disposição e oscilação, e nunca é ligado a meta de peso (nota do revisor).
Decisão do Jean.

## DEC-020 — Tom: parceiro, ajustável, e a IA se adapta com o tempo

19/11/2026. Responde a Q-051. O tom padrão é **parceiro**. A pessoa pode ajustar, e a IA se adapta a ela com o tempo,
sem forçar. Junto com a DEC-009 (ajuste pela experiência). Decisão do Jean.

## DEC-019 — Calorias da foto: número com "aprox.", e a faixa ao tocar

19/11/2026. Responde a Q-040. As calorias estimadas pela foto aparecem como número aproximado ("~650 kcal"). A faixa
("entre 550 e 750") aparece ao tocar no número. Decisão do Jean.

## DEC-018 — Avisos de falha só na área do administrador

19/11/2026. Responde a parte de avisos da Q-059. As falhas dos workflows aparecem **só** na área do administrador
(DEC-025): sem Telegram e sem e-mail. Decisão do Jean.

## DEC-017 — Sem recurso social

19/11/2026. Responde a Q-007. O Toada não tem recurso social (treinar junto, encontros, ranking). Isso também o afastava do app
social de mesmo nome que existia na época (`docs/pesquisa/nome-app.md`, anexo). Decisão do Jean.

## DEC-016 — IA pela OpenAI, como na RXSync

**Substituída pela DEC-186:** a IA do Toada é só o Claude, pela API da Anthropic. Antes, substituída em parte pela
DEC-165 (os modelos e o teste das 50 fotos) e completada pela DEC-167 (a transferência internacional).

19/11/2026. Responde a Q-055. A IA do Toada (conversa, foto do prato, resumo da semana e avisos) usa a **OpenAI**,
como a RXSync. A escolha de modelo, a conta de custo e o teste com 50 fotos de comida brasileira entre dois modelos dela
estão em `docs/pesquisa/tecnico.md` (seções 6 e 8); os modelos de agora estão na DEC-165. A OpenAI fica fora do Brasil: é transferência internacional, e
falta conferir com ela as cláusulas-padrão da ANPD (tarefa do advogado, DEC-031; depois, o consentimento do art. 33,
VIII, como base única, DEC-167 e DEC-172). Substitui a recomendação anterior da
pesquisa (Claude). Decisão do Jean.

## DEC-015 — O app fica no GitHub Pages

Completada pela DEC-103: no começo, sem domínio próprio, em `https://blushingmoonlight.github.io/toada/`.

19/11/2026. Responde a Q-053 e confirma a DEC-003. O app continua servido pelo **GitHub Pages**. O risco da regra de
uso comercial do Pages fica registrado em `docs/pesquisa/tecnico.md` (seção 1), com o caminho de saída (o Dokploy) se um
dia for preciso. Decisão do Jean.

## DEC-014 — Cobrança pelo Asaas

19/11/2026. Responde a Q-004. A cobrança é pelo **Asaas**, como na RXSync: Pix e cartão recorrente. O desenho está em
`docs/fluxo/assinatura.md`. Decisão do Jean. **Substituída pela DEC-150.**

## DEC-013 — Assinatura com teste de 7 dias: R$ 19,90 por mês ou R$ 149,90 por ano

19/11/2026. Responde a Q-003. O Toada é por assinatura, com **teste grátis de 7 dias** e tudo liberado no teste.
Planos: **R$ 19,90 por mês** ou **R$ 149,90 por ano**. Decisão do Jean. **Substituída pela DEC-150** (gratuito e só por convite).

## DEC-012 — Idade mínima: 14 anos, com regras próprias de 14 a 17

19/11/2026. Responde a Q-012. O Toada aceita pessoas a partir de **14 anos**. Abaixo de 14, o app não segue e não
guarda nada. De **14 a 17 anos**, a conta fica no **modo adolescente**:

- sem meta de perda de peso e sem déficit calórico; sem peso-alvo; sem fotos do corpo; sem ranking nem comparação;
- as metas de energia usam equações próprias para adolescentes, não as de adultos (ver `docs/fluxo/motor.md`);
- tom e avisos adequados à idade: menos avisos, silêncio à noite mais longo, nada sobre corpo ou peso nas mensagens;
- **ECA Digital** (Lei 15.211/2025 e Decreto 12.880/2026): a configuração padrão é a mais protetiva; há ferramentas
  de supervisão para o responsável; nada de perfilamento para publicidade; contas de até 16 anos ficam vinculadas a
  um responsável legal (**mudado pela DEC-035: o vínculo vale de 14 a 17**);
- a idade não fica só na autodeclaração: o método de aferição está em aberto (Q-064).

O detalhe está em `docs/pesquisa/regulacao.md` (seção 5) e nos documentos de `docs/fluxo/`. O revisor recomenda
fortemente levar este ponto ao advogado (Q-006). Decisão do Jean.

Substituída em parte pela DEC-202: a aferição da idade fica na confirmação do responsável pelo código no e-mail,
sem outra conferência; quem confirma é tratado como adulto.

## DEC-011 — Profissionais responsáveis: sim, mas o desenho não depende deles

19/11/2026. Responde a Q-005. O Toada vai ter profissionais (nutricionista e profissional de educação física), mas o
desenho não depende deles: a IA faz tudo. Os **limites de segurança e as mensagens de segurança continuam como regra e
texto fixos, conferidos pelo servidor** (`docs/fluxo/motor.md` e `docs/fluxo/ia.md`, seção 7); a IA opera dentro deles
e não os substitui. Decisão do Jean, com a nota do revisor.

## DEC-010 — Escopo: tudo no esqueleto, com a ordem de implementação

19/11/2026. Responde a Q-002. **Tudo** entra no esqueleto completo agora: musculação, corrida e caminhada, bike,
comida por foto, código de barras, texto e voz, água e sal, evolução, avisos e integrações. O fluxo inteiro fica fechado
antes da implementação, sem adaptação depois: nos documentos de fluxo não existe "fica para depois". A implementação vem
por PRs, na ordem marcada em `docs/fluxo/arvore.md` ("Ordem de implementação"); o que não for na primeira entrega fica
desenhado do mesmo jeito. Responde também a Q-025, a Q-026 e a Q-043 (o que entra "no lançamento"): tudo está desenhado,
e a ordem proposta está na árvore. Decisão do Jean.

## DEC-009 — Público: todos, desde o lançamento

Substituída em parte pela DEC-203: o público são os amigos do Jean, por convite (DEC-150); não há lançamento.

19/11/2026. Responde a Q-001. O Toada é para iniciantes, para quem está voltando e para quem já treina, desde o
lançamento. O tom e o nível de detalhe se ajustam pela `experiencia` (ver `docs/fluxo/ia.md`). Decisão do Jean.

## DEC-008 — A IA tem um nome próprio

19/11/2026. Responde a Q-008. A IA do Toada tem um **nome próprio**, ainda a escolher (Q-063; pode virar uma pesquisa
curta de nomes). No que a pessoa lê, ela nunca é apresentada como "personal trainer" nem "treinador"
(`docs/pesquisa/regulacao.md`, seção 8). Nos documentos, "personal" continua como nome de trabalho. Decisão do Jean.

## DEC-007 — O app abre no Hoje; a conversa fica a 1 toque

19/11/2026. Responde a Q-034. A primeira tela é o **Hoje**. A conversa com a IA fica a 1 toque de qualquer tela e não é
uma seção (`docs/fluxo/arvore.md`). Decisão do Jean.

## DEC-006 — Direção de design: Painel do dia, com o tom do Treinador silencioso

19/11/2026. Responde a Q-033. A direção da Fase 2 é o **Painel do dia** (`docs/pesquisa/design.md`, seção 8) com o tom
do **Treinador silencioso**: o Início é o Hoje, a IA aparece em propostas confirmáveis, a conversa fica a 1 toque,
poucos avisos e nenhuma culpa. Decisão do Jean.

## DEC-005 — Ligação do n8n com o GitHub, igual à da RXSync

Implementada em 01/12/2026 pela DEC-106 (o token de publicação numa credencial do n8n, e a regra no banco).

19/11/2026. Os workflows do n8n e o banco ficam guardados e são publicados por este repositório, do mesmo jeito
que no `rxsync-sistema` (referência: `.github/workflows/backup.yml`, `publicar.yml` e `scripts/backup_n8n.mjs` de
lá). São três peças:

1. **Action "Cópia diária do n8n"**: todo dia, e quando o Claude pede uma cópia nova antes de editar um workflow,
   lê todos os workflows pela API do n8n e grava um arquivo por workflow em `n8n/` (`id`, `name`, `active`, `nodes`,
   `connections`, `settings`), num commit `[backup]` na `main`. Se o n8n devolver a lista vazia, para sem apagar nada.
   Antes de copiar, confere se a última publicação ficou verde, para não gravar uma versão velha por cima de um PR.
2. **Action "Publicar no banco e no n8n"**: no Merge que muda `n8n/` ou `sql/`, confere os arquivos, publica
   primeiro o workflow que aplica os SQL (se mudou), aplica os `sql/` novos em ordem e publica os outros workflows
   alterados. Só lê o repositório.
3. **Workflow "00 - Sistema - Aplicar SQL (GitHub)"** no n8n: recebe cada SQL da Action, confere o token de
   publicação e a prova do GitHub (OIDC) de que o pedido vem da Action rodando na `main`, aplica o arquivo numa
   transação e anota no banco o que já rodou (um arquivo aplicado não roda de novo).

Segredos no GitHub: `N8N_URL`, `N8N_API_KEY` e `DEPLOY_TOKEN`. É implantada junto com o n8n, antes do primeiro
workflow de verdade. O workflow 00 fica com o número 00, e o porteiro passa para o 03 (ver `docs/fluxo/arquitetura.md`).
Pedido do Jean.

## DEC-004 — Fluxo e design são trabalhos separados

19/11/2026. O esqueleto (informações, telas, ações, fluxos e de onde cada dado vem e para onde vai) é escrito sem
nenhum visual. A pesquisa anda em paralelo. Juntar os dois (layout, UI, UX e UX writing) é a Fase 2, que só começa
quando o Jean aprovar a Fase 1. Na Fase 1 não se escreve código do app. Pedido do Jean.

## DEC-003 — Arquitetura inicial

19/11/2026. O app é um site (HTML, JS e CSS) usado no celular e no iPad e instalado na Tela de Início; o repositório
dele é o `toada`. O servidor é o n8n (webhooks) e o banco é Postgres.

**Infraestrutura:** a VPS do Jean na Hostinger, com o **Dokploy**. ~~Lá fica um projeto novo do Toada com o n8n, o
Postgres e o Adminer.~~ Lá fica um projeto novo do Toada com o n8n. O proxy com HTTPS é o Traefik do próprio Dokploy.
~~O Adminer fica desligado quando não está em uso.~~ ~~Falta conferir em que país está a VPS, por causa da LGPD (Q-061).~~ A VPS fica em São Paulo, a mesma do
RXSync (Q-061, respondida em 01/12/2026).

**Banco substituído por DEC-093:** o Postgres do app é o do Supabase (ADR 0002 do `saas-standards`), fora do Dokploy;
o banco do próprio n8n fica num Postgres no Dokploy e o Adminer sai (DEC-096). O resto continua valendo.

**Onde o app é servido:** no GitHub Pages (confirmado pela DEC-015). A pesquisa recomendava servir pelo Dokploy,
na mesma VPS, a partir do próprio repositório `toada` (ver `docs/pesquisa/tecnico.md`).

O detalhe e os riscos estão em `docs/pesquisa/tecnico.md` e o rascunho em `docs/fluxo/arquitetura.md`. Pedido do Jean.

## DEC-002 — Dois repositórios

19/11/2026. `BlushingMoonlight/toada-sistema` (privado): documentos, n8n, SQL e scripts; é o único com Issues.
`BlushingMoonlight/toada` (público, GitHub Pages): o site e o app; nada interno, nenhuma senha, token ou dado de
usuário. Pedido do Jean.

## DEC-001 — O nome é Toada

19/11/2026. O nome do app é Toada. A conferência de domínios, marcas e nomes parecidos está em
`docs/pesquisa/marca.md`. Decisão do Jean.
