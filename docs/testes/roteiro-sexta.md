# Roteiro do teste do Jean: quinta, 10/12/2026, às 18h40

Escrito em 09/12/2026 (DEC-310). Antes de os amigos receberem o app na sexta, 11/12, de manhã, o Jean faz o caminho
de um amigo do começo ao fim, no iPhone e depois no iPad. Leva uns 40 minutos. Em cada passo, o que fazer e o que deve
aparecer. **Deu diferente:** anote o número do passo e o que apareceu (uma captura de tela ajuda) e mande ao
orquestrador; a sessão G repassa a quem cuida daquela parte.

O endereço do app: `https://blushingmoonlight.github.io/toada/app/`. O do site: `https://blushingmoonlight.github.io/toada/`.

**Antes de começar:** um e-mail que ainda não tem conta no Toada (Q-305) e o iPad com o administrador aberto. Wi-Fi
ligado. Os passos com a letra da sessão (A a F) dizem quem conserta se der diferente.

## 1. O pedido, no site (iPhone, Safari) · E

| # | Faça | Deve aparecer |
| --- | --- | --- |
| 1.1 | Abra o site | O que é o Toada e, uma vez só, "Pedir para entrar" |
| 1.2 | "Pedir para entrar"; escreva o e-mail, marque "Tenho 14 anos ou mais", "Pedir para entrar" | "Mandamos um e-mail para confirmar o pedido", com o seu e-mail escrito |
| 1.3 | Abra o e-mail e toque no link | A página "Falta só um toque: confirme o seu pedido" |
| 1.4 | "Confirmar o pedido" | "Pedido confirmado. Você recebe um e-mail quando ele for aceito." |

## 2. Aceitar, no administrador (iPad) · A

| # | Faça | Deve aparecer |
| --- | --- | --- |
| 2.1 | Abra `…/toada/app/admin/` e entre | No Hoje do administrador, "Espera por você" com 1 pedido de acesso |
| 2.2 | "Abrir os pedidos de acesso" e "Aceitar" | O pedido sai da lista; o e-mail de aceite chega no iPhone |

## 3. O primeiro acesso (iPhone) · A

| # | Faça | Deve aparecer |
| --- | --- | --- |
| 3.1 | No e-mail de aceite, "Começar" | O app abre com "Começar" (sem "Pedir para entrar") |
| 3.2 | "Começar"; a data de nascimento (18 anos ou mais) | O passo do consentimento, com a caixa desmarcada |
| 3.3 | Marque e "Continuar" | A IA fora do Brasil (a Anthropic, nos Estados Unidos), com a caixa desmarcada e "Agora não" |
| 3.4 | Marque e "Continuar"; o nome; o objetivo; as modalidades (marque musculação e corrida) | Cada escolha única já avança sozinha |
| 3.5 | A experiência em cada uma, a maior corrida recente, onde treina, os dias | Uma pergunta por modalidade marcada, na mesma tela |
| 3.6 | O corpo (sexo, altura, peso), a rotina, a triagem ("Nenhuma destas") | Se escolheu "perder gordura", mais um passo: "Antes do déficit" |
| 3.7 | — | A proposta: o gasto do dia, as metas (calorias, proteína, água) e a primeira semana de treino; cada número com o porquê |
| 3.8 | "Gostei, vamos"; o e-mail; "Mandar código" | "Digite o código" |
| 3.9 | O código de 6 dígitos do e-mail | Avança sozinho no 6º dígito e abre o **Hoje**: o dia, "Oi, (nome)", o treino ou a refeição como ação principal, "+ água" e "Falar com a Dani" |

## 4. Instalar na Tela de Início (iPhone) · A

| # | Faça | Deve aparecer |
| --- | --- | --- |
| 4.1 | Safari › Compartilhar › "Adicionar à Tela de Início" | O ícone do Toada na Tela de Início |
| 4.2 | Abra pelo ícone | O app abre no Hoje, sem a barra do Safari e já com a conta (sem pedir o código de novo) |
| 4.3 | Se o app pedir os avisos, "Permitir" | Um aviso de teste chega (se não chegar, anote: as chaves VAPID e o fuso, tarefas de 10/12) |

## 5. Comida e água · A

| # | Faça | Deve aparecer |
| --- | --- | --- |
| 5.1 | Comida › "Registrar refeição" › "Tirar foto" (um prato de verdade) | Na primeira foto, o pedido para mandar a foto à IA; depois, "Confira a refeição" com os itens e as quantidades |
| 5.2 | "Salvar refeição" | A refeição em Comida, com "Desfazer" por alguns segundos; as metas do dia andam |
| 5.3 | Registrar outra pelo código de barras (um pacote em casa) | O nome do produto e a porção; "Salvar" |
| 5.4 | No Hoje, "+ água" duas vezes | A água do dia sobe duas vezes o seu copo |
| 5.5 | Toque numa meta (calorias) | "Por que este número": a conta e os dados usados; "Entendi" volta |

