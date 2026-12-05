# Questões abertas

O que falta o Jean decidir, juntado de todos os documentos. Cada documento também termina com as suas questões, no
lugar em que elas aparecem.

Como funciona:

- cada questão tem um número (`Q-NNN`), o documento de onde veio e, quando dá, uma sugestão;
- quando o Jean responde, a resposta vira uma decisão (`DEC-NNN` em [decisoes.md](decisoes.md)) e a questão sai
  daqui, no mesmo PR;
- a lista completa da Fase 1 está na Issue "Fase 1 — índice".

Próximo número livre: **Q-205**. (A Q-129 ficou sem uso.)

Entre parênteses, os documentos de onde a questão veio. Cada um tem as suas questões no fim, com mais contexto.

## Em aberto

- **Q-198** Quanto tempo o tempo de uso fica guardado (DEC-140, DEC-143, `fluxo/dados.md`, `tempo_uso`). O
  responsável vê só a semana (R4), e o servidor guarda o total de cada dia até a conta ser apagada, porque nenhum
  documento diz outro prazo. Sugestão: guardar só os últimos 14 dias (a semana de R4 e a anterior), e a limpeza diária
  apaga o resto; o "Baixar meus dados" leva o que estiver guardado.
- **Q-199** O responsável novo e a saúde que o adolescente retirou (DEC-091, DEC-140, DEC-143). Na confirmação, a
  autorização dos dados de saúde é obrigatória (DEC-091) e volta a valer. Mas, se o adolescente retirou a saúde em V10
  e depois um responsável novo confirma (o anterior encerrou o vínculo), a saúde volta sem o adolescente fazer nada, e
  a DEC-140 diz que o responsável nunca dá de novo o que o adolescente retirou. Hoje fica como a DEC-091. Sugestão: a
  confirmação grava a autorização do responsável, mas, se a última palavra do adolescente foi retirar, a saúde continua
  desligada até ele dar de novo em V10 (o responsável vê em R3 "Desligada por ele").
- **Q-200** Duas leituras que o PR 11a fez sem decisão (DEC-143). (1) Como o adolescente fica sabendo que o
  responsável retirou a saúde (a DEC-140 diz que ele "é avisado"): hoje, só pela própria tela (V10 mostra "Retirada
  pelo responsável"); os avisos no aparelho chegam com o workflow 50. (2) A conta que volta pelo "Desfazer" continua
  com a data de antes para os 90 dias sem responsável. Sugestão: as duas como estão; quando o 50 existir, um aviso no
  aparelho também.
- **Q-201** Onde fica o e-mail do administrador (`fluxo/administrador.md`, "Entrada e segurança"). O desenho diz
  "gravado no banco; trocar o e-mail é só por SQL num PR", mas os repositórios estão públicos (desde 05/12/2026) e o
  e-mail do Jean não pode ir para um SQL. Sugestão: um segredo `ADMIN_EMAIL` no GitHub do `toada-sistema`, que a
  Action "Publicar no banco e no n8n" manda ao workflow 00 para gravar no banco; trocar o e-mail é trocar o segredo e
  rodar a Action. Nada do e-mail fica no repositório nem nos logs.
- **Q-202** Como o Jean cria a primeira senha do administrador (a entrada pede e-mail, senha e código, mas nenhum
  fluxo diz de onde vem a senha). Sugestão, como na Central da RXSync: sem senha gravada, o primeiro acesso manda um
  código ao e-mail do administrador e, com ele, pede a senha nova (no mínimo 12 caracteres); depois disso, a entrada
  normal. Esqueceu a senha: o mesmo caminho, pelo "Esqueci a senha", com o código no e-mail e o registro.
- **Q-203** Quem liga de novo uma permissão que um responsável retirou depois que o vínculo dele acabou (DEC-143,
  DEC-144). A saúde volta na confirmação do responsável novo (Q-199), e as fotos também, se ele as marca; o resto (os
  avisos, e as fotos não marcadas na confirmação) hoje ninguém liga: o adolescente não dá de novo o que o responsável
  retirou (DEC-035), e o responsável novo só dá de novo o que ele mesmo retirou. Sugestão: o responsável novo pode dar de novo o que outro
  responsável retirou (ele assume a palavra do responsável); o que o adolescente retirou continua só com o
  adolescente.
- **Q-204** O tempo de uso em mais de um aparelho no mesmo dia (DEC-144). Hoje o servidor fica com o maior total que
  chegou para o dia, então dois aparelhos não somam. Sugestão: cada aparelho manda o seu total com um código do
  aparelho (sem nada que o identifique fora do Toada), o servidor guarda por aparelho e R4 e o limite usam a soma.

**Fora as Q-198 a Q-204, nenhuma questão de produto em aberto.** As Q-196 e Q-197 viraram a DEC-142, e as Q-189 a Q-195, as DEC-140 e
DEC-141 (05/12/2026). As da trilha de design viraram decisões: a Q-186, a DEC-112 (substituída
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
| Q-189 Um e-mail novo do "Desfazer" | DEC-141 |
| Q-190 A conversa desligada pelo responsável | DEC-140 |
| Q-191 O responsável retirar os dados de saúde | DEC-140 |
| Q-192 O tempo de uso | DEC-140 |
| Q-193 Encerrar o vínculo | DEC-140 |
| Q-194 Excluir pelo responsável | DEC-140 |
| Q-195 O responsável dar uma permissão depois | DEC-140 |
| Q-196 O limite diário de tempo que passa | DEC-142 |
| Q-197 O e-mail novo do "Desfazer" pedido pelo responsável | DEC-142 |
