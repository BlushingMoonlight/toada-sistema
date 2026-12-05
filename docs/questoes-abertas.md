# Questões abertas

O que falta o Jean decidir, juntado de todos os documentos. Cada documento também termina com as suas questões, no
lugar em que elas aparecem.

Como funciona:

- cada questão tem um número (`Q-NNN`), o documento de onde veio e, quando dá, uma sugestão;
- quando o Jean responde, a resposta vira uma decisão (`DEC-NNN` em [decisoes.md](decisoes.md)) e a questão sai
  daqui, no mesmo PR;
- a lista completa da Fase 1 está na Issue "Fase 1 — índice".

Próximo número livre: **Q-196**. (A Q-129 ficou sem uso.)

Entre parênteses, os documentos de onde a questão veio. Cada um tem as suas questões no fim, com mais contexto.

## Em aberto

**A área do responsável, R3 a R5 (DEC-139, `fluxo/arvore.md`).** Os PRs 11a e 11b (o servidor e as telas) esperam
estas seis:

- **Q-190** A conversa com a Dani desligada pelo responsável (R3). O protótipo aprovado tem a opção, mas nada diz o
  que acontece. Sugestão: desligada, a conversa fica fechada como antes da confirmação (o adolescente vê "A conversa
  está desligada pelo seu responsável"), e as metas, o treino e os registros continuam; a Dani não manda nada além
  dos textos fixos de segurança (o valor crítico de exame, DEC-069, e os sinais de risco de `pesquisa/regulacao.md`),
  que continuam. O adolescente vê que o controle está ativo (ECA Digital).
- **Q-191** O responsável retirar os dados de saúde (R3). A DEC-135 já supõe que ele retira (o adolescente não dá de
  novo o que o responsável retirou), mas o protótipo não tem a opção. Sugestão: entra em R3, com a confirmação de
  nível 2, e o efeito é o da DEC-135: param o motor, a Dani, a comida, o treino e a evolução, e ficam só ver, baixar e
  apagar; o adolescente é avisado; só o responsável dá de novo.
- **Q-192** O tempo de uso (R4). A DEC-035 diz que o responsável "vê e muda" o tempo de uso, mas nenhum documento diz
  de onde vem o número nem se há limite. Sugestão: o app soma os minutos com a tela aberta e manda com a fila (só o
  total do dia, nada do que foi feito); R4 mostra a semana; e o responsável pode pôr um limite diário opcional, que
  o adolescente sabe que existe (o "muda" da DEC-035 e as ferramentas de supervisão de `pesquisa/regulacao.md`). O
  dado novo (os minutos por dia) entra no `fluxo/dados.md` e na Política.
- **Q-193** Encerrar o vínculo (R5). O protótipo diz que a conta fica "pausada" e os dados ficam 90 dias, mas o banco
  não tem esse estado para o vínculo encerrado (os 90 dias são da conta pausada por pagamento, DEC-033). Sugestão: a
  conta volta a esperar um responsável; um e-mail avisa o adolescente na hora; sem outro responsável em 90 dias, a
  conta é apagada, com e-mails 30 e 7 dias antes, como a pausada. Os mesmos 90 dias valeriam para a conta nova que
  nunca teve a confirmação, para as duas não terem regras diferentes; os dados que já estão no servidor ficam
  guardados nesse tempo, sem uso pela Dani.
- **Q-194** Excluir pelo responsável (R5). Hoje o e-mail com o "Desfazer" vai para o e-mail da conta, que é o do
  adolescente. Sugestão: o "Desfazer" vai ao responsável, que pediu; o adolescente recebe um aviso de que a conta será
  apagada em 7 dias e de que pode pedir ao responsável para desfazer. Nesses 7 dias, o adolescente continua podendo
  baixar os próprios dados (LGPD, art. 18): o aviso leva "Baixar meus dados", e o workflow 13 fica liberado para ele.
- **Q-195** O responsável dar uma permissão depois da confirmação (R3). A confirmação diz que as fotos "podem decidir
  depois", mas R3 diz "nunca mais aberto", e nada decide o caso em que o próprio adolescente retirou. Sugestão: o
  responsável só dá o que ele mesmo retirou, ou o que ficou em aberto na confirmação (as fotos), e nunca o que o
  adolescente retirou.

- **Q-189** Um e-mail novo do "Desfazer" para quem perdeu o primeiro (DEC-135). Hoje, se o e-mail do pedido de
  exclusão cai no spam ou se perde, não há como pedir outro, e a conta é apagada no 8º dia. Sugestão: na entrada, a
  mensagem "Esta conta está sendo excluída" ganha "Mandar o e-mail de novo", depois do código do e-mail; o código novo
  do "Desfazer" troca o anterior.

**Fora a Q-189 e as Q-190 a Q-195, nenhuma questão de produto em aberto.** As da trilha de design viraram decisões: a Q-186, a DEC-112 (substituída
pela DEC-115); a Q-187 (as ações rápidas do Hoje), a DEC-113; a Q-188 (a tela acesa no treino), a DEC-114. A Q-184 (o e-mail
dos códigos) virou a DEC-111. A última da Fase 2, a Q-174, virou a DEC-089; as do banco no Supabase (Q-175 a Q-179 e
Q-181) viraram as DEC-095 a DEC-099 e a DEC-101, e a Q-180 saiu com o Supabase (DEC-110); o nome do app (Q-182) virou a
DEC-102, e o artigo (Q-185), a DEC-105. Depois vêm as tarefas do Jean, separadas: não mudam o fluxo nem o desenho.

## Tarefas fora do esqueleto (DEC-031)

Não mudam o fluxo; são coisas a fazer.

A lista do que o Jean faz à mão é a [saas-standards#2](https://github.com/BlushingMoonlight/saas-standards/issues/2)
(ADR 0015): toda tarefa daqui está lá, e aqui fica o detalhe de cada uma.

**Do Jean**
- **Q-183** Antes do lançamento (DEC-103): a busca e o pedido da marca "Toada" no INPI (classes 9, 41, 42 e 44), o @
  no Instagram e o domínio (o `toada.app` e o `toadaapp.com.br` estavam livres em 01/12/2026). O passo a
  passo está em [pesquisa/marca.md](pesquisa/marca.md). Junta a antiga Q-009 (o domínio). Com o domínio, o e-mail do código passa
  para ele (DEC-111).
- **Q-060** Testar num iPhone e num iPad de verdade antes de cada entrega.
- **Q-155** Levar os protocolos de `conhecimento/` (Parte 2 da frente) ao CRN e ao CREF para revisão e assinatura, a
  cada mudança e uma vez por ano (DEC-058).
- **Q-153** A revisão da lista de valores críticos dos exames por um médico (patologista clínico ou clínico), junto com
  o CRN e o CREF (DEC-058, DEC-065).
- **Criar o cliente na Polar AccessLink** (`admin.polaraccesslink.com`, com a conta Polar Flow do Toada) antes da
  entrega 3, aceitando o acordo da API (DEC-080, DEC-084).
- **Pedir a parceria da Zepp com o CNPJ** (`dev.huami.com`) na entrega 6, a última (DEC-080, DEC-084). Levar as
  perguntas da seção 2.6 de `pesquisa/integracoes-relogios.md`.
- **Q-152** Pedir à PAR-Q+ Collaboration a licença para usar a PAR-Q+ brasileira no app (os termos pedem autorização
  por escrito, e pode haver taxa). Com ela, a triagem passa para a PAR-Q+ (DEC-061).

**Tarefas jurídicas do Jean (DEC-036)**
- **Q-006** Revisão geral de proteção de dados e saúde antes do lançamento (fortemente recomendada pelos 14 anos),
  incluindo o texto da devolução (DEC-034). Vai a um advogado (DEC-110).
- **Q-064** Como aferir a idade além da autodeclaração (ECA Digital e Decreto 12.880/2026). Até lá, a confirmação do responsável só pede o código no e-mail: um adolescente pode convidar outro e-mail dele mesmo, ou de um amigo, e confirmar sozinho (DEC-137). O ECA Digital e a LGPD (art. 14, § 5º) pedem um esforço razoável de verificação: tarefa jurídica do Jean, antes do PR 20.
- **Q-065** O que o responsável pode ver. O Toada já aplica o vínculo de 14 a 17 (DEC-035), mais do que a leitura
  mínima da lei; falta confirmar o limite do que ele vê (a proposta: não vê a conversa nem os registros de comida e
  peso).
- **Q-013** Quem é o encarregado de dados (DPO).
- **Q-016** Quem escreve e revisa as mensagens fixas de segurança e a lista de palavras de risco. Os rascunhos para
  revisar estão em `docs/design/voz.md`, seção 7 (DEC-049). A 7.1 (dor no peito) já foi aprovada (DEC-071).
  Fecha antes do PR 20 da entrega 1, o que abre o app (DEC-134; `docs/fase3/plano.md`, seção 6).
- **Q-018** A vigência da Res. CFN 856/2026 e o PL 2338/2023.
- **Q-011** O pedido da marca no INPI (pessoa física ou CNPJ; com ou sem agente), e a busca de "Dani" (o nome da IA,
  DEC-041) nas classes 9, 41 e 44.
- **Q-170** Confirmar se o consentimento de conexão do relógio (DEC-086), que cita a OpenAI como destino, cumpre o
  acordo da API da Polar (seção 3.1.1: nada a "fontes externas" sem permissão explícita; lei da Finlândia; a Polar pode
  cortar o acesso a qualquer momento).
- **Q-173** A licença do n8n: guardar os tokens OAuth das pessoas pode exigir a licença Embed. Perguntar a
  `license@n8n.io` antes da entrega 3.
- As cláusulas-padrão da ANPD com a OpenAI (DEC-016) e com o Asaas, se for o caso.
- **Q-156** O instrumento para mandar as linhas do exame de sangue à OpenAI (fora do Brasil) e o pedido de retenção
  zero (DEC-065).
- **Q-154** Pedir à USP a autorização de uso comercial da TBCA (licença NC-ND). Até lá, B12, vitamina D e folato ficam
  sem estimativa (DEC-064).

**De pesquisa** (trabalho das sessões do Claude, não do Jean)
- **Q-032** Segunda rodada para conferir os números marcados [não confirmado], incluindo o NASEM 2023. Uma rodada foi
  feita em 20/11/2026 (DEC-057); o NASEM 2023 e os coeficientes da Marinha seguem sem abrir. O preço da OpenAI
  não entra: o custo real é medido na prática pela área do administrador (DEC-037).

## Respondidas

| Questão | Decisão |
| --- | --- |
| Q-001 Público | DEC-009 |
| Q-002 Escopo (e Q-025, Q-026, Q-043) | DEC-010 |
| Q-003 Preço | DEC-013 |
| Q-004 Cobrança | DEC-014 |
| Q-005 Profissionais | DEC-011 |
| Q-007 Social | DEC-017 |
| Q-008 Nome da IA | DEC-008 |
| Q-010 Subtítulo de loja | Saiu da lista (DEC-031) |
| Q-012 Idade mínima | DEC-012 |
| Q-014 Gravidez, renal, insulina | DEC-022 |
| Q-015 e Q-066 Sal | DEC-029 |
| Q-017, Q-035 a Q-039, Q-041, Q-042, Q-044, Q-045, Q-062, Q-067 Começo e telas | DEC-027 |
| Q-019 a Q-021, Q-023, Q-024, Q-027 a Q-032 Dados e motor | DEC-029 |
| Q-022 Ciclo menstrual | DEC-021 |
| Q-033 Direção de design | DEC-006 |
| Q-034 Início | DEC-007 |
| Q-040 Calorias da foto | DEC-019 |
| Q-046 a Q-050, Q-052 A IA e os avisos | DEC-028 |
| Q-051 Tom | DEC-020 |
| Q-053 Onde servir o app | DEC-015 |
| Q-054 Hospedagem | DEC-003 (o banco: DEC-093) |
| Q-055 IA | DEC-016 |
| Q-056 a Q-058, Q-059 Técnica | DEC-030 (e DEC-018, avisos de falha) |
| Q-068 Teste sem cartão | DEC-032 |
| Q-069 Conta pausada | DEC-033 |
| Q-070 Devolução | DEC-034 |
| Q-071 Responsável aos 17 | DEC-035 |
| Q-063 e Q-073 Nome da IA | DEC-041 (Dani) |
| Q-080 Emoji | DEC-050 |
| Q-072 Direção visual | DEC-040 |
| Q-074 Gênero da IA | DEC-042 |
| Q-075 Trocar o nome | DEC-043 |
| Q-076 Tema | DEC-044 |
| Q-077 Vermelho | DEC-045 |
| Q-078 Ícones | DEC-046 |
| Q-079 Marca | DEC-047 |
| Q-081 e Q-150 Gestação e lactação | DEC-054 |
| Q-082 Modo profissional | DEC-052 |
| Q-083 Baixa energia | DEC-055 |
| Q-084, Q-085 e Q-148 Suplementos, rim e teto | DEC-056 |
| Q-086, Q-095, Q-128 e Q-151 Conferir os números | DEC-057 |
| Q-087, Q-096 a Q-101 e Q-104 O começo novo | DEC-061 (a PAR-Q+ pede licença: tarefa do Jean) |
| Q-088 e Q-120 O que os profissionais assinam e a revisão médica | DEC-058 |
| Q-089, Q-091 a Q-094 Treino | DEC-059 |
| Q-090 Teste de campo | DEC-060 |
| Q-102, Q-103 e Q-105 a Q-107 Inferir e campos novos | DEC-062 |
| Q-108 a Q-117 Informações novas | DEC-063 |
| Q-118, Q-141 a Q-147 e Q-149 Micronutrientes | DEC-064 |
| Q-119 a Q-127 Exames | DEC-065 |
| Q-130 a Q-140 Medidas corporais | DEC-066 |
| Q-157 a Q-164 As respostas do encaixe | DEC-068 |
| Q-165 O consentimento da primeira foto | DEC-072 |
| Q-166 O botão das Ideias de refeição | DEC-073 |
| Q-167 As calorias do treino | DEC-081 |
| Q-168 Os dados do relógio | DEC-082 |
| Q-169 e Q-172 As entregas da Polar e da Zepp | DEC-084 |
| Q-171 O adolescente conecta o relógio | DEC-083 |
| Q-170 e Q-173 | Tarefas jurídicas (DEC-080) |
| Q-174 Digitar o nome conta como toque | DEC-089 |
| Q-175 Região e plano do Supabase | DEC-095 |
| Q-176 Banco do n8n e Adminer | DEC-096 |
| Q-177 Entrada | DEC-097 |
| Q-178 Por onde o app chega ao banco | DEC-098 |
| Q-179 Backup | DEC-099 |
| Q-181 Dono das tabelas | DEC-101 |
| Q-180 O Supabase como operador | Saiu com o Supabase (DEC-110) |
| Q-061 País da VPS | Respondida pelo Jean em 01/12/2026: a VPS é a mesma do RXSync, na Hostinger, em São Paulo (fato, sem DEC) |
| Q-182 Nome do app | DEC-102 (Toada) |
| Q-184 O e-mail dos códigos sem domínio próprio | DEC-111 (duartecavalheiro.com, pelo Resend) |
| Q-185 O artigo do nome | DEC-105 ("o Toada") |
| Q-009 Domínio | Juntada à Q-183 (DEC-103: sem domínio por enquanto) |
| Q-186 A ferramenta do redesenho | DEC-112 (substituída pela DEC-115: o design em HTML) |
| Q-187 As ações rápidas do Hoje | DEC-113 |
| Q-188 A tela acesa no treino | DEC-114 (não) |