## 6. Musculação · B

| # | Faça | Deve aparecer |
| --- | --- | --- |
| 6.1 | Treino › "Começar o treino de hoje" | O treino do dia ("Treino A"), os exercícios, "Como você está?" e "Começar" |
| 6.2 | "Começar" | O primeiro exercício, a série, a carga sugerida e "Feita" |
| 6.3 | "Feita" numa série | O descanso contando ("Descanso: 1:30"); depois, a próxima série |
| 6.4 | "Senti dor" uma vez | A pergunta de onde dói, sem número sugerido, com a opção de trocar ou pular |
| 6.5 | "Terminar o treino" | "Treino feito", "Como foi?" de 1 a 5 e "Salvar" |
| 6.6 | "Salvar"; depois Treino › "Histórico" | O treino de hoje no histórico; o Hoje marca o treino como feito |
| 6.7 | Treino › "Plano da semana" | Os dias da semana com o treino de cada um |

## 7. Corrida, caminhada e bike · C (a Polar · F)

| # | Faça | Deve aparecer |
| --- | --- | --- |
| 7.1 | Treino › a corrida de hoje (se o plano tiver) | "Corrida de hoje", "Antes de sair" (água, sal, comida) e "Registrar como foi" |
| 7.2 | Treino › "Registrar atividade" › "Caminhada", o tempo e o esforço (de 1 a 10), "Salvar" | A caminhada no histórico; o gasto do dia em Comida sobe |
| 7.3 | Você › Apps conectados › "Conectar a Polar" (só se a Polar estiver liberada) | A autorização na Polar e a volta com "Polar: conectada" |
| 7.4 | Depois de um treino no relógio | "Sua corrida chegou da Polar"; a análise da sessão com "Polar" ao lado de cada número |

## 8. Evolução · D

| # | Faça | Deve aparecer |
| --- | --- | --- |
| 8.1 | Evolução › "Registrar peso" | O peso de hoje e a tendência (sem conclusão com um ponto só) |
| 8.2 | Evolução › Peso e medidas › "Registrar medida" (a cintura) | A medida na lista |
| 8.3 | Evolução › Força | O exercício de hoje, com a força máxima estimada |
| 8.4 | Evolução › Corrida e bike | A caminhada do passo 7.2 |

## 9. A Dani · A

| # | Faça | Deve aparecer |
| --- | --- | --- |
| 9.1 | De Comida, "Falar com a Dani": "o que eu comi hoje está bom?" | A Dani responde sabendo que você veio da Comida, sem prometer resultado |
| 9.2 | Peça uma mudança ("posso trocar o treino de amanhã?") | Uma proposta com "Aplicar" e "Agora não" |

## 10. Você e a conta · A

| # | Faça | Deve aparecer |
| --- | --- | --- |
| 10.1 | Você › Privacidade e dados › "Baixar meus dados" | Um arquivo com o que você registrou hoje |
| 10.2 | Você › "Sair da conta" | A abertura do app |
| 10.3 | "Já tenho conta", o e-mail, o código | O Hoje de volta, com tudo o que você registrou |

## 11. O iPad (820 px) · todas

| # | Faça | Deve aparecer |
| --- | --- | --- |
| 11.1 | No iPad, abra o app, "Já tenho conta", o mesmo e-mail e o código | O Hoje com os mesmos registros do iPhone |
| 11.2 | Passe por Hoje, Comida, Treino, Evolução e Você, em pé e deitado | Nada cortado, nada rolando para o lado, a barra das seções sempre à vista |
| 11.3 | "+ água" no iPad e abra o Hoje no iPhone | A água do iPad aparece no iPhone |

## 12. Sem internet (iPhone) · A

| # | Faça | Deve aparecer |
| --- | --- | --- |
| 12.1 | Modo avião; abra o app pelo ícone; "+ água" | O app abre; a água entra, com "Sem internet agora. O que você registrou fica guardado aqui e sobe quando a conexão voltar." |
| 12.2 | Desligue o modo avião | A água sobe sozinha; no Hoje, o total é o mesmo |

## Depois do teste

Mande a lista do que deu diferente ao orquestrador. A conta de teste fica ou sai conforme a Q-306.

## Questões abertas para o Jean

- **Q-305:** com que e-mail você testa: o do administrador ou um segundo? Sugestão: um segundo e-mail (pode ser um
  apelido do Gmail ou do iCloud), para a sessão do administrador e a da conta de teste não se misturarem no iPad.
- **Q-306:** a conta de teste fica depois de sexta? Sugestão: fica até segunda, para comparar com o que os amigos
  virem, e depois sai por Você › Privacidade e dados › "Excluir conta" (testa a exclusão também).
