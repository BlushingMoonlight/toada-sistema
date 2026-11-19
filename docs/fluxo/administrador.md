# Área do administrador

Escrito em 19/11/2026. Sem visual (ver [LEIA-ME.md](LEIA-ME.md)). É a área **só do Jean**, no jeito da Central da
RXSync (DEC-025). Entra na **entrega 1** (DEC-027). Os nomes dos dados entram em [dados.md](dados.md) e os workflows
em [arquitetura.md](arquitetura.md).

## Para que serve

Cuidar do Boora sem ver a vida de ninguém: as pessoas e as assinaturas, quanto a IA custa, o que falhou nos
workflows, quantos alertas de segurança aconteceram e os textos fixos de segurança. É o **único lugar dos avisos de
falha** (DEC-018): nada vai por e-mail, Telegram ou aviso no aparelho.

## O que nunca entra aqui

- **Nenhum conteúdo de saúde:** conversa com a IA, refeições, fotos, peso, medidas, gordura, triagem, condições de
  saúde, gravidez, ciclo menstrual, lesões, sono, memória da IA. Nem de uma pessoa, nem somado por pessoa.
- **Alertas de segurança só em número, somados** (por tipo e por semana), nunca ligados a uma pessoa.
- **Nenhum dado de pagamento** além do que o Asaas mostra no painel dele: nada de cartão nem CPF (o Boora não guarda,
  [assinatura.md](assinatura.md)).
- Nada de SQL livre, credenciais, conteúdo das execuções do n8n, ligar ou desligar workflow.

## Entrada e segurança

O mesmo esquema da Central da RXSync:

- **Quem entra:** só o e-mail do Jean, gravado no banco; trocar o e-mail é só por SQL num PR.
- **Dois fatores:** senha (no mínimo 12 caracteres) e um código de 6 dígitos mandado ao e-mail do Jean, que vale 10
  minutos e uma vez só.
- **Lembrar o aparelho:** depois da primeira entrada, o aparelho é lembrado (30 dias sem uso, 90 dias no máximo).
- **Sessão:** 8 horas no máximo e 30 minutos sem uso; lista de aparelhos, "encerrar" um e "Sair de todos".
- **Bloqueio:** 5 tentativas erradas do mesmo lugar em 15 minutos bloqueiam por 15 minutos.
- **Registro (12 meses):** cada entrada, tentativa errada, bloqueio, ação e mudança (antes e depois). Nunca senha,
  código ou segredo.
- **Níveis de confirmação** (como na RXSync): 0 com "Desfazer"; 1 "Salvar"; 2 uma janela que diz o que acontece;
  3 digitar o nome da pessoa ou da coisa.
- **Onde fica:** um endereço próprio dentro do site do Boora, que não aparece em lugar nenhum do app. O site é
  público, mas tudo o que a área mostra vem do servidor, só com a sessão do Jean.

## A árvore

```mermaid
flowchart TD
    AH["Hoje do administrador"]
    AP["Pessoas"]
    AA["Assinaturas"]
    AI["Custo de IA"]
    AF["Falhas"]
    AS["Segurança das pessoas<br/>(só números)"]
    AT["Textos fixos"]
    AY["Sistema"]

    AH --- AP
    AH --- AA
    AH --- AI
    AH --- AF
    AH --- AS
    AH --- AT
    AH --- AY

    AP --> AP2["Ficha da pessoa"]
    AA --> AA2["Pagamentos e atrasos"]
    AI --> AI2["Por pessoa"]
    AF --> AF2["Falha"]
    AT --> AT2["Texto e versões"]
    AY --> AY2["Entrada e aparelhos"]
    AY --> AY3["Chaves"]
```

### Hoje do administrador — 0 toques

- **Para que serve:** ver em segundos se precisa fazer algo.
- **Ação principal:** abrir a primeira coisa que espera o Jean.
- **O que mostra, nesta ordem:**
  1. **se o servidor não respondeu**, isso vem antes de tudo: "O servidor não respondeu às HH:MM", com a última vez que
     respondeu (ver "Falhas", abaixo);
  2. **as rotinas:** a última cópia diária do n8n e a última rodada de cada rotina (assinatura, avisos, ajuste da semana,
     custo de IA, limpeza), com destaque quando uma atrasa **mais de 26 horas**;
  3. o que espera o Jean: falhas abertas (DEC-018), atrasos de pagamento de hoje, versão de texto fixo esperando
     publicação;
  4. os números do dia: pessoas ativas na semana, em teste, assinantes (mensal e anual), pausadas;
  5. o mês: receita, testes que viraram assinatura, cancelamentos, **custo de IA e a porcentagem dele sobre a
     receita**;
  6. alertas de segurança da semana, em número (sem pessoa).

### Pessoas — 1 toque

- **Para que serve:** achar uma pessoa e cuidar da conta dela.
- **Ação principal:** buscar pelo e-mail.
- **Filtros:** em teste, ativas, atrasadas, pausadas, canceladas, sendo excluídas, de 14 a 17 anos.
- **Ficha da pessoa (2 toques):**
  - **conta:** e-mail, nome, faixa etária (não a data), data da conta, último uso, se o app está instalado e os avisos
    ligados;
  - **assinatura:** estado, plano, quem paga (a pessoa ou o responsável), próxima cobrança, os pagamentos (data, valor,
    estado), o link para a cobrança no Asaas;
  - **uso:** dias com uso na semana e no mês, quantos registros por tipo (só a contagem: refeições, água, treinos,
    pesagens), quantas mensagens com a IA;
  - **custo de IA da pessoa no mês;**
  - **ações (até 3 à vista, o resto em "Mais"):** reenviar o link de pagamento (nível 1); estender o teste (nível 2,
    com o motivo); mandar os dados da pessoa ao e-mail dela (nível 1); em "Mais": cancelar a assinatura (nível 2),
    devolver um pagamento (nível 3), pausar ou reativar o acesso (nível 2) e, no fim e separado, excluir a conta a
    pedido da pessoa (nível 3).
- A ficha **não** mostra nada de saúde, nem a conversa, nem os alertas de segurança da pessoa.

### Assinaturas — 1 toque

- **Para que serve:** saber como está o dinheiro.
- **Ação principal:** abrir os atrasos.
- **O que mostra:** receita do mês (o anual dividido por 12), assinantes mensais e anuais, testes começados e
  convertidos (nos últimos 30 dias), atrasos abertos, cancelamentos e os motivos escolhidos (contagem), pausadas e quantas
  serão apagadas nos próximos 30 dias, as assinaturas pagas por um responsável (contagem).
- **Pagamentos e atrasos (2 toques):** a lista dos atrasos, cada um com a pessoa e "Reenviar o link".

### Custo de IA — 1 toque

- **Para que serve:** ver se a IA cabe na mensalidade ([tecnico.md](../pesquisa/tecnico.md), seção 8).
- **Ação principal:** abrir as pessoas que mais gastam.
- **O que mostra:** o total do mês em dólar e em real; a porcentagem sobre a receita; por função (conversa, fotos,
  resumo da semana, avisos); por modelo; a média por pessoa ativa; a evolução por semana.
- **Por pessoa (2 toques):** as que mais gastaram no mês, com o número de fotos e de mensagens (só a contagem).
- **Preço por milhão de tokens** de cada modelo: um ajuste que o Jean muda quando a OpenAI muda o preço (nível 2). A
  conta usa os tokens que a OpenAI devolve em cada resposta.

### Falhas — 1 toque

- **Para que serve:** o único lugar dos avisos de falha (DEC-018).
- **Ação principal:** abrir a falha mais recente sem resolver.
- **O que mostra:** cada falha com o workflow (pelo número), o tipo do erro, quando aconteceu e quantas vezes repetiu.
  Nunca o conteúdo da execução (pode ter dado de saúde).
- **Falha (2 toques):** o detalhe técnico sem dado pessoal e "Marcar como resolvida" (nível 0, com "Desfazer").
- **Quando o próprio servidor cai (o n8n ou o Postgres):** a área não consegue pedir nada ao servidor, então não
  daria para mostrar a pior falha. Por isso:
  - a página do administrador é estática (no GitHub Pages, como o app) e, ao abrir, **tenta falar com o servidor**.
    Sem resposta, ela mostra primeiro, no Hoje: "O servidor não respondeu às HH:MM", com a última vez que respondeu,
    guardada no próprio aparelho;
  - as rotinas com mais de 26 horas sem rodar aparecem em destaque no Hoje (item 2 acima), mesmo quando o servidor
    responde: é o sinal de que algo parou sem dar erro;
  - continua sem e-mail e sem Telegram (DEC-018): o aviso aparece quando o Jean abre a área.

### Segurança das pessoas — 1 toque

- **Para que serve:** ver se as regras de segurança estão funcionando, sem ver ninguém.
- **Ação principal:** nenhuma; é só leitura.
- **O que mostra:** por semana, quantos alertas de cada tipo ([ia.md](ia.md), seção 7): dor no peito, triagem com
  cuidado, lesão, sinais de transtorno alimentar, gravidez, adolescente pedindo perda de peso, palavras de risco.
  Quantos estão ativos. **Sem nome, sem e-mail, sem conteúdo.** Números abaixo de 5 aparecem como "menos de 5", para
  ninguém ser identificado.

### Textos fixos — 1 toque

- **Para que serve:** cuidar das mensagens de segurança e da lista de palavras de risco, que são texto fixo e não são
  geradas pela IA (DEC-011).
- **Ação principal:** abrir um texto.
- **Texto e versões (2 toques):** a versão em uso, as anteriores (com data) e "Nova versão". A versão nova fica como
  **rascunho** até "Publicar" (nível 3); quem revisa o texto antes de publicar é a tarefa Q-016. Publicar grava no
  registro quem e quando.

### Sistema — 1 toque

- **Entrada e aparelhos (2 toques):** os aparelhos lembrados, as sessões, "Sair de todos" e o registro.
- **Chaves (2 toques):** liga e desliga, com nível 2 e registro. Por exemplo: a cobrança em teste ou em produção no
  Asaas; desligar a foto do prato numa emergência de custo (o app explica que a foto está indisponível e oferece a
  busca e o código de barras).
- O estado dos workflows (o resumo também está no Hoje): a última execução de cada rotina (cópia do n8n, rotina da assinatura, avisos, ajuste da
  semana).

## Toques

| O que | Toques do Hoje do administrador |
| --- | --- |
| Ver se há falha nova | 0 (está no Hoje) |
| Ver se o servidor caiu | 0 (é a primeira coisa do Hoje quando não responde) |
| Ver se uma rotina parou (mais de 26 horas) | 0 (está no Hoje) |
| Abrir uma falha e marcar como resolvida | 2 |
| Achar uma pessoa e reenviar o link de pagamento | 3 (Pessoas, buscar, a ação) |
| Ver o custo de IA do mês | 1 |
| Publicar uma versão nova de um texto fixo | 4 (Textos fixos, o texto, "Nova versão" e "Publicar") |

## O que roda por trás

Detalhe em [arquitetura.md](arquitetura.md) (faixa 70–79, DEC-030):

- **75 - Admin - Entrada:** senha, código, lembrança do aparelho, sessão e bloqueio.
- **76 - Admin - Telas e ações:** lê as telas e faz as ações, com o nível de confirmação e o registro.
- **77 - Admin - Custo de IA:** todo dia, soma os tokens de cada chamada à IA (gravados por quem chamou) vezes o preço
  do modelo.
- **01 - Sistema - Falhas:** grava cada falha só com o tipo do erro; a área do administrador lê dali.

## Questões abertas para o Jean

Nenhuma decisão de produto em aberto. Quem revisa os textos fixos de segurança antes de "Publicar" é a tarefa Q-016,
para o advogado (DEC-031).
